defmodule HelpdeskPtik.Verification do
  alias HelpdeskPtik.Repo
  alias HelpdeskPtik.EmailVerificationCodes
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Helpdesk.Email
  alias HelpdeskPtik.Mailer

  @moduledoc """
    modul ini berisi logic backend untuk generate OTP
    menggunakan generator nomor acak bawaan Erlang/OTP
  """

  @otp_expiration_minutes 5
  @resend_cooldown_seconds 60
  @max_attempts 5

  def generate_otp do
    :crypto.strong_rand_bytes(4)
        |> :binary.decode_unsigned()
        |> rem(1_000_000)
        |> Integer.to_string()
        |> String.pad_leading(6, "0")
  end

  @doc """
    insert verification code / otp to database
  """

  def create_verification(email) do
    verification = Helpdesk.get_email_verification_otp(email)
    req = Helpdesk.get_request_registration(email)

    cond do
      is_nil(req) ->
        {:error, :registration_not_found}

      not is_nil(verification) ->
        case verification do
          %EmailVerificationCodes{verified_at: verified_at} = verification
          when not is_nil(verified_at) ->
            {:ok, verification}

          %EmailVerificationCodes{} ->
            resend_code(verification)
        end

      true ->
        otp = generate_otp()
        code_hash = Pbkdf2.hash_pwd_salt(otp)
        time_now = DateTime.utc_now()
        expired_at = DateTime.add(time_now, @otp_expiration_minutes * 60, :second)

        attrs = %{
          email: email,
          code_hash: code_hash,
          expired_at: expired_at,
          attempts: 0,
          last_sent: time_now,
          registration_request_id: req.id
        }

        case Helpdesk.insert_email_verification_codes(
              %EmailVerificationCodes{},
              attrs
            ) do
          {:ok, verification} ->
            case send_email_otp(email, otp) do
              {:ok, _} -> {:ok, verification}
              {:error, reason} -> {:error, reason}
            end

          {:error, changeset} ->
            {:error, changeset}
        end
    end
  end

  @doc"""
    verifikasi code otp
  """
  def verify_code(%EmailVerificationCodes{} = verification, input_code) do
    cond do
      not is_nil(verification.verified_at) ->
        {:error, :already_verified}
      DateTime.compare(DateTime.utc_now(), verification.expired_at) == :gt ->
        {:error, :expired_code}
      verification.attempts >= @max_attempts ->
        {:error, :too_many_attempts}
      Pbkdf2.verify_pass(input_code, verification.code_hash) ->
        verification
          |> EmailVerificationCodes.changeset(%{verified_at: DateTime.utc_now()})
          |> Repo.update()
      true ->
        verification
          |> EmailVerificationCodes.changeset(%{attempts: verification.attempts + 1})
          |> Repo.update()
        {:error, :invalid_code}
    end
  end

  @doc"""
    resend code otp
  """

  def resend_code(%EmailVerificationCodes{} = verification) do
    time_now = DateTime.utc_now()
    cond do
      not is_nil(verification.verified_at) ->
        {:error, :email_verified}
      not is_nil(verification.last_sent) and
        DateTime.diff(time_now, verification.last_sent, :second)
          < @resend_cooldown_seconds ->
            {:error, :cooldown}
      true ->
        otp = generate_otp()
        code_hash = Pbkdf2.hash_pwd_salt(otp)
        expired_at = DateTime.add(time_now, @otp_expiration_minutes * 60, :second)

        attrs = %{
          email: verification.email,
          code_hash: code_hash,
          expired_at: expired_at,
          attempts: 0,
          last_sent: time_now
        }

        case Helpdesk.update_email_verification_codes(verification, attrs) do
          {:ok, verification} ->
            case send_email_otp(verification.email, otp) do
              {:ok, _result} ->
                {:ok, verification}

              {:error, reason} ->
                {:error, {:email_delivery_failed, reason}}
            end
        end
    end
  end

  defp send_email_otp(email, otp) do
    email
    |> Email.send_otp(otp)
    |> Mailer.deliver()
  end
end


defmodule HelpdeskPtik.PasswordReset do
  alias HelpdeskPtik.Repo
  alias HelpdeskPtik.Accounts.User
  alias HelpdeskPtik.PasswordResetCode
  alias HelpdeskPtik.Helpdesk.Email
  alias HelpdeskPtik.Mailer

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


  def create_reset_code(email) do
    email = String.trim(email) |> String.downcase()
    user = Repo.get_by(User, email: email)

    cond do
      is_nil(user) ->
        {:error, :user_not_found}

      is_nil(user.hashed_password) or user.hashed_password == "" ->
        {:error, :password_not_available}

      true ->
        verification = get_latest_reset_code(user.id)

        if is_nil(verification) do
          create_new_code(user)
        else
          resend_code(verification)
        end
    end
  end

  defp create_new_code(user) do
    otp = generate_otp()
    time_now = DateTime.utc_now() |> DateTime.truncate(:second)
    expired_at = DateTime.add(time_now, @otp_expiration_minutes * 60, :second)

    attrs = %{
      user_id: user.id,
      code_hash: Pbkdf2.hash_pwd_salt(otp),
      expired_at: expired_at,
      attempts: 0,
      last_sent: time_now
    }

    case Repo.insert(PasswordResetCode.changeset(%PasswordResetCode{}, attrs)) do
      {:ok, verification} ->
        case send_email_otp(user.email, otp) do
          {:ok, _} ->
            {:ok, verification}

          {:error, reason} ->
            Repo.update(
              PasswordResetCode.changeset(verification, %{used_at: time_now})
            )

            {:error, reason}
        end

      {:error, changeset} ->
        {:error, changeset}
    end
  end


  def get_latest_reset_code(user_id) do
    import Ecto.Query

    Repo.one(
      from c in PasswordResetCode,
        where: c.user_id == ^user_id,
        order_by: [desc: c.inserted_at, desc: c.id],
        limit: 1
    )
  end


  def verify_code(%PasswordResetCode{} = verification, input_code) do
    time_now = DateTime.utc_now() |> DateTime.truncate(:second)

    cond do
      not is_nil(verification.used_at) ->
        {:error, :already_used}

      not is_nil(verification.verified_at) ->
        {:error, :already_verified}

      DateTime.compare(time_now, verification.expired_at) != :lt ->
        {:error, :expired_code}

      verification.attempts >= @max_attempts ->
        {:error, :too_many_attempts}

      Pbkdf2.verify_pass(input_code, verification.code_hash) ->
        verification
        |> PasswordResetCode.changeset(%{verified_at: time_now})
        |> Repo.update()

      true ->
        case Repo.update(
               PasswordResetCode.changeset(verification, %{
                 attempts: verification.attempts + 1
               })
             ) do
          {:ok, _verification} ->
            {:error, :invalid_code}

          {:error, changeset} ->
            {:error, changeset}
        end
    end
  end

  def resend_code(%PasswordResetCode{} = verification) do
    time_now = DateTime.utc_now() |> DateTime.truncate(:second)

    cond do
      not is_nil(verification.last_sent) and
          DateTime.diff(time_now, verification.last_sent, :second) <
            @resend_cooldown_seconds ->
        {:error, :cooldown}

      true ->
        otp = generate_otp()
        expired_at = DateTime.add(time_now, @otp_expiration_minutes * 60, :second)

        attrs = %{
          code_hash: Pbkdf2.hash_pwd_salt(otp),
          expired_at: expired_at,
          attempts: 0,
          last_sent: time_now,
          verified_at: nil,
          used_at: nil
        }

        case Repo.update(PasswordResetCode.changeset(verification, attrs)) do
          {:ok, verification} ->
            case get_user_email(verification.user_id) do
              nil ->
                {:error, :user_not_found}

              email ->
                case send_email_otp(email, otp) do
                  {:ok, _} -> {:ok, verification}
                  {:error, reason} -> {:error, reason}
                end
            end

          {:error, changeset} ->
            {:error, changeset}
        end
    end
  end


  def reset_password(%PasswordResetCode{} = verification, new_password) do
    time_now = DateTime.utc_now() |> DateTime.truncate(:second)

    cond do
      not is_nil(verification.used_at) ->
        {:error, :already_used}

      is_nil(verification.verified_at) ->
        {:error, :not_verified}

      DateTime.compare(time_now, verification.expired_at) != :lt ->
        {:error, :expired_code}

      not is_binary(new_password) or String.length(new_password) < 12 ->
        {:error, :invalid_password}

      true ->
        user = Repo.get(User, verification.user_id)

        if is_nil(user) do
          {:error, :user_not_found}
        else
          hashed_password = Pbkdf2.hash_pwd_salt(new_password)

          Repo.transaction(fn ->
            case Repo.update(
                  Ecto.Changeset.change(user,
                    hashed_password: hashed_password
                  )
                ) do
              {:ok, updated_user} ->

                case Repo.update(
                      PasswordResetCode.changeset(verification, %{
                        used_at: time_now
                      })
                    ) do
                  {:ok, _verification} ->
                    updated_user

                  {:error, changeset} ->
                    Repo.rollback(changeset)
                end

              {:error, changeset} ->
                Repo.rollback(changeset)
            end
          end)
          |> case do
            {:ok, updated_user} ->
              {:ok, updated_user}

            {:error, reason} ->
              {:error, reason}
          end
        end
    end
  end

  defp get_user_email(user_id) do
    case Repo.get(User, user_id) do
      nil -> nil
      user -> user.email
    end
  end

  defp send_email_otp(email, otp) do
    email
    |> Email.password_reset_otp(otp)
    |> Mailer.deliver()
  end
end

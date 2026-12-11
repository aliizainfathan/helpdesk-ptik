defmodule HelpdeskPtik.EmailVerificationCodes do
  use Ecto.Schema
  import Ecto.Changeset

  alias HelpdeskPtik.RegistrationRequest

  schema "email_verification_codes" do
    belongs_to :registration_request, RegistrationRequest

    field :email, :string
    field :code_hash, :string
    field :expired_at, :utc_datetime
    field :attempts, :integer, default: 0
    field :verified_at, :utc_datetime
    field :last_sent, :utc_datetime

    timestamps(type: :utc_datetime)
  end

  def changeset(email_verification_codes, attrs) do
    email_verification_codes
    |> cast(attrs, [
      :registration_request_id,
      :email,
      :code_hash,
      :expired_at,
      :attempts,
      :verified_at,
      :last_sent
    ])
    |> validate_required([
      :registration_request_id,
      :email,
      :code_hash,
      :expired_at,
      :attempts
    ])
    |> foreign_key_constraint(:registration_request_id)
  end
end

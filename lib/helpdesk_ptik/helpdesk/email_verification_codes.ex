defmodule HelpdeskPtik.EmailVerificationCodes do
  use Ecto.Schema
  import Ecto.Changeset

  schema "email_verification_codes" do
    field :email, :string
    field :code_hash, :string
    field :expired_at, :utc_datetime
    field :attempts, :integer, default: 0
    field :verified_at, :utc_datetime
    field :last_sent, :utc_datetime

    timestamps(type: :utc_datetime)
  end

  def changeset(registration_request, attrs) do
    registration_request
      |> cast(attrs, [:email, :code_hash, :expired_at, :attempts, :verified_at, :last_sent])
      |> validate_required([:email, :code_hash, :expired_at, :attempts])
  end
end

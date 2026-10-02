defmodule HelpdeskPtik.EmailVerificationCodes do
  use Ecto.Schema
  import Ecto.Changeset

  schema "email_verification_codes" do
    belongs_to :registration_request, HelpdeskPtik.RegistrationRequest,
    foreign_key: :registrattion_request_id, references: :id, type: :integer

    field :email, :string
    field :code_hash, :string
    field :expired_at, :utc_datetime
    field :attemps, :integer, default: 0
    field :verified_at, :utc_datetime
    field :last_sent, :utc_datetime

    timestamps(type: :utc_datetime)
  end

  def changeset(registration_request, attrs) do
    registration_request
      |> cast(attrs, [:registration_request, :email, :code_hash, :expired_at, :attemps, :verified_at, :last_sent])
      |> validate_required([:email, :code_hash, :expired_at, :attemps])
  end
end

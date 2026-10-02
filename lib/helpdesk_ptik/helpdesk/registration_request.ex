defmodule HelpdeskPtik.RegistrationRequest do
  use Ecto.Schema
  import Ecto.Changeset

  schema "registration_request" do
      field :nim, :string
      field :name, :string
      field :email, :string
      field :password, :string
      field :ktm_key, :string
      field :status, :string
      field :rejected_reason, :string
      field :reviewed_by, :string
      field :reviewed_at, :utc_datetime

      timestamps(type: :utc_datetime)

      has_many :email_verification_codes, HelpdeskPtik.EmailVerificationCodes
  end

  def changeset(registration, attrs) do
    registration
      |> cast(attrs, [:nim, :name, :email, :password, :ktm_key, :status,
          :rejected_reason, :reviewed_by, :reviewed_at])
      |> validate_required([:nim, :name, :email, :password])
      |> validate_format(:email, ~r/^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/)
      |> validate_format(:password, ~r/^.{8,}$/)
  end

end

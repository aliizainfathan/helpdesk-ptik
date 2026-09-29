defmodule HelpdeskPtik.RegistrationRequest do
  use Ecto.Schema
  import Ecto.Changeset

  schema "registration_request" do
      field :nim, :string
      field :nama, :string
      field :email, :string
      field :password, :string
      field :ktm_key, :string
      field :status, :string
      field :rejected_reason, :string
      field :reviewed_by, :string
      field :reviewed_at, :utc_datetime

      timestamps(type: :utc_datetime)

  end

  def changeset(registration, attrs) do
    registration
      |> cast(attrs, [:nim, :nama, :email, :password, :ktm_key, :status,
          :rejected_reason, :reviewed_by, :reviewed_at])
      |> validate_required([:nim, :nama, :email, :password, :ktm_key])
  end
end

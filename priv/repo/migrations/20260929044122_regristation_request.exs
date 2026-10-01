defmodule HelpdeskPtik.Repo.Migrations.RegristationRequest do
  use Ecto.Migration

  def change do
    create table(:registration_request) do
      add :nim, :string
      add :name, :string
      add :email, :citext
      add :password, :string
      add :ktm_key, :string
      add :status, :string
      add :rejected_reason, :string
      add :reviewed_by, :string
      add :reviewed_at, :utc_datetime

      timestamps(type: :utc_datetime)

    end
  end
end

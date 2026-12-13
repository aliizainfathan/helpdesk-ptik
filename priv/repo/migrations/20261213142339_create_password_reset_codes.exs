defmodule HelpdeskPtik.Repo.Migrations.CreatePasswordResetCodes do
  use Ecto.Migration


  def change do
    create table(:password_reset_codes) do
      add :user_id, references(:users, on_delete: :delete_all),
        null: false

      add :code_hash, :string, null: false
      add :expired_at, :utc_datetime, null: false
      add :attempts, :integer, default: 0, null: false
      add :last_sent, :utc_datetime
      add :verified_at, :utc_datetime
      add :used_at, :utc_datetime

      timestamps(type: :utc_datetime)
    end

    create index(:password_reset_codes, [:user_id])
  end

end

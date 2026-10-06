defmodule HelpdeskPtik.Repo.Migrations.EmailVerificationCodes do
  use Ecto.Migration

  def change do
    create table(:email_verification_codes) do
      add :email, :string, null: false
      add :code_hash, :string, null: false
      add :expired_at, :utc_datetime, null: false
      add :attempts, :integer, default: 0, null: false
      add :verified_at, :utc_datetime
      add :last_sent, :utc_datetime
      timestamps(type: :utc_datetime)
    end

    create index(:email_verification_codes, [:email])

  end
end

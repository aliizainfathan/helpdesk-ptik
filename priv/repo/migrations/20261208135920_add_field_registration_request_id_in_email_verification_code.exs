defmodule HelpdeskPtik.Repo.Migrations.AddFieldRegistrationRequestIdInEmailVerificationCode do
  use Ecto.Migration

  def change do
    alter table(:email_verification_codes) do
      add :registration_request_id,
          references(:registration_request, on_delete: :delete_all),
          null: true
    end

    create index(:email_verification_codes, [:registration_request_id])
  end
end

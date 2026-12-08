defmodule HelpdeskPtik.Repo.Migrations.AddFieldInRegistrationRequestTable do
  use Ecto.Migration

  def change do
    alter table(:registration_request) do
      add :study_program, :string
      add :faculty, :string
    end
  end
end


defmodule HelpdeskPtik.Repo.Migrations.CreateStudentProfiles do
  use Ecto.Migration

  def change do
    create table(:student_profiles) do
      add :user_id,
          references(:users, on_delete: :delete_all),
          null: false

      add :nim, :string, null: false
      add :faculty, :string
      add :study_program, :string
      add :academic_year, :string
      add :phone, :string

      timestamps(type: :utc_datetime)
    end

    create unique_index(:student_profiles, [:user_id])
    create unique_index(:student_profiles, [:nim])
  end
end

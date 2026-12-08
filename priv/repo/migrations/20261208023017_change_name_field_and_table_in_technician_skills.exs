defmodule HelpdeskPtik.Repo.Migrations.ChangeNameFieldAndTableInTechnicianSkills do
  use Ecto.Migration

  def change do
    rename table(:technisian_skils), to: table(:technician_skills)

    rename table(:technician_skills), :technisian_id, to: :technician_id
    rename table(:technician_skills), :skil_id, to: :skill_id
  end
end

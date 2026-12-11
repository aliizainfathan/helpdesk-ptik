defmodule HelpdeskPtik.Repo.Migrations.AllowNullNimOnStudentProfiles do
  use Ecto.Migration

  def change do
    alter table(:student_profiles) do
      modify :nim, :string, null: true
    end
  end
end

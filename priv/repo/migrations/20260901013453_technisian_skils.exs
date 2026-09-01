defmodule HelpdeskPtik.Repo.Migrations.TechnisianSkils do
  use Ecto.Migration

  def change  do
    create table(:technisian_skils) do
      add :technisian_id, references(:users, on_delete: :nothing), null: false
      add :skil_id, references(:categories, on_delete: :nothing), null: false

      timestamps()
    end
  end
end

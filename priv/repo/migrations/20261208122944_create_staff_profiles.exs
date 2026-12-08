
defmodule HelpdeskPtik.Repo.Migrations.CreateStaffProfiles do
  use Ecto.Migration

  def change do
    create table(:staff_profiles) do
      add :user_id,
          references(:users, on_delete: :delete_all),
          null: false

      add :nip, :string
      add :nidn, :string
      add :position, :string
      add :department, :string
      add :phone, :string

      timestamps(type: :utc_datetime)
    end

    create unique_index(:staff_profiles, [:user_id])

    create unique_index(:staff_profiles, [:nip])
    create unique_index(:staff_profiles, [:nidn])
  end
end

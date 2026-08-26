defmodule HelpdeskPtik.Repo.Migrations.CreateTickets do
  use Ecto.Migration

  def change do
    create table(:tickets) do
      add :ticket_number, :string
      add :title, :string
      add :description, :text
      add :status, :string
      add :priority, :string
      add :category_id, references(:categories, on_delete: :nothing)
      add :user_id, references(:users, on_delete: :nothing)
      add :technician_id, references(:users, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:tickets, [:category_id])
    create index(:tickets, [:user_id])
    create index(:tickets, [:technician_id])
  end
end

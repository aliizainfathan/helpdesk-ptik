defmodule HelpdeskPtik.Repo.Migrations.CreateNoticationTickets do
  use Ecto.Migration

  def change do
    create table(:notification_tickets) do
      add :user_id, references(:users, on_delete: :nothing), null: false
      add :ticket_id, references(:tickets, on_delete: :nothing), null: false
      add :type, :string
      add :message, :string
      add :read_at, :utc_datetime


      timestamps(type: :utc_datetime)
    end

    create index(:notification_tickets, [:user_id])
  end
end

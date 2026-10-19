defmodule HelpdeskPtik.Repo.Migrations.CreateTicketSessions do
  use Ecto.Migration
  def change do
    create table(:ticket_sessions) do
      add :ticket_id, references(:tickets, on_delete: :delete_all),
        null: false

      add :technician_id, references(:users, on_delete: :restrict),
        null: false

      add :created_by_id, references(:users, on_delete: :restrict),
        null: false

      add :scheduled_at, :utc_datetime
      add :duration_minutes, :integer, default: 30, null: false

      add :method, :string, null: false
      add :location, :string
      add :meeting_url, :string

      add :status, :string, default: "requested", null: false
      add :notes, :text
      add :started_at, :utc_datetime
      add :ended_at, :utc_datetime

      timestamps(type: :utc_datetime)
    end

    create index(:ticket_sessions, [:ticket_id])
    create index(:ticket_sessions, [:technician_id])
    create index(:ticket_sessions, [:scheduled_at])
    create index(:ticket_sessions, [:status])
  end

end

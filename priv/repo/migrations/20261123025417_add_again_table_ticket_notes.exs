defmodule HelpdeskPtik.Repo.Migrations.AddAgainTableTicketNotes do
  use Ecto.Migration

  def change do
    create table(:ticket_notes) do
      add :ticket_id,
          references(:tickets, on_delete: :restrict),
          null: false

      add :technician_id,
          references(:users, on_delete: :restrict),
          null: false

      add :note, :text

      timestamps(type: :utc_datetime_usec)
    end


    create index(:ticket_notes, [:technician_id])

    create index(:ticket_notes, [:ticket_id])

  end
end

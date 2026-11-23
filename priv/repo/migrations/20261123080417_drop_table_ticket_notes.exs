defmodule HelpdeskPtik.Repo.Migrations.DropTableTicketNotes do
  use Ecto.Migration

  def up do
    drop table(:ticket_notes)
  end

  def down do
    create table(:tiket_notes) do
      add :ticket_id,
            references(:tickets, on_delete: :restrict),
            null: false

        add :technician_id,
            references(:users, on_delete: :restrict),
            null: false

        add :note, :text

        timestamps(type: :utc_datetime_usec)
    end
    end
end

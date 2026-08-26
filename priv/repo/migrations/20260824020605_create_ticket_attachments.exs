defmodule HelpdeskPtik.Repo.Migrations.CreateTicketAttachments do
  use Ecto.Migration

  def change do
    create table(:ticket_attachments) do
      add :filename, :string
      add :object_key, :string
      add :mine_type, :string
      add :size, :integer
      add :ticket_id, references(:tickets, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:ticket_attachments, [:ticket_id])
  end
end

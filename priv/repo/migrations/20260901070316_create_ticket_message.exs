defmodule HelpdeskPtik.Repo.Migrations.CreateTicketMessage do
  use Ecto.Migration

  def change do
    create table(:ticket_messages) do
      add :message, :text, null: false
      add :ticket_id, references(:tickets, on_delete: :nothing), null: false
      add :user_id, references(:users, on_delete: :delete_all), null: false

      timestamps()
    end

    create index(:ticket_messages, [:ticket_id])
    create index(:ticket_messages, [:user_id])
  end

end

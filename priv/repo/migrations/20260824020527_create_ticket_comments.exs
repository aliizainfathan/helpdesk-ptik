defmodule HelpdeskPtik.Repo.Migrations.CreateTicketComments do
  use Ecto.Migration

  def change do
    create table(:ticket_comments) do
      add :body, :string
      add :ticket_id, references(:tickets, on_delete: :nothing)
      add :user_id, references(:users, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:ticket_comments, [:ticket_id])
    create index(:ticket_comments, [:user_id])
  end
end

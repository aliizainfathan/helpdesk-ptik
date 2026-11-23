defmodule HelpdeskPtik.Repo.Migrations.RemoveTableTicketComment do
  use Ecto.Migration

  def up do
    drop table(:ticket_comments)
  end

  def down do
    create table(:tiket_comments) do
      add :body, :string
      add :ticket_id, references(:tickets, on_delete: :nothing)
      add :user_id, references(:users, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    end
end

defmodule HelpdeskPtik.Repo.Migrations.AddFieldReatAtTicketMessages do
  use Ecto.Migration

  def change do
    alter table(:ticket_messages) do
      add :read_at, :utc_datetime
    end
  end
end

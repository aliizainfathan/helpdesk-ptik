defmodule HelpdeskPtik.Repo.Migrations.CreateFieldTableTicketSessions do
  use Ecto.Migration

  def change do
    alter table(:ticket_sessions) do
      remove :duration_minutes
      add :time_start, :string
      add :time_end, :string
    end
  end
end

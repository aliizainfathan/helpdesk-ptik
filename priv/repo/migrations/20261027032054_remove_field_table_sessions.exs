defmodule HelpdeskPtik.Repo.Migrations.RemoveFieldTableSessions do
  use Ecto.Migration

  def change do
    alter table(:ticket_sessions) do
      remove :time_start
      remove :time_end
    end
  end
end

defmodule HelpdeskPtik.Repo.Migrations.ChangeTipeColumnTicketSession do
  use Ecto.Migration

  def change do
    alter table(:ticket_sessions) do
      modify :scheduled_at, :date
      modify :started_at, :time
      modify :ended_at, :time
    end
  end
end

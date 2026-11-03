defmodule HelpdeskPtik.Repo.Migrations.CreateFieldGoalsTicketSessions do
  use Ecto.Migration

  def change do
    alter table(:ticket_sessions) do
      add :goals, :string
    end
  end
end

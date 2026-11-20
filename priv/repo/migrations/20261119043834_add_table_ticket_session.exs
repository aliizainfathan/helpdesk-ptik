defmodule HelpdeskPtik.Repo.Migrations.AddTableTicketSession do
  use Ecto.Migration

  def change do
    alter table(:ticket_sessions) do
      add :finished_at, :utc_datetime
    end
  end
end

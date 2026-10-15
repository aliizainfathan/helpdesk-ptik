defmodule HelpdeskPtik.Repo.Migrations.AddResolutionFieldsToTickets do
  use Ecto.Migration

  def change do
    alter table(:tickets) do
      add :resolution_summary, :text
      add :resolved_at, :utc_datetime
    end

  end
end

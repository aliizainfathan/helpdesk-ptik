defmodule HelpdeskPtik.Repo.Migrations.AddDeleteTrackingToTickets do
  use Ecto.Migration

  def change do
    alter table(:tickets) do
      add :technician_deleted_at, :utc_datetime
      add :user_deleted_at, :utc_datetime
      add :user_cancelled_at, :utc_datetime
    end
  end
end

defmodule HelpdeskPtik.Repo.Migrations.Archive_Ticket do
  use Ecto.Migration

  def change do
    alter table(:tickets) do
      add :archive_at, :utc_datetime
    end
  end
end

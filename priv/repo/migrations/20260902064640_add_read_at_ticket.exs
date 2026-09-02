defmodule HelpdeskPtik.Repo.Migrations.AddReadAtTicket do
  use Ecto.Migration

  def change do
    alter table(:tickets) do
      add :read_at, :utc_datetime
    end
  end
end

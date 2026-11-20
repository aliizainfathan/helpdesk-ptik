defmodule HelpdeskPtik.Repo.Migrations.RemoveFieldTicket do
  use Ecto.Migration

  def change do
    alter table(:tickets) do
      remove :response_due_at, :utc_datetime
      remove :resolution_due_at, :utc_datetime
    end
  end
end

defmodule HelpdeskPtik.Repo.Migrations.AddResponseToTickets do
  use Ecto.Migration

  def change do
    alter table(:tickets) do
      add :first_response_at, :utc_datetime
      add :response_due_at, :utc_datetime
      add :resolution_due_at, :utc_datetime
    end
  end
end

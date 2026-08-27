defmodule HelpdeskPtik.Repo.Migrations.CreateTicketCounters do
  use Ecto.Migration

  def change do
    create table(:ticket_counters) do
      add :date, :date, null: false
      add :last_number, :integer, null: false, default: 0

      timestamps()
    end

    create unique_index(:ticket_counters, [:date])
  end
end

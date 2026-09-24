defmodule HelpdeskPtik.Repo.Migrations.TicketStar do
  use Ecto.Migration

  def change do
    create table(:ticket_stars) do
      add :ticket_id, :integer
      add :user_id, :integer

      timestamps(type: :utc_datetime)
    end

    create index(:ticket_stars, [:ticket_id])
    create index(:ticket_stars, [:user_id])
  end
end

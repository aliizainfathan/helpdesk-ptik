defmodule HelpdeskPtik.Repo.Migrations.DropTableTicketStars do
  use Ecto.Migration

  def up do
    drop table(:ticket_stars)
  end

  def down do
    create table(:tiket_stars) do
      add :ticket_id, :integer
      add :user_id, :integer

      timestamps()
    end

    end
end

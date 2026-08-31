defmodule HelpdeskPtik.Repo.Migrations.AddDescriptionToTicketHistories do
  use Ecto.Migration

  def change do
    alter table(:ticket_histories) do
      add :description, :text
    end
  end
end

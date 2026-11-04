defmodule HelpdeskPtik.Repo.Migrations.AddFieldTicketHistories do
  use Ecto.Migration

  def change do
    alter table(:ticket_histories) do
      add :label, :string
    end
  end
end

defmodule HelpdeskPtik.Repo.Migrations.AddFieldTicket do
  use Ecto.Migration

  def change do
    alter table(:tickets) do
      add :started, :boolean
    end
  end
end

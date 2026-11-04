defmodule HelpdeskPtik.Repo.Migrations.DeleteFieldTicketHistoriesTable do
  use Ecto.Migration

  def change do
    alter table(:ticket_histories) do
      remove :old_value
      remove :new_value
      add :value, :string
    end
  end
end

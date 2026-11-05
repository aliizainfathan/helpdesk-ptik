defmodule HelpdeskPtik.Repo.Migrations.AddFieldTicketHistory do
  use Ecto.Migration

  def change do
    alter table(:ticket_histories) do
      add :title, :string
      remove :value, :string
    end
  end
end

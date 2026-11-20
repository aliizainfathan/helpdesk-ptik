defmodule HelpdeskPtik.Repo.Migrations.ChangeFieldTicket do
  use Ecto.Migration

  def change do
    alter table(:tickets) do
      remove :started, :boolean
      add :pin_condition, :boolean
    end
  end
end

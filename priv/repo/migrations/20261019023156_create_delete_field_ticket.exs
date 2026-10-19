defmodule HelpdeskPtik.Repo.Migrations.CreateDeleteFieldTicket do
  use Ecto.Migration

  def change do
    alter table(:tickets) do
      remove :photo_key, :string
      remove :photo_name, :string
    end
  end
end

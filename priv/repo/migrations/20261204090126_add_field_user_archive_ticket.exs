defmodule HelpdeskPtik.Repo.Migrations.AddFieldUserArchiveTicket do
  use Ecto.Migration

  def change do
    alter table(:tickets) do
      add :user_archieve_at, :utc_datetime
    end
  end
end

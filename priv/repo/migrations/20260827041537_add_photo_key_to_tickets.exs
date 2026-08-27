defmodule HelpdeskPtik.Repo.Migrations.AddPhotoKeyToTickets do
  use Ecto.Migration

  def change do
    alter table(:tickets) do
      add :photo_key, :string
    end
  end
end

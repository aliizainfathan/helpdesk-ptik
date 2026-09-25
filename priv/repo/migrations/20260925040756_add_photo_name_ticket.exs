defmodule HelpdeskPtik.Repo.Migrations.AddPhotoNameTicket do
  use Ecto.Migration

  def change do
    alter table(:tickets) do
      add :photo_name, :string
    end
  end
end

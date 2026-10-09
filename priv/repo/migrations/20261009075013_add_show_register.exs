defmodule HelpdeskPtik.Repo.Migrations.AddShowRegister do
  use Ecto.Migration

  def change do
    alter table(:registration_request) do
      add :show_req, :boolean
    end
  end
end

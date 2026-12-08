defmodule HelpdeskPtik.Repo.Migrations.ChangeFieldInTicket do
  use Ecto.Migration


  def change do
    rename table(:tickets), :user_archive__at, to: :user_archive_at
  end

end

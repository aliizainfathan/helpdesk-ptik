defmodule HelpdeskPtik.Repo.Migrations.AddFieldUserPinTicketInTableTicket do
  use Ecto.Migration

  def change do
    alter table(:tickets) do
      add :user_pin_condition, :boolean, default: nil
    end
  end
end

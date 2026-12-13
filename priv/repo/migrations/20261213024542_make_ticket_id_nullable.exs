
defmodule HelpdeskPtik.Repo.Migrations.MakeTicketIdNullable do
  use Ecto.Migration

  def change do
    execute(
      "ALTER TABLE notification_tickets ALTER COLUMN ticket_id DROP NOT NULL",
      "ALTER TABLE notification_tickets ALTER COLUMN ticket_id SET NOT NULL"
    )
  end
end

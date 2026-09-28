defmodule HelpdeskPtik.Helpdesk.TicketMessage do
  use Ecto.Schema
  import Ecto.Changeset

  schema "ticket_messages" do
    field :message, :string

    belongs_to :ticket, HelpdeskPtik.Helpdesk.Ticket
    belongs_to :user, HelpdeskPtik.Accounts.User

    field :read_at, :utc_datetime

    timestamps()
  end

  def changeset(ticket_message, attrs) do
    ticket_message
    |> cast(attrs, [:message, :ticket_id, :user_id, :read_at])
    |> validate_required([:message, :ticket_id, :user_id])
  end
end

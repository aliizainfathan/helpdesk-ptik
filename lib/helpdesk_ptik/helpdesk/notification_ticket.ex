defmodule HelpdeskPtik.Helpdesk.NotificationTicket do
  use Ecto.Schema
  import Ecto.Changeset

  schema "notification_tickets" do
    belongs_to :user, HelpdeskPtik.User, foreign_key: :user_id, references: :id, type: :integer
    belongs_to :ticket, HelpdeskPtik.Helpdesk.Ticket, foreign_key: :ticket_id, references: :id, type: :integer
    field :type, :string
    field :message, :string
    field :read_at, :utc_datetime

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(notification_ticket, attrs) do
    notification_ticket
    |> cast(attrs, [:user_id, :type, :message, :ticket_id, :read_at])
    |> validate_required([:user_id, :type, :message, :ticket_id])
  end
end

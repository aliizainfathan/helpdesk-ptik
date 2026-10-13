defmodule HelpdeskPtik.Helpdesk.Ticket do
  use Ecto.Schema
  import Ecto.Changeset

  schema "tickets" do
    field :ticket_number, :string
    field :title, :string
    field :description, :string
    field :status, :string
    field :priority, :string
    belongs_to :category, HelpdeskPtik.Helpdesk.Category, foreign_key: :category_id
    belongs_to :user, HelpdeskPtik.Accounts.User
    field :technician_id, :id
    field :photo_key, :string
    field :photo_name, :string
    field :read_at, :utc_datetime
    field :archive_at, :utc_datetime

    has_many :ticket_messages, HelpdeskPtik.Helpdesk.TicketMessage
    has_many :notification_ticket, HelpdeskPtik.Helpdesk.NotificationTicket

    timestamps()

  end

  @doc false
  def changeset(ticket, attrs) do
    ticket
    |> cast(attrs, [:ticket_number, :title, :description, :status, :priority, :photo_key,
      :category_id, :user_id, :technician_id, :read_at, :archive_at, :photo_name])
    |> validate_required([:ticket_number, :title, :description, :status, :priority])
  end
end

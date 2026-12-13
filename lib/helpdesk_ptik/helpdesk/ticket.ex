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
    field :read_at, :utc_datetime
    field :archive_at, :utc_datetime
    field :user_archive_at, :utc_datetime
    field :resolution_summary, :string
    field :resolved_at, :utc_datetime
    field :first_response_at, :utc_datetime
    field :pin_condition, :boolean
    field :user_pin_condition, :boolean
    field :technician_deleted_at, :utc_datetime
    field :user_deleted_at, :utc_datetime
    field :user_cancelled_at, :utc_datetime

    has_many :ticket_messages, HelpdeskPtik.Helpdesk.TicketMessage
    has_many :ticket_attachments, HelpdeskPtik.Helpdesk.TicketAttachment
    has_many :notification_ticket, HelpdeskPtik.Helpdesk.NotificationTicket

    timestamps()

  end

  @doc false
  def changeset(ticket, attrs) do
    ticket
    |> cast(attrs, [:ticket_number, :title, :description, :status, :priority, :pin_condition, :user_pin_condition,
      :category_id, :user_id, :technician_id, :read_at, :archive_at, :user_archive_at, :resolution_summary, :resolved_at,
      :first_response_at, :technician_deleted_at, :user_deleted_at, :user_cancelled_at])
    |> validate_required([:ticket_number, :title, :description, :status, :priority, :category_id, :user_id, :technician_id])
    |> validate_inclusion(:status, ["open", "on_progress", "done"])
    |> validate_inclusion(:priority, ["low", "medium", "high", "urgent"])
    |> validate_length(:title, max: 150)
    |> validate_length(:description, max: 5000)
  end
end

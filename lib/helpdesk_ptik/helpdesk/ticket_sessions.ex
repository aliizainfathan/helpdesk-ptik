defmodule HelpdeskPtik.Helpdesk.TicketSession do
  use Ecto.Schema
  import Ecto.Changeset

  schema "ticket_sessions" do
    belongs_to :ticket, HelpdeskPtik.Helpdesk.Ticket,
      foreign_key: :ticket_id

    belongs_to :technician, HelpdeskPtik.Accounts.User,
      foreign_key: :technician_id

    belongs_to :user, HelpdeskPtik.Accounts.User,
      foreign_key: :created_by_id

    field :scheduled_at, :utc_datetime
    field :duration_minutes, :integer, default: 30

    field :method, :string
    field :location, :string
    field :meeting_url, :string

    field :status, :string, default: "requested"
    field :notes, :string
    field :started_at, :utc_datetime
    field :ended_at, :utc_datetime

    timestamps()
  end

  def chnageset(ticket_sessions, attrs) do
    ticket_sessions
      |> cast(attrs, [:ticket_id, :technician_id, :created_by_id, :scheduled_at, :duration_minutes, :method, :location,
        :meeting_url, :status, :notes, :strated_at, :ended_at])
      |> validate_required([:ticket_id, :technician_id, :created_by_id, :scheduled_at, :duration_minutes, :method, :location,
        :meeting_url, :status, :notes, :strated_at, :ended_at])
  end

end

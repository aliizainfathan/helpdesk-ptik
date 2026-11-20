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

    field :scheduled_at, :date

    field :method, :string
    field :location, :string
    field :meeting_url, :string
    field :goals, :string

    field :status, :string, default: "requested"
    field :notes, :string
    field :started_at, :time
    field :ended_at, :time
    field :finished_at, :utc_datetime

    timestamps()
  end

  def changeset(ticket_sessions, attrs) do
    ticket_sessions
      |> cast(attrs, [:ticket_id, :technician_id, :created_by_id, :scheduled_at, :method, :location,
        :meeting_url, :status, :notes, :goals, :started_at, :ended_at, :finished_at])
      |> validate_required([:ticket_id, :technician_id, :created_by_id, :scheduled_at, :method, :location,
        :status, :started_at, :ended_at])
  end

end

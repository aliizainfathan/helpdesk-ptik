defmodule HelpdeskPtik.Helpdesk.TicketCounter do
  use Ecto.Schema
  import Ecto.Changeset

  schema "ticket_counters" do
    field :date, :date
    field :last_number, :integer

    timestamps()
  end

  def changeset(ticket_counter, attrs) do
    ticket_counter
    |> cast(attrs, [:date, :last_number])
    |> validate_required([:date, :last_number])
  end
end

defmodule HelpdeskPtik.TicketHistory do
  use Ecto.Schema
  import Ecto.Changeset

  schema "ticket_histories" do
    field :action, :string
    field :value, :string
    field :ticket_id, :id
    field :user_id, :id
    field :description, :string
    field :label, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(ticket_history, attrs) do
    ticket_history
    |> cast(attrs, [:action, :value, :label, :description, :ticket_id, :user_id])
    |> validate_required([:action, :value, :label, :ticket_id, :user_id])
  end
end

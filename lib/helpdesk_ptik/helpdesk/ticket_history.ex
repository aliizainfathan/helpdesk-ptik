defmodule HelpdeskPtik.TicketHistory do
  use Ecto.Schema
  import Ecto.Changeset

  schema "ticket_histories" do
    field :action, :string
    field :title, :string
    field :ticket_id, :id
    field :user_id, :id
    field :description, :string
    field :label, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(ticket_history, attrs) do
    ticket_history
    |> cast(attrs, [:action, :title, :label, :description, :ticket_id, :user_id])
    |> validate_required([:action, :title, :label, :ticket_id, :user_id])
  end
end

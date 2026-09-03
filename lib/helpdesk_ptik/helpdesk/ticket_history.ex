defmodule HelpdeskPtik.TicketHistory do
  use Ecto.Schema
  import Ecto.Changeset

  schema "ticket_histories" do
    field :action, :string
    field :old_value, :string
    field :new_value, :string
    field :ticket_id, :id
    field :user_id, :id
    field :description, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(ticket_history, attrs) do
    ticket_history
    |> cast(attrs, [:action, :old_value, :new_value, :description, :ticket_id, :user_id])
    |> validate_required([:action, :old_value, :new_value, :ticket_id, :user_id])
  end
end

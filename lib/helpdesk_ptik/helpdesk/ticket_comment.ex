defmodule HelpdeskPtik.TicketComment do
  use Ecto.Schema
  import Ecto.Changeset

  schema "ticket_comments" do
    field :body, :string
    field :ticket_id, :id
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(ticket_comment, attrs) do
    ticket_comment
    |> cast(attrs, [:body])
    |> validate_required([:body])
  end
end

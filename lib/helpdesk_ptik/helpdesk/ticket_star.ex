defmodule HelpdeskPtik.Helpdesk.TicketStar do
  use Ecto.Schema
  import Ecto.Changeset

  schema "ticket_stars" do
    field :ticket_id, :integer
    field :user_id, :integer

    belongs_to :user, HelpdeskPtik.Accounts.User, foreign_key: :star_user_id, references: :id, type: :integer
    belongs_to :ticket, HelpdeskPtik.Helpdesk.Ticket, foreign_key: :star_ticket_id, references: :id, type: :integer

    timestamps()
  end

  def changeset(ticket_stars, attrs) do
    ticket_stars
      |> cast(attrs, [:ticket_id, :user_id])
      |> validate_required([:ticket_id, :user_id])
  end

end

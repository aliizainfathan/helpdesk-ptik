
defmodule HelpdeskPtik.Helpdesk.TicketFeedback do
  use Ecto.Schema
  import Ecto.Changeset

  alias HelpdeskPtik.Accounts.User
  alias HelpdeskPtik.Tickets.Ticket

  schema "ticket_feedbacks" do
    belongs_to :ticket, Ticket
    belongs_to :user, User
    belongs_to :technician, User

    field :rating, :integer
    field :comment, :string

    timestamps(type: :utc_datetime_usec)
  end

  @doc false
  def changeset(ticket_feedback, attrs) do
    ticket_feedback
    |> cast(attrs, [
      :ticket_id,
      :user_id,
      :technician_id,
      :rating,
      :comment
    ])
    |> validate_required([
      :ticket_id,
      :user_id,
      :technician_id,
      :rating
    ])
    |> validate_number(:rating,
      greater_than_or_equal_to: 1,
      less_than_or_equal_to: 5
    )
    |> validate_length(:comment, max: 500)
    |> unique_constraint(:ticket_id)
    |> foreign_key_constraint(:ticket_id)
    |> foreign_key_constraint(:user_id)
    |> foreign_key_constraint(:technician_id)
  end
end

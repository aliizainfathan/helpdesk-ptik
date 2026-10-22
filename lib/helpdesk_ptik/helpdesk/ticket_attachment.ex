defmodule HelpdeskPtik.Helpdesk.TicketAttachment do
  use Ecto.Schema
  import Ecto.Changeset

  schema "ticket_attachments" do
    field :filename, :string
    field :object_key, :string
    field :mine_type, :string
    field :size, :integer
    belongs_to :tickets, HelpdeskPtik.Helpdesk.Ticket, foreign_key: :ticket_id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(ticket_attachment, attrs) do
    ticket_attachment
    |> cast(attrs, [:filename, :object_key, :mine_type, :size, :ticket_id])
    |> validate_required([:filename, :object_key, :mine_type, :size, :ticket_id])
  end
end

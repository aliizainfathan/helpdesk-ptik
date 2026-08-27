defmodule HelpdeskPtik.Helpdesk do
  @moduledoc """
    The Helpdesk context.
  """
  import Ecto.Query
  alias HelpdeskPtik.Repo
  alias HelpdeskPtik.Helpdesk.Ticket
  alias HelpdeskPtik.Helpdesk.TicketCounter

  def list_tickets, do: Repo.all(Ticket)

  def get_ticket!(id), do: Repo.get!(Ticket, id)

  def create_ticket(attrs) do
    today = Date.utc_today()

    Repo.transaction(fn ->
      counter =
        Repo.one(
          from c in TicketCounter,
            where: c.date == ^today,
            lock: "FOR UPDATE"
        )

        counter =
          case counter do
            nil -> %TicketCounter{date: today, last_number: 0}
              |> Repo.insert!()

            counter ->
              counter
          end

        next_number = counter.last_number + 1

        counter
        |> TicketCounter.changeset(%{
          last_number: next_number
        })
        |> Repo.update!()

        ticket_number =
          "TKT-#{Date.to_iso8601(today) |> String.replace("-", "")}-#{String.pad_leading("#{next_number}", 3, "0")}"

        attrs =
          attrs
            |> Map.put("ticket_number", ticket_number)
            |> Map.put("status", "open")

        %Ticket{}
        |> Ticket.changeset(attrs)
        |> Repo.insert!()
      end)
  end

  def update_ticket(%Ticket{} = ticket, attrs) do
    ticket
    |> Ticket.changeset(attrs)
    |> Repo.update()
  end

  def delete_ticket(%Ticket{} = ticket) do
    Repo.delete(ticket)
  end

  def change_ticket(%Ticket{} = ticket, attrs \\ %{}) do
    Ticket.changeset(ticket, attrs)
  end
end

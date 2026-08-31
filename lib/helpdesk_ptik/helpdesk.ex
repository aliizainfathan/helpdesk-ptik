defmodule HelpdeskPtik.Helpdesk do
  @moduledoc """
    The Helpdesk context.
  """
  import Ecto.Query
  alias HelpdeskPtik.TicketHistory
  alias HelpdeskPtik.Repo
  alias HelpdeskPtik.Helpdesk.Ticket
  alias HelpdeskPtik.Helpdesk.Category
  alias HelpdeskPtik.Helpdesk.TicketCounter

  def list_tickets_user(user_id) do
    from(t in Ticket,
      join: c in Category,
      on: c.id == t.category_id,
      where: t.user_id == ^user_id,
      select: %{
        id: t.id,
        ticket_number: t.ticket_number,
        title: t.title,
        description: t.description,
        status: t.status,
        priority: t.priority,
        category_id: c.name,
        created_at: t.inserted_at
      }
      )
      |> Repo.all()
  end

  def get_ticket!(id) do
    from(c in Category,
      join: t in Ticket,
      on: c.id == t.category_id,
      where: t.id == ^id,
      select: %{
        id: t.id,
        ticket_number: t.ticket_number,
        title: t.title,
        description: t.description,
        status: t.status,
        priority: t.priority,
        name: c.name,
        created_at: t.inserted_at
      }
    )
    |> Repo.one()
  end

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

 def history_ticket(id) do
  from(th in TicketHistory,
    where: th.ticket_id == ^id
  )
  |> Repo.all()
  end
end

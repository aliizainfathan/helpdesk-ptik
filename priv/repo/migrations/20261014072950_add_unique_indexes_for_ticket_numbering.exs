defmodule HelpdeskPtik.Repo.Migrations.AddUniqueIndexesForTicketNumbering do
  use Ecto.Migration

  def change do
    create unique_index(
      :ticket_counters,
      [:date],
      name: :ticket_counters_date_unique_index
    )

    create unique_index(
      :tickets,
      [:ticket_number],
      name: :tickets_ticket_number_unique_index
    )
  end
end

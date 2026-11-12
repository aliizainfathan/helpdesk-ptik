
defmodule HelpdeskPtik.Repo.Migrations.CreateTicketFeedback do
  use Ecto.Migration

  def change do
    create table(:ticket_feedbacks) do
      add :ticket_id,
          references(:tickets, on_delete: :restrict),
          null: false

      add :user_id,
          references(:users, on_delete: :restrict),
          null: false

      add :technician_id,
          references(:users, on_delete: :restrict),
          null: false

      add :rating, :integer, null: false
      add :comment, :text

      timestamps(type: :utc_datetime_usec)
    end

    create unique_index(:ticket_feedbacks, [:ticket_id])

    create index(:ticket_feedbacks, [:technician_id])

    create index(:ticket_feedbacks, [:user_id])
    
    create constraint(
      :ticket_feedbacks,
      :rating_must_be_between_1_and_5,
      check: "rating >= 1 AND rating <= 5"
    )
  end
end

defmodule HelpdeskPtik.Repo.Migrations.CreateTicketHistories do
  use Ecto.Migration

  def change do
    create table(:ticket_histories) do
      add :action, :string
      add :old_value, :string
      add :new_value, :string
      add :ticket_id, references(:tickets, on_delete: :nothing)
      add :user_id, references(:users, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:ticket_histories, [:ticket_id])
    create index(:ticket_histories, [:user_id])
  end
end

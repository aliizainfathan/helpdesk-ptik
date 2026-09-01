defmodule HelpdeskPtik.Helpdesk.TechnisianSkils do
  use Ecto.Schema
  import Ecto.Changeset

  schema "technisian_skils" do
    belongs_to :technisian, HelpdeskPtik.User,
    foreign_key: :technisian_id, references: :id, type: :integer

    belongs_to :skil, HelpdeskPtik.Helpdesk.Category,
    foreign_key: :skil_id, references: :id, type: :integer

    timestamps(type: :utc_datetime)
  end
end

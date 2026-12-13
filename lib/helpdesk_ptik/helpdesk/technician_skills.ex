defmodule HelpdeskPtik.Helpdesk.TechnicianSkill do
  use Ecto.Schema
  import Ecto.Changeset

  schema "technician_skills" do
    belongs_to :technician, HelpdeskPtik.Accounts.User,
      foreign_key: :technician_id,
      references: :id,
      type: :integer

    belongs_to :skill, HelpdeskPtik.Helpdesk.Category,
      foreign_key: :skill_id,
      references: :id,
      type: :integer

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(technician_skill, attrs) do
    technician_skill
    |> cast(attrs, [:technician_id, :skill_id])
    |> validate_required([:technician_id, :skill_id])
    |> unique_constraint([:technician_id, :skill_id])
  end
end

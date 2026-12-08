defmodule HelpdeskPtik.Helpdesk.StudentProfile do
  use Ecto.Schema
  import Ecto.Changeset

  alias HelpdeskPtik.Accounts.User

  schema "student_profiles" do
    belongs_to :user, User

    field :nim, :string
    field :faculty, :string
    field :study_program, :string
    field :academic_year, :string
    field :phone, :string

    timestamps(type: :utc_datetime)
  end

  def changeset(student_profile, attrs) do
    student_profile
    |> cast(attrs, [
      :user_id,
      :nim,
      :faculty,
      :study_program,
      :academic_year,
      :phone
    ])
    |> validate_required([:user_id, :nim])
    |> validate_length(:nim, min: 8, max: 20)
    |> unique_constraint(:user_id)
    |> unique_constraint(:nim)
    |> foreign_key_constraint(:user_id)
  end
end

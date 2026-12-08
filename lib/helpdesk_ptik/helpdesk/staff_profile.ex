defmodule HelpdeskPtik.Helpdesk.StaffProfile do

  use Ecto.Schema
  import Ecto.Changeset

  alias HelpdeskPtik.Accounts.User


  schema "staff_profiles" do
    belongs_to :user, User

    field :nip, :string
    field :nidn, :string
    field :position, :string
    field :department, :string
    field :phone, :string

    timestamps(type: :utc_datetime)
  end

  def changeset(staff_profile, attrs) do
    staff_profile
    |> cast(attrs, [
      :user_id,
      :nip,
      :nidn,
      :position,
      :department,
      :phone
    ])
    |> validate_required([:user_id])
    |> unique_constraint(:user_id)
    |> unique_constraint(:nip)
    |> unique_constraint(:nidn)
    |> foreign_key_constraint(:user_id)
  end
end

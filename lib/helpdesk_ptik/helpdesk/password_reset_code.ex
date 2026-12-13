
defmodule HelpdeskPtik.PasswordResetCode do
  use Ecto.Schema
  import Ecto.Changeset

  schema "password_reset_codes" do
    field :code_hash, :string
    field :expired_at, :utc_datetime
    field :attempts, :integer, default: 0
    field :last_sent, :utc_datetime
    field :verified_at, :utc_datetime
    field :used_at, :utc_datetime

    belongs_to :user, HelpdeskPtik.Accounts.User

    timestamps(type: :utc_datetime)
  end

  def changeset(code, attrs) do
    code
    |> cast(attrs, [
      :user_id,
      :code_hash,
      :expired_at,
      :attempts,
      :last_sent,
      :verified_at,
      :used_at
    ])
    |> validate_required([
      :user_id,
      :code_hash,
      :expired_at
    ])
    |> foreign_key_constraint(:user_id)
  end
end


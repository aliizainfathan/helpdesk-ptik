defmodule HelpdeskPtik.Repo do
  use Ecto.Repo,
    otp_app: :helpdesk_ptik,
    adapter: Ecto.Adapters.Postgres
end

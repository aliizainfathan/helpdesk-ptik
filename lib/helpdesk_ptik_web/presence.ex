defmodule HelpdeskPtikWeb.Presence do
    use Phoenix.Presence,
    otp_app: :helpdesk_ptik,
    pubsub_server: HelpdeskPtik.PubSub
end

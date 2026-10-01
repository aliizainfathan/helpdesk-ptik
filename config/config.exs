# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :helpdesk_ptik, :scopes,
  user: [
    default: true,
    module: HelpdeskPtik.Accounts.Scope,
    assign_key: :current_scope,
    access_path: [:user, :id],
    schema_key: :user_id,
    schema_type: :id,
    schema_table: :users,
    test_data_fixture: HelpdeskPtik.AccountsFixtures,
    test_setup_helper: :register_and_log_in_user
  ]

config :helpdesk_ptik,
  ecto_repos: [HelpdeskPtik.Repo],
  generators: [timestamp_type: :utc_datetime]

# Configure the endpoint
config :helpdesk_ptik, HelpdeskPtikWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: HelpdeskPtikWeb.ErrorHTML, json: HelpdeskPtikWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: HelpdeskPtik.PubSub,
  live_view: [signing_salt: "ZBI55BDZ"]

# Configure LiveView
config :phoenix_live_view,
  # the attribute set on all root tags. Used for Phoenix.LiveView.ColocatedCSS.
  root_tag_attribute: "phx-r"

# Configure the mailer
#
# By default it uses the "Local" adapter which stores the emails
# locally. You can see the emails in your browser, at "/dev/mailbox".
#
# For production it's recommended to configure a different adapter
# at the `config/runtime.exs`.
config :helpdesk_ptik, HelpdeskPtik.Mailer, adapter: Swoosh.Adapters.Local

# Configure esbuild (the version is required)
config :esbuild,
  version: "0.25.4",
  helpdesk_ptik: [
    args:
      ~w(js/app.js --bundle --target=es2022 --outdir=../priv/static/assets/js --external:/fonts/* --external:/images/* --alias:@=.),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => [Path.expand("../deps", __DIR__), Mix.Project.build_path()]}
  ]

# Configure tailwind (the version is required)
config :tailwind,
  version: "4.3.0",
  helpdesk_ptik: [
    args: ~w(
      --input=assets/css/app.css
      --output=priv/static/assets/css/app.css
    ),
    cd: Path.expand("..", __DIR__),
    env: %{"NODE_PATH" => [Path.expand("../deps", __DIR__), Mix.Project.build_path()]}
  ]

# Configure Elixir's Logger
config :logger, :default_formatter,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# config swoosh mailer
config :helpdesk_ptik, HelpdeskPtik.Mailer,
  adapter: Swoosh.Adapters.SMTP,
  relay: "smtp.gmail.com",
  username: System.get_env("SMTP_USERNAME"),
  password: System.get_env("SMTP_PASSWORD"),
  port: 587,
  ssl: false,
  tls: :always,
  auth: :always,
  retries: 2,
  no_mx_lookups: false,
  tls_options: [
    verify: :verify_peer,
    cacerts: :public_key.cacerts_get(),
    server_name_indication: ~c"smtp.gmail.com",
    versions: [:"tlsv1.2", :"tlsv1.3"],
    depth: 99
  ]

config :ueberauth, Ueberauth,
  providers: [
    google: {
      Ueberauth.Strategy.Google,
      [
        default_scope: "email profile",
        hd: "student.trunojoyo.ac.id",
        prompt: "select_account"
      ]
    }
  ]

config :email_checker,
  timeout: 3000

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"

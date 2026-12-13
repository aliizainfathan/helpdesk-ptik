defmodule HelpdeskPtikWeb.Router do
  use HelpdeskPtikWeb, :router

  import HelpdeskPtikWeb.UserAuth

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {HelpdeskPtikWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :fetch_current_scope_for_user
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", HelpdeskPtikWeb do
    pipe_through :browser


    # liveview routes
    live "/", Live.LandingPage.LandingPg, :LandingPg

  end

  # Other scopes may use custom stacks.
  # scope "/api", HelpdeskPtikWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:helpdesk_ptik, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: HelpdeskPtikWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end

  ## Authentication routes

  scope "/", HelpdeskPtikWeb do
    pipe_through [:browser, :require_authenticated_user, :require_user]

    live_session :require_user,
      on_mount: [{HelpdeskPtikWeb.UserAuth, :require_authenticated}] do
      live "/users/settings", UserLive.Settings, :edit
      live "/users/settings/confirm-email/:token", UserLive.Settings, :confirm_email


      live "/tickets", Live.User.TicketLive.Index, :index
      live "/tickets/new", Live.User.TicketLive.CreateNewTicket, :create_new_ticket
      live "/tickets/:id", Live.User.TicketLive.Detail, :detail
      live "/dashboard", Live.User.TicketLive.Dashboard, :dashboard
      live "/archive", Live.User.TicketLive.ArchiveTicket, :archive_ticket
      live "/profile", Live.User.TicketLive.Profile, :profile
    end

    post "/users/update-password", UserSessionController, :update_password
  end

  scope "/admin", HelpdeskPtikWeb do
     pipe_through [:browser, :require_authenticated_user, :require_admin]

     live_session :require_admin,
      on_mount: [{HelpdeskPtikWeb.UserAuth, :require_admin}] do

      live "/users/settings", UserLive.Settings, :edit
      live "/users/settings/confirm-email/:token", UserLive.Settings, :confirm_email

      live "/tickets", Live.Admin.Index, :index
      live "/registration", Live.Admin.Registration, :registration
      live "/registration/detail/:id", Live.Admin.DetailRegistration, :detail_registration
      live "/dashboard", Live.Admin.Dashboard, :dashboard
      live "/tickets/:id", Live.Admin.DetailTicket, :detail_ticket
      live "/users", Live.Admin.User, :user
      live "/users/:id", Live.Admin.DetailUser, :detail_user
      live "/category", Live.Admin.Category, :category
      live "/profile", Live.Admin.Profile, :profile

    end
  end

  scope "/technician", HelpdeskPtikWeb do
    pipe_through [:browser, :require_authenticated_user, :require_technician]

    live_session :require_technician,
      on_mount: [{HelpdeskPtikWeb.UserAuth, :require_technician}] do

      live "/users/settings", UserLive.Settings, :edit
      live "/users/settings/confirm-email/:token", UserLive.Settings, :confirm_email

      live "/tickets", Live.Technician.TicketLive.Index, :index
      live "/tickets/new", Live.Technician.TicketLive.CreateNewTicket, :create_new_ticket
      live "/tickets/:id", Live.Technician.TicketLive.Detail, :detail
      live "/dashboard", Live.Technician.TicketLive.Dashboard, :dashboard
      live "/archive", Live.Technician.TicketLive.ArchiveTicket, :archive_ticket
      live "/profile", Live.Technician.TicketLive.Profile, :profile
    end
  end

  scope "/", HelpdeskPtikWeb do
    pipe_through [:browser]

    live_session :current_user,
      on_mount: [{HelpdeskPtikWeb.UserAuth, :mount_current_scope}] do
      live "/users/register", UserLive.Registration, :new
      live "/users/log-in", UserLive.Login, :new
      live "/users/log-in/:token", UserLive.Confirmation, :new
      live "/users/reset-password", UserLive.ResetPassword, :new
    end

    post "/users/log-in", UserSessionController, :create
    delete "/users/log-out", UserSessionController, :delete
  end

  scope "/auth", HelpdeskPtikWeb do
    pipe_through :browser

    get "/:provider", AuthController, :request
    get "/:provider/callback", AuthController, :callback
  end
end

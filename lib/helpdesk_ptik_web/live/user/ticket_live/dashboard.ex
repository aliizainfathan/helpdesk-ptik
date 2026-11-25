defmodule HelpdeskPtikWeb.Live.User.TicketLive.Dashboard do
  alias HelpdeskPtikWeb.Helper.HelperTask
  use HelpdeskPtikWeb, :live_view
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Helper.Style

  @impl true
  def mount(_params, session, socket) do
     current_user =
        if user_token = session["user_token"] do
          case Accounts.get_user_by_session_token(user_token) do
            {user, _timestap} -> user
            nil -> nil
          end

        end

        cond do
          is_nil(current_user) ->
            {:ok, socket
              |> Phoenix.LiveView.put_flash(
                :error,
                "Silakan login terlebih dahulu."
              )
              |> Phoenix.LiveView.redirect(to: ~p"/users/log-in")
            }
          true ->
             all_notifications_user = Helpdesk.get_all_notification_by_user(current_user.id)
            case current_user.role do
              "user" ->
                {:ok, socket
                  |> assign(:current_user, current_user)
                  |> assign(:sidebar_collapsed, false)
                  |> assign(:mobile_sidebar_open, false)
                  |> assign(:notifications, all_notifications_user)
                  |> assign(:show_notifications, false)
                  |> assign(:show_all_notifications, false)
                }
              _ ->
                {:ok, socket
                  |> put_flash(:error, "Kamu tidak diizinkan untuk mwngakses ticket ini.")
                  |> redirect(to: ~p"/users/log-in")
                }
            end
          end

    end

  @impl true
  def handle_params(_params, uri, socket) do
    {:noreply,
      socket
        |> assign(:current_path, URI.parse(uri).path)}
  end

  @impl true
  def handle_event("toggle-sidebar", _params, socket) do
    {:noreply,
      update(socket, :sidebar_collapsed, fn collapsed ->
        not collapsed
      end)}
  end

  def handle_event("toggle-mobile-sidebar", _params, socket) do
  {:noreply,
   update(socket, :mobile_sidebar_open, &(!&1))}
  end

  def handle_event("close-mobile-sidebar", _params, socket) do
    {:noreply, assign(socket, :mobile_sidebar_open, false)}
  end

  @impl true
  def handle_event("notification-button", _, socket) do
    {:noreply,
      socket
        |> assign(show_notifications: true)}
  end

  @impl true
  def handle_event("close-notifications", _, socket) do
    {:noreply,
      socket
        |> assign(show_notifications: false)
    }
  end

  @impl true
  def handle_event("read-notification", %{"id" => id, "ticket-id" => ticket_id}, socket) do
    Helpdesk.read_notification(id)
    {:noreply,
      socket
        |> push_navigate(to: ~p"/technician/tickets/#{ticket_id}")
    }
  end

  @impl true
  def handle_event("all-notifications", _, socket) do
    user_id = socket.assigns.current_user.id
    notifications = Helpdesk.get_all_notification_by_user(user_id)

    if socket.assigns.show_all_notifications do
      {:noreply,
        socket
          |> assign(:notifications, notifications)
          |> assign(:show_all_notifications, false)}
    else
      {:noreply,
        socket
          |> assign(:notifications, notifications)
          |> assign(:show_all_notifications, true)}
    end
  end

  @impl true
  def handle_event("modal_delete_notification", %{"id" => id}, socket) do
    {:noreply, socket
    |> assign(:show_modal_delete, true)
    |> assign(:delete_notification_id, id)}
  end

  @impl true
  def handle_event("cancel", _,socket) do
    {:noreply,
      socket
        |> assign(:show_modal_delete, false)
        |> assign(:delete_notification_id, nil)}
  end

  @impl true
  def handle_event("delete_notification", _, socket) do
    notification_id = String.to_integer(socket.assigns.delete_notification_id)
    case Helpdesk.delete_notification(notification_id) do
      {:ok, _notification} ->
      {:noreply,
       socket
       |> update(:notifications, fn notifications ->
         Enum.reject(notifications, fn notification ->
           notification.id == notification_id
         end)
       end)
       |> assign(:show_modal_delete, false)
       |> assign(:delete_notification_id, nil)
       |> put_flash(:info, "Delete notification successfully.")}

    {:error, _changeset} ->
      {:noreply,
       put_flash(socket, :error, "Gagal menghapus notifikasi")}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
      <div class={[
        "min-h-screen bg-blue-50/50 text-gray-900 dark:bg-gray-900 dark:text-white font-poppins"
      ]}>
        <Layouts.sidebar
          current_user={@current_user}
          current_path={@current_path}
          sidebar_collapsed={@sidebar_collapsed}
          mobile_sidebar_open={@mobile_sidebar_open}
        />

        <div class={[
          "flex min-h-screen min-w-0 flex-1 flex-col",
          "transition-[margin] duration-300 ease-in-out",
          @sidebar_collapsed && "lg:ml-16",
          !@sidebar_collapsed && "lg:ml-60"
        ]}>

          <Layouts.navbar
            title="Dashboard"
            current_user={@current_user}
            notifications={@notifications}
            show_notifications={@show_notifications}
            show_all_notifications={@show_all_notifications}
            sidebar_collapsed={@sidebar_collapsed}
            mobile_sidebar_open={@mobile_sidebar_open}
          />

          <main class="flex-1 min-w-0 w-full overflow-x-hidden">
            <section class="relative w-full min-w-0 bg-linear-to-r from-blue-50 via-blue-100 to-sky-100 px-6 flex flex-col lg:flex-row lg:justify-between overflow-hidden
              lh-30 md:h-30 lg:h-40">
              <div class="absolute inset-0 pointer-events-none overflow-hidden">

                <div class="absolute -right-20 -top-36 w105 h-[105
                            rounded-full bg-blue-400/20 blur-[2px]">
                </div>

                <div class="absolute -right-5 -bottom-64 w-120 h-120
                            rounded-full bg-blue-500/15 blur-[1px]">
                </div>

                <div class="absolute right-[35%] -top-16 w-32 h-32
                            rounded-full bg-sky-400/20 blur-sm">
                </div>

                <div class="absolute right-[25%] bottom-14 w-36 h-36
                            rounded-full bg-blue-300/30 blur-sm">
                </div>

                <div class="absolute right-[8%] top-8 w-16 h-16
                            rounded-full bg-indigo-400/15 blur-sm">
                </div>

                <div class="absolute -left-16 -top-20 w-48 h-48
                            rounded-full bg-blue-300/20 blur-xl">
                </div>

              </div>

              <div class="relative flex gap-3 items-center justify-start py-5 w-full lg:w-[60%] z-1">

                <div class="shrink-0 flex items-center justify-center w-12 h-12 rounded-xl bg-white/70 shadow-sm">
                  <iconify-icon
                    icon="solar:widget-2-bold"
                    width="30"
                    height="30"
                    class="text-blue-600">
                  </iconify-icon>
                </div>

                <div class="flex flex-col items-start justify-center gap-1">
                  <span class="text-lg font-bold text-blue-950">
                    Selamat Datang <%= @current_user.name %>!
                  </span>

                  <span class="text-sm text-blue-900/70 font-semibold">
                    Pantau laporan dan layanan bantuan anda di sini.
                  </span>
                </div>
              </div>

              <div class="relative flex-1 min-h-40 lg:min-h-0 items-center justify-center lg:justify-end pr-0 lg:pr-10 z-1 hidden sm:hidden
              lg:flex">

                <img
                  src={~p"/images/laptop-dashboard.png"}
                  class="relative w-40 lg:w-52 object-contain drop-shadow-xl z-2"
                />

              </div>

            </section>
            <section class="w-full min-w-0 mt-3 px-4">
              <div class="w-full shadow border border-gray-200 bg-white flex flex-col lg:flex-row justify-between items-center gap-4 rounded-lg px-5 py-2
                dark:bg-gray-800 dark:text-white dark:border-gray-700">
                <div class="flex gap-2 items-start">
                  <div class="rounded-xl bg-blue-200 text-blue-600 px-2 py-1 shadow">
                    <iconify-icon
                      icon="streamline-color:customer-support-1"
                      width="30"
                      height="30"
                    ></iconify-icon>
                  </div>
                  <div class="flex flex-col">
                    <span class="font-bold text-sm lg:text-md">Butuh bantuan teknis?</span>
                    <span class="text-xs lg:text-sm">Laporkan kendala perangkat, jaringan, aplikasi, atau akun kampus Anda.</span>
                  </div>
                </div>

                <div class="w-full flex justify-end items-center lg:w-auto">
                  <button
                    type="button"
                    class="bg-blue-500 text-white text-xs lg:text-sm rounded-xl px-4 py-2
                      hover:bg-blue-600 shadow"
                  >
                    <span>Buat Ticket Baru</span>
                    <.icon name="hero-arrow-right" class="size-3 lg:size-4" />
                  </button>
                </div>
              </div>
            </section>
          </main>
        </div>
      </div>
    """
  end
end

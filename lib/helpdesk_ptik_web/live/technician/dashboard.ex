defmodule HelpdeskPtikWeb.Live.Technician.TicketLive.Dashboard do
  use HelpdeskPtikWeb, :live_view
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Accounts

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
              |> Phoenix.LiveView.redirect(to: ~p"/users/log_in")
            }
          true ->
            case current_user.role do
              "technician" ->
                all_notifications_user = Helpdesk.get_all_notification_by_user(current_user.id)
                {:ok,
                  socket
                    |> assign(:current_user, current_user)
                    |> assign(:ticket, Helpdesk.list_ticket_technician(current_user.id))
                    |> assign(:sidebar_collapsed, false)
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
  def handle_info({:notifications, notifications}, socket) do
    {:noreply,
      socket
      |> update(:notifications, fn notifications_info ->
        [notifications | notifications_info]
      end)
  }
  end

  @impl true
  def render(assigns) do
    ~H"""
      <div class="flex min-h-screen bg-blue-50/50 text-gray-900 dark:bg-gray-900 dark:text-white font-poppins">

        <Layouts.sidebar current_user={@current_user} current_path={@current_path} sidebar_collapsed={@sidebar_collapsed} />

        <div class="flex min-w-0 flex-1 flex-col">

          <Layouts.navbar title="Tickets" current_user={@current_user} notifications={@notifications}
          show_notifications={@show_notifications} show_all_notifications={@show_all_notifications} sidebar_collapsed={@sidebar_collapsed} />

          <main class={["flex-1 overflow-y-auto min-w-0 transition-[margin] duration-300 ease-in-out",
            @sidebar_collapsed && "ml-16", !@sidebar_collapsed && "ml-60"]}>
            <section class="relative w-full min-w-0 bg-linear-to-r from-blue-50 via-blue-100 to-sky-100 px-6 flex flex-col lg:flex-row lg:justify-between overflow-hidden">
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

                  <span class="text-sm text-blue-900/70">
                    Berikut ringkasan performa dan ulasan pengguna Anda hari ini.
                  </span>
                </div>
              </div>

              <div class="relative flex-1 min-h-40 lg:min-h-0 flex items-center justify-center lg:justify-end pr-0 lg:pr-10 z-1">

                <img
                  src={~p"/images/laptop-dashboard.png"}
                  class="relative w-40 lg:w-52 object-contain drop-shadow-xl z-2"
                />

              </div>

            </section>

            <section class="grid grid-cols-2 sm:grid-cols-2 lg:grid-cols-4 gap-4 py-3 px-6">
              <div class="relative overflow-hidden flex items-start w-full min-w-0 rounded-xl shadow p-3 gap-2">
                <div class="absolute -right-8 -bottom-12 w-40 h-32 pointer-events-none">

                  <div class="absolute right-0 bottom-0 w-36 h-28
                              rounded-[60%_40%_0_0]
                              bg-linear-to-br from-blue-200/20 to-blue-400/30
                              blur-sm rotate-[-15deg]">
                  </div>

                  <div class="absolute -top-3 left-2 w-20 h-16
                              rounded-full bg-blue-200/30 blur-md">
                  </div>

                  <div class="absolute -top-5 right-4 w-16 h-14
                              rounded-full bg-blue-200/30 blur-md">
                  </div>

                </div>
                <div class="bg-blue-100 rounded-full w-fit h-fit p-1 flex items-center">
                   <iconify-icon
                    icon="mdi:ticket"
                    width="30"
                    height="30"
                    class="text-blue-600">
                  </iconify-icon>
                </div>

                <div class="flex flex-col gap-1">
                  <span class="text-sm font-semibold">Ticket Diselesaikan</span>
                  <span class="text-lg">128</span>
                  <span class="text-xs">Meningkat</span>
                </div>
              </div>
              <div class="relative overflow-hidden flex items-start w-full min-w-0 rounded-lg shadow p-3 gap-2">
                <div class="absolute -right-8 -bottom-12 w-40 h-32 pointer-events-none">

                  <div class="absolute right-0 bottom-0 w-36 h-28
                              rounded-[60%_40%_0_0]
                              bg-linear-to-br from-orange-200/20 to-orange-400/30
                              blur-sm rotate-[-15deg]">
                  </div>

                  <div class="absolute -top-3 left-2 w-20 h-16
                              rounded-full bg-orange-200/30 blur-md">
                  </div>

                  <div class="absolute -top-5 right-4 w-16 h-14
                              rounded-full bg-orange-200/30 blur-md">
                  </div>

                </div>
                <div class="bg-orange-100 rounded-full w-fit h-fit p-1 flex items-center">
                   <iconify-icon
                    icon="mdi:clock"
                    width="30"
                    height="30"
                    class="text-orange-600">
                  </iconify-icon>
                </div>

                <div class="flex flex-col gap-1">
                  <span class="text-sm font-semibold">Rata-Rata Penyelesaian</span>
                  <span class="text-lg">128</span>
                  <span class="text-xs">Meningkat</span>
                </div>
              </div>

              <div class="relative overflow-hidden flex items-start w-full min-w-0 rounded-lg shadow p-3 gap-2">
                <div class="absolute -right-8 -bottom-12 w-40 h-32 pointer-events-none">

                  <div class="absolute right-0 bottom-0 w-36 h-28
                              rounded-[60%_40%_0_0]
                              bg-linear-to-br from-yellow-200/20 to-yellow-400/30
                              blur-sm rotate-[-15deg]">
                  </div>

                  <div class="absolute -top-3 left-2 w-20 h-16
                              rounded-full bg-yellow-200/30 blur-md">
                  </div>

                  <div class="absolute -top-5 right-4 w-16 h-14
                              rounded-full bg-yellow-200/30 blur-md">
                  </div>

                </div>
                <div class="bg-yellow-100 rounded-full w-fit h-fit p-1 flex items-center">
                   <iconify-icon
                    icon="mdi:star"
                    width="30"
                    height="30"
                    class="text-yellow-600">
                  </iconify-icon>
                </div>

                <div class="flex flex-col gap-1">
                  <span class="text-sm font-semibold">Rating Anda</span>
                  <span class="text-lg">128</span>
                  <span class="text-xs">Meningkat</span>
                </div>
              </div>

              <div class="relative overflow-hidden flex items-start w-full min-w-0 rounded-lg shadow p-3 gap-2">
                <div class="absolute -right-8 -bottom-12 w-40 h-32 pointer-events-none">

                  <div class="absolute right-0 bottom-0 w-36 h-28
                              rounded-[60%_40%_0_0]
                              bg-linear-to-br from-green-200/20 to-green-400/30
                              blur-sm rotate-[-15deg]">
                  </div>

                  <div class="absolute -top-3 left-2 w-20 h-16
                              rounded-full bg-green-200/30 blur-md">
                  </div>

                  <div class="absolute -top-5 right-4 w-16 h-14
                              rounded-full bg-green-200/30 blur-md">
                  </div>

                </div>
                <div class="bg-green-100 rounded-full w-fit h-fit p-1 flex items-center">
                   <iconify-icon
                    icon="mdi:chat"
                    width="30"
                    height="30"
                    class="text-green-600">
                  </iconify-icon>
                </div>

                <div class="flex flex-col gap-1">
                  <span class="text-sm font-semibold">Total Ulasan</span>
                  <span class="text-lg">128</span>
                  <span class="text-xs">Meningkat</span>
                </div>
              </div>

            </section>


          </main>
        </div>
      </div>
      <Layouts.flash_group flash={@flash} />
    """
  end
end

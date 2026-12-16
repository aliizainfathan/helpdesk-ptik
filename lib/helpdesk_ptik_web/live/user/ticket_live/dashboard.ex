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
            notification_user = Helpdesk.get_notifications_by_user(current_user.id)
            count_ticket_comparison =  Helpdesk.get_ticket_monthly_comparison(current_user.id, "")
            count_ticket_comparison_on_progress = Helpdesk.get_ticket_monthly_comparison(current_user.id, "on_progress")
            count_ticket_comparison_done = Helpdesk.get_ticket_monthly_comparison(current_user.id, "done")
            page = 1
            per_page = 5

            # subscribe pubsub notifications
            if connected?(socket) do
                Phoenix.PubSub.subscribe(HelpdeskPtik.PubSub, "notifications:user:#{current_user.id}")
            end

            case current_user.role do
              "user" ->
                {:ok, socket
                  |> assign(:current_user, current_user)
                  |> assign(:sidebar_collapsed, false)
                  |> assign(:mobile_sidebar_open, false)
                  |> assign(:all_notifications_user, all_notifications_user)
                  |> assign(:notifications, notification_user)
                  |> assign(:show_notifications, false)
                  |> assign(:show_all_notifications, false)
                  |> assign(:ticket_new, Helpdesk.get_ticket_new(current_user.id))
                  |> assign(:recent_activities, Helpdesk.get_all_history_technician_limit(current_user.id))
                  |> assign(:current_ticket_session, Helpdesk.get_session_ticket_user(current_user.id))
                  |> assign(:all_ticket, Helpdesk.list_tickets_user(current_user.id))
                  |> assign(:count_ticket_comparison, count_ticket_comparison)
                  |> assign(:count_ticket_comparison_on_progress, count_ticket_comparison_on_progress)
                  |> assign(:count_ticket_comparison_done, count_ticket_comparison_done)
                  |> assign(:count_ticket_message_unread, length(Helpdesk.get_message_unread(current_user.id)))
                  |> assign(:all_ticket_session_user, Helpdesk.get_all_session_ticket_user(current_user.id))
                  |> assign(:show_modal_all_ticket, false)
                  |> assign(:show_modal_all_session_ticket, false)
                  |> assign(:show_modal_detail_session, false)
                  |> assign(:user_session, [])
                  |> assign(:user_ticket, [])
                  |> assign(:page, page)
                  |> assign(:per_page, per_page)
                  |> assign(:count_ticket, nil)
                  |> assign(:count_session, nil)
                  |> assign(:count_pages, nil)
                  |> assign(:show_modal_delete, false)
                  |> assign(:show_profile, false)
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
    technician_id = socket.assigns.current_user.id

    ticket = Helpdesk.get_ticket_for_user(ticket_id, technician_id)
    Helpdesk.read_notification(id)

    cond do
      is_nil(ticket) ->
        {:noreply,
        socket
        |> put_flash(:error, "Tiket tidak ditemukan atau tidak dapat diakses.")
        |> push_navigate(to: ~p"/tickets")}

      not is_nil(ticket.user_cancelled_at) ->
        {:noreply,
        socket
        |> put_flash(:warning, "Tiket ini sudah dibatalkan oleh pengguna.")
        |> push_navigate(to: ~p"/tickets")}

      not is_nil(ticket.user_deleted_at) ->
        {:noreply,
        socket
        |> put_flash(:warning, "Tiket ini sudah dihapus oleh pengguna.")
        |> push_navigate(to: ~p"/tickets")}

      true ->
        {:noreply,
        socket
        |> push_navigate(to: ~p"/tickets/#{ticket.id}")}
    end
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
       |> put_flash(:info, "Berhasil menghapus notifikasi.")}

    {:error, _changeset} ->
      {:noreply,
       put_flash(socket, :error, "Gagal menghapus notifikasi")}
    end
  end

  @impl true
  def handle_event("create-ticket", _, socket) do
    {:noreply, redirect(socket, to: ~p"/tickets/new")}
  end

  @impl true
  def handle_event("create-mentoring", _, socket) do
    {:noreply, redirect(socket, to: ~p"/tickets")}
  end

  @impl true
  def handle_event("open-modal-all-session", _params, socket) do
    case Helpdesk.get_all_session_ticket_user(socket.assigns.current_user.id) do
      nil ->
        {:error, socket}
      session ->
        {session, count_session, count_pages} =
          HelperTask.pagination(session, socket.assigns.page, socket.assigns.per_page)
        {:noreply,
          socket
            |> assign(:user_session, session)
            |> assign(:show_modal_all_session_ticket, true)
            |> assign(:count_pages, count_pages)
            |> assign(:count_session, count_session)
        }
    end
  end

  @impl true
  def handle_event("close-modal-all-session-ticket", _params, socket) do
    {:noreply,
      socket
        |> assign(:show_modal_all_session_ticket, false)
        |> assign(:user_session, [])
        |> assign(:count_session, nil)
        |> assign(:count_pages, nil)
    }
  end

  @impl true
  def handle_event("change-page-session", %{"page" => page}, socket) do
    page = String.to_integer(page)

    {session, count_session, count_pages} =
      HelperTask.pagination(socket.assigns.all_ticket_session_user, page, socket.assigns.per_page)

    {:noreply,
      socket
        |> assign(:page, page)
        |> assign(:user_session, session)
        |> assign(:show_modal_all_session_ticket, true)
        |> assign(:count_session, count_session)
        |> assign(:count_pages, count_pages)
    }
  end

  @impl true
  def handle_event("open-modal-all-ticket", _params, socket) do
    case Helpdesk.list_tickets_user(socket.assigns.current_user.id) do
      nil ->
        {:error, socket}
      ticket ->
        {ticket, count_ticket, count_pages} =
          HelperTask.pagination(ticket, socket.assigns.page, socket.assigns.per_page)
        {:noreply,
          socket
            |> assign(:user_ticket, ticket)
            |> assign(:show_modal_all_ticket, true)
            |> assign(:count_pages, count_pages)
            |> assign(:count_ticket, count_ticket)
        }
    end
  end

  @impl true
  def handle_event("close-modal-all-ticket", _params, socket) do
    {:noreply,
      socket
        |> assign(:show_modal_all_ticket, false)
        |> assign(:user_ticket, [])
        |> assign(:count_ticket, nil)
        |> assign(:count_pages, nil)
    }
  end

  @impl true
  def handle_event("change-page", %{"page" => page}, socket) do
    page = String.to_integer(page)

    {ticket, count_ticket, count_pages} =
      HelperTask.pagination(socket.assigns.all_ticket, page, socket.assigns.per_page)

    {:noreply,
      socket
        |> assign(:page, page)
        |> assign(:user_ticket, ticket)
        |> assign(:show_modal_all_ticket, true)
        |> assign(:count_ticket, count_ticket)
        |> assign(:count_pages, count_pages)
    }
  end

  @impl true
  def handle_event("open-modal-detail-session", _, socket) do
    current_ticket_session = Helpdesk.get_session_ticket_user(socket.assigns.current_user.id)
    {:noreply, socket
      |> assign(:current_ticket_session, current_ticket_session)
      |> assign(:show_modal_detail_session, true)
    }
  end

  @impl true
  def handle_event("close-modal-detail-session", _, socket) do
    {:noreply, socket
      |> assign(:show_modal_detail_session, false)
    }
  end

  @impl true
  def handle_event("show-session-detail", %{"id" => id}, socket) do
    {:noreply,
      socket
        |> redirect(to: ~p"/tickets/#{id}")}

  end

  @impl true
  def handle_event("show-ticket-detail", %{"id" => id}, socket) do
    {:noreply,
      socket
        |> redirect(to: ~p"/tickets/#{id}")}

  end

  @impl true
  def handle_event("open-profile", _, socket) do
    {:noreply, update(socket, :show_profile, &(!&1))}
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
            description="Pantau laporan dan layanan bantuan anda di sini."
            current_user={@current_user} all_notifications_user={@all_notifications_user}
            notifications={@notifications}
            show_notifications={@show_notifications}
            show_all_notifications={@show_all_notifications}
            sidebar_collapsed={@sidebar_collapsed}
            mobile_sidebar_open={@mobile_sidebar_open}
            show_profile={@show_profile}
          />

          <main class="flex-1 min-w-0 w-full overflow-x-hidden mb-4">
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
              <div class="w-full shadow border border-gray-200 bg-white flex flex-col lg:flex-row justify-between items-center gap-4 rounded-lg px-5 py-3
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
                    <span class="text-xs">Laporkan kendala perangkat, jaringan, aplikasi, atau akun kampus Anda.</span>
                  </div>
                </div>

                <div class="w-full flex justify-end items-center lg:w-auto">
                  <button
                    type="button"
                    phx-click="create-ticket"
                    class="bg-blue-500 text-white text-xs lg:text-sm rounded-xl px-4 py-2
                      hover:bg-blue-600 shadow"
                  >
                    <span>Buat Ticket Baru</span>
                    <.icon name="hero-arrow-right" class="size-3 lg:size-4" />
                  </button>
                </div>
              </div>
            </section>

            <section class="w-full min-w-0 mt-3 px-4 grid grid-cols-2 sm:grid-cols-2 lg:grid-cols-4 gap-3">
              <div class="relative bg-white rounded-lg px-4 py-4 flex items-start gap-2 shadow
                dark:bg-gray-800 dark:border dark:border-gray-700">
                <div class="text-blue-600">
                  <.icon name="hero-ticket-solid" class="w-8 h-8" />
                </div>
                <div class="flex-1 flex flex-col gap-1">
                  <span class="text-sm font-bold">Total Ticket</span>
                  <span class="text-xl"><%= length(@all_ticket) %></span>
                  <div class={[
                    "flex items-start gap-1 text-xs font-medium mt-1",
                    @count_ticket_comparison.trend == :up && "text-green-600",
                    @count_ticket_comparison.trend == :down && "text-red-500",
                    @count_ticket_comparison.trend == :neutral && "text-gray-400"
                  ]}>

                    <.icon
                      name={
                        case @count_ticket_comparison.trend do
                          :up -> "hero-arrow-trending-up"
                          :down -> "hero-arrow-trending-down"
                          :neutral -> "hero-minus"
                        end
                      }
                      class="size-4"
                    />

                    <span>
                      {if @count_ticket_comparison.difference > 0, do: "+", else: ""}
                      {@count_ticket_comparison.difference} dari bulan lalu
                    </span>

                  </div>
                </div>
                <div class="absolute inset-0">
                  <iconify-icon
                    icon="game-icons:network-bars"
                    width="60"
                    height="60"
                    class="absolute right-1 bottom-1 text-blue-600 opacity-20"
                  ></iconify-icon>
                </div>
              </div>
              <div class="relative bg-white rounded-lg px-4 py-4 flex items-start gap-2 shadow
                dark:bg-gray-800 dark:border dark:border-gray-700">
                <div class="text-orange-600">
                  <.icon name="hero-clock" class="w-8 h-8" />
                </div>
                <div class="flex-1 flex flex-col gap-1">
                  <span class="text-sm font-bold">Diproses</span>
                  <span class="text-xl">
                    <%= Enum.count(@all_ticket, fn ticket -> ticket.status == "on_progress" end) %>
                  </span>
                  <div class={[
                    "flex items-start gap-1 text-xs font-medium mt-1",
                    @count_ticket_comparison_on_progress.trend == :up && "text-green-600",
                    @count_ticket_comparison_on_progress.trend == :down && "text-red-500",
                    @count_ticket_comparison_on_progress.trend == :neutral && "text-gray-400"
                  ]}>

                    <.icon
                      name={
                        case @count_ticket_comparison_on_progress.trend do
                          :up -> "hero-arrow-trending-up"
                          :down -> "hero-arrow-trending-down"
                          :neutral -> "hero-minus"
                        end
                      }
                      class="size-4"
                    />

                    <span>
                      {if @count_ticket_comparison_on_progress.difference > 0, do: "+", else: ""}
                      {@count_ticket_comparison_on_progress.difference} dari bulan lalu
                    </span>

                  </div>
                </div>
                <div class="absolute inset-0">
                  <iconify-icon
                    icon="game-icons:network-bars"
                    width="60"
                    height="60"
                    class="absolute right-1 bottom-1 text-orange-600 opacity-20"
                  ></iconify-icon>
                </div>
              </div>
              <div class="relative bg-white rounded-lg px-4 py-4 flex items-start gap-2 shadow
                dark:bg-gray-800 dark:border dark:border-gray-700">
                <div class="text-green-600">
                  <.icon name="hero-check-circle-solid" class="w-8 h-8" />
                </div>
                <div class="flex-1 flex flex-col gap-1">
                  <span class="text-sm font-bold">Selesai</span>
                   <span class="text-xl">
                    <%= Enum.count(@all_ticket, fn ticket -> ticket.status == "done" end) %>
                  </span>
                  <div class={[
                    "flex items-start gap-1 text-xs font-medium mt-1",
                    @count_ticket_comparison_done.trend == :up && "text-green-600",
                    @count_ticket_comparison_done.trend == :down && "text-red-500",
                    @count_ticket_comparison_done.trend == :neutral && "text-gray-400"
                  ]}>

                    <.icon
                      name={
                        case @count_ticket_comparison_done.trend do
                          :up -> "hero-arrow-trending-up"
                          :down -> "hero-arrow-trending-down"
                          :neutral -> "hero-minus"
                        end
                      }
                      class="size-4"
                    />

                    <span>
                      {if @count_ticket_comparison_done.difference > 0, do: "+", else: ""}
                      {@count_ticket_comparison_done.difference} dari bulan lalu
                    </span>

                  </div>
                </div>
                <div class="absolute inset-0">
                  <iconify-icon
                    icon="game-icons:network-bars"
                    width="60"
                    height="60"
                    class="absolute right-1 bottom-1 text-green-600 opacity-20"
                  ></iconify-icon>
                </div>
              </div>
              <div class="relative bg-white rounded-lg px-4 py-4 flex items-start gap-2 shadow
                dark:bg-gray-800 dark:border dark:border-gray-700">
                <div class="text-violet-300">
                  <.icon name="hero-chat-bubble-oval-left-ellipsis-solid" class="w-8 h-8" />
                </div>
                <div class="flex-1 flex flex-col gap-1">
                  <span class="text-sm font-bold">Pesan Baru</span>
                  <span class="text-xl">
                    <%= @count_ticket_message_unread %>
                  </span>
                  <span class="text-xs">Belum dibaca</span>
                </div>
                <div class="absolute inset-0">
                  <iconify-icon
                    icon="game-icons:network-bars"
                    width="60"
                    height="60"
                    class="absolute right-1 bottom-1 text-violet-600 opacity-20"
                  ></iconify-icon>
                </div>
              </div>
            </section>

            <section class="w-full min-w-0 mt-3 px-4 grid grid-cols-1 lg:grid-cols-3 gap-3">

              <div class="lg:col-span-2 bg-white rounded-xl border border-gray-100 shadow-sm p-4 flex flex-col min-w-0
                dark:bg-gray-800 dark:border dark:border-gray-700">

                <div class="flex items-center justify-between border-b border-gray-100 pb-3 mb-2 dark:border-gray-700">
                  <div class="flex items-center gap-2">
                    <div class="bg-blue-50 text-blue-600 rounded-lg p-2">
                      <.icon name="hero-ticket-solid" class="size-5"/>
                    </div>
                    <div class="flex flex-col">
                      <span class="text-sm font-bold text-gray-800 dark:text-white">
                        Tiket Terbaru
                      </span>
                      <span class="text-[11px] text-gray-400">
                        Laporan terakhir yang Anda buat
                      </span>
                    </div>
                  </div>

                  <button
                    type="button"
                    phx-click="open-modal-all-ticket"
                    class="flex items-center gap-1 text-blue-600 hover:text-blue-700 text-xs font-semibold transition"
                  >
                    Lihat Semua
                    <.icon name="hero-arrow-right" class="size-3"/>
                  </button>
                </div>

                <div class="flex flex-col divide-y divide-gray-100 dark:divide-gray-700">

                  <%= for ticket <- @ticket_new do %>

                    <div
                      class="group flex items-center gap-3 py-3 px-1 hover:bg-blue-50/40 transition rounded-lg cursor-pointer
                        dark:hover:bg-gray-700"
                      phx-click="show-ticket-detail"
                      phx-value-id={ticket.id}
                    >

                      <div class={["size-11 shrink-0 rounded-xl flex items-center justify-center border", Style.color_category_ticket(ticket.category_name)]}>
                        <%= case String.downcase(ticket.category_name) do %>
                            <% "layanan" -> %>
                              <iconify-icon icon="carbon:customer-service" class="text-xl"></iconify-icon>

                            <% "software development (sd)" -> %>
                              <.icon name="hero-code-bracket-square" class="size-5"/>

                            <% "network" -> %>
                              <iconify-icon icon="tabler:network" class="text-xl"></iconify-icon>

                            <% "site reliability" -> %>
                              <iconify-icon icon="dashicons:admin-site-alt3"></iconify-icon>

                            <% _ -> %>
                              <iconify-icon icon="tabler:user-screen" class="size-5"></iconify-icon>
                          <% end %>

                      </div>

                      <div class="flex flex-col flex-1 min-w-0 gap-0.5">

                        <span class="text-[11px] text-blue-600 font-medium dark:text-blue-400">
                          {ticket.ticket_number}
                        </span>

                        <span class="text-xs font-semibold text-gray-800 truncate group-hover:text-blue-600 transition dark:text-gray-400
                         dark:group-hover:text-blue-400">
                          {String.capitalize(ticket.title)}
                        </span>

                      </div>

                      <div class="hidden sm:block min-w-22.5">
                        <span class={["inline-flex items-center rounded-full px-2.5 py-1 text-[10px] font-medium border", Style.color_category_ticket(ticket.category_name)]}>
                          {ticket.category_name}
                        </span>
                      </div>

                      <div class="hidden md:block min-w-18.5 text-center">
                        <span class={[
                          "inline-flex items-center justify-center rounded-full px-2.5 py-1 text-[10px] font-semibold",
                          Style.color_priority(ticket.priority)
                        ]}>
                          <%= case ticket.priority do %>
                            <% "high" -> %> Tinggi
                            <% "medium" -> %> Sedang
                            <% "low" -> %> Rendah
                            <% "urgent" -> %> Penting
                            <% _ -> %> -
                          <% end %>
                        </span>
                      </div>

                      <div class="hidden sm:block min-w-23.5">
                        <span class={[
                          "inline-flex items-center gap-1 rounded-full px-2.5 py-1 text-[10px] font-semibold",
                           Style.color_status(ticket.status)
                        ]}>
                          <.icon
                            name={Style.icon_status(ticket.status)
                            }
                            class="size-3"
                          />

                          <%= case ticket.status do %>
                            <% "open" -> %> Open
                            <% "on_progress" -> %> Diproses
                            <% "done" -> %> Selesai
                            <% _ -> %> -
                          <% end %>
                        </span>
                      </div>

                      <% {tanggal, jam} = HelperTask.convert_utc_datetime(ticket.inserted_at) %>
                      <div class="hidden lg:flex flex-col min-w-18.5 text-right">
                        <span class="text-[10px] font-medium text-gray-600 dark:text-white">
                          <%= tanggal %>
                        </span>
                        <span class="text-[10px] text-gray-400">
                          <%= jam %> WIB
                        </span>
                      </div>

                      <.icon
                        name="hero-chevron-right"
                        class="size-4 shrink-0 text-gray-300 group-hover:text-blue-500 transition"
                      />

                    </div>
                  <% end %>

                  <%= if Enum.empty?(@ticket_new) do %>
                    <div class="flex flex-col items-center justify-center py-10 gap-2">
                      <div class="size-12 rounded-full bg-gray-50 flex items-center justify-center">
                        <.icon name="hero-ticket" class="size-6 text-gray-300"/>
                      </div>
                      <span class="text-xs font-semibold text-gray-600">
                        Belum ada tiket
                      </span>
                      <span class="text-[11px] text-gray-400">
                        Tiket yang Anda buat akan muncul di sini.
                      </span>
                    </div>
                  <% end %>

                </div>
              </div>

              <div class="bg-white border border-gray-100 rounded-2xl shadow-sm p-5
                dark:bg-gray-800 dark:border-gray-700">
                <div class="flex items-center justify-between mb-5">
                  <div class="flex flex-col gap-1">
                    <h3 class="text-sm font-bold text-gray-800 dark:text-white">
                      Aktivitas Terbaru
                    </h3>
                    <p class="text-xs text-gray-400">
                      Pantau perkembangan aktivitas penanganan tiket
                    </p>
                  </div>

                  <div class="flex items-center gap-1.5 rounded-full bg-green-50 px-2.5 py-1">
                    <span class="size-1.5 rounded-full bg-green-500 animate-pulse"></span>
                    <span class="text-[10px] font-semibold text-green-600">
                      Aktivitas
                    </span>
                  </div>
                </div>

                <div class="flex flex-col">
                  <%= if @recent_activities != [] do %>
                    <%= for {activity, index} <- Enum.with_index(@recent_activities) do %>
                      <div class="flex gap-3 relative pb-5 last:pb-0">

                        <div class="flex flex-col items-center shrink-0">
                          <div class={[
                            "size-9 rounded-full flex items-center justify-center",
                            Style.color_log_ticket(activity.label)
                          ]}>
                            <.icon
                              name={Style.icon_log_ticket(activity.label)}
                              class="size-4"
                            />
                          </div>

                          <%= if index < length(@recent_activities) - 1 do %>
                            <div class="w-px flex-1 bg-gray-100 mt-2"></div>
                          <% end %>
                        </div>

                        <div class="flex items-center justify-between gap-1 min-w-0 flex-1 pt-0.5">

                          <div class="flex flex-col items-start">
                            <span class="text-xs font-semibold text-gray-800 dark:text-white">
                              <%= activity.title %>
                            </span>
                            <p class="text-xs text-gray-500 leading-relaxed wrap-break-word dark:text-gray-400">
                              <%= activity.description %>
                            </p>

                          </div>
                          <% {tanggal, jam} = HelperTask.convert_utc_datetime(activity.inserted_at) %>
                          <div class="flex flex-col min-w-18.5 text-right">
                            <span class="text-[10px] font-medium text-gray-600">
                              <%= tanggal %>
                            </span>
                            <span class="text-[10px] text-gray-400">
                              <%= jam %> WIB
                            </span>
                          </div>
                        </div>
                      </div>
                    <% end %>
                  <% else %>
                  <div class="flex flex-col items-center justify-center py-10 text-center">
                    <div class="size-12 rounded-2xl bg-blue-50 flex items-center justify-center mb-3">
                      <.icon name="hero-clock" class="size-6 text-blue-400" />
                    </div>

                    <p class="text-sm font-semibold text-gray-700">
                      Belum Ada Aktivitas
                    </p>

                    <p class="text-xs text-gray-400 mt-1 max-w-55">
                      Aktivitas penanganan ticket akan muncul di sini.
                    </p>
                  </div>
                  <% end %>
                </div>
              </div>

            </section>

            <section class="w-full min-w-0 mt-3 px-4 grid grid-cols-1 lg:grid-cols-2 gap-3">
              <div class="bg-white rounded-xl border border-gray-100 shadow-sm p-4 flex flex-col justify-between
                dark:bg-gray-800 dark:border-gray-700">

                <div class="flex items-start gap-3">
                  <div class="shrink-0 size-11 rounded-xl bg-blue-50 text-blue-600 flex items-center justify-center">
                    <.icon name="hero-calendar-days-solid" class="size-6"/>
                  </div>

                  <div class="flex-1 min-w-0">
                    <h3 class="text-sm font-bold text-gray-800 dark:text-white">
                      Sesi Pendampingan
                    </h3>

                    <p class="text-xs text-gray-500 leading-relaxed mt-1 max-w-md dark:text-gray-400">
                      Dapatkan bantuan langsung dari teknisi melalui sesi pendampingan
                      (onsite atau online) dalam page detail ticket.
                    </p>
                  </div>
                </div>

                <div class="flex justify-end mt-4">
                  <button
                    type="button"
                    phx-click="create-mentoring"
                    class="inline-flex items-center gap-2 rounded-full border border-blue-100
                          bg-blue-50/50 px-4 py-2 text-xs font-semibold text-blue-600
                          hover:bg-blue-100
                          dark:border-blue-500/30 dark:bg-blue-500/15 dark:text-blue-300 dark:hover:bg-blue-500/25
                          transition"
                  >
                    Ajukan Pendampingan
                    <.icon name="hero-arrow-right" class="size-4" />
                  </button>
                </div>

              </div>

              <div class="bg-white rounded-xl border border-gray-100 shadow-sm p-3 dark:bg-gray-800
                dark:border-gray-700">

                <div class="h-full min-h-35 rounded-xl bg-linear-to-r
                  from-blue-50/70 to-indigo-100/80 p-4
                  flex items-center gap-4 dark:from-gray-700 dark:to-gray-600">

                  <%= if @current_ticket_session &&
                      @current_ticket_session.status == "scheduled" do %>

                    <%!-- JIKA ADA SESI AKTIF --%>
                    <div class="shrink-0 size-16 rounded-xl bg-white/80
                                flex items-center justify-center text-blue-600 dark:text-blue-400">
                      <.icon name="hero-calendar-days-solid" class="size-9"/>
                    </div>

                    <div class="flex-1 min-w-0">

                      <div class="flex flex-wrap items-center gap-2 mb-1">
                        <h3 class="text-sm font-bold text-gray-800 dark:text-white">
                          Pendampingan Anda
                        </h3>

                        <span class={[
                          "rounded-full px-2 py-1 text-[10px] font-semibold",
                          if(@current_ticket_session.status == "requested",
                            do: "bg-blue-100 text-blue-700",
                            else: "bg-amber-100 text-amber-700"
                          )
                        ]}>
                          <%= if @current_ticket_session.status == "requested",
                            do: "Menunggu Konfirmasi",
                            else: "Terjadwal"
                          %>
                        </span>
                      </div>

                      <p class="text-xs text-gray-600 dark:text-white">
                        <%= if @current_ticket_session.method == "onsite",
                          do: "Pendampingan Onsite",
                          else: "Pendampingan Online"
                        %>
                      </p>

                      <p class="text-[11px] text-gray-500 mt-1 truncate dark:text-white">
                        {@current_ticket_session.location}
                      </p>

                      <button
                        type="button"
                        phx-click="open-modal-detail-session"
                        phx-value-id={@current_ticket_session.id}
                        class="inline-flex items-center gap-1 mt-2
                              text-xs font-semibold text-blue-600 hover:text-blue-800"
                      >
                        Lihat Detail
                        <.icon name="hero-arrow-right" class="size-3"/>
                      </button>

                    </div>

                  <% else %>
                    <div class="shrink-0 hidden sm:flex size-20 items-center justify-center
                                rounded-xl text-blue-500">
                      <div class="relative">
                        <.icon name="hero-calendar-days" class="size-12"/>
                        <.icon
                          name="hero-clock"
                          class="absolute -bottom-2 -right-3 size-7
                                rounded-full bg-indigo-100 p-1 text-blue-600 dark:text-blue-400"
                        />
                      </div>
                    </div>

                    <div class="flex-1 min-w-0">
                      <h3 class="text-sm font-bold text-gray-800 dark:text-white">
                        Tidak ada sesi pendampingan aktif
                      </h3>

                      <p class="text-xs text-gray-500 mt-1 leading-relaxed dark:text-gray-400">
                        Riwayat sesi Anda akan muncul di sini.
                      </p>

                      <button
                        type="button"
                        phx-click="open-modal-all-session"
                        class="inline-flex items-center gap-1 mt-3
                              text-xs font-semibold text-blue-600
                              hover:text-blue-800 transition dark:text-blue-500 dark:hover:text-blue-600"
                      >
                        Lihat Riwayat
                        <.icon name="hero-arrow-right" class="size-3"/>
                      </button>
                    </div>

                  <% end %>
                </div>
              </div>

            </section>
          </main>
        </div>
      </div>
      <Layouts.flash_group flash={@flash} />
      <Layouts.modal_all_ticket show_modal_all_ticket={@show_modal_all_ticket} user_ticket={@user_ticket} per_page={@per_page} page={@page}
      count_ticket={@count_ticket} count_pages={@count_pages} />
      <Layouts.modal_detail_ticket_session show_modal_detail_session={@show_modal_detail_session} current_ticket_session={@current_ticket_session} />
      <Layouts.modal_all_session_ticket show_modal_all_session_ticket={@show_modal_all_session_ticket} user_session={@user_session} per_page={@per_page} page={@page}
      count_session={@count_session} count_pages={@count_pages} />
      <Layouts.modal_delete show_modal_delete={@show_modal_delete} />
    """
  end
end

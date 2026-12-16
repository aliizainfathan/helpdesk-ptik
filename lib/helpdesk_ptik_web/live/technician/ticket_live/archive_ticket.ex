defmodule HelpdeskPtikWeb.Live.Technician.TicketLive.ArchiveTicket do
  use HelpdeskPtikWeb, :live_view
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtikWeb.Helper.HelperTask
  alias HelpdeskPtikWeb.Helper.Style

  @impl true
  def mount(_params, session, socket) do
    IO.inspect(session, label: "SESSION")
    IO.inspect(socket.assigns, label: "ASSIGNS")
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

            case current_user.role do
              "technician" ->

            if connected?(socket) do
                Phoenix.PubSub.subscribe(
                  HelpdeskPtik.PubSub,
                  "technician:#{socket.assigns.current_scope.user.id}"
                )
            end

            # subscribe pubsub notifications
            if connected?(socket) do
                Phoenix.PubSub.subscribe(HelpdeskPtik.PubSub, "notifications:technician:#{current_user.id}")
            end

            page = 1
            per_page = 5

            all_notifications_user = Helpdesk.get_all_notification_by_user(current_user.id)
            notification_user = Helpdesk.get_notifications_by_user(current_user.id)
            tickets = Helpdesk.all_ticket_archive(current_user.id)

            filtered_all_tickets = tickets

            {filtered_tickets, count_ticket, count_pages} =
            HelperTask.pagination(filtered_all_tickets, page, per_page)

            {:ok,
              socket
                |> assign(:current_user, current_user)
                |> assign(:tickets, tickets)
                |> assign(:filtered_tickets, filtered_tickets)
                |> assign(:filtered_all_tickets, filtered_all_tickets)
                |> assign(:notifications, notification_user)
                |> assign(:all_notifications_user, all_notifications_user)
                |> assign(:show_notifications, false)
                |> assign(:show_all_notifications, false)
                |> assign(:show_modal_restore, false)
                |> assign(:ticket_data, nil)
                |> assign(:search, "")
                |> assign(:category, "")
                |> assign(:priority, "")
                |> assign(:date_range, "")
                |> assign(:sidebar_collapsed, false)
                |> assign(:page, page)
                |> assign(:per_page, per_page)
                |> assign(:count_pages, count_pages)
                |> assign(:count_ticket, count_ticket)
                |> assign(:mobile_sidebar_open, false)
                |> assign(:show_profile, false)
                |> assign(:show_modal_delete_ticket, false)
                |> assign(:delete_ticket_data, nil)
                |> assign(:list_category, Helpdesk.list_categories())
            }
        end
      end
  end

  @impl true
  def handle_event("toggle-sidebar", _params, socket) do
    {:noreply,
      update(socket, :sidebar_collapsed, fn collapsed ->
        not collapsed
      end)
    }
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

    ticket = Helpdesk.get_ticket_for_technician(ticket_id, technician_id)
    Helpdesk.read_notification(id)

    cond do
      is_nil(ticket) ->
        {:noreply,
        socket
        |> put_flash(:error, "Tiket tidak ditemukan atau tidak dapat diakses.")
        |> push_navigate(to: ~p"/technician/tickets")}

      not is_nil(ticket.user_cancelled_at) ->
        {:noreply,
        socket
        |> put_flash(:warning, "Tiket ini sudah dibatalkan oleh pengguna.")
        |> push_navigate(to: ~p"/technician/tickets")}

      not is_nil(ticket.user_deleted_at) ->
        {:noreply,
        socket
        |> put_flash(:warning, "Tiket ini sudah dihapus oleh pengguna.")
        |> push_navigate(to: ~p"/technician/tickets")}

      true ->
        {:noreply,
        socket
        |> push_navigate(to: ~p"/technician/tickets/#{ticket.id}")}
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
  def handle_event("search", %{"search" => search}, socket) do
    search = String.trim(search)
    page = 1

    filtered_all_tickets =
      if search == "" do
        socket.assigns.tickets
      else
        Helpdesk.filter_ticket(socket.assigns.tickets, search)
      end

    {filtered_tickets, count_ticket, count_pages} =
      HelperTask.pagination(filtered_all_tickets, page, socket.assigns.per_page)

    {:noreply,
    socket
      |> assign(:search, search)
      |> assign(:page, page)
      |> assign(:filtered_tickets, filtered_tickets)
      |> assign(:count_ticket, count_ticket)
      |> assign(:count_pages, count_pages)
  }
  end

  @impl true
  def handle_event("clear-search", _, socket) do
    page = 1
    per_page = 5

    filtered_all_tickets = socket.assigns.tickets

    {filtered_tickets, count_ticket, count_pages} =
      HelperTask.pagination(filtered_all_tickets, page, per_page)

    {:noreply,
      socket
        |> assign(:search, "")
        |> assign(:page, page)
        |> assign(:filtered_tickets, filtered_tickets)
        |> assign(:filtered_all_tickets, filtered_all_tickets)
        |> assign(:count_ticket, count_ticket)
        |> assign(:count_pages, count_pages)
  }
  end

  @impl true
  def handle_event("filter-dropdown",
    %{"category" => category,
    "priority" => priority,
    "date_range" => date_range}, socket ) do
      category = String.downcase(category)
      priority = String.downcase(priority)
      date_range = String.downcase(date_range)
    page = 1


    filtered_all_tickets =
      Helpdesk.filter_ticket_dropdown(socket.assigns.tickets,
      category, priority, date_range)

    {filtered_tickets, count_ticket, count_pages} =
      HelperTask.pagination(filtered_all_tickets, page, socket.assigns.per_page)

    {:noreply,
      socket
        |> assign(:filtered_tickets, filtered_tickets)
        |> assign(:filtered_all_tickets, filtered_all_tickets)
        |> assign(:count_ticket, count_ticket)
        |> assign(:count_pages, count_pages)
        |> assign(:category, category)
        |> assign(:priority, priority)
        |> assign(:date_range, date_range)
    }
  end

  @impl true
  def handle_event("reset-filter-dropdown", _, socket) do
    page = 1

    filtered_all_tickets = socket.assigns.tickets

    {filtered_tickets, count_ticket, count_pages} =
      HelperTask.pagination(filtered_all_tickets, page, socket.assigns.per_page)

    {:noreply,
      socket
        |> assign(:filtered_tickets, filtered_tickets)
        |> assign(:filtered_all_tickets, filtered_all_tickets)
        |> assign(:count_ticket, count_ticket)
        |> assign(:count_pages, count_pages)
        |> assign(:category, "")
        |> assign(:priority, "")
        |> assign(:date_range, "")
      }
  end

  def handle_event("modal-restore", %{"id" => id}, socket) do
    ticket = Helpdesk.get_ticket_for_technician(id, socket.assigns.current_user.id)
    {:noreply,
      socket
        |> assign(:show_modal_restore, true)
        |> assign(:ticket_data, ticket)
    }
  end

  def handle_event("close-modal-archive", _, socket) do
    {:noreply,
      socket
        |> assign(:show_modal_restore, false)
        |> assign(:ticket_data, nil)
    }
  end

  def handle_event("restore-ticket-submit", %{"id" => id}, socket) do
    ticket_id = String.to_integer(id)
    case Helpdesk.restore_ticket_archived(ticket_id, socket.assigns.current_user) do
      {:ok, _ticket} ->
        page = 1

        filtered_all_tickets = Helpdesk.all_ticket_archive(socket.assigns.current_user.id)

        {filtered_tickets, count_ticket, count_pages} =
          HelperTask.pagination(filtered_all_tickets, page, socket.assigns.per_page)

        {:noreply,
          socket
          |> assign(:filtered_tickets, filtered_tickets)
          |> assign(:tickets, filtered_tickets)
          |> assign(:count_ticket, count_ticket)
          |> assign(:count_pages, count_pages)
          |> assign(:show_modal_restore, false)
          |> put_flash(:info, "Restore ticket success, you can see ticket in list tickets!")
        }
      {:error, _changeset} ->
        {:noreply, socket}

    end

  end

  @impl true
  def handle_event("change-page", %{"page" => page}, socket) do
    page = String.to_integer(page)

    {filtered_tickets, count_ticket, count_pages} =
      HelperTask.pagination(socket.assigns.tickets, page, socket.assigns.per_page)

    {:noreply,
      socket
        |> assign(:page, page)
        |> assign(:filtered_tickets, filtered_tickets)
        |> assign(:count_ticket, count_ticket)
        |> assign(:count_pages, count_pages)
    }
  end


  @impl true
  def handle_event("toggle-mobile-sidebar", _params, socket) do
  {:noreply,
   update(socket, :mobile_sidebar_open, &(!&1))}
  end

  @impl true
  def handle_event("close-mobile-sidebar", _params, socket) do
    {:noreply, assign(socket, :mobile_sidebar_open, false)}
  end

  @impl true
  def handle_event("open-profile", _, socket) do
    {:noreply, update(socket, :show_profile, &(!&1))}
  end

   @impl true
  def handle_event("show-modal-delete-ticket", %{"id" => id}, socket) do
    ticket = Helpdesk.get_ticket_for_technician(id, socket.assigns.current_user.id)
    if ticket do
      {:noreply,
      socket
      |> assign(:show_modal_delete_ticket, true)
      |> assign(:delete_ticket_data, ticket)}
    else
      {:noreply, put_flash(socket, :error, "Tiket tidak ditemukan.")}
    end

  end

  @impl true
  def handle_event("close-modal-delete-ticket", _params, socket) do
    {:noreply,
    socket
    |> assign(:show_modal_delete_ticket, false)
    |> assign(:delete_ticket_data, nil)}
  end


  @impl true
  def handle_event("delete-ticket-submit", %{"id" => id}, socket) do
    ticket = Helpdesk.get_ticket_for_technician_record(
      id,
      socket.assigns.current_user.id
    )

    if ticket do
      case Helpdesk.update_ticket(ticket, %{
        user_deleted_at: DateTime.utc_now()
      }) do
        {:ok, _updated_ticket} ->
          tickets = Helpdesk.all_ticket_archive(
            socket.assigns.current_user.id
          )

          filtered_all_tickets =
            if socket.assigns.search == "" do
              tickets
            else
              Helpdesk.filter_ticket(
                tickets,
                socket.assigns.search
              )
            end

          filtered_all_tickets =
            if socket.assigns.category != "" or
              socket.assigns.priority != "" or
              socket.assigns.date_range != "" do
              Helpdesk.filter_ticket_dropdown(
                filtered_all_tickets,
                socket.assigns.category,
                socket.assigns.priority,
                socket.assigns.date_range
              )
            else
              filtered_all_tickets
            end

          page = 1

          {filtered_tickets, count_ticket, count_pages} =
            HelperTask.pagination(
              filtered_all_tickets,
              page,
              socket.assigns.per_page
            )

          {:noreply,
            socket
            |> assign(:tickets, tickets)
            |> assign(:filtered_all_tickets, filtered_all_tickets)
            |> assign(:filtered_tickets, filtered_tickets)
            |> assign(:page, page)
            |> assign(:count_ticket, count_ticket)
            |> assign(:count_pages, count_pages)
            |> assign(:show_modal_delete_ticket, false)
            |> assign(:delete_ticket_data, nil)
            |> put_flash(:info, "Tiket berhasil dihapus.")
          }

        {:error, _changeset} ->
          {:noreply,
            put_flash(socket, :error, "Gagal menghapus tiket.")
          }
      end
    else
      {:noreply,
        socket
        |> assign(:show_modal_delete_ticket, false)
        |> assign(:delete_ticket_data, nil)
        |> put_flash(:error, "Tiket tidak ditemukan.")
      }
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
  def handle_params(_params, uri, socket) do
    {:noreply,
      socket
        |> assign(:current_path, URI.parse(uri).path)}
  end




  @impl true
  def render(assigns) do
    ~H"""
      <div class="flex min-h-screen bg-blue-50/40 text-gray-900 dark:bg-gray-900 dark:text-white font-poppins">

       <Layouts.sidebar current_user={@current_user} current_path={@current_path} sidebar_collapsed={@sidebar_collapsed}
        mobile_sidebar_open={@mobile_sidebar_open}/>

        <div class={[
          "flex min-h-screen min-w-0 flex-1 flex-col",
          "transition-[margin] duration-300 ease-in-out",
          @sidebar_collapsed && "lg:ml-16",
          !@sidebar_collapsed && "lg:ml-60"
        ]}>
           <Layouts.navbar title="Arsip Tiket"
            description="Lihat dan kelola tiket helpdesk yang sudah diarsipkan." current_user={@current_user} notifications={@notifications}
            show_notifications={@show_notifications} show_all_notifications={@show_all_notifications} sidebar_collapsed={@sidebar_collapsed}
            mobile_sidebar_open={@mobile_sidebar_open} show_profile={@show_profile} all_notifications_user={@all_notifications_user}/>
          <main class="w-full min-w-0 flex-1 overflow-x-hidden p-4">
            <!-- Hero -->
            <div class="w-full flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">

              <!-- Title -->
              <div class="flex items-start gap-3 min-w-0">
                <div class="flex shrink-0 items-center rounded-xl bg-blue-100 p-2">
                  <.icon name="hero-archive-box" class="size-8 sm:size-10 bg-blue-500" />
                </div>

                <div class="flex min-w-0 flex-col space-y-1">
                  <p class="text-lg sm:text-xl font-semibold text-gray-900 dark:text-white">
                    Arsip Tiket
                  </p>

                  <p class="text-xs sm:text-sm text-gray-500 dark:text-white">
                    Lihat dan kelola tiket helpdesk yang sudah diarsipkan.
                  </p>
                </div>
              </div>

              <div class="
                w-full sm:w-auto
                flex shrink-0 items-center
                rounded-lg border-2 border-blue-100
                bg-blue-50 p-3 dark:bg-gray-800 dark:border-gray-500
              ">
                <div class="flex items-center gap-3">
                  <div class="flex shrink-0 items-center rounded-xl bg-blue-100 p-2">
                    <.icon name="hero-archive-box" class="size-7 sm:size-8 bg-blue-500" />
                  </div>

                  <div class="flex flex-col">
                    <p class="text-xs text-gray-500 dark:text-white">
                      Tiket Diarsipkan
                    </p>

                    <p class="text-lg sm:text-xl font-semibold text-gray-900 dark:text-gray-200">
                      <%= length(@tickets ) %>
                    </p>
                  </div>
                </div>
              </div>
            </div>

            <div class="mb-4 grid grid-cols-1 sm:grid-cols-2 mt-4 gap-2 bg-white rounded-md p-3 shadow-xs dark:bg-gray-950">
              <div class="relative min-w-0">
                <form phx-change="search">
                <.icon
                    name="hero-magnifying-glass"
                    class="pointer-events-none absolute left-3 top-1/2
                          size-4 -translate-y-1/2 text-gray-400"
                  />
                  <input
                    type="text"
                    name="search"
                    value={@search}
                    class="h-10 w-full rounded-md
                          border border-gray-200
                          bg-white px-9
                          text-sm text-gray-700 outline-none
                          placeholder:text-gray-400
                          focus:border-blue-500 dark:bg-gray-950 dark:text-gray-400
                          focus:ring-2 focus:ring-blue-500/20 dark:border-gray-700"
                    placeholder="Cari Nomor Tiket, Judul, dan Pengguna..."
                    autocomplete="off"
                  />
                  <%= if @search != "" do %>
                    <button type="button" phx-click="clear-search" class="absolute size-4 h-full right-3
                     px-1 border-gray-300 text-gray-400 hover:cursor-pointer">
                      <.icon name="hero-x-mark" />
                    </button>
                  <% end %>
                </form>
              </div>

              <form phx-change="filter-dropdown" class="min-w-0">
              <div class="grid grid-cols-2 gap-2 sm:flex sm:items-center">
                <!-- Category -->
                <div class="relative min-w-0">
                  <select
                    name="category"
                    class="h-10 w-full appearance-none rounded-md
                          border border-gray-200
                          bg-white px-3 pr-10
                          text-xs text-gray-700
                          outline-none dark:border-gray-700
                          transition dark:bg-gray-950 dark:text-gray-400
                          focus:border-blue-500
                          focus:ring-2 focus:ring-blue-500/20"
                  >
                    <option value="" selected={@category == ""}>Semua Kategori</option>
                    <%= for {category, index} <- Enum.with_index(@list_category) do %>
                        <option
                          value={String.downcase(category.name)}
                          selected={@category == String.downcase(category.name)}
                        >
                          {Recase.to_title(category.name)}
                        </option>
                      <% end %>
                  </select>

                  <div class="pointer-events-none absolute inset-y-0 right-0 flex items-center">
                    <div class="h-full w-px bg-gray-200 dark:bg-gray-700"></div>

                    <div class="flex h-full w-9 items-center justify-center">
                      <.icon
                        name="hero-chevron-down"
                        class="size-4 text-gray-400"
                      />
                    </div>
                  </div>
                </div>

                <!-- Priority -->
                <div class="relative min-w-0">
                  <select
                    name="priority"
                    class="h-10 w-full appearance-none rounded-md
                          border border-gray-200
                          bg-white px-3 pr-10
                          text-xs text-gray-700
                          outline-none dark:border-gray-700
                          transition dark:bg-gray-950 dark:text-gray-400
                          focus:border-blue-500
                          focus:ring-2 focus:ring-blue-500/20"
                  >
                    <option value="" selected={@priority == ""}>Semua Prioritas</option>
                    <option value="low" selected={@priority == "low"}>Rendah</option>
                    <option value="medium" selected={@priority == "medium"}>Sedan</option>
                    <option value="high" selected={@priority == "high"}>Tinggi</option>
                    <option value="urgent" selected={@priority == "urgent"}>Penting</option>
                  </select>

                  <div class="pointer-events-none absolute inset-y-0 right-0 flex items-center">
                    <div class="h-full w-px bg-gray-200 dark:bg-gray-700"></div>

                    <div class="flex h-full w-9 items-center justify-center">
                      <.icon
                        name="hero-chevron-down"
                        class="size-4 text-gray-400"
                      />
                    </div>
                  </div>
                </div>

                <!-- Date Range -->
                <div class="relative min-w-0">
                  <select
                    name="date_range"
                    value={@date_range}
                    class="h-10 w-full appearance-none rounded-lg
                          border border-gray-200
                          bg-white
                          pl-10 pr-10 dark:border-gray-700
                          text-xs font-medium text-gray-600
                          outline-none dark:bg-gray-950 dark:text-gray-400
                          focus:border-blue-500
                          focus:ring-2 focus:ring-blue-500/20"
                  >
                    <option value="" selected={@date_range == ""}>Rentang Waktu</option>
                    <option value="1" selected={@date_range == "1"}>Hari ini</option>
                    <option value="7" selected={@date_range == "7"}>7 Hari Terakhir</option>
                    <option value="30" selected={@date_range == "30"}>30 Hari Terakhir</option>
                  </select>


                  <div class="pointer-events-none absolute inset-y-0 left-0 flex w-10 items-center justify-center">
                    <.icon
                      name="hero-calendar-days"
                      class="size-4 text-gray-400"
                    />
                  </div>

                  <div class="pointer-events-none absolute inset-y-0 right-0 flex items-center">
                    <div class="h-full w-px bg-gray-200 dark:bg-gray-700"></div>

                    <div class="flex h-full w-9 items-center justify-center">
                      <.icon
                        name="hero-chevron-down"
                        class="size-4 text-gray-400"
                      />
                    </div>
                  </div>
                </div>

                <div class="flex min-w-0 items-center justify-center rounded-lg border border-gray-300 px-1 dark:border-gray-700">
                  <button title="reset" type="button" phx-click="reset-filter-dropdown">
                    <.icon name="hero-arrow-path" />
                  </button>
                </div>
              </div>
             </form>
           </div>

           <!--- content --->
            <div class="overflow-hidden rounded-md bg-white p-2 dark:bg-gray-950 h-[61vh] w-full">
              <%= if @filtered_tickets == [] do %>
                <div class="w-full flex items-center justify-center flex-col h-full">
                  <.icon name="hero-archive-box" class="size-25 bg-gray-200 dark:bg-gray-600"/>
                  <p class="text-sm dark:text-gray-600 text-gray-200">
                    Tidak ada tiket yang diarsipkan.
                  </p>
                </div>
              <% else %>

                <div class="h-full w-full min-w-0 flex flex-col justify-between">

                  <div class="w-full min-w-0 flex-1 overflow-x-auto overflow-y-auto overscroll-x-contain">

                    <table class="w-full min-w-250 table-fixed">
                      <colgroup>
                        <col class="w-[11%]" />
                        <col class="w-[20%]" />
                        <col class="w-[13%]" />
                        <col class="w-[14%]" />
                        <col class="w-[9%]" />
                        <col class="w-[9%]" />
                        <col class="w-[16%]" />
                        <col class="w-[8%]" />
                      </colgroup>

                      <thead class="bg-gray-100 dark:bg-gray-900">
                        <tr class="text-left text-xs uppercase font-semibold">
                          <th class="px-4 py-3 font-medium text-gray-500 dark:text-white">
                            NO. Ticket
                          </th>

                          <th class="px-4 py-3 font-medium text-gray-500 dark:text-white">
                            Judul
                          </th>

                          <th class="px-4 py-3 font-medium text-gray-500 dark:text-white">
                            Pengguna
                          </th>

                          <th class="px-4 py-3 font-medium text-gray-500 dark:text-white">
                            Kategori
                          </th>

                          <th class="px-4 py-3 font-medium text-gray-500 dark:text-white">
                            Prioritas
                          </th>

                          <th class="px-4 py-3 font-medium text-gray-500 dark:text-white">
                            Status
                          </th>

                          <th class="px-4 py-3 font-medium text-gray-500 dark:text-white">
                            Diarsipkan Pada
                          </th>

                          <th class="px-4 py-3 font-medium text-gray-500 dark:text-white">
                            Actions
                          </th>
                        </tr>
                      </thead>

                      <tbody>
                        <%= for ticket <- @filtered_tickets do %>
                          <tr class="text-left text-xs border-b border-gray-200 dark:border-gray-700 hover:bg-gray-50 dark:bg-gray-800
                            dark:hover:bg-gray-900">

                            <td class="px-4 py-3 font-medium text-blue-500">
                              <%= ticket.ticket_number %>
                            </td>

                            <td class="px-4 py-3">
                              <p class="truncate font-semibold text-gray-900 dark:text-white">
                                <%= String.capitalize(ticket.title) %>
                              </p>

                              <p class="line-clamp-2 text-gray-500 dark:text-gray-400">
                                <%= String.capitalize(ticket.description) %>
                              </p>
                            </td>

                            <td class="px-4 py-3 font-medium text-gray-500">
                              <div class="flex items-center gap-2">
                                <div class="flex size-9 shrink-0 items-center justify-center rounded-full border border-gray-200 bg-gray-100 font-semibold text-gray-600 dark:border-gray-700 dark:bg-gray-800 dark:text-gray-300">
                                  <%= HelperTask.initials_name(
                                    Helpdesk.get_user_ticket(ticket.user_id).name
                                  ) %>
                                </div>
                                
                                <div class="min-w-0">
                                  <p class="truncate font-semibold text-gray-900 dark:text-white">
                                    <%= Helpdesk.get_user_ticket(ticket.user_id).name %>
                                  </p>

                                  <p class="dark:text-gray-400">
                                    <%= case Helpdesk.get_user_ticket(ticket.user_id).role do %>
                                      <% "admin" -> %> Admin
                                      <% "user" -> %> User
                                      <% "technician" -> %> Teknisi
                                      <% _ -> %> Tidak Diketahui
                                    <% end %>
                                  </p>
                                </div>
                              </div>
                            </td>

                            <td class="px-4 py-3 font-medium">
                              <% category_label =
                                case String.downcase(ticket.category_name) do
                                  "layanan" -> "Layanan"
                                  "software development (sd)" -> "Software Dev."
                                  "network" -> "Network"
                                  "site reliability" -> "Site Reliability"
                                  _ -> ticket.category_name
                                end
                              %>

                              <div
                                title={ticket.category_name}
                                class={[
                                  "inline-flex max-w-full items-center gap-1.5",
                                  "rounded-full px-2 py-1",
                                  "text-[11px] font-medium leading-4",
                                  "whitespace-nowrap",
                                  Style.color_category_ticket(ticket.category_name)
                                ]}
                              >
                                <span class="shrink-0">
                                  <%= case String.downcase(ticket.category_name) do %>
                                    <% "layanan" -> %>
                                      <iconify-icon icon="carbon:customer-service"></iconify-icon>

                                    <% "software development (sd)" -> %>
                                      <.icon name="hero-code-bracket-square" class="size-3.5" />

                                    <% "network" -> %>
                                      <iconify-icon icon="tabler:network"></iconify-icon>

                                    <% "site reliability" -> %>
                                      <iconify-icon icon="dashicons:admin-site-alt3"></iconify-icon>

                                    <% _ -> %>
                                      <iconify-icon icon="tabler:user-screen"></iconify-icon>
                                  <% end %>
                                </span>

                                <span class="truncate">
                                  <%= category_label %>
                                </span>
                              </div>
                            </td>

                            <td class="px-4 py-3 font-medium">
                              <span class={["w-fit rounded-full px-2 py-1 capitalize", Style.color_priority(ticket.priority)]}>
                                <%= case ticket.priority do %>
                                    <% "high" -> %> Tinggi
                                    <% "medium" -> %> Sedang
                                    <% "low" -> %> Rendah
                                    <% "urgent" -> %> Penting
                                    <% _ -> %> -
                                  <% end %>
                              </span>
                            </td>

                            <td class="px-4 py-3 font-medium text-gray-500">
                              <span class={["w-fit rounded-full px-2 py-1 capitalize", Style.color_status(ticket.status)]}>
                                 <%= case ticket.status do %>
                                    <% "open" -> %> Open
                                    <% "on_progress" -> %> Diproses
                                    <% "done" -> %> Selesai
                                    <% _ -> %> -
                                  <% end %>
                              </span>
                            </td>

                            <td class="px-4 py-3 font-medium text-gray-500">
                              <% {tanggal, jam} = HelperTask.convert_utc_datetime(ticket.archive_at) %>

                              <div class="flex flex-col text-xs leading-tight">
                                <span class="text-gray-700 dark:text-white"><%= tanggal %></span>
                                <span class="text-gray-400"><%= jam %> WIB</span>
                              </div>
                            </td>

                            <td class="px-4 py-3 font-medium text-gray-500">
                              <div class="flex shrink-0 gap-2">
                                <button type="button" phx-click="modal-restore" phx-value-id={ticket.id}
                                  class="bg-blue-200
                                  p-2 rounded-lg shadow-sm hover:bg-blue-300 hover:cursor-pointer" title="restore ticket">
                                  <.icon name="hero-arrow-uturn-left" />
                                </button>
                                 <button
                                  type="button"
                                  phx-click="show-modal-delete-ticket"
                                  phx-value-id={ticket.id}
                                  class="rounded-lg bg-red-50 p-2 text-red-600 transition
                                        hover:bg-red-100 dark:bg-red-950/30
                                        dark:text-red-400 dark:hover:bg-red-950/60"
                                  title="Hapus tiket"
                                >
                                  <.icon name="hero-trash" class="size-4" />
                                </button>
                              </div>
                            </td>

                          </tr>
                        <% end %>
                      </tbody>
                    </table>
                  </div>
                  <div class="flex w-full flex-col gap-3 border-t border-gray-200
                    bg-white p-4 sm:flex-row sm:items-center
                      sm:justify-between dark:bg-gray-950 dark:border-gray-700">

                      <!-- Showing Information -->
                      <p class="text-xs sm:text-sm text-gray-500 dark:text-gray-400 whitespace-nowrap">
                        Showing
                        <span class="font-semibold text-gray-800 dark:text-white">
                          <%= if @count_ticket == 0 do %>
                            0
                          <% else %>
                            <%= (@page - 1) * @per_page + 1 %>-<%= min(@per_page * @page, @count_ticket) %>
                          <% end %>
                        </span>
                        of
                        <span class="font-semibold text-gray-800 dark:text-white">
                          <%= @count_ticket %>
                        </span>
                        tickets
                      </p>

                      <div class="flex items-center gap-1.5">

                        <button
                          type="button"
                          phx-click="change-page"
                          phx-value-page={@page - 1}
                          disabled={@page == 1}
                          class="flex size-8 items-center justify-center rounded-lg
                                border border-gray-200 text-gray-500
                                hover:bg-gray-100 disabled:cursor-not-allowed
                                disabled:opacity-40 dark:border-gray-700
                                dark:text-gray-400 dark:hover:bg-gray-800"
                        >
                          <.icon name="hero-chevron-left" class="size-4"/>
                        </button>

                        <%= for page <- HelperTask.pagination_pages(@page, @count_pages) do %>
                          <button
                            type="button"
                            phx-click="change-page"
                            phx-value-page={page}
                            class={[
                              "flex size-8 items-center justify-center rounded-lg",
                              "border text-xs font-medium transition",
                              if(page == @page,
                                do: "border-blue-600 bg-blue-600 text-white",
                                else: "border-gray-200 bg-white text-gray-600 hover:bg-gray-100 dark:border-gray-700 dark:bg-gray-900 dark:text-gray-400 dark:hover:bg-gray-800"
                              )
                            ]}
                          >
                            <%= page %>
                          </button>
                        <% end %>

                        <button
                          type="button"
                          phx-click="change-page"
                          phx-value-page={@page + 1}
                          disabled={@page >= @count_pages or @count_pages == 0}
                          class="flex size-8 items-center justify-center rounded-lg
                                border border-gray-200 text-gray-500
                                hover:bg-gray-100 disabled:cursor-not-allowed
                                disabled:opacity-40 dark:border-gray-700
                                dark:text-gray-400 dark:hover:bg-gray-800"
                        >
                          <.icon name="hero-chevron-right" class="size-4"/>
                        </button>
                      </div>
                  </div>
                </div>
              <% end %>
              </div>
          </main>
        </div>
      </div>
    <Layouts.flash_group flash={@flash} />
    <Layouts.modal_restore_ticket show_modal_restore={@show_modal_restore} ticket_data={@ticket_data} />
    <Layouts.modal_delete_ticket_for_user show_modal_delete_ticket={@show_modal_delete_ticket} delete_ticket_data={@delete_ticket_data} />
    """
  end
end

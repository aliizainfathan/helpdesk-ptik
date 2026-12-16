defmodule HelpdeskPtikWeb.Live.Technician.TicketLive.Index do
  use HelpdeskPtikWeb, :live_view
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtikWeb.Helper.HelperTask
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtikWeb.Helper.Style

  # alias HelpdeskPtik.Helpdesk.Ticket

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

          tickets = Helpdesk.list_ticket_technician(current_user.id)
          all_notifications_user = Helpdesk.get_all_notification_by_user(current_user.id)
          notification_user = Helpdesk.get_notifications_by_user(current_user.id)
          {:ok,
          socket
          |> assign(:current_user, current_user)
          |> assign(:tickets, tickets)
          |> assign(:notifications, notification_user)
          |> assign(:all_notifications_user, all_notifications_user)
          |> assign(:show_notifications, false)
          |> assign(:show_all_notifications, false)
          |> assign(:show_modal_delete, false)
          |> assign(:show_modal_edit, false)
          |> assign(:delete_notification_id, false)
          |> assign(:archive_ticket_data, nil)
          |> assign(:show_modal_archive, false)
          |> assign(:edit_ticket_data, nil)
          |> assign(:filtered_tickets, tickets)
          |> assign(:open_ticket_menu, nil)
          |> assign(:search, "")
          |> assign(:category, "")
          |> assign(:priority, "")
          |> assign(:date_range, "")
          |> assign(:sidebar_collapsed, false)
          |> assign(:mobile_sidebar_open, false)
          |> assign(:pin_data, nil)
          |> assign(:show_profile, false)
          |> assign(:list_category, Helpdesk.list_categories())
          |> allow_upload(:photo,
          accept: ~w(.jpg .jpeg .png .webp),
          max_entries: 1,
          max_file_size: 10_000_000)
          }
      end
    end
  end

  @impl true
  def handle_event("pin-ticket-submit", %{"ticket_id" => ticket_id}, socket) do
    case Helpdesk.pin_ticket_func(ticket_id, "pin") do
      {:ok, ticket} ->
        {:noreply,
         socket
         |> assign(:filtered_tickets, Helpdesk.list_ticket_technician(socket.assigns.current_scope.user.id))
         |> assign(:open_ticket_menu, nil)
         |> put_flash(:info, "Ticket - ##{ticket.ticket_number} berhasil disematkan.")
        }

      {:error, _} ->
        {:noreply,
         socket
         |> put_flash(:error, "Ticket tidak ditemukan.")}
    end
  end

  @impl true
  def handle_event("unpin-ticket-submit", %{"ticket_id" => ticket_id}, socket) do
    case Helpdesk.pin_ticket_func(ticket_id, "unpin") do
      {:ok, ticket} ->
        {:noreply,
         socket
         |> assign(:filtered_tickets, Helpdesk.list_ticket_technician(socket.assigns.current_scope.user.id))
         |> assign(:open_ticket_menu, nil)
         |> put_flash(:info, "Ticket - ##{ticket.ticket_number} batal disematkan.")
        }

      {:error, _} ->
        {:noreply,
         socket
         |> put_flash(:error, "Ticket tidak ditemukan.")}
    end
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
  def handle_event("show_modal_edit", %{"id" => id}, socket) do
    ticket = Helpdesk.get_ticket_for_technician(id, socket.assigns.current_user.id)
    IO.inspect(ticket, label: "=====INI DATA TICKET YANG MAU DIEDIT=====")
    {:noreply,
      socket
        |> assign(:show_modal_edit, true)
        |> assign(:edit_ticket_data, ticket)
      }
  end

  @impl true
  def handle_event("close_modal_edit", _, socket) do
    {:noreply,
      socket
        |> assign(:show_modal_edit, false)}
  end

  @impl true
  def handle_event("search", %{"search" => search}, socket) do
    search = String.trim(search)

    filtered_tickets =
      if search == "" do
        socket.assigns.tickets
      else
        Helpdesk.filter_ticket(socket.assigns.tickets, search)
      end
    {:noreply,
    socket
      |> assign(:search, search)
      |> assign(:filtered_tickets, filtered_tickets)
  }
  end

  @impl true
  def handle_event("open_ticket_menu", %{"ticket_id" => ticket_id, "column" => column}, socket) do
    ticket_id = String.to_integer(ticket_id)

    map = %{
      ticket_id: ticket_id,
      column: column
    }

    if socket.assigns.open_ticket_menu == map do
      {:noreply, assign(socket, :open_ticket_menu, nil)}
    else
      {:noreply, assign(socket, :open_ticket_menu, map)}
    end
  end

  @impl true
  def handle_event("clear-search", _, socket) do
    {:noreply,
      socket
        |> assign(:search, "")
        |> assign(:filtered_tickets, socket.assigns.tickets)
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

    filtered_tickets =
      Helpdesk.filter_ticket_dropdown(socket.assigns.tickets,
      category, priority, date_range)
    {:noreply,
      socket
        |> assign(:filtered_tickets, filtered_tickets)
        |> assign(:category, category)
        |> assign(:priority, priority)
        |> assign(:date_range, date_range)
    }
  end

  @impl true
  def handle_event("show_modal_archive", %{"id" => id}, socket) do
    ticket = Helpdesk.get_ticket_for_technician(id, socket.assigns.current_user.id)
    {:noreply,
      socket
        |> assign(:archive_ticket_data, ticket)
        |> assign(:show_modal_archive, true)}
  end

  @impl true
  def handle_event("close-modal-archive", _, socket) do
    {:noreply, assign(socket, :show_modal_archive, false)}
  end


  @impl true
  def handle_event("archive-ticket-submit", %{"id" => id}, socket) do
    technician_id = socket.assigns.current_user.id

    case Helpdesk.add_data_archive(id, technician_id) do
      {:ok, _ticket} ->
        ticket_id = String.to_integer(id)

        tickets =
          Enum.reject(socket.assigns.tickets, fn ticket ->
            ticket.id == ticket_id
          end)

        {:noreply,
        socket
        |> put_flash(:info, "Berhasil memindahkan tiket ke arsip!")
        |> assign(:tickets, tickets)
        |> assign(:filtered_tickets, tickets)
        |> assign(:show_modal_archive, false)}

      {:error, :not_authorized} ->
        {:noreply,
        socket
        |> put_flash(
          :error,
          "Kamu tidak memiliki akses untuk mengarsipkan tiket ini."
        )
        |> assign(:show_modal_archive, false)}

      {:error, _changeset} ->
        {:noreply,
        put_flash(socket, :error, "Gagal mengarsipkan tiket!")}
    end
  end

  @impl true
  def handle_event("toggle-sidebar", _params, socket) do
    {:noreply,
      update(socket, :sidebar_collapsed, fn collapsed ->
        not collapsed
      end)}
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
def handle_event("reset-filter-dropdown", _params, socket) do
  {:noreply,
   socket
   |> assign(:category, "")
   |> assign(:priority, "")
   |> assign(:date_range, "")
   |> assign(:search, "")
   |> assign(:filtered_tickets, socket.assigns.tickets)}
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
  def handle_info({:ticket_created, ticket}, socket) do
    ticket = Map.put(ticket, :read_at, nil)

    {:noreply,
    update(socket, :tickets, fn tickets ->
      [ticket | tickets]
    end)}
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

      <Layouts.sidebar current_user={@current_user} current_path={@current_path} sidebar_collapsed={@sidebar_collapsed} mobile_sidebar_open={@mobile_sidebar_open}/>

      <div class={[
          "flex min-h-screen min-w-0 flex-1 flex-col",
          "transition-[margin] duration-300 ease-in-out",
          @sidebar_collapsed && "lg:ml-16",
          !@sidebar_collapsed && "lg:ml-60"
        ]}>

        <Layouts.navbar title="Daftar Tickets"
        description="Lihat dan kelola tiket helpdesk yang sudah dibuat."
        current_user={@current_user} notifications={@notifications} all_notifications_user={@all_notifications_user}
        show_notifications={@show_notifications} show_all_notifications={@show_all_notifications} sidebar_collapsed={@sidebar_collapsed} mobile_sidebar_open={@mobile_sidebar_open}
          show_profile={@show_profile} />

        <main class="flex-1 min-w-0 w-full overflow-x-hidden p-4">

          <div class="flex flex-col gap-3">

            <div class="flex flex-col xl:flex-row xl:items-center gap-3">

              <div class="relative min-w-0 flex-1">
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
                    placeholder="Search ticket number, title, or user..."
                    autocomplete="off"
                    class="h-11 w-full rounded-lg
                          border border-gray-200 bg-white
                          pl-10 pr-10 text-sm text-gray-700
                          shadow-sm outline-none transition
                          placeholder:text-gray-400
                          focus:border-blue-500 focus:ring-2 focus:ring-blue-500/10
                          dark:border-gray-700 dark:bg-gray-950 dark:text-gray-300"
                  />

                  <%= if @search != "" do %>
                    <button
                      type="button"
                      phx-click="clear-search"
                      title="Clear search"
                      class="absolute right-3 top-1/2 -translate-y-1/2
                            text-gray-400 hover:text-gray-700
                            dark:hover:text-white transition"
                    >
                      <.icon name="hero-x-mark" class="size-4"/>
                    </button>
                  <% end %>
                </form>
              </div>

              <!-- Filter -->
              <div class="flex min-w-0 flex-1 items-center gap-2">

                <form phx-change="filter-dropdown" class="min-w-0 flex-1">
                  <div class="grid grid-cols-3 gap-2">

                    <div class="relative min-w-0">
                      <select
                        name="category"
                        class="h-11 w-full appearance-none rounded-lg
                              border border-gray-200 bg-white
                              pl-3 pr-7 text-xs font-medium text-gray-600
                              shadow-sm outline-none transition
                              focus:border-blue-500 focus:ring-2 focus:ring-blue-500/10
                              dark:border-gray-700 dark:bg-gray-950 dark:text-gray-400"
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

                      <.icon
                        name="hero-chevron-down"
                        class="pointer-events-none absolute right-2 top-1/2
                              size-3.5 -translate-y-1/2 text-gray-400"
                      />
                    </div>

                    <!-- Priority -->
                    <div class="relative min-w-0">
                      <select
                        name="priority"
                        class="h-11 w-full appearance-none rounded-lg
                              border border-gray-200 bg-white
                              pl-3 pr-7 text-xs font-medium text-gray-600
                              shadow-sm outline-none transition
                              focus:border-blue-500 focus:ring-2 focus:ring-blue-500/10
                              dark:border-gray-700 dark:bg-gray-950 dark:text-gray-400"
                      >
                        <option value="" selected={@priority == ""}>Prioritas</option>
                        <option value="low" selected={@priority == "low"}>Rendah</option>
                        <option value="medium" selected={@priority == "medium"}>Sedang</option>
                        <option value="high" selected={@priority == "high"}>Tinggi</option>
                        <option value="urgent" selected={@priority == "urgent"}>Penting</option>
                      </select>

                      <.icon
                        name="hero-chevron-down"
                        class="pointer-events-none absolute right-2 top-1/2
                              size-3.5 -translate-y-1/2 text-gray-400"
                      />
                    </div>

                    <!-- Date Range -->
                    <div class="relative min-w-0">
                      <.icon
                        name="hero-calendar-days"
                        class="pointer-events-none absolute left-2 top-1/2
                              size-3.5 -translate-y-1/2 text-gray-400"
                      />

                      <select
                        name="date_range"
                        class="h-11 w-full appearance-none rounded-lg
                              border border-gray-200 bg-white
                              pl-7 pr-6 text-xs font-medium text-gray-600
                              shadow-sm outline-none transition
                              focus:border-blue-500 focus:ring-2 focus:ring-blue-500/10
                              dark:border-gray-700 dark:bg-gray-950 dark:text-gray-400"
                      >
                        <option value="" selected={@date_range == ""}>Rentang Waktu</option>
                        <option value="1" selected={@date_range == "1"}>Hari ini</option>
                        <option value="7" selected={@date_range == "7"}>7 Hari Terakhir</option>
                        <option value="30" selected={@date_range == "30"}>30 Hari Terakhir</option>
                      </select>

                      <.icon
                        name="hero-chevron-down"
                        class="pointer-events-none absolute right-2 top-1/2
                              size-3.5 -translate-y-1/2 text-gray-400"
                      />
                    </div>

                  </div>
                </form>

                <!-- Reset -->
                <button
                  type="button"
                  phx-click="reset-filter-dropdown"
                  title="Reset all filters"
                  aria-label="Reset all filters"
                  class="flex size-11 shrink-0 items-center justify-center
                        rounded-lg border border-gray-200 bg-white
                        text-gray-500 shadow-sm transition
                        hover:border-blue-200 hover:bg-blue-50 hover:text-blue-600
                        dark:border-gray-700 dark:bg-gray-950
                        dark:text-gray-400 dark:hover:bg-blue-950/30"
                >
                  <.icon name="hero-arrow-path" class="size-4"/>
                </button>

              </div>

              <!-- New Ticket -->
              <.link
                href={~p"/technician/tickets/new"}
                class="inline-flex h-11 shrink-0 items-center justify-center
                      gap-2 rounded-lg bg-blue-600 px-5
                      text-sm font-semibold text-white
                      shadow-sm transition
                      hover:bg-blue-700 active:scale-[0.98]"
              >
                <.icon name="hero-plus" class="size-4"/>
                <span>New Ticket</span>
              </.link>

            </div>

            <!-- Active Filter Information (optional) -->
            <div class="flex flex-wrap items-center justify-between gap-2">

              <p class="text-xs text-gray-500 dark:text-gray-400">
                Manage and monitor incoming support requests.
              </p>

              <%= if @category != "" or @priority != "" or @date_range != "" do %>
                <span class="inline-flex items-center gap-1.5 rounded-full
                            bg-blue-50 px-2.5 py-1 text-xs font-medium
                            text-blue-600 dark:bg-blue-950/40 dark:text-blue-400">
                  <.icon name="hero-funnel" class="size-3.5"/>
                  Filters applied
                </span>
              <% end %>

            </div>

          </div>



            <div class="grid grid-cols-1 lg:grid-cols-3 gap-4 mt-6">
              <!--- All Tickets --->
              <div class="h-[75vh]
                  bg-linear-to-b from-blue-50 via-white to-gray-50
                  dark:from-blue-100 dark:via-gray-400 dark:to-gray-500
                  rounded-xl shadow-sm
                  border border-gray-200 dark:border-gray-800
                  flex flex-col overflow-hidden">
                <div class="w-full flex items-center px-3 py-2 text-md gap-2 dark:text-gray-900">
                  <.icon name="hero-ticket" class="text-blue-500" />
                  <p class="font-semibold">Open</p>
                  <% open_tickets = Enum.filter(@filtered_tickets, fn ticket -> ticket.status == "open" end) %>
                  <%= if open_tickets != [] do %>
                    <span class="font-bold text-blue-500 rounded-full bg-blue-100 border border-blue-200 px-2"><%= length(open_tickets) %></span>
                  <% end %>
                </div>
                <%= if open_tickets == []  do %>
                    <div class="h-full w-full flex flex-col items-center justify-center">
                        <.icon name="hero-ticket" class="size-30 text-gray-200" />
                        <div class="flex flex-col items-center text-gray-300">
                          <p class="text-sm">Semua ticket sudah ditangani</p>
                          <p class="text-xs">Tidak ada ticket lain di kategori ini</p>
                        </div>
                    </div>
                <% else %>
                 <div class="flex-1 min-h-0 overflow-y-auto px-4 pb-2">
                  <%= for ticket <- open_tickets   do %>
                  <div class={["relative bg-white rounded-xl border border-gray-200 p-2 dark:bg-gray-800 mb-2
                    hover:cursor-pointer hover:-translate-y-2 hover:ring-2 hover:ring-blue-200 transition-transform",
                    if(ticket.pin_condition == true, do: "border-s-[3px] border-s-blue-400", else: "border-gray-200")]}>
                      <div class="flex justify-between items-center">
                        <div class="flex gap-2 items-center">
                          <%= if(ticket.pin_condition == true) do %>
                            <div class="bg-blue-100 text-blue-500 rounded-2xl py-1 px-2">
                              <span class="flex items-center gap-1 text-xs font-semibold">
                                <iconify-icon
                                  icon="andrsrxn:pin"
                                  width="15"
                                  height="15"
                                ></iconify-icon>
                                Disematkan
                              </span>
                            </div>
                          <% end %>
                          <div class={["w-fit shrink-0 rounded-full font-semibold text-xs px-2 py-1 shadow-xs", Style.color_priority(ticket.priority)]}>
                            <%= case ticket.priority do %>
                              <% "high" -> %> Tinggi
                              <% "medium" -> %> Sedang
                              <% "low" -> %> Rendah
                              <% "urgent" -> %> Penting
                              <% _ -> %> -
                            <% end %>
                          </div>
                        </div>
                        <div class="flex items-center gap-1">
                          <div class={["w-fit shrink-0 rounded-full font-semibold text-xs px-2 py-1 shadow-xs", Style.color_status(ticket.status)]}>
                              <%= case ticket.status do %>
                                <% "open" -> %> Open
                                <% "on_progress" -> %> Diproses
                                <% "done" -> %> Selesai
                                <% _ -> %> -
                              <% end %>
                          </div>
                          <%= if ticket.read_at == nil do %>
                                <span class="animate-pulse shadow-lginline-flex rounded-xl px-2.5 py-1 text-xs font-medium
                                    bg-green-100 text-blue-700
                                    dark:bg-blue-500/40 dark:text-blue-300">
                                NEW
                                </span>
                          <% end %>
                          <button
                            type="button"
                            phx-click="open_ticket_menu"
                            phx-value-ticket_id={ticket.id}
                            phx-value-column="all"
                            class="flex size-8 shrink-0 items-center justify-center
                                  rounded-md text-gray-500 pointer-none
                                  hover:bg-gray-100 hover:text-gray-700 dark:text-white"
                          >
                            <.icon name="hero-ellipsis-vertical" class="size-5" />
                          </button>
                        </div>
                      </div>
                      <div class="flex flex-col mt-1">
                        <.link href={~p"/technician/tickets/#{ticket.id}"}>
                        <div class="w-[80%]">
                          <p class="text-sm font-semibold"><%= String.capitalize(ticket.title) %></p>
                        </div>
                        <div class="mt-2 flex justify-between text-gray-500  dark:text-white">
                           <div class={["flex gap-1 items-center px-2 py-0.5 rounded-full border", Style.color_category_ticket(ticket.category_name)]}>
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
                            <p class="text-xs"><%= ticket.category_name %></p>
                          </div>
                          <.icon name="hero-arrow-right" class="font-semibold size-4" />
                        </div>
                        <div class="text-gray-500 text-xs flex justify-between items-center mt-2  dark:text-white">
                          <div class="flex flex-col gap-1">
                            <p><%= ticket.ticket_number %></p>
                            <div class="flex items-center gap-1">
                              <.icon name="hero-clock" />
                              <p><%= Style.time_ago(ticket.inserted_at) %></p>
                            </div>
                          </div>
                          <div class="flex gap-1 items-center text-xs">
                            <.icon name="hero-user-circle" class="size-6 text-blue-500 font-semibold" />
                            <div class="flex flex-col">
                                <p class="font-semibold"><%= HelperTask.slice_fullname(Helpdesk.get_user_ticket(ticket.id).name) %></p>
                                <p><%= String.capitalize(Helpdesk.get_user_ticket(ticket.id).role) %></p>
                            </div>
                          </div>
                        </div>
                        </.link>
                      </div>

                      <%= if @open_ticket_menu == %{ticket_id: ticket.id, column: "all"} do %>
                        <div class="absolute right-1 top-9 z-50
                          w-44 rounded-lg border border-gray-200
                          bg-white p-1 shadow-lg flex flex-col
                          dark:bg-gray-800 dark:border-gray-700">

                          <%= if ticket.pin_condition == true do %>
                            <button
                              type="button"
                              class="flex w-full items-center gap-2 rounded-md px-3 py-1.5 text-xs
                                hover:bg-gray-50 dark:hover:bg-gray-900 hover:cursor-pointer"
                              phx-click="unpin-ticket-submit"
                              phx-value-ticket_id={ticket.id}>
                              <iconify-icon icon="andrsrxn:pin-off" width="19" height="19"></iconify-icon>
                              Lepas Sematan
                            </button>
                          <% else %>
                            <button
                              type="button"
                              class="flex w-full items-center gap-2 rounded-md px-3 py-1.5 text-xs
                                hover:bg-gray-50 dark:hover:bg-gray-900 hover:cursor-pointer"
                              phx-click="pin-ticket-submit"
                              phx-value-ticket_id={ticket.id}>
                              <iconify-icon icon="andrsrxn:pin" width="19" height="19"></iconify-icon>
                              Sematkan Tiket
                            </button>
                          <% end %>

                          <div class="my-1 border-t border-gray-100 dark:border-gray-700"></div>

                          <button
                            type="button"
                            phx-click="show_modal_edit"
                            phx-value-id={ticket.id}
                            class={[
                              "flex w-full items-center gap-2 rounded-md px-3 py-1.5 text-xs hover:bg-gray-50 dark:hover:bg-gray-900 hover:cursor-pointer"
                            ]}>
                            <.icon name="hero-pencil" class="size-4"/>
                            Edit Ticket
                          </button>

                          <%
                            can_archive = to_string(ticket.status) == "done"
                          %>

                          <button
                            type="button"
                            phx-click="show_modal_archive"
                            phx-value-id={ticket.id}
                            disabled={!can_archive}
                            class={[
                              "flex w-full items-center gap-2 rounded-md px-3 py-1.5 text-xs",
                              if(can_archive,
                                do: "cursor-pointer hover:bg-gray-50 dark:hover:bg-gray-900",
                                else: "cursor-not-allowed opacity-40"
                              )
                            ]}
                          >
                            <.icon name="hero-archive-box" class="size-4" />
                            Arsip
                          </button>
                        </div>
                      <% end %>
                    </div>
                  <% end %>
                 </div>
                <% end %>
              </div>

              <!--- On progress --->

              <div class="h-[75vh] bg-linear-to-b from-yellow-50
                via-white to-gray-50 dark:from-yellow-100 dark:via-gray-400 dark:to-gray-500
                rounded-xl shadow-sm border-gray-200 flex flex-col overflow-hidden">
                <% on_progress_tickets = Enum.filter(@filtered_tickets, fn ticket -> ticket.status == "on_progress" end) %>
                <div class="w-full flex items-center px-3 py-2 text-md gap-2 dark:text-gray-900">
                  <.icon name="hero-clock" class="text-yellow-500 size-7" />
                  <p class="font-semibold">Dalam Proses</p>
                   <%= if on_progress_tickets != [] do %>
                    <span class="font-bold text-yellow-500 rounded-full bg-yellow-100 border border-yellow-200 px-2"><%= length(@filtered_tickets) %></span>
                  <% end %>
                </div>


                  <%= if on_progress_tickets == []  do %>
                    <div class="h-full w-full flex flex-col items-center justify-center">
                        <.icon name="hero-clock" class="size-30 text-gray-200" />
                        <div class="flex flex-col items-center text-gray-300">
                          <p class="text-sm">Semua ticket sudah ditangani</p>
                          <p class="text-xs">Tidak ada ticket lain di kategori ini</p>
                        </div>
                    </div>
                  <% else %>
                  <div class="flex-1 overflow-y-auto px-4 pb-2">
                    <%= for ticket <- on_progress_tickets do %>
                      <div class={["relative bg-white rounded-xl border border-gray-200 p-2 dark:bg-gray-800 mb-2
                        hover:cursor-pointer hover:-translate-y-2 hover:ring-2 hover:ring-blue-200 transition-transform",
                        if(ticket.pin_condition == true, do: "border-s-[3px] border-s-blue-400", else: "border-gray-200")]}>
                          <div class="flex justify-between items-center">
                            <div class="flex gap-2 items-center">
                              <%= if(ticket.pin_condition == true) do %>
                                <div class="bg-blue-100 text-blue-500 rounded-2xl py-1 px-2">
                                  <span class="flex items-center gap-1 text-xs font-semibold">
                                    <iconify-icon
                                      icon="andrsrxn:pin"
                                      width="15"
                                      height="15"
                                    ></iconify-icon>
                                    Disematkan
                                  </span>
                                </div>
                              <% end %>
                              <div class={["w-fit shrink-0 rounded-full font-semibold text-xs px-2 py-1 shadow-xs", Style.color_priority(ticket.priority)]}>
                                <%= case ticket.priority do %>
                                  <% "high" -> %> Tinggi
                                  <% "medium" -> %> Sedang
                                  <% "low" -> %> Rendah
                                  <% "urgent" -> %> Penting
                                  <% _ -> %> -
                                <% end %>
                              </div>
                            </div>
                            <div class="flex items-center gap-1">
                              <div class={["w-fit shrink-0 rounded-full font-semibold text-xs px-2 py-1 shadow-xs", Style.color_status(ticket.status)]}>
                                  <%= case ticket.status do %>
                                    <% "open" -> %> Open
                                    <% "on_progress" -> %> Diproses
                                    <% "done" -> %> Selesai
                                    <% _ -> %> -
                                  <% end %>
                              </div>
                              <button
                                type="button"
                                phx-click="open_ticket_menu"
                                phx-value-column="on_progress"
                                phx-value-ticket_id={ticket.id}
                                class="flex size-8 shrink-0 items-center justify-center
                                      rounded-md text-gray-500 hover:cursor-pointer
                                      hover:bg-gray-100 hover:text-gray-700 dark:text-white"
                              >
                                <.icon name="hero-ellipsis-vertical" class="size-5" />
                              </button>
                            </div>
                          </div>
                          <div class="flex flex-col mt-1">
                            <.link href={~p"/technician/tickets/#{ticket.id}"}>
                            <div class="w-[80%]">
                              <p class="text-sm font-semibold"><%= String.capitalize(ticket.title) %></p>
                            </div>
                            <div class="mt-2 flex justify-between text-gray-500 dark:text-white">
                               <div class={["flex gap-1 items-center px-2 py-0.5 rounded-full border", Style.color_category_ticket(ticket.category_name)]}>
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
                                <p class="text-xs"><%= ticket.category_name %></p>
                            </div>
                              <.icon name="hero-arrow-right" class="font-semibold size-4" />
                            </div>
                            <div class="text-gray-500 text-xs flex justify-between items-center mt-2 dark:text-white">
                              <div class="flex flex-col gap-1">
                                <p><%= ticket.ticket_number %></p>
                                <div class="flex items-center gap-1">
                                  <.icon name="hero-clock" />
                                  <p><%= Style.time_ago(ticket.inserted_at) %></p>
                                </div>
                              </div>
                              <div class="flex gap-1 items-center text-xs">
                                <.icon name="hero-user-circle" class="size-6 text-blue-500 font-semibold" />
                                <div class="flex flex-col">
                                  <p class="font-semibold"><%= HelperTask.slice_fullname(Helpdesk.get_user_ticket(ticket.id).name) %></p>
                                  <p><%= String.capitalize(Helpdesk.get_user_ticket(ticket.id).role) %></p>
                                </div>
                              </div>
                            </div>
                            </.link>
                          </div>
                          <%= if @open_ticket_menu == %{ticket_id: ticket.id, column: "on_progress"} do %>
                            <div class="absolute right-1 top-9 z-50
                              w-44 rounded-lg border border-gray-200
                              bg-white p-1 shadow-lg flex flex-col
                              dark:bg-gray-800 dark:border-gray-700">

                              <%= if ticket.pin_condition == true do %>
                                <button
                                  type="button"
                                  class="flex w-full items-center gap-2 rounded-md px-3 py-1.5 text-xs
                                    hover:bg-gray-50 dark:hover:bg-gray-900 hover:cursor-pointer"
                                  phx-click="unpin-ticket-submit"
                                  phx-value-ticket_id={ticket.id}>
                                  <iconify-icon icon="andrsrxn:pin-off" width="19" height="19"></iconify-icon>
                                  Lepas Sematan
                                </button>
                              <% else %>
                                <button
                                  type="button"
                                  class="flex w-full items-center gap-2 rounded-md px-3 py-1.5 text-xs
                                    hover:bg-gray-50 dark:hover:bg-gray-900 hover:cursor-pointer"
                                  phx-click="pin-ticket-submit"
                                  phx-value-ticket_id={ticket.id}>
                                  <iconify-icon icon="andrsrxn:pin" width="19" height="19"></iconify-icon>
                                  Sematkan Tiket
                                </button>
                              <% end %>

                              <div class="my-1 border-t border-gray-100 dark:border-gray-700"></div>

                              <button
                                type="button"
                                phx-click="show_modal_edit"
                                phx-value-id={ticket.id}
                                 class={[
                                    "flex w-full items-center gap-2 rounded-md px-3 py-1.5 text-xs hover:bg-gray-50 dark:hover:bg-gray-900 hover:cursor-pointer"
                                  ]}>
                                <.icon name="hero-pencil" class="size-4"/>
                                Edit Ticket
                              </button>

                               <%
                                  can_archive = to_string(ticket.status) == "done"
                                %>

                                <button
                                  type="button"
                                  phx-click="show_modal_archive"
                                  phx-value-id={ticket.id}
                                  disabled={!can_archive}
                                  class={[
                                    "flex w-full items-center gap-2 rounded-md px-3 py-1.5 text-xs",
                                    if(can_archive,
                                      do: "cursor-pointer hover:bg-gray-50 dark:hover:bg-gray-900",
                                      else: "cursor-not-allowed opacity-40"
                                    )
                                  ]}
                                >
                                  <.icon name="hero-archive-box" class="size-4" />
                                  Arsip
                                </button>
                            </div>
                          <% end %>
                      </div>
                    <% end %>
                  </div>
                <% end %>

              </div>

            <!--- Done ticket--->

             <div class="h-[75vh] bg-linear-to-b from-green-50 via-white to-gray-50
                dark:from-green-100 dark:via-gray-400 dark:to-gray-500
                rounded-xl shadow-sm
                border-gray-200 flex flex-col overflow-hidden">
                <% done_tickets = Enum.filter(@filtered_tickets, fn ticket -> ticket.status == "done" end) %>
                <div class="w-full flex items-center px-3 py-2 text-md gap-2 dark:text-gray-900">
                  <.icon name="hero-check-circle" class="text-green-500 size-7" />
                  <p class="font-semibold">Tiket Diselesaikan</p>
                   <%= if done_tickets != [] do %>
                    <span class="font-bold text-green-500 rounded-full bg-green-100 border border-green-200 px-2"><%= length(done_tickets) %></span>
                  <% end %>
                </div>


                  <%= if done_tickets == []  do %>
                    <div class="h-full w-full flex flex-col items-center justify-center">
                        <.icon name="hero-check-badge" class="size-30 text-gray-200" />
                        <div class="flex flex-col items-center text-gray-300">
                          <p class="text-sm">Semua ticket telah selesai</p>
                          <p class="text-xs">Tidak ada ticket lain di kategori ini</p>
                        </div>
                    </div>
                  <% else %>
                  <div class="flex-1 overflow-y-auto px-4 pb-2">
                    <%= for ticket <- done_tickets do %>
                      <div class={["relative bg-white rounded-xl border border-gray-200 p-2 dark:bg-gray-800 mb-2
                        hover:cursor-pointer hover:-translate-y-2 hover:ring-2 hover:ring-blue-200 transition-transform",
                        if(ticket.pin_condition == true, do: "border-s-[3px] border-s-blue-400", else: "border-gray-200")]}>
                        <div class="flex justify-between items-center">
                          <div class="flex gap-2 items-center">
                              <%= if(ticket.pin_condition == true) do %>
                                <div class="bg-blue-100 text-blue-500 rounded-2xl py-1 px-2">
                                  <span class="flex items-center gap-1 text-xs font-semibold">
                                    <iconify-icon
                                      icon="andrsrxn:pin"
                                      width="15"
                                      height="15"
                                    ></iconify-icon>
                                    Disematkan
                                  </span>
                                </div>
                              <% end %>
                              <div class={["w-fit shrink-0 rounded-full font-semibold text-xs px-2 py-1 shadow-xs", Style.color_priority(ticket.priority)]}>
                                <%= case ticket.priority do %>
                                  <% "high" -> %> Tinggi
                                  <% "medium" -> %> Sedang
                                  <% "low" -> %> Rendah
                                  <% "urgent" -> %> Penting
                                  <% _ -> %> -
                                <% end %>
                              </div>
                            </div>
                            <div class="flex items-center gap-1">
                               <div class={["w-fit shrink-0 rounded-full font-semibold text-xs px-2 py-1 shadow-xs", Style.color_status(ticket.status)]}>
                                  <%= case ticket.status do %>
                                    <% "open" -> %> Open
                                    <% "on_progress" -> %> Diproses
                                    <% "done" -> %> Selesai
                                    <% _ -> %> -
                                  <% end %>
                                </div>
                                <button
                                  type="button"
                                  phx-click="open_ticket_menu"
                                  phx-value-column="done"
                                  phx-value-ticket_id={ticket.id}
                                  class="flex size-8 shrink-0 items-center justify-center
                                        rounded-md text-gray-500 hover:cursor-pointer
                                        hover:bg-gray-100 hover:text-gray-700 dark:text-white"
                                >
                                  <.icon name="hero-ellipsis-vertical" class="size-5" />
                                </button>
                            </div>
                        </div>
                        <div class="flex flex-col mt-1">
                          <.link href={~p"/technician/tickets/#{ticket.id}"}>
                          <div class="w-[80%]">
                            <p class="text-sm font-semibold"><%= String.capitalize(ticket.title) %></p>
                          </div>
                          <div class="mt-2 flex justify-between text-gray-500 dark:text-white">
                            <div class={["flex gap-1 items-center px-2 py-0.5 rounded-full border", Style.color_category_ticket(ticket.category_name)]}>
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
                              <p class="text-xs"><%= ticket.category_name %></p>
                            </div>
                            <.icon name="hero-arrow-right" class="font-semibold size-4" />
                          </div>
                          <div class="text-gray-500 text-xs flex justify-between items-center mt-2 dark:text-white">
                            <div class="flex flex-col gap-1">
                              <p><%= ticket.ticket_number %></p>
                              <div class="flex items-center gap-1">
                                <.icon name="hero-clock" />
                                <p><%= Style.time_ago(ticket.inserted_at) %></p>
                              </div>
                            </div>
                            <div class="flex gap-1 items-center text-xs">
                              <.icon name="hero-user-circle" class="size-6 text-blue-500 font-semibold" />
                              <div class="flex flex-col">
                                <p class="font-semibold"><%= HelperTask.slice_fullname(Helpdesk.get_user_ticket(ticket.id).name) %></p>
                                <p><%= String.capitalize(Helpdesk.get_user_ticket(ticket.id).role) %></p>
                              </div>
                            </div>
                          </div>
                          </.link>
                        </div>
                         <%= if @open_ticket_menu == %{ticket_id: ticket.id, column: "done"} do %>
                            <div class="absolute right-1 top-9 z-50
                              w-44 rounded-lg border border-gray-200
                              bg-white p-1 shadow-lg flex flex-col
                              dark:bg-gray-800 dark:border-gray-700">

                              <%= if ticket.pin_condition == true do %>
                                <button
                                  type="button"
                                  class="flex w-full items-center gap-2 rounded-md px-3 py-1.5 text-xs
                                    hover:bg-gray-50 dark:hover:bg-gray-900 hover:cursor-pointer"
                                  phx-click="unpin-ticket-submit"
                                  phx-value-ticket_id={ticket.id}>
                                  <iconify-icon icon="andrsrxn:pin-off" width="19" height="19"></iconify-icon>
                                  Lepas Sematan
                                </button>
                              <% else %>
                                <button
                                  type="button"
                                  class="flex w-full items-center gap-2 rounded-md px-3 py-1.5 text-xs
                                    hover:bg-gray-50 dark:hover:bg-gray-900 hover:cursor-pointer"
                                  phx-click="pin-ticket-submit"
                                  phx-value-ticket_id={ticket.id}>
                                  <iconify-icon icon="andrsrxn:pin" width="19" height="19"></iconify-icon>
                                  Sematkan Tiket
                                </button>
                              <% end %>

                              <div class="my-1 border-t border-gray-100 dark:border-gray-700"></div>

                              <button
                                type="button"
                                phx-click="show_modal_edit"
                                phx-value-id={ticket.id}
                                class={[
                                    "flex w-full items-center gap-2 rounded-md px-3 py-1.5 text-xs hover:bg-gray-50 dark:hover:bg-gray-900 hover:cursor-pointer"
                                  ]}>
                                <.icon name="hero-pencil" class="size-4"/>
                                Edit Ticket
                              </button>

                              <%
                                can_archive = to_string(ticket.status) == "done"
                              %>

                              <button
                                type="button"
                                phx-click="show_modal_archive"
                                phx-value-id={ticket.id}
                                disabled={!can_archive}
                                class={[
                                  "flex w-full items-center gap-2 rounded-md px-3 py-1.5 text-xs",
                                  if(can_archive,
                                    do: "cursor-pointer hover:bg-gray-50 dark:hover:bg-gray-900",
                                    else: "cursor-not-allowed opacity-40"
                                  )
                                ]}
                              >
                                <.icon name="hero-archive-box" class="size-4" />
                                Arsip
                              </button>
                            </div>
                          <% end %>
                    </div>
                  <% end %>
                  </div>
                <% end %>

              </div>
            </div>

        </main>
      </div>
    </div>

    <Layouts.flash_group flash={@flash} />
    <Layouts.modal_delete show_modal_delete={@show_modal_delete} />
    <Layouts.modal_edit_ticket show_modal_edit={@show_modal_edit} edit_ticket_data={@edit_ticket_data}
      current_user={@current_user} />
    <Layouts.modal_archive_ticket show_modal_archive={@show_modal_archive} archive_ticket_data={@archive_ticket_data} />
    """
  end
end

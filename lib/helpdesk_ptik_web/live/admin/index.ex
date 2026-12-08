defmodule HelpdeskPtikWeb.Live.Admin.Index do
  use HelpdeskPtikWeb, :live_view
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtikWeb.Helper.HelperTask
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

      tickets = Helpdesk.get_all_ticket()
      filtered_all_ticket = tickets
      all_notifications_user = Helpdesk.get_all_notification_by_user(current_user.id)

       if connected?(socket) do
          Phoenix.PubSub.subscribe(
            HelpdeskPtik.PubSub,
            "notifications:user:#{current_user.id}"
          )
       end

       if connected?(socket) do
          Phoenix.PubSub.subscribe(
            HelpdeskPtik.PubSub,
            "user:#{socket.assigns.current_scope.user.id}"
          )
       end

      page = 1
      per_page = 5


      {filtered_tickets, count_tickets, count_pages} =
      HelperTask.pagination(filtered_all_ticket, page, per_page)

      {:ok,
      socket
      |> assign(:current_user, current_user)
      |> assign(:tickets, tickets)
      |> assign(:notifications, all_notifications_user)
      |> assign(:show_notifications, false)
      |> assign(:show_all_notifications, false)
      |> assign(:show_modal_delete, false)
      |> assign(:show_modal_edit, false)
      |> assign(:delete_notification_id, nil)
      |> assign(:edit_ticket_data, nil)
      |> assign(:search, "")
      |> assign(:category, "")
      |> assign(:priority, "")
      |> assign(:date_range, "")
      |> assign(:filtered_tickets, filtered_tickets)
      |> assign(:filtered_all_registrations, filtered_all_ticket)
      |> assign(:page, page)
      |> assign(:per_page, per_page)
      |> assign(:count_pages, count_pages)
      |> assign(:count_tickets, count_tickets)
      |> assign(:show_profile, false)
    }

  end

  @impl true
  def handle_event("search", %{"search" => search}, socket) do
    search = String.trim(search)
    page = 1

    filtered_all_ticket =
      if search == "" do
        socket.assigns.tickets
      else
        Helpdesk.filter_ticket(socket.assigns.tickets, search)
      end

    {filtered_tickets, count_tickets, count_pages} =
      HelperTask.pagination(filtered_all_ticket, page, socket.assigns.per_page)

    {:noreply,
    socket
      |> assign(:search, search)
      |> assign(:page, page)
      |> assign(:filtered_tickets, filtered_tickets)
      |> assign(:count_pages, count_pages)
      |> assign(:count_tickets, count_tickets)

    }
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
    "date_range" => date_range} = params, socket ) do
      IO.inspect(params, label: "INI DATA FROM PARAMS")
      category = String.downcase(category)
      priority = String.downcase(priority)
      date_range = String.downcase(date_range)

    page = 1
    filtered_all_tickets =
      Helpdesk.filter_ticket_dropdown(socket.assigns.tickets,
      category, priority, date_range)

      {filtered_tickets, count_tickets, count_pages} =
      HelperTask.pagination(filtered_all_tickets, page, socket.assigns.per_page)

    {:noreply,
      socket
        |> assign(:filtered_tickets, filtered_tickets)
        |> assign(:category, category)
        |> assign(:priority, priority)
        |> assign(:date_range, date_range)
        |> assign(:count_pages, count_pages)
        |> assign(:count_tickets, count_tickets)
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
    Helpdesk.read_notification(id)
    {:noreply,
      socket
        |> push_navigate(to: ~p"/tickets/#{ticket_id}")
    }
  end

  @impl true
  def handle_event("all-notifications", _, socket) do
    user_id = socket.assigns.current_user.id

    if socket.assigns.show_all_notifications do
      notifications = Helpdesk.get_notifications_by_user(user_id)
      {:noreply,
        socket
          |> assign(:notifications, notifications)
          |> assign(:show_all_notifications, false)}
    else
      notifications = Helpdesk.get_all_notification_by_user(user_id)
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
  def handle_event("show_modal_edit", %{"id" => id}, socket) do
    ticket = Helpdesk.get_all_ticket(id)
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
  def handle_event("change-page", %{"page" => page}, socket) do
    page = String.to_integer(page)

    {filtered_tickets, count_ticket, count_pages} =
      HelperTask.pagination(socket.assigns.tickets, page, socket.assigns.per_page)

    {:noreply,
      socket
        |> assign(:page, page)
        |> assign(:filtered_tickets, filtered_tickets)
        |> assign(:count_tickets, count_ticket)
        |> assign(:count_pages, count_pages)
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
        |> assign(:count_tickets, count_ticket)
        |> assign(:count_pages, count_pages)
        |> assign(:category, "")
        |> assign(:priority, "")
        |> assign(:date_range, "")
      }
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
  def handle_info({:list_ticket_updated, updated_ticket}, socket) do
    {:noreply,
    socket
      |> update(:tickets, fn tickets ->
        Enum.map(tickets, fn ticket ->
          if ticket.id == updated_ticket.id do
            updated_ticket
          else
            ticket
          end
        end)
    end)}
  end

  @impl true
  def handle_params(_params, uri, socket) do
    IO.inspect(URI.parse(uri).path, label: "nama pathnya======")
    {:noreply,
      socket
        |> assign(:current_path, URI.parse(uri).path)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="flex h-screen w-full max-w-full overflow-hidden bg-gray-50 text-gray-900 dark:bg-gray-900 dark:text-white font-poppins">

      <Layouts.sidebar_admin current_user={@current_user} current_path={@current_path} />

      <div class="flex min-w-0 flex-1 flex-col">

        <Layouts.navbar title="Ticket" description="Kelola ticket helpdesk" current_user={@current_user} notifications={@notifications}
        show_notifications={@show_notifications} show_all_notifications={@show_all_notifications} />

        <main class="min-w-0 min-h-0 flex-1 overflow-x-hidden overflow-y-auto p-3 sm:p-6">
          <div class="w-full min-w-0 max-w-full rounded-md bg-white dark:bg-gray-900">
            <div class="mb-4 w-full min-w-0 rounded-md p-3 shadow-xs">
              <div class="grid grid-cols-1 gap-3 lg:grid-cols-[minmax(0,1fr)_auto] lg:items-center">

                <div class="relative w-full min-w-0">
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
                      class="h-10 w-full min-w-0 rounded-md border border-gray-200
                            bg-white px-9 pr-9 text-sm text-gray-700 outline-none
                            placeholder:text-gray-400 focus:border-blue-500
                            focus:ring-2 focus:ring-blue-500/20
                            dark:bg-gray-900 dark:text-white"
                      placeholder="Search No ticket, judul, atau email..."
                      autocomplete="off"
                    />

                    <%= if @search != "" do %>
                      <button
                        type="button"
                        phx-click="clear-search"
                        class="absolute right-3 top-1/2 -translate-y-1/2
                              text-gray-400 hover:cursor-pointer"
                        title="Hapus pencarian"
                      >
                        <.icon name="hero-x-mark" class="size-4" />
                      </button>
                    <% end %>
                  </form>
                </div>

                <form phx-change="filter-dropdown" class="w-full min-w-0 lg:w-auto">
                  <div class="grid grid-cols-2 gap-2 sm:grid-cols-4 lg:flex lg:items-center">

                    <!-- Category -->
                    <div class="relative min-w-0">
                      <select
                        name="category"
                        class="h-10 w-full appearance-none rounded-md border
                              border-gray-200 bg-white px-3 pr-9 text-xs
                              text-gray-700 shadow-sm outline-none
                              focus:border-blue-500 focus:ring-2 focus:ring-blue-500/20
                              dark:bg-gray-900 dark:text-gray-200"
                      >
                        <option value="" selected={@category == ""}>All Categories</option>
                        <option value="account" selected={@category == "account"}>Account</option>
                        <option value="hardware" selected={@category == "hardware"}>Hardware</option>
                        <option value="software" selected={@category == "software"}>Software</option>
                        <option value="network" selected={@category == "network"}>Network</option>
                      </select>
                      <div class="pointer-events-none absolute inset-y-0 right-0 flex w-8 items-center justify-center">
                        <.icon name="hero-chevron-down" class="size-4 text-gray-400" />
                      </div>
                    </div>

                    <!-- Priority -->
                    <div class="relative min-w-0">
                      <select
                        name="priority"
                        class="h-10 w-full appearance-none rounded-md border
                              border-gray-200 bg-white px-3 pr-9 text-xs
                              text-gray-700 shadow-sm outline-none
                              focus:border-blue-500 focus:ring-2 focus:ring-blue-500/20
                              dark:bg-gray-900 dark:text-gray-200"
                      >
                        <option value="" selected={@priority == ""}>All Priorities</option>
                        <option value="low" selected={@priority == "low"}>Low</option>
                        <option value="medium" selected={@priority == "medium"}>Medium</option>
                        <option value="high" selected={@priority == "high"}>High</option>
                        <option value="urgent" selected={@priority == "urgent"}>Urgent</option>
                      </select>
                      <div class="pointer-events-none absolute inset-y-0 right-0 flex w-8 items-center justify-center">
                        <.icon name="hero-chevron-down" class="size-4 text-gray-400" />
                      </div>
                    </div>

                    <!-- Date Range -->
                    <div class="relative min-w-0">
                      <select
                        name="date_range"
                        class="h-10 w-full appearance-none rounded-md border
                              border-gray-200 bg-white pl-9 pr-8 text-xs
                              font-medium text-gray-600 shadow-sm outline-none
                              focus:border-blue-500 focus:ring-2 focus:ring-blue-500/20
                              dark:bg-gray-900 dark:text-gray-200"
                      >
                        <option value="" selected={@date_range == ""}>Date Range</option>
                        <option value="1" selected={@date_range == "1"}>Today</option>
                        <option value="7" selected={@date_range == "7"}>Last 7 Days</option>
                        <option value="30" selected={@date_range == "30"}>Last 30 Days</option>
                      </select>
                      <div class="pointer-events-none absolute inset-y-0 left-0 flex w-8 items-center justify-center">
                        <.icon name="hero-calendar-days" class="size-4 text-gray-400" />
                      </div>
                      <div class="pointer-events-none absolute inset-y-0 right-0 flex w-7 items-center justify-center">
                        <.icon name="hero-chevron-down" class="size-4 text-gray-400" />
                      </div>
                    </div>

                    <button
                      title="Reset filter"
                      type="button"
                      phx-click="reset-filter-dropdown"
                      class="flex h-10 w-auto items-center justify-center gap-2
                            rounded-md border border-gray-300 px-3 text-sm
                            text-gray-600 hover:bg-gray-100
                            dark:border-gray-700 dark:text-gray-200
                            dark:hover:bg-gray-800"
                    >
                      <.icon name="hero-arrow-path" class="size-4" />
                      <span class="sm:hidden lg:inline">Reset</span>
                    </button>

                  </div>
                </form>

              </div>
            </div>

          <!-- Table -->
          <div
            class="overflow-hidden rounded-xl border border-gray-200
                  bg-white shadow-sm h-140
                  dark:border-gray-800 dark:bg-gray-950 flex flex-col justify-between"
          >
            <div class="flex min-h-0 flex-1 flex-col overflow-x-auto overflow-y-hidden">
              <table class="w-full min-w-257.5 table-fixed text-left text-sm">
                <colgroup>
                  <col class="w-[11%]" />
                  <col class="w-[20%]" />
                  <col class="w-[25%]" />
                  <col class="w-[10%]" />
                  <col class="w-[10%]" />
                  <col class="w-[11%]" />
                  <col class="w-[13%]" />
                </colgroup>

                <thead
                  class="border-b border-gray-200 bg-gray-50
                        text-xs uppercase text-gray-500 w-full
                        dark:border-gray-800 dark:bg-gray-900 dark:text-gray-400"
                >
                  <tr>
                    <th class="px-5 py-4">No Ticket</th>
                    <th class="px-5 py-4">Judul</th>
                    <th class="px-5 py-4">Deskripsi</th>
                    <th class="px-5 py-4">Kategori</th>
                    <th class="px-5 py-4">Prioritas</th>
                    <th class="px-5 py-4">Status</th>
                    <th class="px-5 py-4">Actions</th>
                  </tr>
                </thead>

                <tbody class="divide-y divide-gray-200 dark:divide-gray-800">

                  <%= if Enum.empty?(@tickets) do %>

                    <tr>
                      <td
                        colspan="7"
                        class="px-5 py-12 text-center text-gray-500 dark:text-gray-400"
                      >
                        <div class="flex flex-col items-center gap-2 w-full">

                          <.icon
                            name="hero-ticket"
                            class="size-10 text-gray-300 dark:text-gray-700"
                          />

                          <p class="font-medium">
                            No ticket found
                          </p>

                          <p class="text-xs">
                            All ticket will be show in here.
                          </p>

                        </div>
                      </td>
                    </tr>

                  <% else %>

                    <%= for {ticket, index} <- Enum.with_index(@filtered_tickets) do %>

                      <tr
                        class="hover:bg-gray-50
                              dark:hover:bg-gray-900/50 transition text-xs"
                      >
                        <td class="px-5 py-4 font-mono text-xs text-gray-500">
                          <%= ticket.ticket_number %>
                        </td>

                        <td class="max-w-md truncate px-5 py-4 text-gray-500 dark:text-gray-400">
                          <%= ticket.title %>
                        </td>

                        <td class="px-5 py-4 text-gray-600 dark:text-gray-400">
                          <%= ticket.description %>
                        </td>
                        <td class="px-5 py-4 text-gray-600 dark:text-gray-400">
                          <%= ticket.category_name %>
                        </td>
                        <td class="px-5 py-4">
                          <span
                            class={["inline-flex rounded-full px-2.5 py-1
                                  text-xs font-medium", Style.color_priority(ticket.priority)]}
                          >
                            <%= String.capitalize(ticket.priority || "") %>
                          </span>
                        </td>

                        <td class="px-5 py-4">
                          <span
                            class={["inline-flex rounded-full px-2.5 py-1
                                  text-xs font-medium", Style.color_status_registration(ticket.status)]}
                          >
                            <%= String.capitalize(ticket.status || "") %>
                          </span>
                        </td>

                        <td class="px-5 py-4">
                          <div class="flex items-center justify-start gap-2">
                            <.link
                              href={~p"/admin/registration/detail/#{ticket.id}"}
                              class="flex text-xs justify-center items-center gap-1
                                px-3 py-1 bg-blue-300 rounded-md border border-blue-400
                                shadow-sm text-gray-900 hover:bg-blue-400"
                              title="Lihat detail"
                            >
                              <.icon name="hero-eye" class="size-5" />
                              <span>Lihat Detail</span>
                            </.link>

                          </div>
                        </td>
                      </tr>

                    <% end %>

                  <% end %>

                </tbody>
              </table>
            </div>
            <div class="w-full flex items-center justify-between p-3 mb-0 border-t border-gray-200 dark:bg-gray-900 dark:border-gray-800">
              <p class="text-sm text-gray-500 dark:text-white">
                <%= if(@count_pages == 1 and @count_tickets == 0) do %>
                  Showing 0 - <%= min(@per_page * @page, @count_tickets) %> of <%= @count_tickets %> tickets
                <% else %>
                  Showing <%= (@page - 1) * @per_page + 1 %> - <%= min(@per_page * @page, @count_tickets) %> of <%= @count_tickets %> tickets
                <% end %>
              </p>

              <!--- Pagination --->
              <div class="flex gap-2 items-center">
                <button type="button" phx-click="change-page"
                  phx-value-page={@page - 1}
                  disabled={@page == 1}
                  class="text-gray-500 dark:text-white hover:cursor-pointer
                    hover:bg-gray-100 rounded-md p-1 dark:hover:bg-gray-600">
                    <.icon name="hero-chevron-left" class="size-4"/>
                </button>

                <%= for page <- HelperTask.pagination_pages(@page, @count_pages) do %>
                  <button type="button" phx-click="change-page" phx-value-page={page}
                    class={
                      [
                        "relative h-7 min-w-7 rounded-md border px-3 text-sm hover:cursor-pointer hover:-translate-y-1 transform",
                        if(page == @page,
                          do: "bg-blue-600 text-white border-blue-600 hover:bg-blue-700",
                          else: "bg-white text-gray-600 hover:bg-gray-100")
                      ]
                    }>
                    <%= page %>
                  </button>
                <% end %>

                <button type="button" phx-click="change-page"
                  phx-value-page={@page + 1}
                  disabled={@page == @count_pages}
                  class="text-gray-500 dark:text-white hover:cursor-pointer
                    hover:bg-gray-100 rounded-md p-1 dark:hover:bg-gray-600">
                    <.icon name="hero-chevron-right" class="size-4"/>
                </button>
              </div>
            </div>
          </div>
        </div>
        </main>
      </div>
    </div>
    <Layouts.flash_group flash={@flash} />
    <Layouts.modal_delete show_modal_delete={@show_modal_delete} />
    <Layouts.modal_edit_ticket show_modal_edit={@show_modal_edit} edit_ticket_data={@edit_ticket_data} />
    """
  end
end

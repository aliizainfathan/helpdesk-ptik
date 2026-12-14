defmodule HelpdeskPtikWeb.Live.Admin.Index do
  use HelpdeskPtikWeb, :live_view

  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtikWeb.Helper.HelperTask
  alias HelpdeskPtikWeb.Helper.Style

  @impl true
  def mount(_params, session, socket) do
    current_user =
      if token = session["user_token"] do
        case Accounts.get_user_by_session_token(token) do
          {user, _timestamp} -> user
          nil -> nil
        end
      end

    if is_nil(current_user) do
      {:ok, redirect(socket, to: ~p"/users/log-in")}
    else
      tickets = Helpdesk.get_all_ticket()
      all_notifications_user =
        Helpdesk.get_all_notification_by_user(current_user.id)

      notification_user = Helpdesk.get_notifications_by_user(current_user.id)

      if connected?(socket) do
        Phoenix.PubSub.subscribe(
          HelpdeskPtik.PubSub,
          "notifications:admin:#{current_user.id}"
        )
      end

      page = 1
      per_page = 5

      {filtered_tickets, count_tickets, count_pages} =
        HelperTask.pagination(tickets, page, per_page)

      {:ok,
       socket
       |> assign(:current_user, current_user)
       |> assign(:tickets, tickets)
       |> assign(:filtered_all_tickets, tickets)
       |> assign(:filtered_tickets, filtered_tickets)
       |> assign(:notifications, notification_user)
       |> assign(:all_notifications_user, all_notifications_user)
       |> assign(:show_notifications, false)
       |> assign(:show_all_notifications, false)
       |> assign(:show_modal_delete, false)
       |> assign(:show_modal_edit, false)
       |> assign(:show_modal_archive, false)
       |> assign(:selected_ticket_id, nil)
       |> assign(:delete_notification_id, nil)
       |> assign(:edit_ticket_data, nil)
       |> assign(:search, "")
       |> assign(:category, "")
       |> assign(:priority, "")
       |> assign(:date_range, "")
       |> assign(:page, page)
       |> assign(:per_page, per_page)
       |> assign(:count_pages, count_pages)
       |> assign(:count_tickets, count_tickets)
       |> assign(:show_profile, false)
       |> assign(:sidebar_collapsed, false)
       |> assign(:mobile_sidebar_open, false)
       |> assign(:show_modal_delete_ticket, false)
       |> assign(:ticket, nil)
       |> assign(:show_modal_delete, false)
      }
    end
  end


  defp apply_filters(socket, params \\ %{}) do
    search =
      Map.get(params, "search", socket.assigns.search)
      |> String.trim()

    category = Map.get(params, "category", socket.assigns.category)
    priority = Map.get(params, "priority", socket.assigns.priority)
    date_range = Map.get(params, "date_range", socket.assigns.date_range)

    filtered =
      socket.assigns.tickets
      |> then(fn tickets ->
        if search == "" do
          tickets
        else
          Helpdesk.filter_ticket(tickets, search)
        end
      end)
      |> Helpdesk.filter_ticket_dropdown(
        String.downcase(category),
        String.downcase(priority),
        String.downcase(date_range)
      )

    page = 1

    {filtered_tickets, count_tickets, count_pages} =
      HelperTask.pagination(filtered, page, socket.assigns.per_page)

    socket
    |> assign(:search, search)
    |> assign(:category, category)
    |> assign(:priority, priority)
    |> assign(:date_range, date_range)
    |> assign(:filtered_all_tickets, filtered)
    |> assign(:filtered_tickets, filtered_tickets)
    |> assign(:page, page)
    |> assign(:count_tickets, count_tickets)
    |> assign(:count_pages, count_pages)
    |> assign(:show_modal_delete_ticket, false)
  end

  @impl true
  def handle_event("search", params, socket) do
    {:noreply, apply_filters(socket, params)}
  end

  @impl true
  def handle_event("clear-search", _, socket) do
    {:noreply, apply_filters(socket, %{"search" => ""})}
  end

  @impl true
  def handle_event("filter-dropdown", params, socket) do
    {:noreply, apply_filters(socket, params)}
  end

  @impl true
  def handle_event("reset-filter-dropdown", _, socket) do
    {:noreply,
     apply_filters(socket, %{
       "search" => "",
       "category" => "",
       "priority" => "",
       "date_range" => ""
     })}
  end


  @impl true
  def handle_event("change-page", %{"page" => page}, socket) do
    page =
      page
      |> String.to_integer()
      |> max(1)
      |> min(max(socket.assigns.count_pages, 1))

    {filtered_tickets, count_tickets, count_pages} =
      HelperTask.pagination(
        socket.assigns.filtered_all_tickets,
        page,
        socket.assigns.per_page
      )

    {:noreply,
     socket
     |> assign(:page, page)
     |> assign(:filtered_tickets, filtered_tickets)
     |> assign(:count_tickets, count_tickets)
     |> assign(:count_pages, count_pages)}
  end

  @impl true
  def handle_event("notification-button", _, socket) do
    {:noreply, assign(socket, :show_notifications, true)}
  end

  @impl true
  def handle_event("close-notifications", _, socket) do
    {:noreply, assign(socket, :show_notifications, false)}
  end

  @impl true
  def handle_event("read-notification", %{"id" => id}, socket) do
    notification_id = String.to_integer(id)

    case Helpdesk.read_notification(notification_id) do
      {:ok, _notification} ->
        notifications =
          Helpdesk.get_all_notification_by_user(socket.assigns.current_user.id)

        {:noreply,
        socket
        |> assign(:notifications, notifications)
        |> push_navigate(to: ~p"/admin/registration")}

      {:error, _changeset} ->
        {:noreply,
        put_flash(socket, :error, "Gagal membaca notifikasi.")}
    end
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
    {:noreply,
     socket
     |> assign(:show_modal_delete, true)
     |> assign(:delete_notification_id, id)}
  end

  @impl true
  def handle_event("cancel", _, socket) do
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
           Enum.reject(notifications, &(&1.id == notification_id))
         end)
         |> assign(:show_modal_delete, false)
         |> assign(:delete_notification_id, nil)
         |> put_flash(:info, "Notifikasi berhasil dihapus.")}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Gagal menghapus notifikasi.")}
    end
  end

  @impl true
  def handle_event("open-profile", _, socket) do
    {:noreply, update(socket, :show_profile, &(!&1))}
  end

  @impl true
  def handle_event("toggle-sidebar", _, socket) do
    {:noreply, update(socket, :sidebar_collapsed, &(!&1))}
  end

  @impl true
  def handle_event("toggle-mobile-sidebar", _, socket) do
    {:noreply, update(socket, :mobile_sidebar_open, &(!&1))}
  end

  @impl true
  def handle_event("close-mobile-sidebar", _, socket) do
    {:noreply, assign(socket, :mobile_sidebar_open, false)}
  end

  @impl true
  def handle_event("show-modal-delete-ticket", %{"id" => id}, socket) do
    ticket = Helpdesk.get_ticket_for_admin_by_id(id)

    if is_nil(ticket) do
      {:noreply,
      put_flash(socket, :error, "Data tiket tidak ditemukan.")}
    else
      {:noreply,
      socket
      |> assign(:show_modal_delete_ticket, true)
      |> assign(:ticket, ticket)}
    end
  end

  @impl true
  def handle_event("close-delete-modal-ticket", _, socket) do
    {:noreply, socket
      |> assign(:show_modal_delete_ticket, false)
      |> assign(:ticket, nil)
    }
  end

  @impl true
  def handle_event("delete-ticket", _params, socket) do
    case socket.assigns.ticket do
      nil ->
        {:noreply,
        socket
        |> assign(:show_modal_delete_ticket, false)
        |> put_flash(:error, "Data tiket tidak ditemukan.")}

      ticket ->
        case Helpdesk.delete_ticket_admin(ticket) do
          {:ok, _deleted_ticket} ->
            remaining_tickets =
              Enum.reject(socket.assigns.tickets, &(&1.id == ticket.id))

            {:noreply,
            socket
            |> assign(:tickets, remaining_tickets)
            |> assign(:ticket, nil)
            |> apply_filters()
            |> put_flash(:info, "Tiket #{ticket.ticket_number} berhasil dihapus.")}

          {:error, _reason} ->
            {:noreply,
            socket
            |> assign(:show_modal_delete_ticket, false)
            |> assign(:ticket, nil)
            |> put_flash(:error, "Gagal menghapus tiket.")}
        end
    end
  end


  @impl true
  def handle_info({:notifications, notification}, socket) do
    {:noreply,
     update(socket, :notifications, fn notifications ->
       [notification | notifications]
     end)}
  end

  @impl true
  def handle_info({:list_ticket_updated, updated_ticket}, socket) do
    tickets =
      Enum.map(socket.assigns.tickets, fn ticket ->
        if ticket.id == updated_ticket.id do
          updated_ticket
        else
          ticket
        end
      end)

    socket =
      socket
      |> assign(:tickets, tickets)
      |> apply_filters()

    {:noreply, socket}
  end

  @impl true
  def handle_params(_params, uri, socket) do
    {:noreply,
     assign(socket, :current_path, URI.parse(uri).path)}
  end


  @impl true
  def render(assigns) do
    ~H"""
    <div class="flex min-h-screen bg-gray-50 font-poppins text-gray-900 dark:bg-gray-900 dark:text-white">

      <Layouts.sidebar_admin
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
          title="Ticket"
          description="Kelola ticket helpdesk"
          current_user={@current_user}
          notifications={@notifications}
          show_notifications={@show_notifications}
          show_all_notifications={@show_all_notifications}
          all_notifications_user={@all_notifications_user}
          show_profile={@show_profile}
          sidebar_collapsed={@sidebar_collapsed}
          mobile_sidebar_open={@mobile_sidebar_open}
        />

        <main class="w-full min-w-0 flex-1 overflow-x-hidden px-4 py-2">

          <div class="mb-4 w-full min-w-0 rounded-md p-3 shadow-xs">
            <div class="grid grid-cols-1 gap-3 lg:grid-cols-[minmax(0,1fr)_auto] lg:items-center">

              <div class="relative w-full min-w-0">
                <form phx-change="search">
                  <.icon
                    name="hero-magnifying-glass"
                    class="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-gray-400"
                  />

                  <input
                    type="text"
                    name="search"
                    value={@search}
                    placeholder="Cari nomor tiket, judul, atau email pelapor..."
                    autocomplete="off"
                    class="h-10 w-full rounded-md border border-gray-200 bg-white px-9 pr-9 text-sm text-gray-700 outline-none focus:border-blue-500 focus:ring-2 focus:ring-blue-500/20 dark:border-gray-800 dark:bg-gray-950 dark:text-white"
                  />

                  <%= if @search != "" do %>
                    <button
                      type="button"
                      phx-click="clear-search"
                      class="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-700"
                      title="Hapus pencarian"
                    >
                      <.icon name="hero-x-mark" class="size-4"/>
                    </button>
                  <% end %>
                </form>
              </div>

              <form phx-change="filter-dropdown" class="w-full min-w-0 lg:w-auto">
                <div class="grid grid-cols-2 gap-2 sm:grid-cols-4 lg:flex lg:items-center">

                  <select
                    name="category"
                    class="h-10 min-w-0 rounded-md border border-gray-200 bg-white px-3 text-xs text-gray-700 dark:border-gray-800 dark:bg-gray-950 dark:text-white"
                  >
                    <option value="" selected={@category == ""}>Semua Kategori</option>
                    <option value="hardware" selected={@category == "hardware"}>Perangkat Keras</option>
                    <option value="software" selected={@category == "software"}>Perangkat Lunak</option>
                    <option value="network" selected={@category == "network"}>Jaringan</option>
                    <option value="siakad" selected={@category == "siakad"}>SIAKAD</option>
                    <option value="akun & akses" selected={@category == "akun & akses"}>Akun & Akses</option>
                  </select>

                  <select
                    name="priority"
                    class="h-10 min-w-0 rounded-md border border-gray-200 bg-white px-3 text-xs text-gray-700 dark:border-gray-800 dark:bg-gray-950 dark:text-white"
                  >
                    <option value="" selected={@priority == ""}>Semua Prioritas</option>
                    <option value="low" selected={@priority == "low"}>Rendah</option>
                    <option value="medium" selected={@priority == "medium"}>Sedang</option>
                    <option value="high" selected={@priority == "high"}>Tinggi</option>
                    <option value="urgent" selected={@priority == "urgent"}>Mendesak</option>
                  </select>

                  <select
                    name="date_range"
                    class="h-10 min-w-0 rounded-md border border-gray-200 bg-white px-3 text-xs text-gray-700 dark:border-gray-800 dark:bg-gray-950 dark:text-white"
                  >
                    <option value="" selected={@date_range == ""}>Semua Tanggal</option>
                    <option value="1" selected={@date_range == "1"}>Hari Ini</option>
                    <option value="7" selected={@date_range == "7"}>7 Hari Terakhir</option>
                    <option value="30" selected={@date_range == "30"}>30 Hari Terakhir</option>
                  </select>

                  <button
                    type="button"
                    phx-click="reset-filter-dropdown"
                    class="flex h-10 items-center justify-center gap-2 rounded-md border border-gray-300 px-3 text-xs text-gray-600 hover:bg-gray-100 dark:border-gray-700 dark:text-gray-200 dark:hover:bg-gray-800"
                  >
                    <.icon name="hero-arrow-path" class="size-4"/>
                    Atur Ulang
                  </button>

                </div>
              </form>
            </div>
          </div>

          <div class="flex h-140 min-w-0 flex-col justify-between overflow-hidden rounded-xl border border-gray-200 bg-white shadow-sm dark:border-gray-800 dark:bg-gray-950">

            <div class="min-h-0 min-w-0 flex-1 overflow-x-auto overflow-y-auto overscroll-x-contain">
              <table class="w-full min-w-257.5 table-fixed text-left text-sm">

                <colgroup>
                  <col class="w-[13%]"/>
                  <col class="w-[19%]"/>
                  <col class="w-[24%]"/>
                  <col class="w-[12%]"/>
                  <col class="w-[10%]"/>
                  <col class="w-[11%]"/>
                  <col class="w-[11%]"/>
                </colgroup>

                <thead class="sticky top-0 z-10 border-b border-gray-200 bg-gray-50 text-xs uppercase text-gray-500 dark:border-gray-800 dark:bg-gray-900 dark:text-gray-400">
                  <tr>
                    <th class="px-5 py-4">Nomor Tiket</th>
                    <th class="px-5 py-4">Judul</th>
                    <th class="px-5 py-4">Deskripsi</th>
                    <th class="px-5 py-4">Kategori</th>
                    <th class="px-5 py-4">Prioritas</th>
                    <th class="px-5 py-4">Status</th>
                    <th class="px-5 py-4 text-center">Aksi</th>
                  </tr>
                </thead>

                <tbody class="divide-y divide-gray-200 dark:divide-gray-800">

                  <%= if Enum.empty?(@filtered_tickets) do %>
                    <tr>
                      <td colspan="7" class="px-5 py-16 text-center">
                        <div class="flex flex-col items-center gap-3">

                          <div class="flex size-14 items-center justify-center rounded-full bg-gray-100 dark:bg-gray-800">
                            <.icon name="hero-ticket" class="size-7 text-gray-400"/>
                          </div>

                          <div>
                            <p class="text-sm font-semibold text-gray-700 dark:text-gray-200">
                              <%= if @search != "" or @category != "" or @priority != "" or @date_range != "" do %>
                                Tiket Tidak Ditemukan
                              <% else %>
                                Belum Ada Tiket
                              <% end %>
                            </p>

                            <p class="mt-1 text-xs text-gray-500 dark:text-gray-400">
                              <%= if @search != "" or @category != "" or @priority != "" or @date_range != "" do %>
                                Tidak ada tiket yang sesuai dengan pencarian atau filter yang dipilih.
                              <% else %>
                                Saat ini belum ada tiket yang terdaftar di sistem helpdesk.
                              <% end %>
                            </p>
                          </div>

                          <%= if @search != "" or @category != "" or @priority != "" or @date_range != "" do %>
                            <button
                              type="button"
                              phx-click="reset-filter-dropdown"
                              class="mt-1 inline-flex items-center gap-2 rounded-md border border-gray-200 px-3 py-2 text-xs font-medium text-gray-600 transition hover:bg-gray-100 dark:border-gray-700 dark:text-gray-300 dark:hover:bg-gray-800"
                            >
                              <.icon name="hero-arrow-path" class="size-3.5"/>
                              Atur Ulang Filter
                            </button>
                          <% end %>

                        </div>
                      </td>
                    </tr>
                  <% else %>

                    <%= for ticket <- @filtered_tickets do %>
                      <tr class="text-xs transition hover:bg-gray-50 dark:hover:bg-gray-900/50">

                        <td class="px-5 py-4 font-mono text-gray-500">
                          <%= ticket.ticket_number %>
                        </td>

                        <td class="truncate px-5 py-4 font-medium text-gray-700 dark:text-gray-200">
                          <%= ticket.title %>
                        </td>

                        <td class="px-5 py-4 text-gray-500 dark:text-gray-400">
                          <p class="line-clamp-2">
                            <%= ticket.description %>
                          </p>
                        </td>

                        <td class="px-5 py-4 text-gray-600 dark:text-gray-400">
                          <%= ticket.category_name %>
                        </td>

                        <td class="px-5 py-4">
                          <span class={[
                            "inline-flex rounded-full px-2.5 py-1 text-xs font-medium",
                            Style.color_priority(ticket.priority)
                          ]}>
                            <%= case ticket.priority do %>
                              <% "low" -> %> Rendah
                              <% "medium" -> %> Sedang
                              <% "high" -> %> Tinggi
                              <% "urgent" -> %> Penting
                              <% _ -> %> -
                            <% end %>
                          </span>
                        </td>

                        <td class="px-5 py-4">
                          <span class={[
                            "inline-flex shrink-0 rounded-full px-2.5 py-1 text-xs font-medium",
                            Style.color_status(ticket.status)
                          ]}>
                            <%= case ticket.status do %>
                              <% "open" -> %> Open
                              <% "on_progress" -> %> Diproses
                              <% "done" -> %> Selesai
                              <% _ -> %> -
                            <% end %>
                          </span>
                        </td>

                        <td class="px-5 py-4">
                          <div class="flex items-center justify-center gap-2">

                            <.link
                              navigate={~p"/admin/tickets/#{ticket.id}"}
                              title="Lihat detail tiket"
                              class="flex size-8 items-center justify-center rounded-md border border-blue-200 bg-blue-50 text-blue-600 transition hover:bg-blue-100 dark:border-blue-900 dark:bg-blue-950 dark:text-blue-400"
                            >
                              <.icon name="hero-eye" class="size-4"/>
                            </.link>

                            <button
                              type="button"
                              phx-click="show-modal-delete-ticket"
                              phx-value-id={ticket.id}
                              title="Hapus Tiket"
                              class="flex size-8 items-center justify-center rounded-md border border-red-200 bg-red-50 text-red-600 transition hover:bg-red-100 dark:border-red-900 dark:bg-red-950 dark:text-red-400"
                            >
                              <.icon name="hero-trash" class="size-4"/>
                            </button>

                          </div>
                        </td>

                      </tr>
                    <% end %>

                  <% end %>

                </tbody>
              </table>
            </div>

            <!-- Pagination -->
            <div class="flex w-full shrink-0 flex-col gap-3 border-t border-gray-200 p-3 dark:border-gray-800 dark:bg-gray-900 sm:flex-row sm:items-center sm:justify-between">

              <p class="text-xs text-gray-500 dark:text-gray-400">
                Menampilkan
                <%= if @count_tickets == 0 do %>
                  0
                <% else %>
                  {(@page - 1) * @per_page + 1}
                <% end %>
                - {min(@per_page * @page, @count_tickets)}
                dari {@count_tickets} tiket
              </p>

              <div class="flex items-center gap-2 self-end sm:self-auto">

                <button
                  type="button"
                  phx-click="change-page"
                  phx-value-page={@page - 1}
                  disabled={@page <= 1}
                  class="rounded-md p-1 text-gray-500 hover:bg-gray-100 disabled:cursor-not-allowed disabled:opacity-30 dark:text-white dark:hover:bg-gray-800"
                >
                  <.icon name="hero-chevron-left" class="size-4"/>
                </button>

                <%= for page <- HelperTask.pagination_pages(@page, @count_pages) do %>
                  <button
                    type="button"
                    phx-click="change-page"
                    phx-value-page={page}
                    class={[
                      "h-7 min-w-7 rounded-md border px-3 text-sm",
                      if(page == @page,
                        do: "border-blue-600 bg-blue-600 text-white",
                        else: "border-gray-200 bg-white text-gray-600 hover:bg-gray-100 dark:border-gray-700 dark:bg-gray-900 dark:text-gray-300")
                    ]}
                  >
                    {page}
                  </button>
                <% end %>

                <button
                  type="button"
                  phx-click="change-page"
                  phx-value-page={@page + 1}
                  disabled={@page >= @count_pages}
                  class="rounded-md p-1 text-gray-500 hover:bg-gray-100 disabled:cursor-not-allowed disabled:opacity-30 dark:text-white dark:hover:bg-gray-800"
                >
                  <.icon name="hero-chevron-right" class="size-4"/>
                </button>

              </div>
            </div>
          </div>

        </main>
      </div>
    </div>

    <Layouts.flash_group flash={@flash} />
    <Layouts.modal_delete show_modal_delete={@show_modal_delete} />
    <Layouts.modal_edit_ticket
      show_modal_edit={@show_modal_edit}
      edit_ticket_data={@edit_ticket_data}
    />
    <Layouts.modal_delete_ticket
      show_modal_delete_ticket={@show_modal_delete_ticket}
      ticket={@ticket}
    />
     <Layouts.modal_delete show_modal_delete={@show_modal_delete} />
    """

  end
end

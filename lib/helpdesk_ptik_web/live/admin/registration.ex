defmodule HelpdeskPtikWeb.Live.Admin.Registration do
  use HelpdeskPtikWeb, :live_view
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtikWeb.Helper.Style
  alias HelpdeskPtikWeb.Helper.HelperTask

  @impl true
  def mount(_params, session, socket) do
      current_user =
        if user_token = session["user_token"] do
          case Accounts.get_user_by_session_token(user_token) do
            {user, _timestap} -> user
            nil -> nil
          end

        end

      regist_request = Helpdesk.get_registration_request()
      filtered_all_registration = regist_request
      all_notifications_user = Helpdesk.get_all_notification_by_user(current_user.id)
      notification_user = Helpdesk.get_notifications_by_user(current_user.id)
      count_status_pending = Helpdesk.get_count_status_registration("pending")

       if connected?(socket) do
          Phoenix.PubSub.subscribe(
            HelpdeskPtik.PubSub,
            "notifications:admin:#{current_user.id}"
          )
       end

       if connected?(socket) do
        Phoenix.PubSub.subscribe(
            HelpdeskPtik.PubSub,
            "admin:registration_requests"
          )
       end

      page = 1
      per_page = 5


      {filtered_registrations, count_registrations, count_pages} =
        HelperTask.pagination(filtered_all_registration, page, per_page)

      {:ok,
      socket
      |> assign(:current_user, current_user)
      |> assign(:req_registration, regist_request)
      |> assign(:notifications, notification_user)
      |> assign(:all_notifications_user, all_notifications_user)
      |> assign(:show_notifications, false)
      |> assign(:show_all_notifications, false)
      |> assign(:show_modal_delete, false)
      |> assign(:show_modal_edit, false)
      |> assign(:delete_notification_id, nil)
      |> assign(:edit_ticket_data, nil)
      |> assign(:search, "")
      |> assign(:category_status, "")
      |> assign(:date_range, "")
      |> assign(:filtered_registrations, filtered_registrations)
      |> assign(:filtered_all_registrations, filtered_all_registration)
      |> assign(:page, page)
      |> assign(:per_page, per_page)
      |> assign(:count_pages, count_pages)
      |> assign(:count_registrations, count_registrations)
      |> assign(:count_status_pending, count_status_pending)
      |> assign(:show_profile, false)
      |> assign(:sidebar_collapsed, false)
      |> assign(:mobile_sidebar_open, false)
      |> assign(:show_modal_delete_registration, false)
      |> assign(:selected_registration, nil)
      |> assign(:show_modal_delete, false)
    }
  end

  @impl true
  def handle_event("search", %{"search" => search}, socket) do
    search = String.trim(search)
    page = 1

    filtered_all_registration =
      if search == "" do
        socket.assigns.req_registration
      else
        Helpdesk.filter_registrations(socket.assigns.req_registration, search)
      end

    {:noreply,
    socket
      |> assign(:search, search)
      |> assign(:page, page)
      |> assign(:filtered_registrations, filtered_all_registration)

  }
  end

  @impl true
  def handle_event(
        "filter-dropdown",
        %{"category_status" => status, "date_range" => date_range},
        socket
      ) do

    IO.inspect(status, label: "FILTER STATUS")
    IO.inspect(date_range, label: "FILTER DATE RANGE")

    filtered_all_registrations =
      Helpdesk.filter_registrations_dropdown(
        socket.assigns.req_registration,
        status,
        date_range
      )

    IO.inspect(
      length(filtered_all_registrations),
      label: "JUMLAH HASIL FILTER"
    )

    page = 1

    {filtered_registrations, count_registrations, count_pages} =
      HelperTask.pagination(
        filtered_all_registrations,
        page,
        socket.assigns.per_page
      )

    {:noreply,
    socket
    |> assign(:category_status, status)
    |> assign(:date_range, date_range)
    |> assign(:filtered_all_registrations, filtered_all_registrations)
    |> assign(:filtered_registrations, filtered_registrations)
    |> assign(:page, page)
    |> assign(:count_registrations, count_registrations)
    |> assign(:count_pages, count_pages)}
  end

  def handle_event("reset-filter-dropdown", _, socket) do
    filtered_all_regiatrations = socket.assigns.req_registration

    {:noreply,
      socket
        |> assign(:filtered_registrations,  filtered_all_regiatrations)
        |> assign(:filtered_all_regiatrations, filtered_all_regiatrations)
        |> assign(:category_status, "")
        |> assign(:date_range, "")
      }
  end

  def handle_event("change-page", %{"page" => page}, socket) do
    page = String.to_integer(page)

    {filtered_registrations, count_registrations, count_pages} =
      HelperTask.pagination(
        socket.assigns.filtered_all_registrations,
        page,
        socket.assigns.per_page
      )

    {:noreply,
    socket
    |> assign(:page, page)
    |> assign(:filtered_registrations, filtered_registrations)
    |> assign(:count_registrations, count_registrations)
    |> assign(:count_pages, count_pages)}
  end

  @impl true
  def handle_event("reset_filter_dropdown", _, socket) do
    page = 1

    filtered_all_registrations = socket.assigns.req_registration

    {filtered_registrations, count_ticket, count_pages} =
      HelperTask.pagination(filtered_all_registrations, page, socket.assigns.per_page)

    {:noreply,
      socket
        |> assign(:filtered_registrations, filtered_registrations)
        |> assign(:filtered_all_registrations, filtered_all_registrations)
        |> assign(:count_ticket, count_ticket)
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
def handle_event("show-modal-delete-registration", %{"id" => id}, socket) do
  registration =
    Enum.find(socket.assigns.req_registration, fn req ->
      to_string(req.id) == id
    end)

  if registration do
    {:noreply,
     socket
     |> assign(:show_modal_delete_registration, true)
     |> assign(:selected_registration, registration)}
  else
    {:noreply,
     put_flash(socket, :error, "Data registrasi tidak ditemukan.")}
  end
end

@impl true
def handle_event("close-modal-delete-registration", _, socket) do
  {:noreply,
   socket
   |> assign(:show_modal_delete_registration, false)
   |> assign(:selected_registration, nil)}
end

@impl true
def handle_event("delete-registration", _, socket) do
  registration = socket.assigns.selected_registration

  if registration do
    case Helpdesk.delete_registration_request(registration.id) do
      {:ok, _deleted} ->
        registrations = Helpdesk.get_registration_request()
        page = 1

        {filtered_registrations, count_registrations, count_pages} =
          HelperTask.pagination(
            registrations,
            page,
            socket.assigns.per_page
          )

        {:noreply,
         socket
         |> assign(:req_registration, registrations)
         |> assign(:filtered_all_registrations, registrations)
         |> assign(:filtered_registrations, filtered_registrations)
         |> assign(:count_registrations, count_registrations)
         |> assign(:count_pages, count_pages)
         |> assign(:page, page)
         |> assign(:show_modal_delete_registration, false)
         |> assign(:selected_registration, nil)
         |> put_flash(:info, "Registrasi berhasil dihapus.")}

      {:error, _changeset} ->
        {:noreply,
         socket
         |> assign(:show_modal_delete_registration, false)
         |> put_flash(:error, "Registrasi gagal dihapus. Silakan coba lagi.")}
    end
  else
    {:noreply,
     socket
     |> assign(:show_modal_delete_registration, false)
     |> put_flash(:error, "Data registrasi tidak ditemukan.")}
  end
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
  def handle_info({:registration_request, data_request}, socket) do
    new_requests =
      case data_request do
        requests when is_list(requests) -> requests
        request when is_struct(request, HelpdeskPtik.RegistrationRequest) -> [request]
        _ -> []
      end

    registrations =
      (new_requests ++ (socket.assigns.req_registration || []))
      |> Enum.uniq_by(& &1.id)
      |> Enum.sort_by(& &1.inserted_at, {:desc, DateTime})

    filtered_registrations =
      registrations
      |> Helpdesk.filter_registrations(socket.assigns.search)
      |> Helpdesk.filter_registrations_dropdown(
        socket.assigns.category_status,
        socket.assigns.date_range
      )

    {paginated_registrations, count_registrations, count_pages} =
      HelperTask.pagination(
        filtered_registrations,
        socket.assigns.page,
        socket.assigns.per_page
      )

    {:noreply,
    socket
    |> assign(:req_registration, registrations)
    |> assign(:filtered_all_registrations, filtered_registrations)
    |> assign(:filtered_registrations, paginated_registrations)
    |> assign(:count_registrations, count_registrations)
    |> assign(:count_pages, count_pages)
    |> assign(:count_status_pending, Helpdesk.get_count_status_registration("pending"))}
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
    IO.inspect(URI.parse(uri).path, label: "nama pathnya======")
    {:noreply,
      socket
        |> assign(:current_path, URI.parse(uri).path)}
  end


  @impl true
  def render(assigns) do
    ~H"""
    <div class="flex min-h-screen bg-gray-50 text-gray-900 dark:bg-gray-900 dark:text-white font-poppins">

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
          title="Registrasi Pengguna"
          description="Kelola permintaan registrasi pengguna"
          current_user={@current_user}
          notifications={@notifications}
          show_notifications={@show_notifications}
          show_all_notifications={@show_all_notifications}
          all_notifications_user={@all_notifications_user}
          show_profile={@show_profile}
          sidebar_collapsed={@sidebar_collapsed}
          mobile_sidebar_open={@mobile_sidebar_open}
        />

        <main class="flex-1 min-w-0 w-full overflow-x-hidden px-4 py-2">

          <div class="rounded-md dark:bg-gray-900">

            <!-- FILTER -->
            <div class="mb-4 grid grid-cols-1 gap-2 rounded-md p-3 shadow-xs sm:flex sm:items-center sm:justify-between">

              <div class="relative min-w-0 w-full flex-1">
                <form phx-change="search">
                  <.icon
                    name="hero-magnifying-glass"
                    class="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-gray-400"
                  />

                  <input
                    type="text"
                    name="search"
                    value={@search}
                    class="h-10 w-full rounded-md border border-gray-200 bg-white px-9 text-sm text-gray-700 outline-none placeholder:text-gray-400 focus:border-blue-500 focus:ring-2 focus:ring-blue-500/20 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                    placeholder="Search nim, nama, atau email.."
                    autocomplete="off"
                  />

                  <%= if @search != "" do %>
                    <button
                      type="button"
                      phx-click="clear-search"
                      class="absolute right-3 top-1/2 flex h-full size-4 -translate-y-1/2 items-center px-1 text-gray-400 hover:cursor-pointer hover:text-gray-700 dark:hover:text-white"
                    >
                      <.icon name="hero-x-mark"/>
                    </button>
                  <% end %>
                </form>
              </div>

              <form phx-change="filter-dropdown" class="min-w-0">
                <div class="grid grid-cols-3 gap-2 sm:flex sm:items-center">

                  <div class="relative min-w-0">
                    <select
                      name="category_status"
                      class="h-10 w-full appearance-none rounded-md border border-gray-200 bg-white px-3 pr-10 text-xs text-gray-700 outline-none transition focus:border-blue-500 focus:ring-2 focus:ring-blue-500/20 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                    >
                      <option value="" selected={@category_status == ""}>Semua Status</option>
                      <option value="pending" selected={@category_status == "pending"}>Pending</option>
                      <option value="rejected" selected={@category_status == "rejected"}>Ditolak</option>
                      <option value="accepted" selected={@category_status == "accepted"}>Diterima</option>
                    </select>

                    <div class="pointer-events-none absolute inset-y-0 right-0 flex items-center">
                      <div class="h-full w-px bg-gray-200 dark:bg-gray-700"></div>
                      <div class="flex h-full w-9 items-center justify-center">
                        <.icon name="hero-chevron-down" class="size-4 text-gray-400"/>
                      </div>
                    </div>
                  </div>

                  <div class="relative min-w-0">
                    <select
                      name="date_range"
                      value={@date_range}
                      class="h-10 w-full appearance-none rounded-lg border border-gray-200 bg-white pl-10 pr-10 text-xs font-medium text-gray-600 outline-none focus:border-blue-500 focus:ring-2 focus:ring-blue-500/20 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                    >
                      <option value="" selected={@date_range == ""}>Semua Rentang Waktu</option>
                      <option value="1" selected={@date_range == "1"}>Hari ini</option>
                      <option value="7" selected={@date_range == "7"}>7 Hari Terakhir</option>
                      <option value="30" selected={@date_range == "30"}>30 Hari Terakhir</option>
                    </select>

                    <div class="pointer-events-none absolute inset-y-0 left-0 flex w-10 items-center justify-center">
                      <.icon name="hero-calendar-days" class="size-4 text-gray-400"/>
                    </div>

                    <div class="pointer-events-none absolute inset-y-0 right-0 flex items-center">
                      <div class="h-full w-px bg-gray-200 dark:bg-gray-700"></div>
                      <div class="flex h-full w-9 items-center justify-center">
                        <.icon name="hero-chevron-down" class="size-4 text-gray-400"/>
                      </div>
                    </div>
                  </div>

                  <button
                    title="Reset filter"
                    type="button"
                    phx-click="reset-filter-dropdown"
                    class="flex h-10 w-auto items-center justify-center gap-2 rounded-md border border-gray-300 px-3 text-sm text-gray-600 hover:bg-gray-100 dark:border-gray-700 dark:text-gray-200 dark:hover:bg-gray-800"
                  >
                    <.icon name="hero-arrow-path" class="size-4"/>
                    <span class="sm:hidden lg:inline">Reset</span>
                  </button>

                </div>
              </form>
            </div>

            <%= if @count_status_pending > 0 do %>
              <div class="mb-2 mt-1 w-full border-gray-100 px-4 py-2 text-sm font-semibold text-gray-700 dark:border-gray-700 dark:text-gray-300">
                <div class="w-full">
                  <span>{@count_status_pending} registrasi menunggu persetujuan</span>
                </div>
              </div>
            <% end %>

            <div class="flex h-140 w-full min-w-0 flex-col overflow-hidden rounded-xl border border-gray-200 bg-white shadow-sm dark:border-gray-800 dark:bg-gray-950">

              <div class="min-h-0 min-w-0 flex-1 overflow-x-auto overflow-y-auto overscroll-x-contain">

                <table class="w-full min-w-225 table-fixed text-left text-sm">

                  <colgroup>
                    <col class="w-[7%]"/>
                    <col class="w-[13%]"/>
                    <col class="w-[20%]"/>
                    <col class="w-[24%]"/>
                    <col class="w-[16%]"/>
                    <col class="w-[11%]"/>
                    <col class="w-[9%]"/>
                  </colgroup>

                  <thead class="sticky top-0 z-10 border-b border-gray-200 bg-gray-50 text-xs uppercase text-gray-500 dark:border-gray-800 dark:bg-gray-900 dark:text-gray-400">
                    <tr>
                      <th class="px-5 py-4">No</th>
                      <th class="px-5 py-4">NIM</th>
                      <th class="px-5 py-4">Nama</th>
                      <th class="px-5 py-4">Email</th>
                      <th class="px-5 py-4">Tanggal Daftar</th>
                      <th class="px-5 py-4">Status</th>
                      <th class="px-5 py-4 text-center">Aksi</th>
                    </tr>
                  </thead>

                  <tbody class="divide-y divide-gray-200 dark:divide-gray-800">

                    <%= if Enum.empty?(@filtered_registrations) do %>

                      <tr>
                        <td colspan="7" class="h-96 px-5 py-12 text-center">
                          <div class="flex h-full flex-col items-center justify-center">

                            <div class="mb-4 flex size-16 items-center justify-center rounded-2xl bg-gray-100 dark:bg-gray-900">
                              <.icon
                                name="hero-document"
                                class="size-8 text-gray-400 dark:text-gray-600"
                              />
                            </div>

                            <h3 class="text-sm font-semibold text-gray-800 dark:text-white">
                              <%= if @search != "" or @category_status != "" or @date_range != "" do %>
                                Registrasi Tidak Ditemukan
                              <% else %>
                                Belum Ada Registrasi
                              <% end %>
                            </h3>

                            <p class="mt-1 max-w-sm text-xs leading-relaxed text-gray-500 dark:text-gray-400">
                              <%= if @search != "" or @category_status != "" or @date_range != "" do %>
                                Tidak ditemukan registrasi yang sesuai dengan pencarian atau filter yang dipilih.
                              <% else %>
                                Saat ini belum ada permintaan registrasi pengguna yang masuk ke sistem.
                              <% end %>
                            </p>

                            <%= if @search != "" or @category_status != "" or @date_range != "" do %>
                              <button
                                type="button"
                                phx-click="reset-filter-dropdown"
                                class="mt-5 inline-flex h-9 items-center gap-2 rounded-md bg-blue-600 px-4 text-xs font-medium text-white transition hover:bg-blue-700"
                              >
                                <.icon name="hero-arrow-path" class="size-4"/>
                                Reset Pencarian & Filter
                              </button>
                            <% end %>

                          </div>
                        </td>
                      </tr>

                    <% else %>

                      <%= for {req, index} <- Enum.with_index(@filtered_registrations, (@page - 1) * @per_page) do %>

                        <tr class="text-xs transition hover:bg-gray-50 dark:hover:bg-gray-900/50">

                          <td class="px-5 py-4 font-mono text-xs text-gray-500">
                            {index + 1}
                          </td>

                          <td class="px-5 py-4 font-medium text-gray-900 dark:text-white">
                            {req.nim}
                          </td>

                          <td class="max-w-md truncate px-5 py-4 text-gray-500 dark:text-gray-400">
                            {req.name}
                          </td>

                          <td class="px-5 py-4 text-gray-600 dark:text-gray-400">
                            {req.email}
                          </td>

                          <td class="whitespace-nowrap px-5 py-4 text-gray-600 dark:text-gray-400">
                            <% {tanggal, jam} = HelperTask.convert_utc_datetime(req.inserted_at) %>
                            {tanggal}, {jam}
                          </td>

                          <td class="px-5 py-4">
                            <span class={[
                              "inline-flex whitespace-nowrap rounded-full px-2.5 py-1 text-xs font-medium",
                              Style.color_status_registration(req.status)
                            ]}>
                              {String.capitalize(req.status || "")}
                            </span>
                          </td>

                          <td class="px-5 py-4">
                            <div class="flex items-center justify-center gap-2">

                              <.link
                                navigate={~p"/admin/registration/detail/#{req.id}"}
                                title="Lihat detail registrasi"
                                class="flex size-8 shrink-0 items-center justify-center rounded-md border border-blue-200 bg-blue-50 text-blue-600 transition hover:bg-blue-100 dark:border-blue-900 dark:bg-blue-950 dark:text-blue-400"
                              >
                                <.icon name="hero-eye" class="size-4"/>
                              </.link>

                              <button
                                type="button"
                                phx-click="show-modal-delete-registration"
                                phx-value-id={req.id}
                                title="Hapus Registrasi"
                                class="flex size-8 shrink-0 items-center justify-center rounded-md border border-red-200 bg-red-50 text-red-600 transition hover:bg-red-100 dark:border-red-900 dark:bg-red-950 dark:text-red-400"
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

              <!-- PAGINATION -->
              <div class="flex w-full shrink-0 flex-col gap-3 border-t border-gray-200 bg-white p-3 dark:border-gray-800 dark:bg-gray-900 sm:flex-row sm:items-center sm:justify-between">

                <p class="text-xs text-gray-500 dark:text-gray-400">
                  Menampilkan
                  <span class="font-semibold text-gray-800 dark:text-white">
                    <%= if @count_registrations == 0 do %>
                      0
                    <% else %>
                      {(@page - 1) * @per_page + 1}
                    <% end %>
                    - {min(@per_page * @page, @count_registrations)}
                  </span>
                  dari
                  <span class="font-semibold text-gray-800 dark:text-white">
                    {@count_registrations}
                  </span>
                  registrasi
                </p>

                <div class="flex items-center gap-2">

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
                          else: "border-gray-200 bg-white text-gray-600 hover:bg-gray-100 dark:border-gray-700 dark:bg-gray-900 dark:text-gray-300"
                        )
                      ]}
                    >
                      {page}
                    </button>
                  <% end %>

                  <button
                    type="button"
                    phx-click="change-page"
                    phx-value-page={@page + 1}
                    disabled={@page >= @count_pages || @count_pages == 0}
                    class="rounded-md p-1 text-gray-500 hover:bg-gray-100 disabled:cursor-not-allowed disabled:opacity-30 dark:text-white dark:hover:bg-gray-800"
                  >
                    <.icon name="hero-chevron-right" class="size-4"/>
                  </button>

                </div>
              </div>

            </div>
          </div>
        </main>
      </div>
    </div>

    <Layouts.flash_group flash={@flash}/>
    <Layouts.modal_delete show_modal_delete={@show_modal_delete}/>
    <Layouts.modal_delete_registration
      show_modal_delete_registration={@show_modal_delete_registration}
      selected_registration={@selected_registration}
    />
     <Layouts.modal_delete show_modal_delete={@show_modal_delete} />
    """

  end
end

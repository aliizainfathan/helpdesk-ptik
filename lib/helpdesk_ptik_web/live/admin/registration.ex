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
      count_status_pending = Helpdesk.get_count_status_registration("pending")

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

       if connected?(socket) do
        Phoenix.PubSub.subscribe(
            HelpdeskPtik.PubSub,
            "admin:registration_request"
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
      |> assign(:notifications, all_notifications_user)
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
  def handle_event("filter-dropdown",
    %{"category_status" => status,
    "date_range" => date_range}, socket ) do
      status = String.downcase(status)
      date_range = String.downcase(date_range)


    filtered_all_registrations =
      Helpdesk.filter_registrations_dropdown(socket.assigns.req_registration,
      status, date_range)

    {:noreply,
      socket
        |> assign(:filtered_registrations, filtered_all_registrations)
        |> assign(:filtered_all_registrations, filtered_all_registrations)
        |> assign(:category_status, status)
        |> assign(:date_range, date_range)
    }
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

  @impl true
  def handle_event("change-page", %{"page" => page}, socket) do
    page = String.to_integer(page)

    {filtered_regiatrations, count_registrations, count_pages} =
      HelperTask.pagination(socket.assigns.req_registrations, page, socket.assigns.per_page)

    {:noreply,
      socket
        |> assign(:page, page)
        |> assign(:filtered_regiatrations, filtered_regiatrations)
        |> assign(:count_registrations, count_registrations)
        |> assign(:count_pages, count_pages)
    }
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
  def handle_info({:registration_request, req}, socket) do
    {:noreply,
      socket
        |> update(:filtered_registrations, fn register ->
            [req | register]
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
    <div class="flex h-screen overflow-hidden bg-gray-50 text-gray-900 dark:bg-gray-900 dark:text-white font-poppins">

      <Layouts.sidebar_admin current_user={@current_user} current_path={@current_path} />

      <div class="flex min-w-0 flex-1 flex-col">

        <Layouts.navbar title="Registrasi Pengguna"
        description="Kelola permintaan registrasi pengguna" current_user={@current_user} notifications={@notifications}
        show_notifications={@show_notifications} show_all_notifications={@show_all_notifications} show_profile={@show_profile} />

        <main class="flex-1 overflow-y-hidden p-6">
          <div class="bg-white rounded-md dark:bg-gray-900">
            <div class="mb-4 grid grid-cols-1 gap-2 sm:flex sm:items-center sm:justify-between rounded-md p-3 shadow-xs">
              <div class="relative min-w-0 w-full flex-1">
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
                          focus:border-blue-500
                          dark:bg-gray-900 dark:text-white
                          focus:ring-2 focus:ring-blue-500/20"
                    placeholder="Search nim, nama, atau email.."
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
              <div class="grid grid-cols-3 gap-2 sm:flex sm:items-center">
                <!-- Status -->
                <div class="relative min-w-0">
                  <select
                    name="category_status"
                    class="h-10 w-full appearance-none rounded-md
                          border border-gray-200
                          bg-white px-3 pr-10
                          text-xs text-gray-700
                          outline-none
                          transition
                          focus:border-blue-500
                          dark:bg-gray-900 dark:text-white
                          focus:ring-2 focus:ring-blue-500/20"
                  >
                    <option value="" selected={@category_status == ""}>All Status</option>
                    <option value="pending" selected={@category_status == "pending"}>Pending</option>
                    <option value="rejected" selected={@category_status == "rejected"}>Rejected</option>
                    <option value="accepted" selected={@category_status == "accepted"}>Accepted</option>
                  </select>

                  <div class="pointer-events-none absolute inset-y-0 right-0 flex items-center">
                    <div class="h-full w-px bg-gray-200"></div>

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
                          pl-10 pr-10
                          text-xs font-medium text-gray-600
                          outline-none
                          focus:border-blue-500
                          dark:bg-gray-900 dark:text-white
                          focus:ring-2 focus:ring-blue-500/20"
                  >
                    <option value="" selected={@date_range == ""}>Date Range</option>
                    <option value="1" selected={@date_range == "1"}>Today</option>
                    <option value="7" selected={@date_range == "7"}>Last 7 Days</option>
                    <option value="30" selected={@date_range == "30"}>Last 30 Days</option>
                  </select>


                  <div class="pointer-events-none absolute inset-y-0 left-0 flex w-10 items-center justify-center">
                    <.icon
                      name="hero-calendar-days"
                      class="size-4 text-gray-400"
                    />
                  </div>

                  <div class="pointer-events-none absolute inset-y-0 right-0 flex items-center">
                    <div class="h-full w-px bg-gray-200"></div>

                    <div class="flex h-full w-9 items-center justify-center">
                      <.icon
                        name="hero-chevron-down"
                        class="size-4 text-gray-400"
                      />
                    </div>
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
           <%= if(@count_status_pending > 0) do %>
            <div class="w-full mt-1 border-gray-100 dark:border-gray-700 text-sm px-4 py-2 mb-2 font-semibold">
                <div class="w-full">
                  <span><%= @count_status_pending %> registrasi menunggu persetujuan</span>
                </div>
            </div>
          <% end %>
          <!-- Table -->
          <div
            class="overflow-hidden rounded-xl border border-gray-200
                  bg-white shadow-sm h-140
                  dark:border-gray-800 dark:bg-gray-950 flex flex-col justify-between"
          >
            <div class="flex min-h-0 flex-1 flex-col">
              <table class="w-full text-left text-sm">

                <thead
                  class="border-b border-gray-200 bg-gray-50
                        text-xs uppercase text-gray-500
                        dark:border-gray-800 dark:bg-gray-900 dark:text-gray-400"
                >
                  <tr>
                    <th class="px-5 py-4">No</th>
                    <th class="px-5 py-4">NIM</th>
                    <th class="px-5 py-4">Nama</th>
                    <th class="px-5 py-4">Email</th>
                    <th class="px-5 py-4">Tanggal Daftar</th>
                    <th class="px-5 py-4">Status</th>
                    <th class="px-5 py-4">Actions</th>
                  </tr>
                </thead>

                <tbody class="divide-y divide-gray-200 dark:divide-gray-800">

                  <%= if Enum.empty?(@req_registration) do %>

                    <tr>
                      <td
                        colspan="7"
                        class="px-5 py-12 text-center text-gray-500 dark:text-gray-400"
                      >
                        <div class="flex flex-col items-center gap-2 w-full">

                          <.icon
                            name="hero-document"
                            class="size-10 text-gray-300 dark:text-gray-700"
                          />

                          <p class="font-medium">
                            No registration found
                          </p>

                          <p class="text-xs">
                            User registration will show in here.
                          </p>

                        </div>
                      </td>
                    </tr>

                  <% else %>

                    <%= for {req, index} <- Enum.with_index(@filtered_registrations) do %>

                      <tr
                        class="hover:bg-gray-50
                              dark:hover:bg-gray-900/50 transition text-xs"
                      >
                        <td class="px-5 py-4 font-mono text-xs text-gray-500">
                          <%= index + 1 %>
                        </td>

                        <td class="px-5 py-4 font-medium text-gray-900 dark:text-white">
                          <%= req.nim %>
                        </td>

                        <td class="max-w-md truncate px-5 py-4 text-gray-500 dark:text-gray-400">
                          <%= req.name %>
                        </td>

                        <td class="px-5 py-4 text-gray-600 dark:text-gray-400">
                          <%= req.email %>
                        </td>
                        <td class="px-5 py-4 text-gray-600 dark:text-gray-400">
                          <% {tanggal, jam} = HelperTask.convert_utc_datetime(req.inserted_at) %>
                          <%= tanggal %>, <%= jam %>
                        </td>

                        <td class="px-5 py-4">
                          <span
                            class={["inline-flex rounded-full px-2.5 py-1
                                  text-xs font-medium", Style.color_status_registration(req.status)]}
                          >
                            <%= String.capitalize(req.status || "") %>
                          </span>
                        </td>

                        <td class="px-5 py-4">
                          <div class="flex items-center justify-start gap-2">
                            <.link
                              href={~p"/admin/registration/detail/#{req.id}"}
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
                <%= if(@count_pages == 1 and @count_registrations == 0) do %>
                  Showing 0 - <%= min(@per_page * @page, @count_registrations) %> of <%= @count_registrations %> tickets
                <% else %>
                  Showing <%= (@page - 1) * @per_page + 1 %> - <%= min(@per_page * @page, @count_registrations) %> of <%= @count_registrations %> tickets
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

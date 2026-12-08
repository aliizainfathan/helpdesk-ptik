defmodule HelpdeskPtikWeb.Live.Admin.Dashboard do
  alias HelpdeskPtik.Accounts
  use HelpdeskPtikWeb, :live_view
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtikWeb.Helper.HelperTask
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

    all_notifications_user = Helpdesk.get_all_notification_by_user(current_user.id)

    {:ok,
      socket
        |> assign(:current_user, current_user)
        |> assign(:count_ticket, Helpdesk.count_ticket())
        |> assign(:count_ticket_today, Helpdesk.count_ticket_today())
        |> assign(:count_pending_status, Helpdesk.get_count_status_registration("pending"))
        |> assign(:count_rejected_status, Helpdesk.get_count_status_registration("rejected"))
        |> assign(:count_user, length(Helpdesk.get_all_users()))
        |> assign(:req_registration, Helpdesk.get_some_registration_request(5))
        |> assign(:notifications, all_notifications_user)
        |> assign(:show_notifications, false)
        |> assign(:show_all_notifications, false)
        |> assign(:show_modal_delete, false)
        |> assign(:show_modal_edit, false)
        |> assign(:delete_notification_id, nil)
        |> assign(:edit_ticket_data, nil)
        |> assign(:show_profile, false)
    }
  end

  @impl true
  def handle_event("open-profile", _, socket) do
    {:noreply, update(socket, :show_profile, &(!&1))}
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

        <Layouts.navbar title="Dashboard"
         description="Kelola layanan Helpdesk dan akun pengguna UPT TIK"
         current_user={@current_user} notifications={@notifications}
        show_notifications={@show_notifications} show_all_notifications={@show_all_notifications}
         show_profile={@show_profile}/>

        <main class="flex-1 overflow-y-auto p-6 h-screen flex flex-col">

            <!-- Page Header -->

            <div class="relative isolate w-full rounded-lg bg-white border border-gray-200 px-4 py-7 overflow-hidden dark:bg-gray-950">
              <div class="pointer-events-none absolute inset-0 -z-10 overflow-hidden">
                <span class="absolute -right-10 -top-10 size-48 rounded-full bg-blue-50"></span>
                <span class="absolute -bottom-24 right-20 size-36 rounded-full bg-blue-50"></span>
              </div>

              <div class="relative z-10 max-w-[60%]">
                <span class="block text-xl font-semibold">
                  Selamat Datang, Admin HELPDESK👋
                </span>

                <span class="mt-2 block text-sm">
                  Kelola layanan Helpdesk dan akun pengguna UPT TIK
                </span>
              </div>

              <div class="pointer-events-none absolute inset-y-0 right-4 z-10 flex items-center">
                <img
                  src={~p"/images/dashboard.svg"}
                  alt="Laptop device"
                  class="h-32 w-32 object-contain sm:h-36 sm:w-36"
                />
              </div>
            </div>
            <div class="grid grid-cols-2 sm:grid-cols-2 lg:grid-cols-4 gap-4 mt-4">
              <div class="flex bg-white dark:bg-gray-950 min-w-0 rounded-lg border border-gray-200 px-4 py-3 gap-2">
                <div class="flex items-center justify-center rounded-full bg-blue-500 size-10 shrink-0 p-2 text-white">
                  <.icon name="hero-ticket" class="size-5" />
                </div>
                <div class="flex flex-col">
                  <span class="text-xs text-gray-400">Total Tickets</span>
                  <span class="text-lg font-semibold"><%= @count_ticket %></span>
                  <div class="text-xs text-green-600 flex items-center gap-1">
                    <.icon name="hero-arrow-long-up" class="size-3" />
                    <%= @count_ticket_today %>
                    <span>hari ini</span>
                  </div>
                </div>
              </div>
              <div class="flex bg-white dark:bg-gray-950 min-w-0 rounded-lg border border-gray-200 px-4 py-3 gap-2">
                <div class="flex items-center justify-center rounded-full bg-yellow-500 size-10 shrink-0 p-2 text-white">
                  <.icon name="hero-user" class="size-5" />
                </div>
                <div class="flex flex-col">
                  <span class="text-xs text-gray-400">Pending Registration</span>
                  <span class="text-lg font-semibold"><%= @count_pending_status %></span>
                  <div class="text-xs text-gray-400 flex items-center gap-1">
                    <.icon name="hero-cursor-arrow-rays" class="size-5" />
                    <span>Perlu dicek</span>
                  </div>
                </div>
              </div>
              <div class="flex bg-white dark:bg-gray-950 min-w-0 rounded-lg border border-gray-200 px-4 py-3 gap-2">
                <div class="flex items-center justify-center rounded-full bg-green-600 size-10 shrink-0 p-2 text-white">
                  <.icon name="hero-user-group" class="size-5" />
                </div>
                <div class="flex flex-col">
                  <span class="text-xs text-gray-400">Total Users</span>
                  <span class="text-lg font-semibold"><%= @count_user %></span>
                  <div class="text-xs flex items-center gap-1 text-green-600">
                    <span>Aktif</span>
                  </div>
                </div>
              </div>
              <div class="flex bg-white dark:bg-gray-950 min-w-0 rounded-lg border border-gray-200 px-4 py-3 gap-2">
                <div class="flex items-center justify-center rounded-full bg-red-500 size-10 shrink-0 p-2 text-white">
                  <.icon name="hero-exclamation-triangle" class="size-5" />
                </div>
                <div class="flex flex-col">
                  <span class="text-xs text-gray-400">Rejected Registration</span>
                  <span class="text-lg font-semibold"><%= @count_rejected_status %></span>
                  <div class="text-xs flex items-center gap-1 text-gray-400">
                    <span> Akun total</span>
                  </div>
                </div>
              </div>
            </div>

            <div class="flex-1 h-full w-full rounded-lg bg-white dark:bg-gray-950 px-6 py-3 mt-4 border border-gray-200">
              <div class="w-full flex items-center justify-between">
                <span class="font-semibold">Registrasi Terbaru</span>
                <.link navigate={~p"/admin/registration"} class="text-xs text-blue-500">
                  Lihat Semua <.icon name="hero-arrow-right" class="size-3" /></.link>
              </div>

              <!-- Table -->
            <div
              class="overflow-hidden rounded-xl border border-gray-200
                    bg-white shadow-sm mt-4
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

                      <%= for {req, index} <- Enum.with_index(@req_registration) do %>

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
                        </tr>

                      <% end %>

                    <% end %>

                  </tbody>
                </table>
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

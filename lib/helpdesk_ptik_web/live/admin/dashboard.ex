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

      cond do
        is_nil(current_user) ->
          {:ok,
          socket
          |> put_flash(:error, "Silakan login terlebih dahulu.")
          |> redirect(to: ~p"/users/log-in")}

        current_user.role != "admin" ->
          {:ok,
          socket
          |> put_flash(:error, "Anda tidak memiliki akses.")
          |> redirect(to: ~p"/")}

        true ->
          if connected?(socket) do
            Phoenix.PubSub.subscribe(
              HelpdeskPtik.PubSub,
              "notifications:admin:#{current_user.id}"
            )

          if connected?(socket) do
            Phoenix.PubSub.subscribe(
              HelpdeskPtik.PubSub,
              "admin:registration_requests"
            )
          end
          end
            all_notifications_user = Helpdesk.get_all_notification_by_user(current_user.id)
            notification_user = Helpdesk.get_notifications_by_user(current_user.id)
              {:ok,
                socket
                  |> assign(:current_user, current_user)
                  |> assign(:count_ticket, Helpdesk.count_ticket())
                  |> assign(:count_ticket_today, Helpdesk.count_ticket_today())
                  |> assign(:count_pending_status, Helpdesk.get_count_status_registration("pending"))
                  |> assign(:count_rejected_status, Helpdesk.get_count_status_registration("rejected"))
                  |> assign(:count_user, length(Helpdesk.get_all_users()))
                  |> assign(:req_registration, Helpdesk.get_some_registration_request(5))
                  |> assign(:notifications, notification_user)
                  |> assign(:all_notifications_user, all_notifications_user)
                  |> assign(:show_notifications, false)
                  |> assign(:show_all_notifications, false)
                  |> assign(:show_modal_delete, false)
                  |> assign(:show_modal_edit, false)
                  |> assign(:delete_notification_id, nil)
                  |> assign(:edit_ticket_data, nil)
                  |> assign(:show_profile, false)
                  |> assign(:sidebar_collapsed, false)
                  |> assign(:mobile_sidebar_open, false)
              }
        end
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
  def handle_info({:notifications, notifications}, socket) do
    {:noreply,
      socket
      |> update(:notifications, fn notifications_info ->
        [notifications | notifications_info]
      end)
  }
  end

  @impl true
  def handle_info({:registration_request, data_request}, socket) do
    new_requests =
      if is_list(data_request) do
        data_request
      else
        [data_request]
      end

    req_registration =
      (new_requests ++ (socket.assigns.req_registration || []))
      |> Enum.uniq_by(& &1.id)
      |> Enum.sort_by(& &1.inserted_at, {:desc, NaiveDateTime})
      |> Enum.take(5)

    {:noreply,
    assign(socket, :req_registration, req_registration)}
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

      <Layouts.sidebar_admin current_user={@current_user} current_path={@current_path} sidebar_collapsed={@sidebar_collapsed}
          mobile_sidebar_open={@mobile_sidebar_open}/>

      <div class={[
          "flex min-h-screen min-w-0 flex-1 flex-col",
          "transition-[margin] duration-300 ease-in-out",
          @sidebar_collapsed && "lg:ml-16",
          !@sidebar_collapsed && "lg:ml-60"
        ]}>

        <Layouts.navbar title="Dashboard"
         description="Kelola layanan Helpdesk dan akun pengguna UPT TIK"
         current_user={@current_user} notifications={@notifications}
          show_notifications={@show_notifications} show_all_notifications={@show_all_notifications}
          all_notifications_user={@all_notifications_user}
          show_profile={@show_profile}
          sidebar_collapsed={@sidebar_collapsed}
          mobile_sidebar_open={@mobile_sidebar_open}/>

        <main class="flex-1 min-w-0 w-full overflow-x-hidden px-4 py-2">

            <div class="relative isolate w-full rounded-lg bg-white border border-gray-200 px-4 py-7 overflow-hidden dark:bg-gray-950
              dark:border-gray-700">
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
              <div class="flex bg-white dark:bg-gray-950 min-w-0 rounded-lg border border-gray-200 px-4 py-3 gap-2 dark:border-gray-700">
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
              <div class="flex bg-white dark:bg-gray-950 min-w-0 rounded-lg border border-gray-200 px-4 py-3 gap-2 dark:border-gray-700">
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
              <div class="flex bg-white dark:bg-gray-950 min-w-0 rounded-lg border border-gray-200 px-4 py-3 gap-2 dark:border-gray-700">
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
              <div class="flex bg-white dark:bg-gray-950 min-w-0 rounded-lg border border-gray-200 px-4 py-3 gap-2 dark:border-gray-700">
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
            <div class="mt-4 flex h-auto w-full min-w-0 max-w-full flex-1 flex-col overflow-hidden rounded-lg border border-gray-200 bg-white px-4 py-4 dark:border-gray-800 dark:bg-gray-950 sm:px-6">

              <div class="flex w-full min-w-0 shrink-0 items-center justify-between gap-3">
                <div class="min-w-0">
                  <h3 class="text-sm font-semibold text-gray-900 dark:text-white">
                    Registrasi Terbaru
                  </h3>
                  <p class="mt-1 text-xs text-gray-500 dark:text-gray-400">
                    Daftar pengajuan registrasi pengguna terbaru.
                  </p>
                </div>

                <.link
                  navigate={~p"/admin/registration"}
                  class="inline-flex shrink-0 items-center gap-1 text-xs font-medium text-blue-600 transition hover:text-blue-700 dark:text-blue-400 dark:hover:text-blue-300"
                >
                  Lihat Semua
                  <.icon name="hero-arrow-right" class="size-3.5"/>
                </.link>
              </div>

              <div class="mt-4 w-full min-w-0 max-w-full flex-1 overflow-hidden rounded-lg border border-gray-200 dark:border-gray-800">

                <%= if Enum.empty?(@req_registration) do %>
                  <div class="flex min-h-64 flex-col items-center justify-center gap-2 px-4 py-10 text-center">
                    <div class="flex size-12 items-center justify-center rounded-full bg-gray-100 dark:bg-gray-900">
                      <.icon name="hero-document-text" class="size-6 text-gray-400 dark:text-gray-600"/>
                    </div>

                    <p class="text-sm font-medium text-gray-700 dark:text-gray-300">
                      Belum Ada Registrasi
                    </p>

                    <p class="max-w-xs text-xs text-gray-500 dark:text-gray-400">
                      Pengajuan registrasi pengguna akan ditampilkan di sini.
                    </p>
                  </div>
                <% else %>

                  <div class="h-full w-full min-w-0 max-w-full overflow-x-auto overscroll-x-contain">
                    <table class="w-full min-w-212.5 text-left text-sm">

                      <thead class="border-b border-gray-200 bg-gray-50 text-[11px] font-semibold uppercase tracking-wide text-gray-500 dark:border-gray-800 dark:bg-gray-900 dark:text-gray-400">
                        <tr>
                          <th class="whitespace-nowrap px-5 py-4">No</th>
                          <th class="whitespace-nowrap px-5 py-4">NIM</th>
                          <th class="whitespace-nowrap px-5 py-4">Nama</th>
                          <th class="whitespace-nowrap px-5 py-4">Email</th>
                          <th class="whitespace-nowrap px-5 py-4">Tanggal Daftar</th>
                          <th class="whitespace-nowrap px-5 py-4">Status</th>
                        </tr>
                      </thead>

                      <tbody class="divide-y divide-gray-100 dark:divide-gray-800">
                        <%= for {req, index} <- Enum.with_index(@req_registration) do %>
                          <tr class="text-xs transition hover:bg-gray-50 dark:hover:bg-gray-900/60">

                            <td class="whitespace-nowrap px-5 py-4 font-mono text-gray-500 dark:text-gray-400">
                              <%= index + 1 %>
                            </td>

                            <td class="whitespace-nowrap px-5 py-4 font-medium text-gray-800 dark:text-gray-200">
                              <%= req.nim %>
                            </td>

                            <td class="max-w-55 truncate px-5 py-4 font-medium text-gray-800 dark:text-gray-200">
                              <%= req.name %>
                            </td>

                            <td class="whitespace-nowrap px-5 py-4 text-gray-600 dark:text-gray-400">
                              <%= req.email %>
                            </td>

                            <td class="whitespace-nowrap px-5 py-4 text-gray-600 dark:text-gray-400">
                              <% {tanggal, jam} = HelperTask.convert_utc_datetime(req.inserted_at) %>
                              <%= tanggal %>, <%= jam %>
                            </td>

                            <td class="whitespace-nowrap px-5 py-4">
                              <span class={[
                                "inline-flex items-center rounded-full px-2.5 py-1 text-[11px] font-medium",
                                Style.color_status_registration(req.status)
                              ]}>
                                <%= String.capitalize(req.status || "") %>
                              </span>
                            </td>

                          </tr>
                        <% end %>
                      </tbody>
                    </table>
                  </div>

                  <div class="flex items-center justify-center gap-2 border-t border-gray-100 bg-gray-50 px-3 py-2 dark:border-gray-800 dark:bg-gray-900 sm:hidden">
                    <.icon name="hero-arrows-right-left" class="size-3.5 text-gray-400"/>
                    <span class="text-[10px] text-gray-500 dark:text-gray-400">
                      Geser tabel ke samping untuk melihat seluruh data
                    </span>
                  </div>

                <% end %>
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

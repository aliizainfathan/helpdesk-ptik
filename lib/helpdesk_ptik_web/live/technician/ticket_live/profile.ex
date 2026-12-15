defmodule HelpdeskPtikWeb.Live.Technician.TicketLive.Profile do
  use HelpdeskPtikWeb, :live_view

  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtikWeb.Helper.HelperTask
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
              |> Phoenix.LiveView.redirect(to: ~p"/users/log-in")
            }
          true ->
            all_notifications_user = Helpdesk.get_all_notification_by_user(current_user.id)
            notification_user = Helpdesk.get_notifications_by_user(current_user.id)
            IO.inspect(Helpdesk.get_user_with_profiles(current_user.id), label: "DATA TEKNISI USER")
            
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
            case current_user.role do
              "technician" ->
                {:ok, socket
                  |> assign(:current_user, Helpdesk.get_user_with_profiles(current_user.id))
                  |> assign(:sidebar_collapsed, false)
                  |> assign(:mobile_sidebar_open, false)
                  |> assign(:notifications, notification_user)
                  |> assign(:all_notifications_user, all_notifications_user)
                  |> assign(:show_notifications, false)
                  |> assign(:show_all_notifications, false)
                  |> assign(:division_technician, Helpdesk.get_category_technician(current_user.id))
                  |> assign(:show_profile, false)
                  |> assign(:mobile_sidebar_open, false)
                  |> assign(:show_modal_edit_profile, false)
                  |> assign(:profile_form, to_form(%{}, as: :profile))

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
  def handle_event("toggle-mobile-sidebar", _params, socket) do
  {:noreply,
   update(socket, :mobile_sidebar_open, &(!&1))}
  end

  @impl true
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
  def handle_event("open-profile", _, socket) do
    {:noreply, update(socket, :show_profile, &(!&1))}
  end

  @impl true
  def handle_event("show_modal_edit_profile", _params, socket) do
    user = socket.assigns.current_user
    staff = user.staff_profile

    profile_data = %{
      "name" => user.name || "",
      "email" => user.email || "",
      "nip" => (staff && staff.nip) || "",
      "nidn" => (staff && staff.nidn) || "",
      "position" => (staff && staff.position) || "",
      "department" => (staff && staff.department) || "",
      "phone" => (staff && staff.phone) || ""
    }

    {:noreply,
    socket
    |> assign(:show_modal_edit_profile, true)
    |> assign(:profile_form, to_form(profile_data, as: :profile))}
  end

  @impl true
  def handle_event("update-profile", %{"profile" => params}, socket) do
    user = socket.assigns.current_user

    case Helpdesk.update_user_profile(user, params) do
      {:ok, updated_user} ->
        {:noreply,
        socket
        |> assign(:current_user, updated_user)
        |> assign(:show_modal_edit_profile, false)
        |> put_flash(:info, "Profil teknisi berhasil diperbarui.")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply,
        socket
        |> assign(:profile_form, to_form(changeset, as: :profile))
        |> put_flash(:error, "Periksa kembali informasi profil kamu.")}

      {:error, :profile_not_found} ->
        {:noreply,
        socket
        |> put_flash(:error, "Profil staf belum tersedia.")}

      _ ->
        {:noreply,
        put_flash(socket, :error, "Gagal memperbarui profil teknisi.")}
    end
  end

  @impl true
  def handle_event("close_modal_edit_profile", _params, socket) do
    {:noreply,
    socket
    |> assign(:show_modal_edit_profile, false)}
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
            title="Profile Pengguna"
            description="Kelola informasi dan identitas akun Anda"
            current_user={@current_user} all_notifications_user={@all_notifications_user}
            notifications={@notifications}
            show_notifications={@show_notifications}
            show_all_notifications={@show_all_notifications}
            sidebar_collapsed={@sidebar_collapsed}
            mobile_sidebar_open={@mobile_sidebar_open}
            show_profile={@show_profile}
          />
          <main class="flex-1 min-w-0 w-full overflow-x-hidden mb-4">
            <div class="w-full min-w-0 space-y-5 px-4 mt-3">

              <% current_user = @current_user %>

              <div>
                <h1 class="text-lg font-semibold text-gray-900 dark:text-gray-100">
                  Profil Teknisi
                </h1>
                <p class="mt-1 text-xs text-gray-500 dark:text-gray-400">
                  Kelola informasi akun, divisi, dan keahlian teknisi
                </p>
              </div>

              <div class="relative overflow-hidden rounded-xl border border-gray-200
                bg-white p-5 dark:border-gray-800 dark:bg-gray-950">

                <div class="flex flex-col gap-5 sm:flex-row sm:items-center">

                  <div class="relative shrink-0">
                    <div class="flex h-24 w-24 items-center justify-center overflow-hidden
                      rounded-full border-4 border-blue-50 bg-blue-100
                      dark:border-blue-950 dark:bg-blue-900">

                      <span class="text-3xl font-semibold text-blue-700 dark:text-blue-300">
                        <%= HelperTask.initials_name(current_user.name) %>
                      </span>
                    </div>
                  </div>

                  <div class="min-w-0 flex-1">
                    <h2 class="text-xl font-semibold text-gray-900 dark:text-gray-100">
                      {current_user.name}
                    </h2>

                    <div class="mt-2">
                      <span class="inline-flex items-center gap-1.5 rounded-md
                        bg-blue-50 px-2.5 py-1 text-xs font-medium text-blue-700
                        dark:bg-blue-950 dark:text-blue-300">

                        <.icon name="hero-wrench-screwdriver" class="size-3.5"/>
                        Teknisi
                      </span>
                    </div>

                    <div class="mt-3 flex flex-col gap-2 text-xs text-gray-500
                      dark:text-gray-400 sm:flex-row sm:flex-wrap sm:items-center">

                      <div class="flex items-center gap-2">
                        <.icon name="hero-envelope" class="size-4 text-gray-400"/>
                        <span class="break-all">{current_user.email}</span>
                      </div>

                      <span class="hidden text-gray-300 sm:block">|</span>

                      <div class="flex items-center gap-2">
                        <.icon name="hero-briefcase" class="size-4 text-gray-400"/>
                        <span>
                          <%= if @division_technician == [] do %>
                            Belum memiliki divisi
                          <% else %>
                            {Enum.map_join(@division_technician, ", ", & &1.category_name)}
                          <% end %>
                        </span>
                      </div>
                    </div>
                  </div>

                  <div class="shrink-0">
                    <button
                      type="button"
                      phx-click="show_modal_edit_profile"
                      class="inline-flex w-full items-center justify-center gap-2
                        rounded-lg border border-blue-600 px-4 py-2 text-xs
                        font-medium text-blue-600 transition hover:bg-blue-50
                        dark:hover:bg-blue-950 sm:w-auto">

                      <.icon name="hero-pencil" class="size-4"/>
                      Edit Profil
                    </button>
                  </div>

                </div>
              </div>

              <div class="overflow-hidden rounded-xl border border-gray-200
                bg-white dark:border-gray-800 dark:bg-gray-950">

                <div class="flex items-center gap-2.5 border-b border-gray-100
                  px-4 py-3 dark:border-gray-800">

                  <div class="flex size-8 items-center justify-center rounded-lg
                    bg-blue-50 text-blue-600 dark:bg-blue-950 dark:text-blue-400">
                    <.icon name="hero-user" class="size-4"/>
                  </div>

                  <div>
                    <h3 class="text-sm font-semibold text-gray-900 dark:text-gray-100">
                      Informasi Akun
                    </h3>
                    <p class="text-[11px] text-gray-500 dark:text-gray-400">
                      Informasi dasar akun teknisi
                    </p>
                  </div>
                </div>

                <div class="grid grid-cols-1 gap-x-8 gap-y-5 p-4 sm:grid-cols-2">

                  <div>
                    <p class="text-xs text-gray-500 dark:text-gray-400">
                      Nama Lengkap
                    </p>
                    <p class="mt-1 text-sm font-medium text-gray-800 dark:text-gray-200">
                      {current_user.name}
                    </p>
                  </div>

                  <div>
                    <p class="text-xs text-gray-500 dark:text-gray-400">
                      Email
                    </p>
                    <p class="mt-1 break-all text-sm font-medium text-gray-800 dark:text-gray-200">
                      {current_user.email}
                    </p>
                  </div>

                  <div>
                    <p class="text-xs text-gray-500 dark:text-gray-400">
                      NIP
                    </p>
                    <p class="mt-1 text-sm font-medium text-gray-800 dark:text-gray-200">
                      {Map.get(current_user.staff_profile, :nip) || "Belum diisi"}
                    </p>
                  </div>

                  <div>
                    <p class="text-xs text-gray-500 dark:text-gray-400">
                      Role Pengguna
                    </p>
                    <p class="mt-1 text-sm font-medium text-gray-800 dark:text-gray-200">
                      Teknisi
                    </p>
                  </div>

                  <div>
                    <p class="text-xs text-gray-500 dark:text-gray-400">
                      Status Akun
                    </p>
                    <div class="mt-1">
                      <span class="inline-flex items-center gap-1.5 rounded-full
                        bg-green-50 px-2 py-1 text-[11px] font-medium text-green-700
                        dark:bg-green-950 dark:text-green-400">
                        <span class="size-1.5 rounded-full bg-green-500"></span>
                        Aktif
                      </span>
                    </div>
                  </div>

                  <div>
                    <p class="text-xs text-gray-500 dark:text-gray-400">
                      Tanggal Bergabung
                    </p>
                    <p class="mt-1 text-sm font-medium text-gray-800 dark:text-gray-200">
                      {if current_user.inserted_at,
                        do: Calendar.strftime(current_user.inserted_at, "%d %B %Y"),
                        else: "—"}
                    </p>
                  </div>

                </div>
              </div>

              <div class="overflow-hidden rounded-xl border border-gray-200
                bg-white dark:border-gray-800 dark:bg-gray-950">

                <div class="flex items-center gap-2.5 border-b border-gray-100
                  px-4 py-3 dark:border-gray-800">

                  <div class="flex size-8 items-center justify-center rounded-lg
                    bg-blue-50 text-blue-600 dark:bg-blue-950 dark:text-blue-400">
                    <.icon name="hero-wrench-screwdriver" class="size-4"/>
                  </div>

                  <div>
                    <h3 class="text-sm font-semibold text-gray-900 dark:text-gray-100">
                      Informasi Tambahan
                    </h3>
                    <p class="text-[11px] text-gray-500 dark:text-gray-400">
                      Divisi dan kompetensi teknis yang dimiliki
                    </p>
                  </div>
                </div>

                <div class="grid grid-cols-1 gap-5 p-4 sm:grid-cols-2">
                  <div>
                    <p class="text-xs font-medium text-gray-500 dark:text-gray-400">
                      Divisi Teknis
                    </p>

                    <%= if @division_technician == [] do %>
                      <p class="mt-2 text-sm text-gray-500 dark:text-gray-400">
                        Belum ada divisi teknis yang terdaftar.
                      </p>
                    <% else %>
                      <div class="mt-2 flex flex-wrap gap-2">
                        <%= for division <- @division_technician do %>
                          <span class="inline-flex items-center gap-1.5 rounded-md
                            bg-blue-50 px-2.5 py-1.5 text-xs font-medium text-blue-700
                            dark:bg-blue-950 dark:text-blue-300">
                            <.icon name="hero-briefcase" class="size-3.5"/>
                            {division.category_name}
                          </span>
                        <% end %>
                      </div>
                    <% end %>
                  </div>

                  <div>
                    <p class="text-xs font-medium text-gray-500 dark:text-gray-400">
                      Keahlian Teknisi
                    </p>

                    <%= if @division_technician == [] do %>
                      <p class="mt-2 text-sm text-gray-500 dark:text-gray-400">
                        Belum ada keahlian yang terdaftar.
                      </p>
                    <% else %>
                      <div class="mt-2 flex flex-wrap gap-2">
                        <%= for division <- @division_technician do %>
                          <span class="inline-flex items-center gap-1.5 rounded-md
                            border border-gray-200 px-2.5 py-1.5 text-xs
                            font-medium text-gray-700 dark:border-gray-700
                            dark:text-gray-300">
                            <.icon name="hero-check-badge"
                              class="size-3.5 text-green-600 dark:text-green-400"/>
                            {division.description}
                          </span>
                        <% end %>
                      </div>
                    <% end %>
                  </div>

                  <div>
                    <p class="text-xs font-medium text-gray-500 dark:text-gray-400">
                      Departemen
                    </p>
                    <div class="mt-1 flex items-center gap-2">
                      <.icon name="hero-building-office-2"
                        class="size-4 text-gray-400"/>
                      <p class="text-sm font-medium text-gray-800 dark:text-gray-200">
                        {Map.get(current_user.staff_profile, :department) || "Belum diisi"}
                      </p>
                    </div>
                  </div>

                  <div>
                    <p class="text-xs font-medium text-gray-500 dark:text-gray-400">
                      Jabatan
                    </p>
                    <div class="mt-1 flex items-center gap-2">
                      <.icon name="hero-identification"
                        class="size-4 text-gray-400"/>
                      <p class="text-sm font-medium text-gray-800 dark:text-gray-200">
                        {Map.get(current_user.staff_profile, :position) || "Belum diisi"}
                      </p>
                    </div>
                  </div>

                  <div>
                    <p class="text-xs font-medium text-gray-500 dark:text-gray-400">
                      Nomor HP
                    </p>
                    <div class="mt-1 flex items-center gap-2">
                      <.icon name="hero-phone"
                        class="size-4 text-gray-400"/>
                      <p class="text-sm font-medium text-gray-800 dark:text-gray-200">
                        {Map.get(current_user.staff_profile, :phone) || "Belum diisi"}
                      </p>
                    </div>
                  </div>

                </div>
              </div>

            </div>
          </main>

        </div>
      </div>


      <Layouts.modal_edit_profile_technician
        current_user={@current_user}
        show_modal_edit_profile={@show_modal_edit_profile}
        profile_form={@profile_form}
      />
    <Layouts.flash_group flash={@flash} />
    """
  end
end

defmodule HelpdeskPtikWeb.Live.User.TicketLive.Profile do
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

            # subscribe pubsub notifications
            if connected?(socket) do
                Phoenix.PubSub.subscribe(HelpdeskPtik.PubSub, "notifications:user:#{current_user.id}")
            end

            IO.inspect(Helpdesk.get_user_with_profiles(current_user.id), label: "Data profile user")
            case current_user.role do
              "user" ->
                {:ok, socket
                  |> assign(:current_user, Helpdesk.get_user_with_profiles(current_user.id))
                  |> assign(:sidebar_collapsed, false)
                  |> assign(:mobile_sidebar_open, false)
                  |> assign(:notifications, notification_user)
                  |> assign(:all_notifications_user, all_notifications_user)
                  |> assign(:show_notifications, false)
                  |> assign(:show_all_notifications, false)
                  |> assign(:show_profile, false)
                  |> assign(:show_modal_edit_profile, false)
                  |> assign(:mobile_sidebar_open, false)
                  |> assign(:profile_form, to_form(%{}, as: :profile))

                }
              _ ->
                {:ok, socket
                  |> put_flash(:error, "Kamu tidak diizinkan untuk mengakses ticket ini.")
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
  def handle_event("open-profile", _, socket) do
    {:noreply, update(socket, :show_profile, &(!&1))}
  end


  @impl true
  def handle_event("show_modal_edit_profile", _params, socket) do
    user = socket.assigns.current_user
    student = user.student_profile

    profile_data = %{
      "name" => user.name || "",
      "email" => user.email || "",
      "nim" => (student && student.nim) || "",
      "faculty" => (student && student.faculty) || "",
      "study_program" => (student && student.study_program) || "",
      "academic_year" => (student && student.academic_year) || "",
      "phone" => (student && student.phone) || ""
    }

    {:noreply,
    socket
    |> assign(:show_modal_edit_profile, true)
    |> assign(:profile_form, to_form(profile_data, as: :profile))}
  end


  @impl true
  def handle_event("close_modal_edit_profile", _params, socket) do
    {:noreply, assign(socket, :show_modal_edit_profile, false)}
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
        |> put_flash(:info, "Profil berhasil diperbarui.")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply,
        socket
        |> assign(:profile_form, to_form(changeset, as: :profile))
        |> put_flash(:error, "Periksa kembali data profil kamu.")}

      {:error, :profile_not_found} ->
        {:noreply,
        socket
        |> put_flash(:error, "Data profil pengguna tidak ditemukan.")}

      _ ->
        {:noreply,
        put_flash(socket, :error, "Gagal memperbarui profil pengguna.")}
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

              <div class="flex items-center justify-between">
                <div>
                  <h1 class="text-lg font-semibold text-gray-900 dark:text-gray-100">
                    Profil Pengguna
                  </h1>
                  <p class="mt-1 text-xs text-gray-500 dark:text-gray-400">
                    Kelola informasi dan identitas akun Anda
                  </p>
                </div>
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
                        <.icon name="hero-check-circle-solid" class="size-3.5"/>
                        <%= case @current_user.role do %>
                          <% "admin" -> %> Admin
                          <% "user" -> %> User
                          <% "technician" -> %> Teknisi
                          <% _ -> %> Tidak Diketahui
                        <% end %>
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
                        <.icon name="hero-identification" class="size-4 text-gray-400"/>
                        <span>
                          <%= cond do %>
                            <% current_user.student_profile -> %>
                              {current_user.student_profile.nim || "Belum diisi"}

                            <% current_user.staff_profile -> %>
                              {current_user.staff_profile.nip || current_user.staff_profile.nidn || "Belum diisi"}

                            <% true -> %>
                              Belum diisi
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
                      Informasi dasar akun pengguna
                    </p>
                  </div>
                </div>

                <div class="grid grid-cols-1 gap-x-8 gap-y-4 p-4 sm:grid-cols-2">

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
                    <p class="mt-1 break-all text-sm font-medium text-gray-800
                      dark:text-gray-200">
                      {current_user.email}
                    </p>
                  </div>

                  <div>
                    <p class="text-xs text-gray-500 dark:text-gray-400">
                      NIM
                    </p>
                    <p class="mt-1 text-sm font-medium text-gray-800 dark:text-gray-200">
                      {Map.get(current_user.student_profile, :nim) || "Belum diisi"}
                    </p>
                  </div>

                  <div>
                    <p class="text-xs text-gray-500 dark:text-gray-400">
                      Role Pengguna
                    </p>
                    <p class="mt-1 text-sm font-medium capitalize text-gray-800
                      dark:text-gray-200">
                      <%= case @current_user.role do %>
                        <% "admin" -> %> Admin
                        <% "user" -> %> User
                        <% "technician" -> %> Teknisi
                        <% _ -> %> Tidak Diketahui
                      <% end %>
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
                      {if Map.get(current_user, :inserted_at),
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
                    <.icon name="hero-information-circle" class="size-4"/>
                  </div>

                  <div>
                    <h3 class="text-sm font-semibold text-gray-900 dark:text-gray-100">
                      Informasi Tambahan
                    </h3>
                    <p class="text-[11px] text-gray-500 dark:text-gray-400">
                      Informasi akademik dan kontak pengguna
                    </p>
                  </div>
                </div>

                <div class="grid grid-cols-1 gap-x-8 gap-y-4 p-4 sm:grid-cols-2">
                  <%= if current_user.student_profile do %>
                    <div>
                      <p class="text-xs text-gray-500 dark:text-gray-400">Program Studi</p>
                      <p class="mt-1 text-sm font-medium text-gray-800 dark:text-gray-200">
                        {current_user.student_profile.study_program || "Belum diisi"}
                      </p>
                    </div>

                    <div>
                      <p class="text-xs text-gray-500 dark:text-gray-400">Fakultas</p>
                      <p class="mt-1 text-sm font-medium text-gray-800 dark:text-gray-200">
                        {current_user.student_profile.faculty || "Belum diisi"}
                      </p>
                    </div>

                    <div>
                      <p class="text-xs text-gray-500 dark:text-gray-400">Tahun Akademik</p>
                      <p class="mt-1 text-sm font-medium text-gray-800 dark:text-gray-200">
                        {current_user.student_profile.academic_year || "Belum diisi"}
                      </p>
                    </div>

                    <div>
                      <p class="text-xs text-gray-500 dark:text-gray-400">Nomor HP</p>
                      <p class="mt-1 text-sm font-medium text-gray-800 dark:text-gray-200">
                        {current_user.student_profile.phone || "Belum diisi"}
                      </p>
                    </div>
                  <% end %>

                  <%= if current_user.staff_profile do %>
                    <div>
                      <p class="text-xs text-gray-500 dark:text-gray-400">NIP</p>
                      <p class="mt-1 text-sm font-medium text-gray-800 dark:text-gray-200">
                        {current_user.staff_profile.nip || "Belum diisi"}
                      </p>
                    </div>

                    <div>
                      <p class="text-xs text-gray-500 dark:text-gray-400">NIDN</p>
                      <p class="mt-1 text-sm font-medium text-gray-800 dark:text-gray-200">
                        {current_user.staff_profile.nidn || "Belum diisi"}
                      </p>
                    </div>

                    <div>
                      <p class="text-xs text-gray-500 dark:text-gray-400">Jabatan</p>
                      <p class="mt-1 text-sm font-medium text-gray-800 dark:text-gray-200">
                        {current_user.staff_profile.position || "Belum diisi"}
                      </p>
                    </div>

                    <div>
                      <p class="text-xs text-gray-500 dark:text-gray-400">Departemen</p>
                      <p class="mt-1 text-sm font-medium text-gray-800 dark:text-gray-200">
                        {current_user.staff_profile.department || "Belum diisi"}
                      </p>
                    </div>

                    <div>
                      <p class="text-xs text-gray-500 dark:text-gray-400">Nomor HP</p>
                      <p class="mt-1 text-sm font-medium text-gray-800 dark:text-gray-200">
                        {current_user.staff_profile.phone || "Belum diisi"}
                      </p>
                    </div>
                  <% end %>

                  <%= if is_nil(current_user.student_profile) and is_nil(current_user.staff_profile) do %>
                    <p class="col-span-full text-xs text-gray-500">
                      Informasi tambahan belum tersedia.
                    </p>
                  <% end %>

                </div>
              </div>
            </div>
          </main>
        </div>
      </div>


     <Layouts.modal_edit_profile_user
          current_user={@current_user}
          show_modal_edit_profile={@show_modal_edit_profile}
          profile_form={@profile_form}
        />
      <Layouts.flash_group flash={@flash} />
    """
  end
end

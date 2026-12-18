defmodule HelpdeskPtikWeb.Live.Admin.DetailUser do
  use HelpdeskPtikWeb, :live_view

  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtikWeb.Layouts

  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Helper.HelperTask

  @impl true
  def mount(%{"id" => id}, session, socket) do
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
              "admin" ->
                if connected?(socket) do
                  Phoenix.PubSub.subscribe(
                    HelpdeskPtik.PubSub,
                    "notifications:admin:#{current_user.id}"
                  )
                end
                  all_notifications_user = Helpdesk.get_all_notification_by_user(current_user.id)
                  notification_user = Helpdesk.get_notifications_by_user(current_user.id)
                  selected_user = Helpdesk.get_user_with_profiles(id)
                 {:ok,
                    socket
                    |> assign(:current_path, "/admin/users")
                    |> assign(:current_user, current_user)
                    |> assign(:selected_user, selected_user)
                    |> assign(:get_category_technician, Helpdesk.get_category_technician(selected_user.id))
                    |> assign(:sidebar_collapsed, false)
                    |> assign(:mobile_sidebar_open, false)
                    |> assign(:show_profile, false)
                    |> assign(:notifications, notification_user)
                    |> assign(:all_notifications_user, all_notifications_user)
                    |> assign(:show_notifications, false)
                    |> assign(:show_all_notifications, false)
                    |> assign(:show_modal_delete, false)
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
          title="Detail Pengguna"
          description="Informasi lengkap akun pengguna"
          current_user={@current_user}
          notifications={@notifications}
          show_notifications={@show_notifications}
          show_all_notifications={@show_all_notifications}
          all_notifications_user={@all_notifications_user}
          show_profile={@show_profile}
          sidebar_collapsed={@sidebar_collapsed}
          mobile_sidebar_open={@mobile_sidebar_open}
        />

        <main class="w-full min-w-0 flex-1 overflow-x-hidden px-4 py-3">

          <!-- Breadcrumb -->
          <div class="mb-4 flex flex-wrap items-center justify-between gap-3 px-2">
            <div class="flex flex-wrap items-center gap-2 text-xs text-gray-500 dark:text-gray-400">
              <.link
                navigate={~p"/admin/users"}
                class="transition hover:text-blue-600"
              >
                Kembali ke daftar pengguna
              </.link>

              <.icon name="hero-chevron-right" class="size-3"/>

              <span class="text-gray-800 dark:text-gray-200">
                Detail Pengguna
              </span>
            </div>
          </div>

          <div class="w-full rounded-md bg-white px-4 py-5 shadow-xs dark:bg-gray-800 sm:px-5">

            <div class="flex flex-col gap-4 border-b border-gray-100 pb-5 dark:border-gray-700 sm:flex-row sm:items-start sm:justify-between">

              <div class="flex min-w-0 items-center gap-3">
                <div class="flex size-12 shrink-0 items-center justify-center rounded-full bg-blue-50 text-blue-600 dark:bg-blue-950 dark:text-blue-400">
                  <.icon name="hero-user" class="size-6"/>
                </div>

                <div class="min-w-0">
                  <h2 class="truncate text-base font-semibold text-gray-900 dark:text-white">
                    {@selected_user.name}
                  </h2>

                  <p class="mt-1 break-all text-xs text-gray-500 dark:text-gray-400">
                    {@selected_user.email}
                  </p>
                </div>
              </div>

              <div class="flex flex-wrap items-center gap-2 sm:justify-end">

                <span class={[
                  "inline-flex items-center rounded-full px-3 py-1 text-xs font-medium",
                  case @selected_user.role do
                    "admin" -> "bg-purple-100 text-purple-700 dark:bg-purple-950 dark:text-purple-300"
                    "technician" -> "bg-blue-100 text-blue-700 dark:bg-blue-950 dark:text-blue-300"
                    "user" -> "bg-green-100 text-green-700 dark:bg-green-950 dark:text-green-300"
                    _ -> "bg-gray-100 text-gray-600 dark:bg-gray-700 dark:text-gray-300"
                  end
                ]}>
                  <%= case @selected_user.role do %>
                    <% "admin" -> %> Administrator
                    <% "technician" -> %> Teknisi
                    <% "user" -> %>
                      <%= if @selected_user.student_profile do %>
                        Mahasiswa
                      <% else %>
                        Pengguna
                      <% end %>
                    <% _ -> %> {@selected_user.role}
                  <% end %>
                </span>

                <span class={[
                  "inline-flex items-center gap-1.5 rounded-full px-3 py-1 text-xs font-medium",
                  if(@selected_user.confirmed_at,
                    do: "bg-green-100 text-green-700 dark:bg-green-950 dark:text-green-300",
                    else: "bg-yellow-100 text-yellow-700 dark:bg-yellow-950 dark:text-yellow-300"
                  )
                ]}>
                  <span class={[
                    "size-1.5 rounded-full",
                    if(@selected_user.confirmed_at, do: "bg-green-500", else: "bg-yellow-500")
                  ]}>
                  </span>

                  <%= if @selected_user.confirmed_at do %>
                    Aktif
                  <% else %>
                    Belum Terverifikasi
                  <% end %>
                </span>

              </div>
            </div>

            <div class="mt-5 grid grid-cols-1 gap-4 lg:grid-cols-2">
              <div class="min-w-0 rounded-md border border-gray-200 bg-gray-50 px-4 py-4 dark:border-gray-700 dark:bg-gray-900">

                <div class="flex items-center gap-2">
                  <.icon name="hero-user-circle" class="size-5 text-blue-500"/>
                  <h3 class="text-sm font-semibold text-gray-800 dark:text-white">
                    Informasi Akun
                  </h3>
                </div>

                <div class="mt-4 overflow-x-auto">
                  <table class="w-full text-left text-xs">
                    <tbody class="divide-y divide-gray-200 dark:divide-gray-700">

                      <tr>
                        <th class="w-1/3 py-3 pr-3 font-semibold text-gray-700 dark:text-gray-200">
                          Nama Lengkap
                        </th>
                        <td class="wrap-break-word py-3 text-gray-600 dark:text-gray-300">
                          {@selected_user.name}
                        </td>
                      </tr>

                      <tr>
                        <th class="py-3 pr-3 font-semibold text-gray-700 dark:text-gray-200">
                          Email
                        </th>
                        <td class="break-all py-3 text-gray-600 dark:text-gray-300">
                          {@selected_user.email}
                        </td>
                      </tr>

                      <tr>
                        <th class="py-3 pr-3 font-semibold text-gray-700 dark:text-gray-200">
                          Role
                        </th>
                        <td class="py-3 text-gray-600 dark:text-gray-300">
                          <%= case @selected_user.role do %>
                            <% "admin" -> %> Administrator
                            <% "technician" -> %> Teknisi
                            <% "user" -> %> Pengguna
                            <% _ -> %> {@selected_user.role}
                          <% end %>
                        </td>
                      </tr>

                      <tr>
                        <th class="py-3 pr-3 font-semibold text-gray-700 dark:text-gray-200">
                          Status Akun
                        </th>
                        <td class="py-3 text-gray-600 dark:text-gray-300">
                          <%= if @selected_user.confirmed_at do %>
                            Terverifikasi
                          <% else %>
                            Belum Terverifikasi
                          <% end %>
                        </td>
                      </tr>

                      <tr>
                        <th class="py-3 pr-3 font-semibold text-gray-700 dark:text-gray-200">
                          Tanggal Dibuat
                        </th>
                        <td class="py-3 text-gray-600 dark:text-gray-300">
                          <% {tanggal, jam} = HelperTask.convert_utc_datetime(@selected_user.inserted_at) %>
                          <%= "#{tanggal}, #{jam} WIB" %>
                        </td>
                      </tr>

                    </tbody>
                  </table>
                </div>
              </div>
              <div class="min-w-0 rounded-md border border-gray-200 bg-gray-50 px-4 py-4 dark:border-gray-700 dark:bg-gray-900">

                <div class="flex items-center gap-2">
                  <.icon name="hero-identification" class="size-5 text-blue-500"/>
                  <h3 class="text-sm font-semibold text-gray-800 dark:text-white">
                    Informasi Profil
                  </h3>
                </div>

                <div class="mt-4">

                  <%= if @selected_user.student_profile do %>
                    <div class="mb-4 flex items-center gap-2">
                      <span class="rounded-md bg-green-100 p-2 text-green-600 dark:bg-green-950 dark:text-green-400">
                        <.icon name="hero-academic-cap" class="size-5"/>
                      </span>

                      <div>
                        <p class="text-xs font-semibold text-gray-800 dark:text-white">
                          Profil Mahasiswa
                        </p>
                        <p class="text-[11px] text-gray-500 dark:text-gray-400">
                          Informasi akademik mahasiswa
                        </p>
                      </div>
                    </div>

                    <table class="w-full text-left text-xs">
                      <tbody class="divide-y divide-gray-200 dark:divide-gray-700">

                        <tr>
                          <th class="w-1/3 py-3 pr-3 font-semibold text-gray-700 dark:text-gray-200">
                            NIM
                          </th>
                          <td class="wrap-break-word py-3 text-gray-600 dark:text-gray-300">
                            {@selected_user.student_profile.nim || "-"}
                          </td>
                        </tr>

                        <tr>
                          <th class="py-3 pr-3 font-semibold text-gray-700 dark:text-gray-200">
                            Fakultas
                          </th>
                          <td class="wrap-break-word py-3 text-gray-600 dark:text-gray-300">
                            {@selected_user.student_profile.faculty || "-"}
                          </td>
                        </tr>

                        <tr>
                          <th class="py-3 pr-3 font-semibold text-gray-700 dark:text-gray-200">
                            Program Studi
                          </th>
                          <td class="wrap-break-word py-3 text-gray-600 dark:text-gray-300">
                            {@selected_user.student_profile.study_program || "-"}
                          </td>
                        </tr>

                        <tr>
                          <th class="py-3 pr-3 font-semibold text-gray-700 dark:text-gray-200">
                            Angkatan
                          </th>
                          <td class="wrap-break-word py-3 text-gray-600 dark:text-gray-300">
                            {@selected_user.student_profile.academic_year || "-"}
                          </td>
                        </tr>

                        <tr>
                          <th class="py-3 pr-3 font-semibold text-gray-700 dark:text-gray-200">
                            Nomor Telepon
                          </th>
                          <td class="py-3 text-gray-600 dark:text-gray-300">
                            {@selected_user.student_profile.phone || "-"}
                          </td>
                        </tr>

                      </tbody>
                    </table>

                  <!-- Staff Profile -->
                  <% else %>
                    <%= if @selected_user.staff_profile do %>
                    <div class="mb-4 flex items-center gap-2">
                      <span class="rounded-md bg-blue-100 p-2 text-blue-600 dark:bg-blue-950 dark:text-blue-400">
                        <.icon name="hero-briefcase" class="size-5"/>
                      </span>

                      <div>
                        <p class="text-xs font-semibold text-gray-800 dark:text-white">
                          Profil Dosen / Staff
                        </p>
                        <p class="text-[11px] text-gray-500 dark:text-gray-400">
                          Informasi kepegawaian
                        </p>
                      </div>
                    </div>

                    <table class="w-full text-left text-xs">
                      <tbody class="divide-y divide-gray-200 dark:divide-gray-700">

                        <tr>
                          <th class="w-1/3 py-3 pr-3 font-semibold text-gray-700 dark:text-gray-200">
                            NIP
                          </th>
                          <td class="wrap-break-word py-3 text-gray-600 dark:text-gray-300">
                            {@selected_user.staff_profile.nip || "-"}
                          </td>
                        </tr>

                        <tr>
                          <th class="py-3 pr-3 font-semibold text-gray-700 dark:text-gray-200">
                            NIDN
                          </th>
                          <td class="wrap-break-word py-3 text-gray-600 dark:text-gray-300">
                            {@selected_user.staff_profile.nidn || "-"}
                          </td>
                        </tr>

                        <tr>
                          <th class="py-3 pr-3 font-semibold text-gray-700 dark:text-gray-200">
                            Jabatan
                          </th>
                          <td class="wrap-break-word py-3 text-gray-600 dark:text-gray-300">
                            {@selected_user.staff_profile.position || "-"}
                          </td>
                        </tr>

                        <tr>
                          <th class="py-3 pr-3 font-semibold text-gray-700 dark:text-gray-200">
                            Unit / Departemen
                          </th>
                          <td class="wrap-break-word py-3 text-gray-600 dark:text-gray-300">
                            {@selected_user.staff_profile.department || "-"}
                          </td>
                        </tr>

                        <tr>
                          <th class="py-3 pr-3 font-semibold text-gray-700 dark:text-gray-200">
                            Nomor Telepon
                          </th>
                          <td class="py-3 text-gray-600 dark:text-gray-300">
                            {@selected_user.staff_profile.phone || "-"}
                          </td>
                        </tr>

                        <tr>
                          <th class="py-3 pr-3 font-semibold text-gray-700 dark:text-gray-200">
                            Keahlian
                          </th>
                          <td class="py-3 text-gray-600 dark:text-gray-300">
                            {if @get_category_technician != [] do
                              Enum.map_join(@get_category_technician, ", ", & &1.category_name)
                            else
                              "-"
                            end}
                          </td>
                        </tr>

                      </tbody>
                    </table>

                  <% else %>
                    <div class="flex min-h-48 flex-col items-center justify-center gap-3 text-center">
                      <div class="flex size-12 items-center justify-center rounded-full bg-gray-100 dark:bg-gray-800">
                        <.icon name="hero-identification" class="size-6 text-gray-400"/>
                      </div>

                      <div>
                        <p class="text-xs font-semibold text-gray-700 dark:text-gray-200">
                          Profil Tambahan Tidak Tersedia
                        </p>
                        <p class="mt-1 max-w-xs text-xs text-gray-500 dark:text-gray-400">
                          Pengguna ini tidak memiliki data profil mahasiswa maupun staff.
                        </p>
                      </div>
                    </div>
                  <% end %>
                <% end %>

                </div>
              </div>

            </div>


            <div class="mt-4 rounded-md border border-gray-200 bg-gray-50 px-4 py-4 dark:border-gray-700 dark:bg-gray-900">

              <div class="flex items-center gap-2">
                <.icon name="hero-shield-check" class="size-5 text-green-500"/>
                <h3 class="text-sm font-semibold text-gray-800 dark:text-white">
                  Informasi Verifikasi
                </h3>
              </div>

              <div class="mt-4 grid grid-cols-1 gap-3 sm:grid-cols-2">

                <div class="flex items-start gap-3 rounded-md border border-gray-200 bg-white p-3 dark:border-gray-700 dark:bg-gray-800">
                  <div class={[
                    "flex size-8 shrink-0 items-center justify-center rounded-full",
                    if(@selected_user.confirmed_at,
                      do: "bg-green-100 text-green-600 dark:bg-green-950 dark:text-green-400",
                      else: "bg-yellow-100 text-yellow-600 dark:bg-yellow-950 dark:text-yellow-400"
                    )
                  ]}>
                    <.icon
                      name={if @selected_user.confirmed_at, do: "hero-check", else: "hero-clock"}
                      class="size-4"
                    />
                  </div>

                  <div>
                    <p class="text-xs font-semibold text-gray-800 dark:text-white">
                      Verifikasi Email
                    </p>
                    <p class="mt-1 text-[11px] text-gray-500 dark:text-gray-400">
                      <%= if @selected_user.confirmed_at do %>
                        Email telah berhasil diverifikasi.
                      <% else %>
                        Email belum dikonfirmasi.
                      <% end %>
                    </p>
                  </div>
                </div>

                <div class="flex items-start gap-3 rounded-md border border-gray-200 bg-white p-3 dark:border-gray-700 dark:bg-gray-800">
                  <div class="flex size-8 shrink-0 items-center justify-center rounded-full bg-blue-100 text-blue-600 dark:bg-blue-950 dark:text-blue-400">
                    <.icon name="hero-user-group" class="size-4"/>
                  </div>

                  <div>
                    <p class="text-xs font-semibold text-gray-800 dark:text-white">
                      Jenis Pengguna
                    </p>
                    <p class="mt-1 text-[11px] text-gray-500 dark:text-gray-400">
                      <%= cond do %>
                        <% @selected_user.student_profile -> %>
                          Pengguna terdaftar sebagai mahasiswa.
                        <% @selected_user.staff_profile -> %>
                          Pengguna terdaftar sebagai dosen atau staff.
                        <% @selected_user.role == "admin" -> %>
                          Pengguna memiliki hak akses administrator.
                        <% true -> %>
                          Tidak terdapat informasi profil tambahan.
                      <% end %>
                    </p>
                  </div>
                </div>

              </div>
            </div>

          </div>
        </main>
      </div>
    </div>

    <Layouts.flash_group flash={@flash} />
     <Layouts.modal_delete show_modal_delete={@show_modal_delete} />
    """
  end

end

defmodule HelpdeskPtikWeb.Live.Admin.DetailTicket do
  use HelpdeskPtikWeb, :live_view

  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtikWeb.Helper.Style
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
                 {:ok,
                    socket
                    |> assign(:current_path, "/admin/tickets")
                    |> assign(:ticket, Helpdesk.get_ticket_for_admin(id))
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
    <div class="flex min-h-screen bg-gray-50 text-gray-900 dark:bg-gray-900 dark:text-white font-poppins">

      <Layouts.sidebar_admin
        current_user={@current_scope.user}
        current_path={@current_path}
        sidebar_collapsed={@sidebar_collapsed}
        mobile_sidebar_open={@mobile_sidebar_open}
      />

      <div class={[
        "flex min-h-screen min-w-0 flex-1 flex-col transition-[margin] duration-300",
        @sidebar_collapsed && "lg:ml-16",
        !@sidebar_collapsed && "lg:ml-60"
      ]}>

        <Layouts.navbar
          title="Detail Tiket"
          description="Informasi lengkap tiket Helpdesk"
          current_user={@current_scope.user}
          notifications={[]}
          all_notifications_user={@all_notifications_user}
          show_notifications={false}
          show_all_notifications={false}
          show_profile={@show_profile}
          sidebar_collapsed={@sidebar_collapsed}
          mobile_sidebar_open={@mobile_sidebar_open}
        />

        <main class="min-w-0 flex-1 overflow-y-auto px-4 py-5 sm:px-6 lg:px-8">

          <!-- Breadcrumb -->
          <div class="mb-5 flex flex-wrap items-center justify-between gap-3">

            <div>
              <div class="mb-2 flex items-center gap-2 text-xs text-gray-500 dark:text-gray-400">
                <.link navigate={~p"/admin/tickets"} class="hover:text-blue-600">
                  Manajemen Tiket
                </.link>
                <.icon name="hero-chevron-right" class="size-3"/>
                <span class="text-gray-800 dark:text-gray-200">
                  Detail Tiket
                </span>
              </div>

              <h2 class="text-lg font-semibold text-gray-900 dark:text-white">
                Detail Tiket
              </h2>

              <p class="mt-1 text-xs text-gray-500 dark:text-gray-400">
                Informasi dan rincian tiket yang dilaporkan pengguna.
              </p>
            </div>

          </div>

          <!-- Ticket Header -->
          <div class="mb-5 rounded-xl border border-gray-200 bg-white p-5 shadow-sm dark:border-gray-800 dark:bg-gray-950">

            <div class="flex flex-col justify-between gap-4 sm:flex-row sm:items-start">

              <div class="min-w-0">
                <div class="mb-2 flex flex-wrap items-center gap-2">
                  <span class="font-mono text-xs text-gray-500 dark:text-gray-400">
                    {@ticket.ticket_number}
                  </span>

                  <span class={[
                    "rounded-full px-2.5 py-1 text-xs font-medium",
                    Style.color_status_registration(@ticket.status)
                  ]}>
                    <%= case @ticket.status do %>
                        <% "open" -> %> Open
                        <% "on_progress" -> %> Diproses
                        <% "done" -> %> Selesai
                        <% _ -> %> -
                      <% end %>
                  </span>
                </div>

                <h1 class="text-xl font-semibold text-gray-900 dark:text-white">
                  {@ticket.title}
                </h1>

                <p class="mt-2 text-xs text-gray-500 dark:text-gray-400">
                  <% {tanggal, jam} = HelperTask.convert_utc_datetime(@ticket.inserted_at) %>
                  Dibuat pada {tanggal}, {jam} WIB
                </p>
              </div>

              <span class={[
                "inline-flex w-fit items-center rounded-full px-3 py-1.5 text-xs font-semibold",
                Style.color_priority(@ticket.priority)
              ]}>
                Prioritas
                <%= case @ticket.priority do %>
                  <% "high" -> %> Tinggi
                  <% "medium" -> %> Sedang
                  <% "low" -> %> Rendah
                  <% "urgent" -> %> Penting
                  <% _ -> %> -
                <% end %>
              </span>

            </div>
          </div>

          <div class="grid grid-cols-1 gap-5 lg:grid-cols-3">
            <div class="space-y-5 lg:col-span-2">

              <section class="rounded-xl border border-gray-200 bg-white p-5 shadow-sm dark:border-gray-800 dark:bg-gray-950">

                <h3 class="mb-4 flex items-center gap-2 text-sm font-semibold">
                  <.icon name="hero-document-text" class="size-5 text-blue-500"/>
                  Deskripsi Permasalahan
                </h3>

                <div class="rounded-lg bg-gray-50 px-4 py-1 dark:bg-gray-900">
                  <p class="whitespace-pre-line text-sm leading-7 text-gray-600 dark:text-gray-300">
                    {if @ticket.description in [nil, ""], do: "Tidak ada deskripsi.", else: @ticket.description}
                  </p>
                </div>

              </section>

              <section class="rounded-xl border border-gray-200 bg-white p-5 shadow-sm dark:border-gray-800 dark:bg-gray-950">

                <h3 class="mb-4 flex items-center gap-2 text-sm font-semibold">
                  <.icon name="hero-clipboard-document-list" class="size-5 text-blue-500"/>
                  Informasi Tiket
                </h3>

                <div class="grid grid-cols-1 gap-5 sm:grid-cols-2">

                  <div>
                    <p class="mb-1 text-xs text-gray-400">Kategori</p>
                    <p class="text-sm font-medium text-gray-700 dark:text-gray-200">
                      {@ticket.category_name || "-"}
                    </p>
                  </div>

                  <div>
                    <p class="mb-1 text-xs text-gray-400">Prioritas</p>
                    <p class="text-sm font-medium text-gray-700 dark:text-gray-200">
                      <%= case @ticket.priority do %>
                        <% "high" -> %> Tinggi
                        <% "medium" -> %> Sedang
                        <% "low" -> %> Rendah
                        <% "urgent" -> %> Penting
                        <% _ -> %> -
                      <% end %>
                    </p>
                  </div>

                  <div>
                    <p class="mb-1 text-xs text-gray-400">Status Tiket</p>
                    <p class="text-sm font-medium text-gray-700 dark:text-gray-200">
                      <%= case @ticket.status do %>
                        <% "open" -> %> Open
                        <% "on_progress" -> %> Diproses
                        <% "done" -> %> Selesai
                        <% _ -> %> -
                      <% end %>
                    </p>
                  </div>

                  <div>
                    <p class="mb-1 text-xs text-gray-400">Terakhir Diperbarui</p>
                    <p class="text-sm font-medium text-gray-700 dark:text-gray-200">
                      <% {tanggal, jam} = HelperTask.convert_utc_datetime(@ticket.updated_at) %>
                      {tanggal}, {jam} WIB
                    </p>
                  </div>

                </div>

              </section>

              <%= if @ticket.status == "done" do %>
                <section class="rounded-xl border border-green-200 bg-white p-5 shadow-sm dark:border-green-900 dark:bg-gray-950">

                  <h3 class="mb-4 flex items-center gap-2 text-sm font-semibold">
                    <.icon name="hero-check-circle" class="size-5 text-green-500"/>
                    Informasi Penyelesaian
                  </h3>

                  <p class="mb-2 text-xs text-gray-400">
                    Ringkasan Penyelesaian
                  </p>

                  <p class="whitespace-pre-line text-sm leading-7 text-gray-600 dark:text-gray-300">
                    {if @ticket.resolution_summary in [nil, ""], do: "Tidak ada ringkasan penyelesaian.", else: @ticket.resolution_summary}
                  </p>

                  <div class="mt-4 border-t border-gray-100 pt-4 dark:border-gray-800">
                    <p class="text-xs text-gray-400">Tanggal Penyelesaian</p>
                    <p class="mt-1 text-sm font-medium text-gray-700 dark:text-gray-200">
                      <% {tanggal, jam} = HelperTask.convert_utc_datetime(@ticket.inserted_at) %>
                      {tanggal}, {jam} WIB
                    </p>
                  </div>

                </section>
              <% end %>

            </div>
            <div class="space-y-5">

              <section class="rounded-xl border border-gray-200 bg-white p-5 shadow-sm dark:border-gray-800 dark:bg-gray-950">

                <h3 class="mb-4 flex items-center gap-2 text-sm font-semibold">
                  <.icon name="hero-user" class="size-5 text-blue-500"/>
                  Informasi Pelapor
                </h3>

                <div class="flex items-center gap-3">
                  <div class="flex size-11 shrink-0 items-center justify-center rounded-full bg-blue-100 text-blue-600 dark:bg-blue-950 dark:text-blue-400">
                    <.icon name="hero-user" class="size-5"/>
                  </div>

                  <div class="min-w-0">
                    <p class="truncate text-sm font-semibold text-gray-800 dark:text-white">
                      {@ticket.name_user || "Tidak diketahui"}
                    </p>
                    <p class="truncate text-xs text-gray-500 dark:text-gray-400">
                      {@ticket.email_user || "-"}
                    </p>
                  </div>
                </div>

              </section>

              <section class="rounded-xl border border-gray-200 bg-white p-5 shadow-sm dark:border-gray-800 dark:bg-gray-950">

                <h3 class="mb-4 flex items-center gap-2 text-sm font-semibold">
                  <.icon name="hero-wrench-screwdriver" class="size-5 text-blue-500"/>
                  Teknisi Penanggung Jawab
                </h3>

                <%= if @ticket.name_technician do %>
                  <div class="flex items-center gap-3">
                    <div class="flex size-11 shrink-0 items-center justify-center rounded-full bg-purple-100 text-purple-600 dark:bg-purple-950 dark:text-purple-400">
                      <.icon name="hero-user" class="size-5"/>
                    </div>

                    <div class="min-w-0">
                      <p class="truncate text-sm font-semibold text-gray-800 dark:text-white">
                        {@ticket.name_technician}
                      </p>
                      <p class="text-xs text-gray-500 dark:text-gray-400">
                        Teknisi
                      </p>
                    </div>
                  </div>
                <% else %>
                  <div class="rounded-lg bg-gray-50 p-3 text-center dark:bg-gray-900">
                    <p class="text-xs text-gray-500 dark:text-gray-400">
                      Belum ada teknisi yang ditugaskan.
                    </p>
                  </div>
                <% end %>

              </section>


              <section class="rounded-xl border border-gray-200 bg-white p-5 shadow-sm dark:border-gray-800 dark:bg-gray-950">

                <h3 class="mb-4 flex items-center gap-2 text-sm font-semibold">
                  <.icon name="hero-clock" class="size-5 text-blue-500"/>
                  Informasi Waktu
                </h3>

                <div class="space-y-4">

                  <div>
                    <p class="text-xs text-gray-400">Dibuat</p>
                    <p class="mt-1 text-sm text-gray-700 dark:text-gray-200">
                    <% {tanggal, jam} = HelperTask.convert_utc_datetime(@ticket.inserted_at) %>
                      {tanggal}, {jam} WIB
                    </p>
                  </div>

                  <div>
                    <p class="text-xs text-gray-400">Respons Pertama</p>
                    <p class="mt-1 text-sm text-gray-700 dark:text-gray-200">
                    <%= if @ticket.first_response_at do %>
                      <% {tanggal, jam} = HelperTask.convert_utc_datetime(@ticket.first_response_at) %>
                      <%= "#{tanggal}, #{jam} WIB" %>
                    <% else %>
                      Belum di response teknisi.
                    <% end %>
                    </p>
                  </div>

                  <div>
                    <p class="text-xs text-gray-400">Diselesaikan</p>
                    <p class="mt-1 text-sm text-gray-700 dark:text-gray-200">
                      <%= if @ticket.resolved_at do %>
                        <% {tanggal, jam} = HelperTask.convert_utc_datetime(@ticket.resolved_at) %>
                          <%= "#{tanggal}, #{jam} WIB" %>
                        <% else %>
                          Belum di selesaikan teknisi.
                        <% end %>
                    </p>
                  </div>

                </div>

              </section>

            </div>
          </div>

        </main>
      </div>
    </div>

    <Layouts.flash_group flash={@flash}/>
     <Layouts.modal_delete show_modal_delete={@show_modal_delete} />
    """
  end
end

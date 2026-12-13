defmodule HelpdeskPtikWeb.Live.Technician.TicketLive.CreateNewTicket do
  use HelpdeskPtikWeb, :live_view

  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtik.Gallery.Minio
  alias HelpdeskPtikWeb.Helper.HelperTask
  alias HelpdeskPtik.Mailer
  alias HelpdeskPtik.Helpdesk.Email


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

          case current_user.role do
            "technician" ->
            notification_user = Helpdesk.get_notifications_by_user(current_user.id)
            all_notifications_user = Helpdesk.get_all_notification_by_user(current_user.id)

            # subscribe pubsub notifications
            if connected?(socket) do
                Phoenix.PubSub.subscribe(HelpdeskPtik.PubSub, "notifications:technician:#{current_user.id}")
            end

            {:ok,
            socket
            |> assign(:current_user, current_user)
            |> assign(:form_params, %{})
            |> assign(:notifications, notification_user)
            |> assign(:all_notifications_user, all_notifications_user)
            |> assign(:show_notifications, false)
            |> assign(:show_all_notifications, false)
            |> assign(:show_modal_delete, false)
            |> assign(:delete_notification_id, nil)
            |> assign(:sidebar_collapsed, false)
            |> assign(:mobile_sidebar_open, false)
            |> assign(:search_user, "")
            |> assign(:search_results, [])
            |> assign(:selected_user, nil)
            |> assign(:detail_selected_user, nil)
            |> assign(:user_search_error, nil)
            |> assign(:show_profile, false)
            |> allow_upload(:attachments,
              accept: ~w(.jpg .jpeg .png .pdf .doc .docx),
              max_entries: 5,
              max_file_size: 10_000_000,
              auto_upload: true
          )}
        end
      end
    end

  @impl true
  def handle_event("search-user", %{"value" => value}, socket) do
    query = String.trim(value)

    socket =
      socket
        |> assign(:search_user, query)
        |> assign(:selected_user, nil)
        |> assign(:search_results, [])
        |> assign(:user_search_error, nil)
    cond do
      query == "" ->
        {:noreply, socket}
      true ->
        all_users = Helpdesk.get_all_users()
        users = Helpdesk.filter_users(all_users, query)
        {:noreply,
          socket
          |> assign(:search_results, users)
          |> assign(
            :user_search_error,
            if(users == [], do: "Pengguna tidak ditemukan.", else: nil)
          )}

    end
  end

  @impl true
  def handle_event("select-user", %{"id" => id}, socket) do
    case Helpdesk.get_user(id) do
      nil ->
      {:noreply,
       socket
       |> assign(:selected_user, nil)
       |> put_flash(:error, "Pengguna tidak ditemukan.")}

      user ->
        user_profile = Helpdesk.get_student_profile(user.id)
        {:noreply,
        socket
        |> assign(:selected_user, user)
        |> assign(:detail_selected_user, user_profile)
        |> assign(:search_results, [])
        |> assign(:search_user, user.name)}
      end
  end

  @impl true
  def handle_event("clear-selected-user", _, socket) do
    {:noreply,
      socket
        |> assign(:search_user, "")
        |> assign(:search_results, [])
        |> assign(:selected_user, nil)
        |> assign(:user_search_error, nil)
    }
  end

  def handle_event("update-search-user", %{"search_user" => query}, socket) do
    {:noreply, assign(socket, :search_user, query)}
  end

  @impl true
  def handle_event("toggle-sidebar", _params, socket) do
    {:noreply,
      update(socket, :sidebar_collapsed, fn collapsed ->
        not collapsed
      end)
    }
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

    # event validate form
    @impl true
    def handle_event("validate", params, socket) do
      IO.inspect(params, label: "=== VALIDATE PARAMS ===")

      {:noreply, assign(socket, :form_params, params)}
    end

    # event create ticket

  @impl true
  def handle_event("create_ticket", params, socket) do
    selected_user = socket.assigns.selected_user
    entries = socket.assigns.uploads.attachments.entries

    cond do
      is_nil(selected_user) ->
        {:noreply,
        socket
        |> put_flash(:error, "Silakan pilih pengguna yang melaporkan kendala.")}

      Enum.any?(entries, fn entry -> not entry.done? end) ->
        {:noreply,
        socket
        |> put_flash(:error, "Mohon tunggu sampai seluruh file selesai diunggah.")}

      true ->
        user_id = selected_user.id

        all_technician_id =
          Helpdesk.get_technicians_by_category(params["category_id"])

        case all_technician_id do
          [] ->
            {:noreply,
            socket
            |> put_flash(:error, "Belum ada teknisi dalam kategori yang dipilih.")}

          technicians ->
            technician_id = Enum.random(technicians).technician_id

            ticket_params =
              params
              |> Map.put("title", String.trim(params["title"]))
              |> Map.put("description", String.trim(params["description"]))
              |> Map.put("user_id", user_id)
              |> Map.put("technician_id", technician_id)

            case Helpdesk.create_ticket(ticket_params) do
              {:ok, ticket} ->

                  consume_uploaded_entries(
                    socket,
                    :attachments,
                    fn %{path: path}, entry ->

                      extension = Path.extname(entry.client_name)
                      filename = "#{Ecto.UUID.generate()}#{extension}"

                      object_key =
                        "tickets/#{ticket.id}/attachment/#{filename}"

                      case Minio.upload(path, object_key) do
                        {:ok, _response} ->

                          attachment_params = %{
                            filename: entry.client_name,
                            object_key: object_key,
                            mine_type: entry.client_type,
                            size: entry.client_size
                          }

                          case Helpdesk.insert_attachment(
                                ticket.id,
                                attachment_params
                              ) do
                            {:ok, attachment} ->
                              {:ok, attachment}

                            {:error, changeset} ->
                              IO.inspect(
                                changeset,
                                label: "GAGAL MENYIMPAN METADATA ATTACHMENT"
                              )

                              {:postpone, changeset}
                          end

                        {:error, reason} ->
                          IO.inspect(reason, label: "GAGAL UPLOAD KE MINIO"
                          )

                          {:postpone, reason}
                      end
                    end
                  )

                Mailer.deliver(Email.ticket_created(ticket))

                notif_data = %{
                  type: "Tiket Dibuat",
                  ticket_id: ticket.id,
                  message: "Tiket baru berhasil dibuat -  #{ticket.ticket_number}"
                }

                case Helpdesk.insert_notifications(
                      notif_data,
                      technician_id
                    ) do
                  {:ok, notif_ticket} ->
                    Phoenix.PubSub.broadcast(
                      HelpdeskPtik.PubSub,
                      HelperTask.notifications_technician(technician_id),
                      {:notifications, notif_ticket}
                    )

                  {:error, changeset} ->
                    IO.inspect(
                      changeset,
                      label: "GAGAL MENYIMPAN NOTIFIKASI"
                    )
                end


                new_ticket = Helpdesk.list_ticket_technician(ticket.id)

                Phoenix.PubSub.broadcast(
                  HelpdeskPtik.PubSub,
                  "technician:#{technician_id}",
                  {:ticket_created, new_ticket}
                )

                {:noreply,
                socket
                |> assign(:selected_user, nil)
                |> assign(:search_user, "")
                |> assign(:search_results, [])
                |> assign(:form_params, %{})
                |> put_flash(:info, "Ticket berhasil dibuat!")}

              {:error, changeset} ->
                {:noreply,
                socket
                |> assign(:form, to_form(changeset))
                |> put_flash(:error, "Gagal membuat ticket. Periksa masukan.")}
            end
        end
    end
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
  def handle_event("cancel-upload", %{"ref" => ref}, socket) do
    {:noreply, cancel_upload(socket, :attachments, ref)}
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
  def handle_params(_params, uri, socket) do
    {:noreply,
      socket
        |> assign(:current_path, URI.parse(uri).path)}
  end

    @impl true
    def render(assigns) do
      ~H"""
        <div class="flex min-h-screen bg-blue-50/40 text-gray-900 dark:bg-gray-900 dark:text-white font-poppins">
          <Layouts.sidebar current_user={@current_user} current_path={@current_path}  sidebar_collapsed={@sidebar_collapsed}
          mobile_sidebar_open={@mobile_sidebar_open}/>
          <div class={[
            "flex min-h-screen min-w-0 flex-1 flex-col",
            "transition-[margin] duration-300 ease-in-out",
            @sidebar_collapsed && "lg:ml-16",
            !@sidebar_collapsed && "lg:ml-60"
          ]}>
            <Layouts.navbar title="Buat Tiket Baru"
            description="Buat ticket bantuan baru untuk pengguna."
            current_user={@current_user} notifications={@notifications}
            show_notifications={@show_notifications} show_all_notifications={@show_all_notifications} all_notifications_user={@all_notifications_user}
            sidebar_collapsed={@sidebar_collapsed} mobile_sidebar_open={@mobile_sidebar_open} show_profile={@show_profile} />

           <main class="flex-1 min-w-0 w-full overflow-x-hidden p-4">

             <!-- Breadcrumb -->
              <div class="mb-1">
                <.link
                  navigate={~p"/technician/tickets"}
                  class="text-sm text-gray-500 hover:text-gray-700 dark:text-gray-400"
                >
                  Tickets
                </.link>

                <.icon
                  name="hero-chevron-right"
                  class="size-4 text-gray-400"
                />

                <.link
                  navigate={~p"/tickets/new"}
                  class="text-sm font-semibold text-gray-950 hover:text-gray-700 dark:text-gray-400"
                >
                  Buat Ticket Baru
                </.link>
              </div>

              <div class="mb-3 flex items-center justify-between">
                <div>
                  <p class="text-lg font-semibold text-gray-900 dark:text-white">
                    Buat Ticket Baru
                  </p>

                  <p class="mt-1 text-sm text-gray-500 dark:text-gray-400">
                    Catat keluhan pengguna yang datang langsung ke UPT TIK.
                  </p>
                </div>
              </div>

              <!-- Form create -->
              <div class="grid grid-cols-1 sm:grid-cols-3 gap-4 p-2">
                <div class="w-full sm:col-span-2" id="form-new-ticket">
                  <form phx-submit="create_ticket" name="form-new-ticket" phx-change="validate">
                    <div class="w-full border border-gray-200 bg-white p-3 shadow-sm dark:border-gray-800 dark:bg-gray-900
                      rounded-xl">

                        <div class="flex flex-col gap-2">
                          <div class="w-full min-w-0 flex gap-3 items-start">
                            <div class="rounded-full w-fit h-fit bg-blue-600 text-white text-sm px-3 py-1 shrink-0">
                              <span>1</span>
                            </div>
                            <div class="flex flex-col">
                              <span class="text-sm font-semibold">Informasi Pelapor</span>
                              <span class="text-xs">Cari dan pilih pengguna yang melaporkan kendala.</span>
                            </div>
                          </div>
                          <div class="flex gap-2">
                            <div class="relative flex-1 w-full min-w-0">
                              <.icon
                                name="hero-magnifying-glass"
                                class="pointer-events-none absolute left-3 top-1/2
                                      size-4 -translate-y-1/2 text-gray-400"
                              />

                              <input
                                type="text"
                                name="search_user"
                                value={@search_user}
                                phx-keyup="search-user"
                                phx-debounce="400"
                                class="h-8 w-full rounded-lg border border-gray-200
                                      bg-white px-9 text-xs text-gray-700 outline-none
                                      placeholder:text-gray-400 focus:border-blue-500
                                      dark:bg-gray-800 dark:text-white dark:border-gray-700
                                      focus:ring-2 focus:ring-blue-500/20"
                                placeholder="Masukkan NIM atau email pengguna..."
                                autocomplete="off"
                              />

                              <%= if @search_user != "" do %>
                                <button
                                  type="button"
                                  phx-click="clear-selected-user"
                                  class="absolute right-3 top-1/2 -translate-y-1/2
                                        text-gray-400 hover:text-gray-600"
                                >
                                  <.icon name="hero-x-mark" class="size-4" />
                                </button>
                              <% end %>
                            </div>
                            <%= if @search_results != [] do %>
                              <div class="absolute mt-9 overflow-hidden rounded-lg border
                                border-gray-200 bg-white shadow-sm min-w-lg dark:bg-gray-800 dark:text-white
                                dark:border-gray-700 z-10">

                                <%= for user <- @search_results do %>
                                  <button
                                    type="button"
                                    phx-click="select-user"
                                    phx-value-id={user.id}
                                    class="flex w-full items-center gap-3 p-3 text-left
                                    transition hover:bg-blue-50 dark:hover:bg-gray-700"
                                  >
                                    <div class="rounded-full size-8 bg-blue-400 text-white
                                      shadow flex items-end min-w-0 justify-center">
                                      <.icon name="hero-user-solid" class="size-7" />
                                    </div>

                                    <div class="min-w-0 flex-1">
                                      <p class="truncate text-sm font-semibold text-gray-800 dark:text-white">
                                        {user.name}
                                      </p>

                                      <p class="truncate text-xs text-gray-500 dark:text-white">
                                        {user.email}
                                      </p>
                                    </div>

                                    <.icon
                                      name="hero-chevron-right"
                                      class="size-4 text-gray-400"
                                    />
                                  </button>
                                <% end %>
                              </div>
                            <% end %>
                          </div>

                          <%= if(@selected_user != nil) do %>
                          <div class="relative flex items-center justify-between px-6 py-2 bg-blue-100 rounded-lg
                            border border-blue-300 flex-col sm:flex-col lg:flex-row gap-2 dark:bg-gray-800 dark:border-gray-400">
                            <div class="flex gap-3">
                              <div class="rounded-full size-8 bg-blue-400 text-white
                                shadow flex items-end min-w-0 justify-center">
                                <.icon name="hero-user-solid" class="size-7" />
                              </div>

                              <div class="flex flex-col text-xs">
                                <span class="font-semibold"><%= @selected_user.name %></span>
                                <span>NIM. {@detail_selected_user.nim || "-"} - Mahasiswa {@detail_selected_user.study_program || "-"}</span>
                              </div>
                            </div>

                            <div class="h-full w-full min-w-0 flex items-end justify-end sm:w-full lg:w-auto
                              lg:items-center lg:justify-center">
                              <div class="text-[10px] bg-green-50 text-green-700 w-fit h-fit rounded-full p-1
                                border border-green-700">
                                <.icon name="hero-check-circle-solid" class="size-4" />
                                <span>Pengguna Ditemukan</span>
                              </div>
                            </div>

                            <button
                                  type="button"
                                  phx-click="clear-selected-user"
                                  class="absolute right-1 top-3 -translate-y-1/2
                                        text-gray-400 hover:text-gray-600"
                                >
                                  <.icon name="hero-x-mark" class="size-4" />
                            </button>
                          </div>
                          <% end %>
                          <%= if @user_search_error do %>
                              <p class="mt-2 text-xs text-red-500">
                                {@user_search_error}
                              </p>
                          <% end %>
                        </div>

                        <div class="flex flex-col gap-2 mt-3">
                          <div class="w-full min-w-0 flex gap-3 items-start">
                            <div class="rounded-full w-fit h-fit bg-blue-600 text-white text-sm px-2.5 py-1 shrink-0">
                              <span>2</span>
                            </div>
                            <div class="flex flex-col">
                              <span class="text-sm font-semibold">Detail Permasalahan</span>
                              <span class="text-xs">Lengkapi Informasi Keluhan Pengguna.</span>
                            </div>
                          </div>

                          <div>
                            <label
                              for="title"
                              class="mb-1 block text-sm font-medium text-gray-700 dark:text-gray-300"
                            >
                              Judul Permasalahan <span class="text-red-500">*</span>
                            </label>

                            <input
                              id="title"
                              name="title"
                              type="text"
                              placeholder="Masukkan judul permasalahan pengguna..."
                              class="w-full rounded-lg border border-gray-300 bg-white px-3 py-2
                                    text-gray-900 outline-none transition
                                    placeholder:text-gray-400 text-xs
                                    focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                                    dark:border-gray-700 dark:bg-gray-800 dark:text-white
                                    dark:placeholder:text-gray-500" value={Map.get(@form_params, "title", "")}
                              required
                            />
                          </div>

                          <div class="flex w-full gap-2">
                            <div class="relative flex-1">
                              <label
                                for="category_id"
                                class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300"
                              >
                                Kategori <span class="text-red-500">*</span>
                              </label>

                              <iconify-icon
                                icon="solar:widget-2-bold"
                                width="17"
                                height="17"
                                class="absolute left-2 top-9.5 text-gray-900">
                              </iconify-icon>

                              <select
                                id="category_id"
                                name="category_id"
                                required
                                class="w-full rounded-lg border border-gray-300 bg-white px-6 py-2 text-xs
                                      text-gray-900 outline-none transition
                                      focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                                      dark:border-gray-700 dark:bg-gray-800 dark:text-white">
                              <option
                                  value="none"
                                  selected={Map.get(@form_params, "category_id", "none") == "none"}
                                >
                                  Pilih Kategori
                                </option>

                                <option
                                  value="1"
                                  selected={Map.get(@form_params, "category_id") == "1"}
                                >
                                  Hardware
                                </option>

                                <option
                                  value="2"
                                  selected={Map.get(@form_params, "category_id") == "2"}
                                >
                                  Software
                                </option>

                                <option
                                  value="3"
                                  selected={Map.get(@form_params, "category_id") == "3"}
                                >
                                  Network
                                </option>

                                <option
                                  value="4"
                                  selected={Map.get(@form_params, "category_id") == "4"}
                                >
                                  Siakad
                                </option>


                                <option
                                  value="5"
                                  selected={Map.get(@form_params, "category_id") == "5"}
                                >
                                  Akun & Akses
                                </option>
                              </select>
                            </div>

                            <div class="relative flex-1">
                              <label
                                for="priority"
                                class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300"
                              >
                                Prioritas <span class="text-red-500">*</span>
                              </label>

                              <div class="absolute left-2 top-8.5">
                                <.icon name="hero-flag-solid" class="size-4" />
                              </div>

                              <select
                                id="priority"
                                name="priority"
                                required
                                class="w-full rounded-lg border border-gray-300 bg-white px-6 py-2 text-xs
                                      text-gray-900 outline-none transition
                                      focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                                      dark:border-gray-700 dark:bg-gray-800 dark:text-white"
                              >
                                <option
                                  value="none"
                                  selected={Map.get(@form_params, "priority", "none") == "none"}
                                >
                                  Pilih Prioritas
                                </option>

                                <option
                                  value="low"
                                  selected={Map.get(@form_params, "priority") == "low"}
                                >
                                  Rendah
                                </option>

                                <option
                                  value="medium"
                                  selected={Map.get(@form_params, "priority") == "medium"}
                                >
                                  Sedang
                                </option>

                                <option
                                  value="high"
                                  selected={Map.get(@form_params, "priority") == "high"}
                                >
                                  Tinggi
                                </option>

                                <option
                                  value="urgent"
                                  selected={Map.get(@form_params, "priority") == "urgent"}
                                >
                                  Penting
                                </option>
                              </select>
                            </div>
                          </div>
                          <div>
                            <label
                              for="description"
                              class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300"
                            >
                              Deskripsi Keluhan <span class="text-red-500">*</span>
                            </label>

                              <textarea
                                id="description"
                                name="description"
                                rows="5"
                                placeholder="Jelaskan detail permasalahan yang dialami oleh pengguna..."
                                class="w-full resize-none rounded-lg border border-gray-300 bg-white px-3 py-2 text-xs
                                      text-gray-900 outline-none transition
                                      placeholder:text-gray-400
                                      focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                                      dark:border-gray-700 dark:bg-gray-800 dark:text-white
                                      dark:placeholder:text-gray-500"
                              ><%= Map.get(@form_params, "description", "") %></textarea>
                          </div>

                        </div>

                        <div class="flex flex-col gap-2 mt-2">
                          <div class="w-full min-w-0 flex gap-3 items-start">
                            <div class="rounded-full w-fit h-fit bg-blue-600 text-white text-sm px-2.5 py-1 shrink-0">
                              <span>3</span>
                            </div>
                            <div class="flex flex-col">
                              <span class="text-sm font-semibold">Dokumentasi (Opsional)</span>
                              <span class="text-xs">Lampirkan foto atau bukti permasalahan jika ada.</span>
                            </div>
                          </div>
                          <div class="relative w-full min-w-0">
                            <div
                              id="attachments-upload-area"
                              phx-drop-target={@uploads.attachments.ref}
                              class={[
                                "relative overflow-hidden rounded-xl border-2 border-dashed",
                                "border-blue-300 bg-blue-50/40 dark:border-blue-800 dark:bg-blue-950/20",
                                "transition-all duration-200"
                              ]}
                            >
                              <.live_file_input
                                upload={@uploads.attachments}
                                class="absolute inset-0 z-20 h-full w-full cursor-pointer opacity-0"
                              />

                              <%= if @uploads.attachments.entries == [] do %>
                                <div class="pointer-events-none flex flex-col items-center justify-center px-5 py-5 text-center">
                                  <div class="mb-3 flex size-12 items-center justify-center rounded-xl bg-blue-100 text-blue-600">
                                    <.icon name="hero-cloud-arrow-up" class="size-6" />
                                  </div>

                                  <p class="text-sm font-semibold text-gray-800 dark:text-gray-100">
                                    Klik untuk mengunggah file
                                  </p>

                                  <p class="mt-1 text-xs text-gray-500">
                                    atau drag dan drop file di sini
                                  </p>

                                  <p class="mt-2 text-[11px] text-gray-400">
                                    JPG, PNG, PDF, DOC, DOCX — Maksimal 10 MB
                                  </p>
                                </div>
                              <% else %>
                                <div class="space-y-3 p-4">
                                  <%= for entry <- @uploads.attachments.entries do %>
                                    <div class="flex items-start gap-3 rounded-lg border border-gray-200 bg-white p-3 dark:border-gray-700 dark:bg-gray-800">
                                      <.icon name="hero-document" class="size-6 text-blue-600" />

                                      <div class="min-w-0 flex-1">
                                        <p class="truncate text-sm font-semibold">
                                          {entry.client_name}
                                        </p>

                                        <div class="mt-2 flex justify-between text-xs">
                                          <span>
                                            {if entry.done?, do: "Upload selesai", else: "Mengunggah file..."}
                                          </span>
                                          <span>{entry.progress}%</span>
                                        </div>

                                        <div class="mt-1.5 h-1.5 overflow-hidden rounded-full bg-gray-100">
                                          <div
                                            class="h-full rounded-full bg-blue-600 transition-all"
                                            style={"width: #{entry.progress}%"}
                                          />
                                        </div>
                                      </div>

                                      <button
                                        type="button"
                                        phx-click="cancel-upload"
                                        phx-value-ref={entry.ref}
                                        class="text-gray-400 hover:text-red-500 z-50"
                                      >
                                        <.icon name="hero-x-mark" class="size-5" />
                                      </button>
                                    </div>
                                  <% end %>
                                </div>
                              <% end %>
                            </div>

                            <%= for err <- upload_errors(@uploads.attachments) do %>
                              <p class="mt-2 text-xs text-red-500">
                                <%= HelperTask.error_to_string(err) %>
                              </p>
                            <% end %>

                            <%= for entry <- @uploads.attachments.entries do %>
                              <%= for err <- upload_errors(@uploads.attachments, entry) do %>
                                <p class="mt-2 text-xs text-red-500">
                                  <%= HelperTask.error_to_string(err) %>
                                </p>
                              <% end %>
                            <% end %>

                          </div>


                        </div>

                        <div class="mt-6 flex justify-end gap-3 border-t border-gray-200 pt-5 dark:border-gray-800">

                          <.link
                            type="button"
                           navigate={~p"/technician/tickets"}
                            class="rounded-lg border border-gray-300 px-4 py-2 text-sm font-medium
                                  text-gray-700 transition hover:bg-gray-50
                                  dark:border-gray-700 dark:text-gray-300 dark:hover:bg-gray-800"
                          >
                            Cancel
                          </.link>

                          <button
                            type="submit"
                            class="rounded-lg bg-sky-600 px-5 py-2 text-sm font-medium
                                  text-white transition hover:bg-sky-700
                                  focus:outline-none focus:ring-2 focus:ring-sky-500 focus:ring-offset-2"
                          >
                            <.icon name="hero-paper-airplane" /> Create Ticket
                          </button>
                        </div>
                      </div>
                  </form>
                </div>

                <div class="w-full flex flex-col gap-4">
                  <div class="flex border border-gray-200 w-full bg-white flex-col gap-2 p-4 rounded-xl shadow-md
                  dark:border-gray-800 dark:bg-gray-900 overflow-hidden">
                    <div class="relative p-2 flex justify-center w-full overflow-hidden">
                      <div class="absolute rounded-full h-32 w-32 bg-blue-600/20 z-0
                        left-5 -bottom-10"></div>
                      <div class="absolute rounded-full h-20 w-20 bg-blue-600/30 z-0
                        -right-5 -bottom-2"></div>
                      <div class="absolute rounded-full h-50 w-50 bg-blue-600/20 z-0
                        left-20 -top-20"></div>
                      <div class="absolute rounded-full h-50 w-50 bg-blue-600/20 z-0
                        left-20 -top-20 blur-lg"></div>
                      <div class="absolute rounded-full h-20 w-20 bg-blue-600/30 z-0
                        -right-5 -bottom-2 blur-lg"></div>
                      <div class="absolute rounded-full h-32 w-32 bg-blue-600/30 z-0
                        left-10 top-1 blur-lg"></div>
                      <img
                        src={~p"/images/laptop2.png"}
                        alt="Laptop device"
                        class="w-48 sm:w-60 max-h-40 object-contain z-10"
                      />
                    </div>
                    <div>
                      <div class="text-gray-900 font-semibold text-sm dark:text-white">
                        <p>Tips Membuat Ticket</p>
                      </div>

                      <div class="divide-y-2 divide-dashed divide-gray-200">
                        <div class="text-gray-900 flex gap-2 items-start p-2">
                          <div class="inline-flex">
                            <.icon name="hero-check-circle-solid" class="size-5 bg-blue-400 font-bold" />
                          </div>
                          <div class="flex">
                            <p class="text-xs text-justify dark:text-white">Pastikan identitas pengguna sudah sesuai
                            (NIM atau Email).</p>
                          </div>
                        </div>

                        <div class="text-gray-900 flex gap-2 items-start p-2">
                          <div class="inline-flex">
                            <.icon name="hero-check-circle-solid" class="size-5 bg-blue-400 font-bold" />
                          </div>
                          <div class="flex">
                            <p class="text-xs text-justify dark:text-white">Isi judul dan deskripsi dengan jelas dan singkat.</p>
                          </div>
                        </div>

                        <div class="text-gray-900 flex gap-2 items-start p-2">
                          <div class="inline-flex">
                            <.icon name="hero-check-circle-solid" class="size-5 bg-blue-400 font-bold" />
                          </div>
                          <div class="flex">
                            <p class="text-xs text-justify dark:text-white">Pilih kategori dan prioritas sesuai dengan kendala.</p>
                          </div>
                        </div>

                        <div class="text-gray-900 flex gap-2 items-start p-2">
                          <div class="inline-flex">
                            <.icon name="hero-check-circle-solid" class="size-5 bg-blue-400 font-bold" />
                          </div>
                          <div class="flex">
                            <p class="text-xs text-justify dark:text-white">Lampirkan bukti jika diperlukan.</p>
                          </div>
                        </div>
                      </div>
                    </div>
                  </div>

                  <div class="flex border border-gray-200 w-full bg-white flex-col gap-2 p-4 rounded-xl shadow-md
                  dark:border-gray-800 dark:bg-gray-900 overflow-hidden">
                    <div class="flex items-start justify-start gap-2">
                      <iconify-icon
                        icon="streamline-plump-color:customer-support-7"
                        width="35"
                        height="35"
                        class="text-gray-900">
                      </iconify-icon>
                      <div class="flex flex-col">
                        <span class="font-semibold text-sm">Informasi Layanan</span>
                        <span class="text-xs">Untuk pertanyaan seputar layanan, hubungi Helpdesk UPT TIK</span>
                      </div>
                    </div>

                    <div class="flex flex-col gap-1 items-center py-1 bg-blue-100 rounded-lg
                      dark:bg-gray-800">
                      <div class="flex gap-1 items-center text-xs">
                        <iconify-icon
                          icon="andrsrxn:mail"
                          width="15"
                          height="15"
                          class="text-blue-600">
                        </iconify-icon>
                        <span>Helpdesk@trunojoyo.ac.id</span>
                      </div>
                      <div class="flex gap-1 items-center text-xs">
                        <iconify-icon
                          icon="bi:telephone-fill"
                          width="15"
                          height="15"
                          class="text-blue-600">
                        </iconify-icon>
                        <span>00000000000000</span>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            </main>
          </div>
        </div>
        <Layouts.modal_delete show_modal_delete={@show_modal_delete} />
        <Layouts.flash_group flash={@flash} />
      """
    end
end

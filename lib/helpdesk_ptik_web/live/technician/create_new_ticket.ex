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
      |> allow_upload(:photo,
       accept: ~w(.jpg .jpeg .png .webp),
       max_entries: 1,
       max_file_size: 10_000_000
     )}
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
        # get user_id to params
        user_id = socket.assigns.current_user.id

        # get technician_id to params
        all_technician_id = Helpdesk.get_technicians_by_category(params["category_id"])
        case all_technician_id do
          [] -> {:noreply,
                  socket
                    |> put_flash(:error, "Belum ada teknisi dalam kategori yang dipilih.")
                }
          technician ->
            technician_id = Enum.random(technician).technician_id
            # insert user_id and technician_id to params
            params =
              params
              |> Map.put("user_id", user_id)
              |> Map.put("technician_id", technician_id)
            case Helpdesk.create_ticket(params) do
              {:ok, ticket} ->
                # notif email ke users
                Mailer.deliver(Email.ticket_created(ticket))

                notif_data = %{
                    type: "ticket_created",
                    ticket_id: ticket.id,
                    message: "new ticket created #{ticket.ticket_number}"}

                notification_result = Helpdesk.insert_notifications(notif_data, technician_id)

                case notification_result do
                  {:ok, notif_ticket} ->

                    # PubSub ticket create notification to page technician
                    Phoenix.PubSub.broadcast(HelpdeskPtik.PubSub,
                      HelperTask.notifications_technician(technician_id), {:notifications, notif_ticket})

                  {:error, changeset} ->
                    IO.inspect(changeset, label: "Gagal menyimpan notifikasi")
                end

                # new ticket query broadcast to page technician
                new_ticket = Helpdesk.list_ticket_technician(ticket.id)
                # PubSub interface ke page technician
                Phoenix.PubSub.broadcast(HelpdeskPtik.PubSub,
                  "technician:#{technician_id}", {:ticket_created, new_ticket})


                entries = socket.assigns.uploads.photo.entries

                if Enum.any?(entries, & &1.done?) do
                  consume_uploaded_entries(socket, :photo, fn %{path: path}, entry ->
                      extension = Path.extname(entry.client_name)
                      filename = "#{Ecto.UUID.generate()}#{extension}"
                      object_key = "tickets/#{ticket.id}/#{filename}"

                      # debugging output
                      IO.inspect(path, label: "=== FILE PATH ===")
                      IO.inspect(entry.client_name, label: "=== FILE NAME ===")
                      IO.inspect(object_key, label: "=== OBJECT KEY ===")

                      case Minio.upload(path, object_key) do
                        {:ok, response} ->
                          IO.inspect(response, label: "=== MINIO SUCCESS ===")

                          case Helpdesk.update_ticket(ticket, %{
                                photo_key: object_key
                              }) do
                            {:ok, _ticket} ->
                              {:ok, object_key}

                            {:error, changeset} ->
                              {:postpone, changeset}
                          end

                        {:error, reason} ->
                          {:postpone, reason}
                      end
                    end)
                end

              {:noreply, socket
                  |> put_flash(:info, "Ticket created successfully!")
              }

              {:error, changeset} ->
                IO.inspect(changeset.errors, label: "TICKET VALIDATION ERRORS")
                IO.inspect(changeset.changes, label: "TICKET CHANGES")
                IO.inspect(changeset.data, label: "TICKET DATA")

                {:noreply,
                socket
                |> assign(:form, to_form(changeset))
                |> put_flash(:error, "Gagal membuat ticket. Periksa masukan.")}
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
    Helpdesk.read_notification(id)
    {:noreply,
      socket
        |> push_navigate(to: ~p"/technician/tickets/#{ticket_id}")
    }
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
            <Layouts.navbar title="Create New Ticket" current_user={@current_user} notifications={@notifications}
            show_notifications={@show_notifications} show_all_notifications={@show_all_notifications} all_notifications_user={@all_notifications_user}
            sidebar_collapsed={@sidebar_collapsed} mobile_sidebar_open={@mobile_sidebar_open} />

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
                  New Ticket
                </.link>
              </div>

               <div class="mb-6 flex items-center justify-between">
                <div>
                  <h3 class="text-xl font-semibold text-gray-900 dark:text-white">
                    Ticket
                  </h3>

                  <p class="mt-1 text-sm text-gray-500 dark:text-gray-400">
                    Tell us what you're experiencing and we'll help you resolve it.
                  </p>
                </div>
              </div>

              <!-- Form create -->
              <div class="grid grid-cols-1 sm:grid-cols-3 gap-4 border-2 border-dashed border-gray-200 dark:border-white p-2">
                <div class="w-full sm:col-span-2" id="form-new-ticket">
                  <form phx-submit="create_ticket" name="form-new-ticket" phx-change="validate">
                    <div class="w-full border border-gray-200 bg-white p-6 shadow-sm dark:border-gray-800 dark:bg-gray-900">

                        <div class="mb-6">
                          <h2 class="text-xl font-semibold text-gray-900 dark:text-white">
                            Create New Ticket
                          </h2>

                          <p class="mt-1 text-sm text-gray-500 dark:text-gray-400">
                            Fill in the information below to create a new ticket.
                          </p>
                        </div>

                        <div class="space-y-5">

                          <div>
                            <label
                              for="title"
                              class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300"
                            >
                              Subject (Title) <span class="text-red-500">*</span>
                            </label>

                            <input
                              id="title"
                              name="title"
                              type="text"
                              placeholder="Enter ticket title"
                              class="w-full rounded-lg border border-gray-300 bg-white px-3 py-2 text-sm
                                    text-gray-900 outline-none transition
                                    placeholder:text-gray-400
                                    focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                                    dark:border-gray-700 dark:bg-gray-800 dark:text-white
                                    dark:placeholder:text-gray-500" value={Map.get(@form_params, "title", "")}
                              required
                            />
                          </div>

                          <div class="flex w-full gap-2">
                            <div class="flex-1">
                              <label
                                for="category_id"
                                class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300"
                              >
                                Category <span class="text-red-500">*</span>
                              </label>

                              <select
                                id="category_id"
                                name="category_id"
                                required
                                class="w-full rounded-lg border border-gray-300 bg-white px-3 py-2 text-sm
                                      text-gray-900 outline-none transition
                                      focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                                      dark:border-gray-700 dark:bg-gray-800 dark:text-white">
                              <option
                                  value="none"
                                  selected={Map.get(@form_params, "category_id", "none") == "none"}
                                >
                                  Select category
                                </option>

                                <option
                                  value="1"
                                  selected={Map.get(@form_params, "category_id") == "1"}
                                >
                                  Hardaware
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

                            <div class="flex-1">
                              <label
                                for="priority"
                                class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300"
                              >
                                Priority <span class="text-red-500">*</span>
                              </label>

                              <select
                                id="priority"
                                name="priority"
                                required
                                class="w-full rounded-lg border border-gray-300 bg-white px-3 py-2 text-sm
                                      text-gray-900 outline-none transition
                                      focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                                      dark:border-gray-700 dark:bg-gray-800 dark:text-white"
                              >
                                <option
                                  value="none"
                                  selected={Map.get(@form_params, "priority", "none") == "none"}
                                >
                                  Select priority
                                </option>

                                <option
                                  value="low"
                                  selected={Map.get(@form_params, "priority") == "low"}
                                >
                                  Low
                                </option>

                                <option
                                  value="medium"
                                  selected={Map.get(@form_params, "priority") == "medium"}
                                >
                                  Medium
                                </option>

                                <option
                                  value="high"
                                  selected={Map.get(@form_params, "priority") == "high"}
                                >
                                  High
                                </option>

                                <option
                                  value="urgent"
                                  selected={Map.get(@form_params, "priority") == "urgent"}
                                >
                                  Urgent
                                </option>
                              </select>
                            </div>
                          </div>
                          <div>
                            <label
                              for="description"
                              class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300"
                            >
                              Description <span class="text-red-500">*</span>
                            </label>

                              <textarea
                                id="description"
                                name="description"
                                rows="5"
                                placeholder="Describe your problem..."
                                class="w-full resize-none rounded-lg border border-gray-300 bg-white px-3 py-2 text-sm
                                      text-gray-900 outline-none transition
                                      placeholder:text-gray-400
                                      focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                                      dark:border-gray-700 dark:bg-gray-800 dark:text-white
                                      dark:placeholder:text-gray-500"
                              ><%= Map.get(@form_params, "description", "") %></textarea>
                          </div>

                          <div>
                            <label
                              for="photo"
                              class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300"
                            >
                              Attachment
                            </label>
                            <.live_file_input
                              upload={@uploads.photo}
                            />

                          </div>

                          <div class="mt-3">
                            <%= for entry <- @uploads.photo.entries do %>
                              <div class="rounded-lg bg-gray-100 p-3 dark:bg-gray-800">
                                <div>
                                  File: <%= entry.client_name %>
                                </div>

                                <div>
                                  Progress: <%= entry.progress %>%
                                </div>
                              </div>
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

                <div class="w-full">
                  <div class="flex border border-gray-200 w-full bg-white flex-col gap-4 p-4 rounded-md shadow-md
                  dark:border-gray-800 dark:bg-gray-900">
                    <div class="text-gray-900 font-semibold text-md dark:text-white">
                      <p>Tips for a faster response</p>
                    </div>

                    <div class="divide-y-2 divide-dashed divide-gray-200">
                      <div class="text-gray-900 flex gap-2 items-start px-2 py-5">
                        <div class="inline-flex p-2 rounded-full bg-blue-100">
                          <.icon name="hero-light-bulb-solid" class="size-5 bg-blue-400 font-bold" />
                        </div>
                        <div class="flex flex-col">
                          <p class="text-md font-bold text-blue-400">Be Specific</p>
                          <p class="text-sm text-justify dark:text-white">Provide as much detail as possible about your issue so technician can
                          understand the problem better.</p>
                        </div>
                      </div>

                      <div class="text-gray-900 flex gap-2 items-start px-2 py-5">
                        <div class="inline-flex p-2 rounded-full bg-blue-100">
                          <.icon name="hero-camera" class="size-5 bg-blue-400 font-bold" />
                        </div>
                        <div class="flex flex-col">
                          <p class="text-md font-bold text-blue-400">Add a photo</p>
                          <p class="text-sm text-justify dark:text-white">Screenshot or photo can help us identify issue more quickly.</p>
                        </div>
                      </div>

                      <div class="text-gray-900 flex gap-2 items-start px-2 py-5">
                        <div class="inline-flex p-2 rounded-full bg-blue-100">
                          <.icon name="hero-clock" class="size-5 bg-blue-400 font-bold" />
                        </div>
                        <div class="flex flex-col">
                          <p class="text-md font-bold text-blue-400">We'll get back to you</p>
                          <p class="text-sm text-justify dark:text-white">
                          Our technician will review your ticcket and respond as soon as possible.  </p>
                        </div>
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

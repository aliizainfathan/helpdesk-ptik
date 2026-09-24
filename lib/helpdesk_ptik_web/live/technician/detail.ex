defmodule HelpdeskPtikWeb.Live.Technician.TicketLive.Detail do
  use HelpdeskPtikWeb, :live_view
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtik.Repo
  alias HelpdeskPtik.Gallery.Minio
  alias HelpdeskPtikWeb.Helper.HelperTask
  alias HelpdeskPtikWeb.Helper.Style
  alias HelpdeskPtik.Mailer
  alias HelpdeskPtik.Helpdesk.Email

  @impl true
  def mount(%{"id" => id}, session, socket) do
    current_user =
      if user_token = session["user_token"] do
        case Accounts.get_user_by_session_token(user_token) do
          {user, _timestap} -> user
          nil -> nil
        end
      end

    ticket_id = String.to_integer(id)
    ticket_query = Helpdesk.get_ticket!(id)
    history_ticket = Helpdesk.history_ticket(id)
    messages = Helpdesk.list_ticket_messages(id)
    notification_user = Helpdesk.get_notifications_by_user(current_user.id)
    all_notifications_user = Helpdesk.get_all_notification_by_user(current_user.id)

    IO.inspect(current_user, label: "CURRENT USER DATA")
    IO.inspect(ticket_query, label: "DATA QUERY TICKET")

    # update status read ticket
    Helpdesk.read_ticket_status(ticket_id)

    #subscribe pubsub message new ticket
    if connected?(socket) do
      Phoenix.PubSub.subscribe(HelpdeskPtik.PubSub, "ticket:#{ticket_id}")
    end

    # subscribe pubsub notifications
    if connected?(socket) do
        Phoenix.PubSub.subscribe(HelpdeskPtik.PubSub, "notifications:technician:#{current_user.id}")
    end

    {:ok, socket
      |> assign(current_user: current_user)
      |> assign(ticket: ticket_query)
      |> assign(activities: history_ticket)
      |> assign(messages: messages)
      |> assign(ticket_id: ticket_id)
      |> assign(message: [])
      |> assign(:show_photo, false)
      |> assign(:photo_url, nil)
      |> assign(:notifications, notification_user)
      |> assign(:all_notifications_user, all_notifications_user)
      |> assign(:show_notifications, false)
      |> assign(:show_all_notifications, false)
      |> assign(:show_modal_delete, false)
      |> assign(:delete_notification_id, nil)
      |> assign(:show_modal_edit, false)
      |> assign(:edit_ticket_data, nil)
      |> allow_upload(:photo,
       accept: ~w(.jpg .jpeg .png .webp),
       max_entries: 1,
       max_file_size: 10_000_000
     )
    }
  end

  @impl true
  def handle_event("send_message", %{"message" => message}, socket) do
    ticket_id = socket.assigns.ticket.id
    user_id = socket.assigns.current_user.id

    message = String.trim(message)

    attrs = %{
      "message" => message,
      "ticket_id" => ticket_id,
      "user_id" => user_id

    }

    if message == "" do
      {:noreply, socket}
    else
      case Helpdesk.create_ticket_message(attrs) do
        {:ok, ticket_message} ->

          notif_data = %{type: "new_messages",
            ticket_id: ticket_id,
            message: "New Message from technician #{socket.assigns.current_user.name}"}

          case Helpdesk.insert_notifications(notif_data, socket.assigns.ticket.user_id) do
            {:ok, notif_ticket} ->
              # pubsub realtime message notifications
              Phoenix.PubSub.broadcast(HelpdeskPtik.PubSub, HelperTask.notifications_user(socket.assigns.ticket.user_id),
              {:notifications, notif_ticket})

              ticket_message = Repo.preload(ticket_message, :user)
              # pubsub realtime message
              Phoenix.PubSub.broadcast(HelpdeskPtik.PubSub, "ticket:#{ticket_id}",
              {:new_message, ticket_message})
              {:noreply, socket}
            {:error, _changeset} -> {:noreply, socket}
        end
        {:error, _changeset} -> {:noreply, socket}
      end
    end
  end

  @impl true
  def handle_event("button_status", %{"value" => value}, socket) do
    ticket_id = socket.assigns.ticket_id
    old_status = socket.assigns.ticket.status
    user_id = socket.assigns.ticket.user_id
    IO.inspect(ticket_id, label: "INI TICKET ID GUYSS=====")

    notif_data =
      case old_status do
        "open" ->
          %{
            type: "ticket_status_updated",
            ticket_id: ticket_id,
            message: "Ticket status updated to #{value}."
          }

        "on_progress" ->
          %{
            type: "ticket_status_completed",
            ticket_id: ticket_id,
            message: "Ticket has been resolved"
          }

        _ ->
          %{
            type: "ticket_status_updated",
            ticket_id: ticket_id,
            message: "Ticket status updated to #{value}."
          }
      end

    case Helpdesk.update_status_ticket(ticket_id, value) do
      {:ok, _updated_ticket} ->

        updated_ticket = Helpdesk.get_ticket_after_update(ticket_id)
        # send email updated ticket
        Mailer.deliver(Email.update_status(updated_ticket))

        Phoenix.PubSub.broadcast(HelpdeskPtik.PubSub, "user:#{user_id}", {:list_ticket_updated, updated_ticket})
        # save notification
        case Helpdesk.insert_notifications(notif_data, user_id) do
          {:ok, notification} ->
            IO.inspect(notification, label: "NOTIFICATION")
            Phoenix.PubSub.broadcast(HelpdeskPtik.PubSub, HelperTask.notifications_user(socket.assigns.ticket.user_id),
              {:notifications, notification})

          {:error, changeset} ->
            IO.inspect(changeset, label: "NOTIFICATION ERROR")
        end

        # Simpan history
        case Helpdesk.add_history_ticket(ticket_id, %{
          action: "technician",
          old_value: old_status,
          new_value: value,
          user_id: socket.assigns.current_user.id,
          description: "Update status ticket #{old_status} => #{value}"
        }) do
          {:ok, _history} ->
            IO.inspect("HISTORY BERHASIL")

          {:error, changeset} ->
            IO.inspect(changeset, label: "HISTORY ERROR")
        end

        # read new data ticket
        updated_ticket = Helpdesk.get_ticket!(ticket_id)
        activities = Helpdesk.history_ticket(ticket_id)

        {:noreply,
        socket
        |> assign(:ticket, updated_ticket)
        |> assign(:activities, activities)
        |> put_flash(:info, "Status ticket berhasil diubah!")}

      {:error, changeset} ->
        IO.inspect(changeset, label: "UPDATE STATUS ERROR")

        {:noreply,
        socket
        |> put_flash(:error, "Gagal memperbarui status ticket!")}
    end
  end

  def handle_event("validate", params, socket) do
    {:noreply, assign(socket, :form_params, params)}
  end

  @impl true
  def handle_event("edit_ticket", params, socket) do
    user_id = socket.assigns.ticket.user_id

    all_technician_id =
      Helpdesk.get_technicians_by_category(params["category_id"])

    technician_id =
      Enum.random(all_technician_id).technician_id

    params =
      params
      |> Map.put("user_id", user_id)
      |> Map.put("technician_id", technician_id)

    case Helpdesk.edit_ticket(socket.assigns.ticket_id, params) do
      {:ok, ticket} ->

        # Notification
        notif_data = %{
          type: "ticket_updated",
          ticket_id: ticket.id,
          message: "ticket #{ticket.ticket_number} updated succesfully"
        }

        case Helpdesk.insert_notifications(notif_data, user_id) do
          {:ok, notif_ticket} ->
            Phoenix.PubSub.broadcast(
              HelpdeskPtik.PubSub,
              HelperTask.notifications_user(user_id),
              {:notifications, notif_ticket}
            )

          {:error, changeset} ->
            IO.inspect(changeset, label: "NOTIFICATION ERROR")
        end

        entries = socket.assigns.uploads.photo.entries
        IO.inspect(entries, label: "SUDAH MASUK KE CONSUME DAN INI NAMA CLIENTNYA")

        if Enum.any?(entries, & &1.done?) do
          consume_uploaded_entries(socket, :photo, fn %{path: path}, entry ->
            extension = Path.extname(entry.client_name)
            filename = "#{Ecto.UUID.generate()}#{extension}"
            object_key = "tickets/#{ticket.id}/#{filename}"

            case Minio.upload(path, object_key) do
              {:ok, _response} ->
                case Helpdesk.update_ticket(ticket, %{photo_key: object_key}) do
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

        # Log
        data_log_ticket = %{
          action: "user",
          old_value: "-",
          new_value: "-",
          ticket_id: ticket.id,
          user_id: ticket.technician_id,
          description: "Update information ticket"
        }

        Helpdesk.insert_log_activities_ticket(data_log_ticket)

        {:noreply,
        socket
        |> assign(:ticket, Helpdesk.get_ticket!(ticket.id))
        |> assign(:show_modal_edit, false)
        |> assign(:edit_ticket_data, nil)
        |> put_flash(:info, "Ticket berhasil diperbarui!")}

      {:error, changeset} ->
        IO.inspect(changeset, label: "EDIT TICKET ERROR")

        {:noreply,
        socket
        |> put_flash(:error, "Gagal memperbarui ticket!")}
    end
  end

  @impl true
  def handle_event("reset-photo", %{"ref" => ref}, socket) do
    {:noreply,
      socket
        |> cancel_upload(:photo, ref)
    }
  end

  @impl true
  def handle_event("detail-photo", %{"url" => url}, socket) do
    IO.inspect(label: "masuk ke event detail_event.=======")
    {:noreply,
   socket
   |> assign(:show_photo, true)
   |> assign(:photo_url, url)}
  end

  @impl true
  def handle_event("close-photo", _, socket) do
  {:noreply,
    socket
      |> assign(:show_photo, false)
      |> assign(:photo_url, nil)
  }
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
  def handle_event("show_modal_edit", %{"id" => id}, socket) do
    ticket = Helpdesk.get_ticket!(id)
    IO.inspect(ticket, label: "=====INI DATA TICKET YANG MAU DIEDIT=====")
    {:noreply,
      socket
        |> assign(:show_modal_edit, true)
        |> assign(:edit_ticket_data, ticket)
      }
  end

  @impl true
  def handle_event("close_modal_edit", _, socket) do
    {:noreply,
      socket
        |> assign(:show_modal_edit, false)}
  end

  @impl true
  def handle_info({:new_message, message}, socket) do
    message = Repo.preload(message, :user)
    {:noreply, update(socket, :messages, fn messages ->
      messages ++ [message]
    end)}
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

       <Layouts.sidebar current_user={@current_user} current_path={@current_path}/>

        <div class="flex min-w-0 flex-1 flex-col">
           <Layouts.navbar title="Detail Ticket" current_user={@current_user} notifications={@notifications}
           show_notifications={@show_notifications} show_all_notifications={@show_all_notifications} all_notifications_user={@all_notifications_user} />
          <main class="flex-1 overflow-y-auto p-6">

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

            <span class="text-sm font-semibold text-gray-700 dark:text-gray-200">
              #<%= @ticket.ticket_number %>
            </span>

           </div>

            <div class="flex w-full flex-col gap-1 bg-white p-3 border-b border-gray-200 dark:bg-gray-950 dark:text-white dark:border-gray-800">
              <div class="flex justify-between bg-white dark:bg-gray-950 dark:text-white">
                <div class="flex gap-2">
                  <div
                    class="flex size-10 shrink-0 items-center justify-center
                          rounded-lg bg-blue-100 text-blue-600 shadow-lg
                          dark:bg-blue-500/50 dark:text-white"
                  >
                    <.icon name="hero-ticket" class="size-5" />
                  </div>
                  <div class="flex flex-col">
                    <h2 class="uppercase text-lg font-bold">#<%= @ticket.ticket_number %></h2>
                    <p class="text-xs">This is detail ticket</p>
                  </div>
                </div>

                <div>
                  <div class="grid grid-cols-1 sm:grid-cols-2 gap-1">
                  <%= case @ticket.status do %>
                    <% "open" -> %>
                        <button
                          type="button"
                          phx-click="button_status"
                          value="on_progress"
                          class="bg-amber-100 text-amber-700 hover:bg-amber-200 rounded-md px-2 py-1.5 flex items-center gap-1.5 font-semibold transition dark:bg-amber-900/30 dark:text-amber-400 dark:hover:bg-amber-900/50"
                        >
                          <.icon name="hero-play" class="w-4 h-4" />
                          <p class="text-xs">Approved</p>
                        </button>

                      <% "on_progress" -> %>
                        <button
                          value="done"
                          type="button"
                          phx-click="button_status"
                          class="bg-blue-100 text-blue-700 hover:bg-blue-200 rounded-md px-2 py-1.5 flex items-center gap-1.5 font-semibold transition dark:bg-blue-900/30 dark:text-blue-400 dark:hover:bg-blue-900/50"
                        >
                          <.icon name="hero-check-circle" class="w-4 h-4" />
                          <p class="text-xs">Mark Done</p>
                        </button>

                      <% _ -> %>
                        <button
                          type="button"
                          disabled
                          class="bg-green-100 text-green-700 rounded-md px-2 py-1.5 flex items-center gap-1.5 font-semibold cursor-default dark:bg-green-900/30 dark:text-green-400"
                        >
                          <.icon name="hero-check-circle" class="w-4 h-4" />
                          <p class="text-xs">Done</p>
                        </button>
                  <% end %>
                    <button
                      phx-click="show_modal_edit"
                      phx-value-id={@ticket_id}
                      class="flex items-center rounded-md bg-blue-800 text-white
                        shadow-sm dark:text-white dark:bg-gray-400 p-1 font-semibold hover:cursor-pointer">
                      <.icon name="hero-pencil-square" />
                      <p class="text-xs">Edit Ticket</p>
                    </button>
                  </div>
                </div>
              </div>

              <div class="bg-white dark:bg-gray-950">
                <div class="ms-2 mt-1 text-gray-900 text-xs flex gap-2 dark:text-white">
                  <.icon name="hero-calendar" />
                  <p>Created at <%= Calendar.strftime(@ticket.created_at, "%d %b %Y, %H:%M") %></p>
                </div>
                <div class="text-sm text-gray-900 dark:text-white gap-2 flex mt-2">
                  <span class={["inline-flex rounded-full px-2.5 py-1
                                  text-xs font-medium", Style.color_status(@ticket.status)]}>
                                  • <%= @ticket.status %></span>
                  <span class={["inline-flex rounded-full px-2.5 py-1
                                  text-xs font-medium", Style.color_priority(@ticket.priority)]}>
                                  • <%= @ticket.priority %></span>
                </div>
              </div>
            </div>
            <div class="grid grid-cols-1 sm:grid-cols-3 gap-2 mt-8">
              <div class="w-full bg-gray-50 sm:col-span-2 rounded-lg dark:bg-gray-900 flex flex-col gap-5">
                <div class="shadow-md rounded-lg bg-white dark:bg-gray-900">
                  <div class="w-full bg-gray-40 p-3 font-bold border-b border-gray-200 rounded-lg dark:bg-gray-950 dark:border-gray-800">
                  <h2>Ticket Information</h2>
                  </div>
                  <div class="bg-white w-auto p-4 flex flex-col dark:bg-gray-800 gap-2 rounded-b rounded-lg">
                      <div class="flex items-center gap-1 text-sm ">
                        <.icon name="hero-document-text" />
                        <p>Description</p>
                      </div>
                      <div class="bg-gray-50 dark:bg-gray-950 rounded-lg p-2 text-sm">
                        <p><%= @ticket.description %></p>
                      </div>
                  </div>
                </div>
                <div class="shadow-md rounded-lg bg-white dark:bg-gray-900">
                  <div class="w-full bg-gray-40 p-3 font-bold flex items-center gap-1 border-b border-gray-200 rounded-lg dark:bg-gray-950 dark:border-gray-800">
                    <.icon class="text-lg" name="hero-chat-bubble-oval-left" />
                    <h2>Ticket Activity Log</h2>
                  </div>
                  <div class="bg-white w-auto p-4 flex flex-col dark:bg-gray-800 gap-2 rounded-b rounded-lg">
                     <div class="relative">
                      <div class="absolute left-[7px] top-2 bottom-2 w-0.5 bg-gray-200 dark:bg-gray-700">
                      </div>

                      <%= for {activity, index} <- Enum.with_index(@activities) do %>
                        <div class="relative flex gap-4 mb-2">
                          <div class="relative z-10 flex-shrink-0 w-4 h-4">
                            <div class={[
                              "w-4 h-4 rounded-full border-4 border-white dark:border-gray-800",
                              if(activity.action == "system",
                                do: "bg-blue-500",
                                else: "bg-green-500"
                              )
                            ]}>
                            </div>
                          </div>
                          <div class="flex-1 border border-gray-200 rounded-lg p-2 text-sm bg-gray-50 dark:bg-gray-800 dark:border-gray-700 flex justify-between items-center gap-4">
                              <%= activity.description %>
                              <div><%= Calendar.strftime(activity.inserted_at, "%d %b %Y, %H:%M") %></div>
                          </div>
                        </div>
                      <% end %>
                    </div>
                  </div>
                </div>
                <div class="shadow-md rounded-lg bg-white dark:bg-gray-900">
                  <div class="w-full bg-gray-40 p-3 font-bold flex items-center gap-1 border-b border-gray-200 rounded-lg dark:bg-gray-950 dark:border-gray-800">
                    <.icon class="text-lg" name="hero-chat-bubble-left-right" />
                    <h2>Communication Center</h2>
                  </div>
                  <div class="bg-white p-4 flex dark:bg-gray-800 ">
                    <div class="h-[400px] p-2 w-full flex flex-col justify-between">
                      <div class="space-y-4 overflow-y-auto h-[300px]">
                        <%= if Enum.empty?(@messages) do %>
                          <div class="flex flex-col items-center gap-2 mt-20">
                            <.icon name="hero-chat-bubble-left-right" class="size-10 text-gray-300 dark:text-gray-700" />
                            <p class="font-medium text-gray-500 dark:text-gray-400">No messages yet</p>
                          </div>
                        <% else %>
                          <%= for message <- @messages do %>
                            <%= if message.user_id != @current_user.id do %>
                              <!-- technician message -->
                              <div class="flex items-start gap-3">

                                <!-- Avatar -->
                                <div class="flex-shrink-0 w-9 h-9 rounded-full bg-blue-500 text-white flex items-center justify-center font-semibold text-sm">
                                  <%= Helpdesk.initials_name(message.user.name) %>
                                </div>

                                <!-- Message -->
                                <div class="max-w-[75%]">
                                  <div class="flex items-center gap-2 mb-1">
                                    <span class="text-sm font-semibold">
                                    <%= message.user.name %>
                                    </span>

                                    <span class="text-xs text-gray-400">
                                      <%= Calendar.strftime(message.inserted_at, "%H:%M %p") %>
                                    </span>
                                  </div>

                                  <div class="bg-gray-100 dark:bg-gray-700 rounded-2xl rounded-tl-sm px-4 py-3 text-sm">
                                    <%= message.message%>
                                  </div>
                                </div>

                              </div>

                            <% else %>

                              <!-- customer message -->
                              <div class="flex items-start justify-end gap-3">

                                <!-- Message -->
                                <div class="max-w-[75%]">
                                  <div class="flex items-center justify-end gap-2 mb-1">
                                    <span class="text-xs text-gray-400">
                                      <%= Calendar.strftime(message.inserted_at, "%H:%M %p") %>
                                    </span>

                                    <span class="text-sm font-semibold">
                                      <%= message.user.name %>
                                    </span>
                                  </div>

                                  <div class="bg-blue-500 text-white rounded-2xl rounded-tr-sm px-4 py-3 text-sm">
                                    <%= message.message %>
                                  </div>
                                </div>

                                <!-- Avatar -->
                                <div class="flex-shrink-0 w-9 h-9 rounded-full bg-gray-600 text-white flex items-center justify-center font-semibold text-sm">
                                  <%= Helpdesk.initials_name(@current_user.name) %>
                                </div>
                              </div>
                            <% end %>
                          <% end %>
                        <% end %>
                      </div>

                      <!---field input message --->
                      <div class="border-t border-gray-200 dark:border-gray-700 mt-3 pt-4">
                        <form phx-submit="send_message" class="flex gap-2">
                          <div class="flex-1">
                            <textarea
                                name="message"
                                rows="2"
                                placeholder="Type your message..."
                                class="w-full resize-none rounded-lg border border-gray-300 bg-gray-50 p-3 text-sm
                                focus:border-blue-500 focus:ring-blue-900 focus:outline-none dark:border-gray-600 dark:bg-gray-700 dark:text-white"
                              ></textarea>
                          </div>
                          <div class="flex items-center p-2">
                            <button type="submit" class="w-full flex p-3 items-center justify-center gap-2 rounded-full bg-blue-600 text-sm font-semibold text-white hover:bg-blue-700">
                                <.icon name="hero-paper-airplane" />
                            </button>
                          </div>
                        </form>
                      </div>
                    </div>
                  </div>
                </div>
              </div>

              <div class="w-full bg-gray-50 rounded-lg dark:bg-gray-900 flex flex-col gap-2">
                <div class="shadow-md rounded-lg bg-white dark:bg-gray-900">
                  <div class="w-full bg-gray-40 p-3 font-bold border-b border-gray-200 rounded-lg dark:bg-gray-950 dark:border-gray-800">
                    <h2>Details</h2>
                  </div>
                  <div class="bg-white w-auto p-4 dark:bg-gray-800 gap-2 rounded-b rounded-lg flex flex-col gap-1">
                    <div class="flex justify-between p-2 text-sm bg-gray-50 rounded-lg dark:bg-gray-950">
                      <p class="text-gray-500">Customer</p>
                      <p><%= Helpdesk.get_user_ticket(@ticket.id).name %></p>
                    </div>
                    <div class="flex justify-between p-2 text-sm bg-gray-50 rounded-lg dark:bg-gray-950">
                      <p class="text-gray-500">Assigned to</p>
                      <p><%= HelperTask.slice_fullname(@ticket.name_technician) %></p>
                    </div>
                    <div class="flex justify-between p-2 text-sm bg-gray-50 rounded-lg dark:bg-gray-950">
                      <p class="text-gray-500">Department</p>
                      <p><%= @ticket.name %></p>
                    </div>
                    <div class="flex justify-between p-2 text-sm bg-gray-50 rounded-lg dark:bg-gray-950">
                      <p class="text-gray-500">Category</p>
                      <p><%= @ticket.name%></p>
                    </div>
                  </div>
                </div>

                <div>
                    <div class="w-full h-[300px] bg-white rounded-sm shadow-md overflow-hidden flex flex-col">
                      <div class="bg-gray-40 p-2 font-bold border-b border-gray-200 dark:bg-gray-950 dark:border-gray-800">
                          Image Upload
                      </div>
                      <%= if is_nil(@ticket.photo_key) or @ticket.photo_key == "" do %>
                      <div class="flex flex-1 items-center justify-center">
                        <p class="text-sm text-gray-500 dark:text-gray-400">
                          Empty Photo
                        </p>
                      </div>
                    <% else %>
                      <img
                        src={Minio.url(@ticket.photo_key)}
                        alt="Ticket attachment"
                        class="w-full h-full object-cover"
                      />

                      <div class="flex justify-between p-1 bg-white font-semibold text-sm dark:bg-gray-950 dark:border-gray-800">
                        <p>
                          <%= Path.basename(@ticket.photo_key) %>
                        </p>

                        <button
                          phx-click="detail-photo"
                          phx-value-url={Minio.url(@ticket.photo_key)}
                          title="see detail photo"
                          class="hover:cursor-pointer"
                        >
                          <.icon name="hero-eye" />
                        </button>
                      </div>
                    <% end %>
                    </div>
                </div>
              </div>
            </div>
          </main>
        </div>
      </div>

      <%= if @show_photo  do %>
         <div
            class="fixed inset-0 z-50 flex items-center justify-center bg-black/70 p-6"
          >
            <div
                class="relative max-w-5xl max-h-[90vh] flex gap-4"
              >
              <img
                src={@photo_url}
                alt="ticket_attachment"
                class="max-w-[85vh] rounded-lg object-contain shadow-2xl"
              />
              <div class="w-full">
                <button class="flex items-start hover:cursor-pointer hover:bg-blue-400 hover:rounded-full transition" phx-click="close-photo">
                  <.icon name="hero-x-mark" class="font-bold text-white w-8 h-8 hover:bg-gray-900" />
                </button>
              </div>

            </div>
          </div>
      <% end %>
      <Layouts.modal_edit_ticket show_modal_edit={@show_modal_edit} edit_ticket_data={@edit_ticket_data} uploads={@uploads} />
      <Layouts.flash_group flash={@flash} />
    """
  end
end

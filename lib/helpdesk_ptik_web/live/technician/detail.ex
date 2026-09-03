defmodule HelpdeskPtikWeb.Live.Technician.TicketLive.Detail do
  use HelpdeskPtikWeb, :live_view
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtik.Repo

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

    all_tickets = Helpdesk.list_tickets_user(current_user.id)
    ticket_query = Helpdesk.get_ticket!(id)
    history_ticket = Helpdesk.history_ticket(id)
    messages = Helpdesk.list_ticket_messages(id)

    # update status read ticket
    Helpdesk.read_ticket_status(ticket_id)

    if connected?(socket) do
      Phoenix.PubSub.subscribe(HelpdeskPtik.PubSub, "ticket:#{ticket_id}")
    end

    {:ok, socket
      |> assign(current_user: current_user)
      |> assign(list_ticket: all_tickets)
      |> assign(ticket: ticket_query)
      |> assign(activities: history_ticket)
      |> assign(messages: messages)
      |> assign(ticket_id: ticket_id)
      |> assign(message: [])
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
          Phoenix.PubSub.broadcast(HelpdeskPtik.PubSub, "ticket:#{ticket_id}",
          {:new_message, ticket_message})

          ticket_message = Repo.preload(ticket_message, :user)
          {:noreply,
            update(socket, :messages, fn messages ->
              messages ++ [ticket_message]
            end)}

        {:error, _changeset} ->
          {:noreply, socket}
      end
    end
  end

  @impl true
  def handle_event("button_status", %{"value" => value}, socket) do
    old_status = socket.assigns.ticket.status
    ticket = socket.assigns.ticket_id

    case Helpdesk.update_status_ticket(ticket, value) do
      {:ok, _ticket} ->
         case Helpdesk.add_history_ticket(ticket, %{
          action: "technician",
            old_value: old_status,
            new_value: value,
            user_id: socket.assigns.current_user.id,
            description: "Update status ticket #{old_status} => #{value}"
          }

        ) do
          {:ok, _history} ->
            IO.inspect("MASUK HISTORY TICKET ========")
            activities = Helpdesk.history_ticket(ticket)
            updated_ticket = Helpdesk.get_ticket!(socket.assigns.ticket_id)
            {:noreply,
              socket
                |> assign(:ticket, updated_ticket)
                |> assign(activities: activities)
                |> put_flash(:info, "Status ticket berhasil diubah!")
            }

          {:error, _changeset} -> {:noreply, socket}
        end

      _ ->
        {:noreply,
        socket
          |> put_flash(:error, "Gagal memperbarui status ticket!")
      }
    end
  end

  @impl true
  def handle_info({:new_message, message}, socket) do
    {:noreply, update(socket, :messages, fn messages ->
      messages ++ [message]
    end)}
  end

  @impl true
  def render(assigns) do
    ~H"""
      <div class="flex min-h-screen bg-gray-50 text-gray-900 dark:bg-gray-900 dark:text-white">

       <Layouts.sidebar current_user={@current_user} />

        <div class="flex min-w-0 flex-1 flex-col">
           <Layouts.navbar title="Detail Ticket" current_user={@current_user} />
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
                    <div class="flex items-center rounded-md bg-blue-800 text-white
                        shadow-sm dark:text-white dark:bg-gray-400 p-1 font-semibold">
                      <.icon name="hero-pencil-square" />
                      <p class="text-xs">Edit Ticket</p>
                    </div>
                  </div>
                </div>
              </div>

              <div class="bg-white dark:bg-gray-950">
                <div class="ms-2 mt-1 text-gray-900 text-xs flex gap-2 dark:text-white">
                  <.icon name="hero-calendar" />
                  <p>Created at <%= Calendar.strftime(@ticket.created_at, "%d %b %Y, %H:%M") %></p>
                </div>
                <div class="text-sm text-gray-900 dark:text-white gap-2 flex mt-2">
                  <span class="inline-flex rounded-full px-2.5 py-1
                                  text-xs font-medium
                                  bg-blue-100 text-blue-700
                                  dark:bg-blue-900/40 dark:text-blue-300">
                                  • <%= @ticket.status %></span>
                  <span class="inline-flex rounded-full px-2.5 py-1
                                  text-xs font-medium
                                  bg-red-100 text-red-700
                                  dark:bg-red-800 dark:text-red-300">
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

              <div class="w-full bg-gray-50 rounded-lg dark:bg-gray-900 flex flex-col gap-5">
                <div class="shadow-md rounded-lg bg-white dark:bg-gray-900">
                  <div class="w-full bg-gray-40 p-3 font-bold border-b border-gray-200 rounded-lg dark:bg-gray-950 dark:border-gray-800">
                    <h2>Details</h2>
                  </div>
                  <div class="bg-white w-auto p-4 dark:bg-gray-800 gap-2 rounded-b rounded-lg flex flex-col gap-1">
                    <div class="flex justify-between p-2 text-sm bg-gray-50 rounded-lg dark:bg-gray-950">
                      <p class="text-gray-500">Customer</p>
                      <p><%= @current_user.name %></p>
                    </div>
                    <div class="flex justify-between p-2 text-sm bg-gray-50 rounded-lg dark:bg-gray-950">
                      <p class="text-gray-500">Assigned to</p>
                      <p><%= @ticket.name_technician %></p>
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
              </div>
            </div>
          </main>
        </div>
      </div>
      <Layouts.flash_group flash={@flash} />
    """
  end
end

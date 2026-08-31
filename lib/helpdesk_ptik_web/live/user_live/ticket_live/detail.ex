defmodule HelpdeskPtikWeb.Live.TicketLive.Detail do
  use HelpdeskPtikWeb, :live_view
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Layouts

  @impl true
  def mount(%{"id" => id}, session, socket) do
    current_user =
      if user_token = session["user_token"] do
        case Accounts.get_user_by_session_token(user_token) do
          {user, _timestap} -> user
          nil -> nil
        end
      end

    all_tickets = Helpdesk.list_tickets_user(current_user.id)
    ticket_query = Helpdesk.get_ticket!(id)
    history_ticket = Helpdesk.history_ticket(id)

    IO.inspect(ticket_query, label: "return data get_ticket")

    {:ok, socket
      |> assign(current_user: current_user)
      |> assign(list_ticket: all_tickets)
      |> assign(ticket: ticket_query)
      |> assign(activities: history_ticket)
    }
  end

  @impl true
  def render(assigns) do
    ~H"""
      <div class="flex min-h-screen bg-gray-50 text-gray-900 dark:bg-gray-900 dark:text-white">

       <Layouts.sidebar current_user={@current_user} />

        <div class="flex min-w-0 flex-1 flex-col">
           <Layouts.navbar title="Detail Ticket" current_user={@current_user} />
           <main class="flex-1 overflow-y-auto p-6">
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
                  <div class="w-full flex size-6 items-center justify-center rounded-md bg-blue-800 text-white
                  shadow-sm dark:text-white dark:bg-gray-400 p-2">
                    <.icon name="hero-pencil-square" />
                    <p class="text-xs">Edit Ticket</p>
                  </div>
                </div>
              </div>

              <div class="bg-white dark:bg-gray-950">
                <div class="ms-2 mt-1 text-gray-900 text-xs flex gap-2 dark:text-white">
                  <.icon name="hero-calendar" />
                  <p>Created at <%= Calendar.strftime(@ticket.inserted_at, "%d %b %Y, %H:%M") %></p>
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
                        <div class="relative flex gap-4">
                          <div class="relative z-10 flex-shrink-0 w-4 h-4">
                            <div class={[
                              "w-4 h-4 rounded-full border-4 border-white dark:border-gray-800",
                              if(activity.action == "create",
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
              </div>
              <div class="w-full bg-white p-4">2</div>
            </div>
          </main>
        </div>
      </div>
    """
  end
end

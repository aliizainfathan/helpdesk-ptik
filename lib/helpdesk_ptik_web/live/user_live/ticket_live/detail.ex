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

    IO.inspect(ticket_query, label: "return data get_ticket")

    {:ok, socket
      |> assign(current_user: current_user)
      |> assign(list_ticket: all_tickets)
      |> assign(ticket: ticket_query)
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
            <div class="grid grid-cols-1 sm:grid-cols-2 gap-2 mt-2">
              <div class="w-full bg-white p-4">1</div>
              <div class="w-full bg-white p-4">2</div>
            </div>
          </main>
        </div>
      </div>
    """
  end
end

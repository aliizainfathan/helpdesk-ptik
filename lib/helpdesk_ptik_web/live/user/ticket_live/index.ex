defmodule HelpdeskPtikWeb.Live.User.TicketLive.Index do
  use HelpdeskPtikWeb, :live_view
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Layouts

  # alias HelpdeskPtik.Helpdesk.Ticket

  @impl true
  def mount(_params, session, socket) do
    IO.inspect(session, label: "SESSION")
    IO.inspect(socket.assigns, label: "ASSIGNS")

      current_user =
        if user_token = session["user_token"] do
          case Accounts.get_user_by_session_token(user_token) do
            {user, _timestap} -> user
            nil -> nil
          end

        end

      tickets = Helpdesk.list_tickets_user(current_user.id)
      all_notifications_user = Helpdesk.get_all_notification_by_user(current_user.id)

       if connected?(socket) do
          Phoenix.PubSub.subscribe(
            HelpdeskPtik.PubSub,
            "notifications:user:#{current_user.id}"
          )
       end

       if connected?(socket) do
          Phoenix.PubSub.subscribe(
            HelpdeskPtik.PubSub,
            "user:#{socket.assigns.current_scope.user.id}"
          )
       end

      {:ok,
      socket
      |> assign(:current_user, current_user)
      |> assign(:tickets, tickets)
      |> assign(:notifications, all_notifications_user)
      |> assign(:show_notifications, false)
      |> assign(:show_all_notifications, false)
      |> assign(:show_modal_delete, false)
      |> assign(:show_modal_edit, false)
      |> assign(:delete_notification_id, nil)
      |> assign(:edit_ticket_data, nil)
      |> assign(:sidebar_collapsed, false)
      |> assign(:mobile_sidebar_open, false)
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

  @impl true
  def handle_event("toggle-sidebar", _params, socket) do
    {:noreply,
      update(socket, :sidebar_collapsed, fn collapsed ->
        not collapsed
      end)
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
        |> push_navigate(to: ~p"/tickets/#{ticket_id}")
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
    ticket = Helpdesk.get_ticket_for_user(id, socket.assigns.current_user.id )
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
  def handle_info({:notifications, notifications}, socket) do
    {:noreply,
      socket
      |> update(:notifications, fn notifications_info ->
        [notifications | notifications_info]
      end)
  }
  end

  @impl true
  def handle_info({:list_ticket_updated, updated_ticket}, socket) do
    {:noreply,
    socket
      |> update(:tickets, fn tickets ->
        Enum.map(tickets, fn ticket ->
          if ticket.id == updated_ticket.id do
            updated_ticket
          else
            ticket
          end
        end)
    end)}
  end

  @impl true
  def handle_params(_params, uri, socket) do
    IO.inspect(URI.parse(uri).path, label: "nama pathnya======")
    {:noreply,
      socket
        |> assign(:current_path, URI.parse(uri).path)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="flex min-h-screen bg-gray-50 text-gray-900 dark:bg-gray-900 dark:text-white font-poppins">

      <Layouts.sidebar current_user={@current_user} current_path={@current_path} sidebar_collapsed={@sidebar_collapsed} mobile_sidebar_open={@mobile_sidebar_open}/>

     <div class={[
          "flex min-h-screen min-w-0 flex-1 flex-col",
          "transition-[margin] duration-300 ease-in-out",
          @sidebar_collapsed && "lg:ml-16",
          !@sidebar_collapsed && "lg:ml-60"
        ]}>

        <Layouts.navbar title="Tickets" current_user={@current_user} notifications={@notifications}
        show_notifications={@show_notifications} show_all_notifications={@show_all_notifications} sidebar_collapsed={@sidebar_collapsed} mobile_sidebar_open={@mobile_sidebar_open} />

        <main class="flex-1 min-w-0 w-full overflow-x-hidden p-4">

            <!-- Page Header -->
            <div class="mb-6 flex items-center justify-between">
              <div>
                <h3 class="text-xl font-semibold text-gray-900 dark:text-white">
                 All Tickets
                </h3>

                <p class="mt-1 text-sm text-gray-500 dark:text-gray-400">
                  Manage and monitor support tickets.
                </p>
              </div>

            <.link
              href={~p"/tickets/new"}
              class="inline-flex items-center gap-2 rounded-lg
                    bg-blue-600 px-4 py-2
                    text-sm font-medium text-white
                    hover:bg-blue-500 transition"
            >
              <.icon name="hero-plus" class="size-4" />
              New Ticket
            </.link>
          </div>

          <!-- Table -->
          <div
            class="overflow-hidden rounded-xl border border-gray-200
                  bg-white shadow-sm
                  dark:border-gray-800 dark:bg-gray-950"
          >
            <div class="overflow-x-auto">
              <table class="w-full text-left text-sm">

                <thead
                  class="border-b border-gray-200 bg-gray-50
                        text-xs uppercase text-gray-500
                        dark:border-gray-800 dark:bg-gray-900 dark:text-gray-400"
                >
                  <tr>
                    <th class="px-5 py-4">ID</th>
                    <th class="px-5 py-4">Judul</th>
                    <th class="px-5 py-4">Deskripsi</th>
                    <th class="px-5 py-4">Kategori</th>
                    <th class="px-5 py-4">Status</th>
                    <th class="px-5 py-4">Actions</th>
                  </tr>
                </thead>

                <tbody class="divide-y divide-gray-200 dark:divide-gray-800">

                  <%= if Enum.empty?(@tickets) do %>

                    <tr>
                      <td
                        colspan="5"
                        class="px-5 py-12 text-center text-gray-500 dark:text-gray-400"
                      >
                        <div class="flex flex-col items-center gap-2">

                          <.icon
                            name="hero-ticket"
                            class="size-10 text-gray-300 dark:text-gray-700"
                          />

                          <p class="font-medium">
                            No tickets found
                          </p>

                          <p class="text-xs">
                            Create a new ticket to get started.
                          </p>

                        </div>
                      </td>
                    </tr>

                  <% else %>

                    <%= for ticket <- @tickets do %>

                      <tr
                        class="hover:bg-gray-50
                              dark:hover:bg-gray-900/50 transition"
                      >
                        <td class="px-5 py-4 font-mono text-xs text-gray-500">
                          #{ticket.id}
                        </td>

                        <td class="px-5 py-4 font-medium text-gray-900 dark:text-white">
                          {ticket.title}
                        </td>

                        <td class="max-w-md truncate px-5 py-4 text-gray-500 dark:text-gray-400">
                          {ticket.description}
                        </td>

                        <td class="px-5 py-4 text-gray-600 dark:text-gray-400">
                          {ticket.category_id}
                        </td>

                        <td class="px-5 py-4">
                          <span
                            class="inline-flex rounded-full px-2.5 py-1
                                  text-xs font-medium
                                  bg-blue-100 text-blue-700
                                  dark:bg-blue-900/40 dark:text-blue-300"
                          >
                            {ticket.status}
                          </span>
                        </td>

                        <td class="px-5 py-4">
                          <div class="flex items-center justify-start gap-2">
                            <.link
                              href={~p"/tickets/#{ticket.id}"}
                              class="inline-flex size-9 items-center justify-center rounded-lg
                                    text-gray-500
                                    hover:bg-gray-100 hover:text-blue-600
                                    dark:text-gray-400
                                    dark:hover:bg-gray-800 dark:hover:text-blue-400"
                              title="Lihat detail"
                            >
                              <.icon name="hero-eye" class="size-5" />
                            </.link>

                            <button
                              phx-click="show_modal_edit"
                              phx-value-id={ticket.id}
                              type="button"
                              class="inline-flex size-9 items-center justify-center rounded-lg
                                    text-gray-500
                                    hover:bg-gray-100 hover:text-yellow-600
                                    dark:text-gray-400
                                    dark:hover:bg-gray-800 dark:hover:text-yellow-400"
                              title="Edit ticket"
                            >
                              <.icon name="hero-pencil-square" class="size-5" />
                            </button>

                            <button
                              type="button"
                              phx-click="delete_ticket"
                              phx-value-id={ticket.id}
                              data-confirm="Apakah kamu yakin ingin menghapus ticket ini?"
                              class="inline-flex size-9 items-center justify-center rounded-lg
                                    text-gray-500
                                    hover:bg-gray-100 hover:text-red-600
                                    dark:text-gray-400
                                    dark:hover:bg-gray-800 dark:hover:text-red-400"
                              title="Hapus ticket"
                            >
                              <.icon name="hero-trash" class="size-5" />
                            </button>

                          </div>
                        </td>
                      </tr>

                    <% end %>

                  <% end %>

                </tbody>
              </table>
            </div>
          </div>

        </main>
      </div>
    </div>
    <Layouts.flash_group flash={@flash} />
    <Layouts.modal_delete show_modal_delete={@show_modal_delete} />
    <Layouts.modal_edit_ticket show_modal_edit={@show_modal_edit} edit_ticket_data={@edit_ticket_data} />
    """
  end
end

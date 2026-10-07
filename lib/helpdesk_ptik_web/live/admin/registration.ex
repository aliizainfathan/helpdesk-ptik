defmodule HelpdeskPtikWeb.Live.Admin.Registration do
  use HelpdeskPtikWeb, :live_view
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtikWeb.Helper.Style
  alias HelpdeskPtikWeb.Helper.HelperTask

  @impl true
  def mount(_params, session, socket) do
      current_user =
        if user_token = session["user_token"] do
          case Accounts.get_user_by_session_token(user_token) do
            {user, _timestap} -> user
            nil -> nil
          end

        end

      regist_request = Helpdesk.get_registration_request()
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
      |> assign(:req_registration, regist_request)
      |> assign(:notifications, all_notifications_user)
      |> assign(:show_notifications, false)
      |> assign(:show_all_notifications, false)
      |> assign(:show_modal_delete, false)
      |> assign(:show_modal_edit, false)
      |> assign(:delete_notification_id, nil)
      |> assign(:edit_ticket_data, nil)
    }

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
    <div class="flex h-screen overflow-hidden bg-gray-50 text-gray-900 dark:bg-gray-900 dark:text-white font-poppins">

      <Layouts.sidebar_admin current_user={@current_user} current_path={@current_path} />

      <div class="flex min-w-0 flex-1 flex-col">

        <Layouts.navbar title="Registrasi Pengguna" current_user={@current_user} notifications={@notifications}
        show_notifications={@show_notifications} show_all_notifications={@show_all_notifications} />

        <main class="flex-1 overflow-y-hidden p-6">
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
                    <th class="px-5 py-4">No</th>
                    <th class="px-5 py-4">NIM</th>
                    <th class="px-5 py-4">Nama</th>
                    <th class="px-5 py-4">Email</th>
                    <th class="px-5 py-4">Tanggal Daftar</th>
                    <th class="px-5 py-4">Status</th>
                    <th class="px-5 py-4">Actions</th>
                  </tr>
                </thead>

                <tbody class="divide-y divide-gray-200 dark:divide-gray-800">

                  <%= if Enum.empty?(@req_registration) do %>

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

                    <%= for {req, index} <- Enum.with_index(@req_registration) do %>

                      <tr
                        class="hover:bg-gray-50
                              dark:hover:bg-gray-900/50 transition text-xs"
                      >
                        <td class="px-5 py-4 font-mono text-xs text-gray-500">
                          <%= index + 1 %>
                        </td>

                        <td class="px-5 py-4 font-medium text-gray-900 dark:text-white">
                          <%= req.nim %>
                        </td>

                        <td class="max-w-md truncate px-5 py-4 text-gray-500 dark:text-gray-400">
                          <%= req.name %>
                        </td>

                        <td class="px-5 py-4 text-gray-600 dark:text-gray-400">
                          <%= req.email %>
                        </td>
                        <td class="px-5 py-4 text-gray-600 dark:text-gray-400">
                          <% {tanggal, jam} = HelperTask.convert_utc_datetime(req.inserted_at) %>
                          <%= tanggal %>, <%= jam %>
                        </td>

                        <td class="px-5 py-4">
                          <span
                            class={["inline-flex rounded-full px-2.5 py-1
                                  text-xs font-medium", Style.color_status_registration(req.status)]}
                          >
                            <%= String.capitalize(req.status) %>
                          </span>
                        </td>

                        <td class="px-5 py-4">
                          <div class="flex items-center justify-start gap-2">
                            <.link
                              href={~p"/admin/registration/detail/#{req.id}"}
                              class="flex text-xs justify-center items-center gap-1
                                px-3 py-1 bg-blue-300 rounded-md border border-blue-400
                                shadow-sm text-gray-900 hover:bg-blue-400"
                              title="Lihat detail"
                            >
                              <.icon name="hero-eye" class="size-5" />
                              <span>Lihat Detail</span>
                            </.link>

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

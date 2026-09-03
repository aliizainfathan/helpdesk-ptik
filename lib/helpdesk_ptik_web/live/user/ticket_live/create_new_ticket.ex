defmodule HelpdeskPtikWeb.Live.User.TicketLive.CreateNewTicket do
  use HelpdeskPtikWeb, :live_view

  alias HelpdeskPtik.Repo
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtik.Gallery.Minio
  alias HelpdeskPtik.TicketHistory

    @impl true
    def mount(_params, session, socket) do
      current_user =
        if user_token = session["user_token"] do
          case Accounts.get_user_by_session_token(user_token) do
            {user, _timestap} -> user
            nil -> nil
          end
        end

      {:ok,
      socket
      |> assign(:current_user, current_user)
      |> assign(:form_params, %{})
      |> allow_upload(:photo,
       accept: ~w(.jpg .jpeg .png .webp),
       max_entries: 1,
       max_file_size: 10_000_000
     )}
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
      IO.inspect(params, label: "=== PARAMS ===")

      IO.inspect(
        socket.assigns.uploads.photo.entries,
        label: "=== PHOTO ENTRIES ==="
      )

      # get user_id to params
      user_id = socket.assigns.current_user.id

      # get technisian_id to paramss
      all_technisian_id = Helpdesk.get_technicians_by_category(params["category_id"])

      technisian_id = Enum.random(all_technisian_id).technician_id

      # insert user_id and technisian_id to params
      params =
        params
        |> Map.put("user_id", user_id)
        |> Map.put("technician_id", technisian_id)


      case Helpdesk.create_ticket(params) do
        {:ok, ticket} ->
          Phoenix.PubSub.broadcast(HelpdeskPtik.PubSub, "technician:#{technisian_id}", {:ticket_created, ticket})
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
                  {:ok, ticket} ->
                    IO.inspect(ticket.photo_key, label: "=== PHOTO KEY ===")
                    {:ok, object_key}

                  {:error, changeset} ->
                    IO.inspect(changeset, label: "=== UPDATE ERROR ===")
                    {:postpone, changeset}
                end

              {:error, reason} ->
                IO.inspect(reason, label: "=== MINIO ERROR ===")
                {:postpone, reason}
            end
          end)

          # insert log ticket
          %TicketHistory{
            action: "system",
            old_value: "-",
            new_value: "-",
            ticket_id: ticket.id,
            user_id: ticket.user_id,
            description: "Create ticket"
            }
          |> Repo.insert()

          {:noreply, socket}

        {:error, changeset} ->
          {:noreply, assign(socket, :form, to_form(changeset))}
        end
      end

    @impl true
    def render(assigns) do
      ~H"""
        <div class="flex min-h-screen bg-gray-50 text-gray-900 dark:bg-gray-900 dark:text-white">
          <Layouts.sidebar current_user={@current_user} />
          <div class="flex flex-col flex-1 min-w-0">
            <Layouts.navbar title="Create New Ticket" current_user={@current_user} />

            <main class="flex-1 p-6 overflow-y-auto">

             <!-- Breadcrumb -->
              <div class="mb-1">
                <.link
                  navigate={~p"/tickets"}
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
                    Create a new ticket in fields.
                  </p>
                </div>
              </div>

              <!-- Form create -->
              <div class="overflow-hidden rounded-xl border border-gray-200
                  bg-white shadow-sm
                  dark:border-gray-800 dark:bg-gray-950">
                <div class="text-center p-2 font-bold bg-gray-50 dark:bg-gray-800">
                  <h4>Create your ticket now!</h4>
                </div>
                <form phx-submit="create_ticket" name="form-new-ticket" phx-change="validate" class="w-full max-w-2xl mx-auto p-2" id="form-new-ticket">
                  <div class="border border-gray-200 bg-white p-6 shadow-sm dark:border-gray-800 dark:bg-gray-900">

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
                            Title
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
                          />
                        </div>

                        <div>
                          <label
                            for="category_id"
                            class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300"
                          >
                            Category
                          </label>

                          <select
                            id="category_id"
                            name="category_id"
                            class="w-full rounded-lg border border-gray-300 bg-white px-3 py-2 text-sm
                                  text-gray-900 outline-none transition
                                  focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                                  dark:border-gray-700 dark:bg-gray-800 dark:text-white"
                          >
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

                        <div>
                          <label
                            for="priority"
                            class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300"
                          >
                            Priority
                          </label>

                          <select
                            id="priority"
                            name="priority"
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

                        <div>
                          <label
                            for="description"
                            class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300"
                          >
                            Description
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

                        <button
                          type="button"
                          onclick="history.back()"
                          class="rounded-lg border border-gray-300 px-4 py-2 text-sm font-medium
                                text-gray-700 transition hover:bg-gray-50
                                dark:border-gray-700 dark:text-gray-300 dark:hover:bg-gray-800"
                        >
                          Cancel
                        </button>

                        <button
                          type="submit"
                          class="rounded-lg bg-sky-600 px-5 py-2 text-sm font-medium
                                text-white transition hover:bg-sky-700
                                focus:outline-none focus:ring-2 focus:ring-sky-500 focus:ring-offset-2"
                        >
                          Create Ticket
                        </button>
                      </div>
                    </div>
                </form>
              </div>
            </main>
          </div>
        </div>
      """
    end
end

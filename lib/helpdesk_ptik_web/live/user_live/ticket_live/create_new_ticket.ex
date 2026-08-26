defmodule HelpdeskPtikWeb.Live.TicketLive.CreateNewTicket do
  use HelpdeskPtikWeb, :live_view

  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtik.Gallery.Minio

    @impl true
    def mount(_params, session, socket) do
      current_user =
        if user_token = session["user_token"] do
          Accounts.get_user_by_session_token(user_token)
        end

      {:ok,
      socket
      |> assign(:current_user, current_user)
      |> allow_upload(:photo,
       accept: ~w(.jpg .jpeg .png .webp),
       max_entries: 1,
       max_file_size: 10_000_000
     )}
    end

    @impl true
    def handle_event("create_ticket", _params, socket) do
      consume_uploaded_entries(socket, :photo, fn %{path: path}, entry ->
        case Minio.upload(path, entry.client_name) do
          {:ok, response} -> {:ok, entry.client_name}
          IO.inspect(response, label: "MINIO SUCCESS")
          {:error, reason} -> {:postpone, reason}
        end
      end)
    end

    @impl true
    def render(assigns) do
      ~H"""
        <div class="flex min-h-screen bg-gray-50 text-gray-900 dark:bg-gray-900 dark:text-white">
          <Layouts.sidebar current_user={@current_user} />
          <div class="flex flex-col flex-1 min-w-0">
            <Layouts.navbar title="Create New Ticket" current_user={@current_user} />

            <main class="flex-1 p-6 overflow-y-auto">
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
                <form phx-submit="create-ticket" name="form-new-ticket" class="w-full max-w-2xl mx-auto p-2">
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
                                  dark:placeholder:text-gray-500"
                          />
                        </div>

                        <div>
                          <label
                            for="category"
                            class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300"
                          >
                            Category
                          </label>

                          <select
                            id="category"
                            name="category"
                            class="w-full rounded-lg border border-gray-300 bg-white px-3 py-2 text-sm
                                  text-gray-900 outline-none transition
                                  focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                                  dark:border-gray-700 dark:bg-gray-800 dark:text-white"
                          >
                            <option value="none">Select category</option>
                            <option value="hardware">Hardware</option>
                            <option value="software">Software</option>
                            <option value="network">Network</option>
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
                            <option value="none">Select priority</option>
                            <option value="low">Low</option>
                            <option value="medium">Medium</option>
                            <option value="high">High</option>
                            <option value="urgent">Urgent</option>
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
                          ></textarea>
                        </div>

                        <div>
                          <label
                            for="attachment"
                            class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300"
                          >
                            Attachment
                          </label>

                          <input
                            id="attachment"
                            name="attachment"
                            type="file"
                            class="w-full rounded-lg border border-gray-300 bg-white text-sm
                                  text-gray-600
                                  file:mr-4 file:border-0
                                  file:bg-gray-100 file:px-4 file:py-2
                                  file:text-sm file:font-medium
                                  dark:border-gray-700 dark:bg-gray-800 dark:text-gray-400
                                  dark:file:bg-gray-700 dark:file:text-gray-200"
                          />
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

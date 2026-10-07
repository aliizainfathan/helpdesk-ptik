defmodule HelpdeskPtikWeb.Live.Admin.DetailRegistration do
  use HelpdeskPtikWeb, :live_view
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtikWeb.Helper.Style
  alias HelpdeskPtikWeb.Helper.HelperTask
  alias HelpdeskPtik.Siakad
  alias HelpdeskPtik.Gallery.Minio

  @impl true
  def mount(%{"id" => id}, session, socket) do
      current_user =
        if user_token = session["user_token"] do
          case Accounts.get_user_by_session_token(user_token) do
            {user, _timestap} -> user
            nil -> nil
          end

        end

      registration_requset_by_id = Helpdesk.get_registration_request_by_id(id)
      all_notifications_user = Helpdesk.get_all_notification_by_user(current_user.id)
      {:ok, student} = Siakad.find_student_by_nim(registration_requset_by_id.nim)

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
      |> assign(:req_registration, registration_requset_by_id)
      |> assign(:data_mahasiswa, student)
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

        <main class="max-h-screen overflow-y-hidden p-6">
          <.link navigate={~p"/admin/registration"}
            class="w-full flex items-center justify-start gap-1 text-xs
              text-blue-400">
            <.icon name="hero-arrow-left" />
            <span>Kembali ke Daftar Registrasi</span>
          </.link>

          <div class="w-full px-5 py-4 bg-white mt-5 rounded-md shadow-xs">
            <div class="flex justify-between">
              <span class="font-semibold">Detail Registrasi</span>
              <span
                class={["inline-flex rounded-full px-2.5 py-1
                      text-xs font-medium", Style.color_status_registration(@req_registration.status)]}
              >
                <%= String.capitalize(@req_registration.status) %>
              </span>
            </div>

            <!--- Content --->
              <div class="grid grid-cols-1 sm:grid-cols-2 mt-3 gap-4">
                <div class="rounded-md bg-gray-50 px-4 py-2
                    border border-gray-200 w-auto">
                  <div>
                    <.icon name="hero-user" class="size-5"/>
                    <span class="font-semibold text-sm">Data Mahasiswa</span>
                  </div>
                  <div class="flex w-auto mt-5">
                    <div class="flex flex-col gap-2 text-xs text-gray-500 w-40">
                      <div class="flex items-center justify-start">
                        Nama
                      </div>
                      <div class="flex items-center justify-start">
                        NIM
                      </div>
                      <div class="flex items-center justify-start">
                        Program Studi
                      </div>
                      <div class="flex items-center justify-start">
                        Fakultas
                      </div>
                      <div class="flex items-center justify-start">
                        Email
                      </div>
                      <div class="flex items-center justify-start">
                        Tanggal Daftar
                      </div>
                    </div>
                    <div class="flex flex-1 flex-col gap-2 text-xs text-gray-500">
                      <div class="flex items-center justify-start">
                        <%= @req_registration.name %>
                      </div>
                      <div class="flex items-center justify-start">
                        <%= @req_registration.nim %>
                      </div>
                      <div class="flex items-center justify-start">
                         <%= @data_mahasiswa["study_program"] %>
                      </div>
                      <div class="flex items-center justify-start">
                        <%= @data_mahasiswa["faculty"] %>
                      </div>
                      <div class="flex items-center justify-start">
                        <%= @req_registration.email %>
                      </div>
                      <div class="flex items-center justify-start">
                         <% {tanggal, jam} = HelperTask.convert_utc_datetime(@req_registration.inserted_at) %>
                          <%= tanggal %>, <%= jam %>
                      </div>
                    </div>
                  </div>
                </div>

                <div class="rounded-md bg-gray-50 px-4 py-2
                    border border-gray-200 w-auto">
                  <div>
                    <.icon name="hero-paper-clip" class="size-5"/>
                    <span class="font-semibold text-sm">Dokumen KTM</span>
                  </div>
                  <div class="flex w-auto mt-5">
                    <div class="h-auto w-auto shrink-0 overflow-hidden bg-gray-200 dark:bg-gray-800">
                      <img
                        src={Minio.url(@req_registration.ktm_key)}
                        alt="photo ktm"
                        class="h-full w-full object-cover"
                      />
                    </div>
                  </div>
                </div>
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

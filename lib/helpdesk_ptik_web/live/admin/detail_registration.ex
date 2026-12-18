defmodule HelpdeskPtikWeb.Live.Admin.DetailRegistration do
  use HelpdeskPtikWeb, :live_view
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtikWeb.Helper.Style
  alias HelpdeskPtikWeb.Helper.HelperTask
  alias HelpdeskPtik.Siakad
  alias HelpdeskPtik.Gallery.Minio
  alias HelpdeskPtik.Mailer
  alias HelpdeskPtik.Helpdesk.Email
  alias HelpdeskPtik.Repo
  alias HelpdeskPtik.Accounts.User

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
      notification_user = Helpdesk.get_notifications_by_user(current_user.id)
      {:ok, student} = Siakad.find_student_by_nim(registration_requset_by_id.nim)

       if connected?(socket) do
          Phoenix.PubSub.subscribe(
            HelpdeskPtik.PubSub,
            "notifications:admin:#{current_user.id}"
          )
       end

      {:ok,
      socket
      |> assign(:current_user, current_user)
      |> assign(:req_registration, registration_requset_by_id)
      |> assign(:data_mahasiswa, student)
      |> assign(:notifications, notification_user)
      |> assign(:all_notifications_user, all_notifications_user)
      |> assign(:show_notifications, false)
      |> assign(:show_all_notifications, false)
      |> assign(:show_modal_reject_registration, false)
      |> assign(:show_modal_accept_registration, false)
      |> assign(:show_photo, false)
      |> assign(:show_modal_edit, false)
      |> assign(:delete_notification_id, nil)
      |> assign(:show_profile, false)
      |> assign(:sidebar_collapsed, false)
      |> assign(:mobile_sidebar_open, false)
      |> assign(:show_modal_delete, false)
    }

  end

  @impl true
  def handle_event("close_modal_reject", _, socket) do
    {:noreply,
      socket
        |> assign(:show_modal_reject_registration, false)
    }
  end

  @impl true
  def handle_event("accept-registration", _, socket) do
    {:noreply,
      socket
        |> assign(:show_modal_accept_registration, true)
    }
  end

   @impl true
  def handle_event("close_modal_accept", _, socket) do
    {:noreply,
      socket
        |> assign(:show_modal_accept_registration, false)
    }
  end


  @impl true
  def handle_event("approve_registration", %{"id" => id}, socket) do
    id_request = String.to_integer(id)
    req = Helpdesk.get_registration_request_by_id(id_request)
    IO.inspect(req, label: "data form" )
    if is_nil(req) do
      {:noreply,
      socket
      |> put_flash(:error, "Data registrasi tidak ditemukan.")}
    else
      result =
        Repo.transaction(fn ->
          case Helpdesk.update_registration_request(req, %{
                reject_reason: nil,
                status: "approved"
              }) do
            {:ok, updated_req} ->
              attrs_user = %{
                email: updated_req.email,
                name: updated_req.name,
                role: "user",
                hashed_password: updated_req.password,
                confirmed_at: DateTime.utc_now()
              }

              case User.register_user_with_hashed_password(attrs_user) do
                {:ok, user} ->
                  attrs_detail_user = %{
                    nim: updated_req.nim,
                    faculty: updated_req.faculty,
                    study_program: updated_req.study_program,
                    user_id: user.id
                  }

                  case Helpdesk.insert_student_profile(attrs_detail_user) do
                    {:ok, _student_profile} ->
                      updated_req

                    {:error, changeset} ->
                      Repo.rollback(changeset)
                  end

                {:error, changeset} ->
                  Repo.rollback(changeset)
              end

            {:error, changeset} ->
              Repo.rollback(changeset)
          end
        end)

      case result do
        {:ok, updated_registration} ->
          case Mailer.deliver(
                Email.registration_accepted(updated_registration.email)
              ) do
            {:ok, _email} ->
              {:noreply,
              socket
              |> assign(:req_registration, updated_registration)
              |> assign(:show_modal_accept_registration, false)
              |> put_flash(:info, "Pengguna berhasil disetujui dan email telah dikirim.")}

            {:error, _reason} ->
              {:noreply,
              socket
              |> assign(:req_registration, updated_registration)
              |> assign(:show_modal_accept_registration, false)
              |> put_flash(:warning, "Pengguna berhasil dibuat, tetapi email gagal dikirim.")}
          end

        {:error, reason} ->
          IO.inspect(reason, label: "error setujui")
          {:noreply,
          socket
          |> put_flash(:error, "Gagal menyetujui registrasi email sudah terdaftar di database.")}
      end
    end
  end

  @impl true
  def handle_event("reject-registration", %{"id" => id}, socket) do
    {:noreply,
    socket
    |> assign(:show_modal_reject_registration, true)
    |> assign(:id_registration, id)}
  end

  @impl true
  def handle_event("confirm-reject-registration", params, socket) do
    id_request = socket.assigns.req_registration.id

    req = Helpdesk.get_registration_request_by_id(id_request)
    case Helpdesk.update_registration_request(req, %{reject_reason: params["reason"],
      status: "rejected"}) do
      {:ok, req} ->
        update_registration = Helpdesk.get_registration_request_by_id(req.id)
        case Mailer.deliver(Email.registration_declined(update_registration.email, update_registration.rejected_reason)) do
          {:ok, _email} -> {:noreply, socket}
          {:error, reason} -> {:error, reason}
        end
        {:noreply,
          socket
            |> assign(req_registration: update_registration)
            |> assign(:show_modal_reject_registration, false)
            |> put_flash(:info, "Registrasi pengguna telah ditolak.")
        }
      {:error, changeset} -> {:error, changeset}
    end
  end

  @impl true
  def handle_event("detail-photo", %{"url" => url}, socket) do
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
  def handle_event("open-profile", _, socket) do
    {:noreply, update(socket, :show_profile, &(!&1))}
  end

   @impl true
  def handle_event("toggle-sidebar", _params, socket) do
    {:noreply,
      update(socket, :sidebar_collapsed, fn collapsed ->
        not collapsed
      end)}
  end

  def handle_event("toggle-mobile-sidebar", _params, socket) do
  {:noreply,
   update(socket, :mobile_sidebar_open, &(!&1))}
  end

  def handle_event("close-mobile-sidebar", _params, socket) do
    {:noreply, assign(socket, :mobile_sidebar_open, false)}
  end

  @impl true
  def handle_event("notification-button", _, socket) do
    {:noreply, assign(socket, :show_notifications, true)}
  end

  @impl true
  def handle_event("close-notifications", _, socket) do
    {:noreply, assign(socket, :show_notifications, false)}
  end

  @impl true
  def handle_event("read-notification", %{"id" => id}, socket) do
    notification_id = String.to_integer(id)

    case Helpdesk.read_notification(notification_id) do
      {:ok, _notification} ->
        notifications =
          Helpdesk.get_all_notification_by_user(socket.assigns.current_user.id)

        {:noreply,
        socket
        |> assign(:notifications, notifications)
        |> push_navigate(to: ~p"/admin/registration")}

      {:error, _changeset} ->
        {:noreply,
        put_flash(socket, :error, "Gagal membaca notifikasi.")}
    end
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
    {:noreply,
     socket
     |> assign(:show_modal_delete, true)
     |> assign(:delete_notification_id, id)}
  end

  @impl true
  def handle_event("cancel", _, socket) do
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
           Enum.reject(notifications, &(&1.id == notification_id))
         end)
         |> assign(:show_modal_delete, false)
         |> assign(:delete_notification_id, nil)
         |> put_flash(:info, "Notifikasi berhasil dihapus.")}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Gagal menghapus notifikasi.")}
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
    IO.inspect(URI.parse(uri).path, label: "nama pathnya======")
    {:noreply,
      socket
        |> assign(:current_path, URI.parse(uri).path)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="flex min-h-screen bg-gray-50 text-gray-900 dark:bg-gray-900 dark:text-white font-poppins">

      <Layouts.sidebar_admin current_user={@current_user} current_path={@current_path} sidebar_collapsed={@sidebar_collapsed}
          mobile_sidebar_open={@mobile_sidebar_open}/>

        <div class={[
          "flex min-h-screen min-w-0 flex-1 flex-col",
          "transition-[margin] duration-300 ease-in-out",
          @sidebar_collapsed && "lg:ml-16",
          !@sidebar_collapsed && "lg:ml-60"
        ]}>

        <Layouts.navbar title="Registrasi Pengguna"
        description="Kelola permintaan registrasi pengguna" current_user={@current_user} notifications={@notifications}
        show_notifications={@show_notifications} show_all_notifications={@show_all_notifications} all_notifications_user={@all_notifications_user}
          show_profile={@show_profile} sidebar_collapsed={@sidebar_collapsed}
          mobile_sidebar_open={@mobile_sidebar_open}/>

        <main class="flex-1 min-w-0 w-full overflow-x-hidden px-4 py-2">
          <div class="mb-2 mt-2 flex flex-wrap items-center justify-between gap-3 px-2">
            <div>
              <div class="mb-2 flex items-center gap-2 text-xs text-gray-500 dark:text-gray-400">
                <.link navigate={~p"/admin/registration"} class="hover:text-blue-600">
                  Kembali ke daftar registrasi
                </.link>
                <.icon name="hero-chevron-right" class="size-3"/>
                <span class="text-gray-800 dark:text-gray-200">
                  Detail Registrasi Pengguna
                </span>
              </div>
            </div>

          </div>
          <div class="w-full px-5 py-4 bg-white rounded-md shadow-xs dark:bg-gray-800">
            <div class="flex items-start justify-between">
              <span class="font-semibold">Detail Registrasi</span>

              <div class="flex flex-col items-end gap-3">
                <div
                  class={[
                    "inline-flex rounded-full px-2.5 py-1 text-xs font-medium",
                    Style.color_status_registration(@req_registration.status)
                  ]}
                >
                  <%= String.capitalize(@req_registration.status) %>
                </div>

                <div class="flex items-center gap-2 text-sm">
                  <button
                    phx-click="reject-registration" phx-value-id={@req_registration.id}
                    class="rounded-md border border-red-400 bg-red-50 px-3 py-1.5
                          font-medium text-red-500 hover:bg-red-100 hover:cursor-pointer"
                  >
                    Tolak
                  </button>

                  <button
                    phx-click="accept-registration"
                    class="rounded-md bg-blue-500 px-3 py-1.5
                          font-medium text-white hover:bg-blue-600 hover:cursor-pointer"
                  >
                    Setujui
                  </button>
                </div>
              </div>
            </div>

              <div class="grid grid-cols-1 sm:grid-cols-2 mt-3 gap-4">
                <div>
                  <div class="rounded-md bg-gray-50 px-4 py-2
                    border border-gray-200 w-auto dark:bg-gray-900">
                    <div>
                      <.icon name="hero-user" class="size-5"/>
                      <span class="font-semibold text-sm">Data Mahasiswa</span>
                    </div>
                    <div class="flex w-auto mt-5">
                      <div class="flex flex-col gap-2 text-xs text-gray-500 w-40">
                        <table class="w-full text-left text-xs text-gray-700">
                          <tbody class="divide-y divide-gray-100">
                            <tr>
                              <th class="py-2.5 pr-4 font-semibold text-gray-900 w-1/3 dark:text-white">Nama</th>
                              <td class="py-2.5 text-gray-600 dark:text-gray-300"><%= @req_registration.name %></td>
                            </tr>
                            <tr>
                              <th class="py-2.5 pr-4 font-semibold text-gray-900 dark:text-white">NIM</th>
                              <td class="py-2.5 text-gray-600 dark:text-gray-300"><%= @req_registration.nim %></td>
                            </tr>
                            <tr>
                              <th class="py-2.5 pr-4 font-semibold text-gray-900 dark:text-white">Program Studi</th>
                              <td class="py-2.5 text-gray-600 dark:text-gray-300"><%= @req_registration.study_program %></td>
                            </tr>
                            <tr>
                              <th class="py-2.5 pr-4 font-semibold text-gray-900 dark:text-white">Fakultas</th>
                              <td class="py-2.5 text-gray-600 dark:text-gray-300"><%= @req_registration.faculty %></td>
                            </tr>
                            <tr>
                              <th class="py-2.5 pr-4 font-semibold text-gray-900 dark:text-white">Email</th>
                              <td class="py-2.5 text-gray-600 dark:text-gray-300"><%= @req_registration.email %></td>
                            </tr>
                            <tr>
                              <th class="py-2.5 pr-4 font-semibold text-gray-900 dark:text-white">Tanggal Daftar</th>
                              <td class="py-2.5 text-gray-600 dark:text-gray-300">
                                <% {tanggal, jam} = HelperTask.convert_utc_datetime(@req_registration.inserted_at) %> WIB
                                <%= "#{tanggal}, #{jam}" %>
                              </td>
                            </tr>
                          </tbody>
                        </table>
                      </div>
                    </div>
                  </div>
                  <div class="rounded-md bg-gray-50 px-4 py-2
                    border border-gray-200 w-auto mt-4 dark:bg-gray-900">
                    <div>
                      <.icon name="hero-document-text" class="size-5"/>
                      <span class="font-semibold text-sm">Hasil Verifikasi</span>
                    </div>
                    <div class="flex w-auto mt-5">
                      <div class="flex flex-col gap-4 text-xs text-gray-500 w-full">
                        <div class="flex items-center justify-start gap-2">
                          <div class="w-fit h-fit p-1 bg-green-500 text-white rounded-full">
                            <.icon name="hero-check" />
                          </div>
                          <span class="dark:text-gray-300">Data SIAKAD berhasil diverifikasi</span>
                        </div>
                        <div class="flex items-center justify-start gap-2">
                         <div class="w-fit h-fit p-1 bg-green-500 text-white rounded-full">
                            <.icon name="hero-check" />
                          </div>
                          <span class="dark:text-gray-300">Email berhasil diverifikasi</span>
                        </div>
                        <div class="flex items-center justify-start gap-2">
                          <div class="w-fit h-fit p-1 bg-green-500 text-white rounded-full">
                            <.icon name="hero-check" />
                          </div>
                          <span class="dark:text-gray-300">KTM telah diupload</span>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>

                <div>
                  <div class="rounded-md bg-gray-50 px-4 py-2
                    border border-gray-200 w-auto shrink-0 overflow-hidden dark:bg-gray-900">
                    <div>
                      <.icon name="hero-identification" class="size-5"/>
                      <span class="font-semibold text-sm">Dokumen KTM</span>
                    </div>
                    <div class="flex w-auto mt-5 items-center justify-center">
                      <div class="w-full overflow-hidden bg-gray-200 dark:bg-gray-800 rounded-lg shadow-sm">
                        <img
                          src={Minio.url(@req_registration.ktm_key)}
                          alt="photo ktm"
                          class="h-full w-full object-contain"
                        />
                      </div>
                    </div>
                    <div class="mt-4 flex items-center justify-center">
                      <button phx-click="detail-photo"
                          phx-value-url={Minio.url(@req_registration.ktm_key)}
                        class="text-sm font-semibold text-blue-500
                          hover:cursor-pointer hover:text-blue-600">
                        <div class="flex items-center">
                          <div class="flex items-center justify-center">
                            <.icon name="hero-pencil-square" class="size-6" />
                          </div>
                          <div class="flex items-center justify-center">
                            <span>Lihat gambar penuh</span>
                          </div>
                        </div>
                      </button>
                    </div>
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
                class="relative max-w-7xl max-h-[90vh] flex gap-4"
              >
              <img
                src={@photo_url}
                alt="ticket_attachment"
                class="max-w-[85vh] rounded-lg object-contain shadow-2xl"
              />
              <div class="w-full">
                <button class="flex items-start hover:cursor-pointer hover:bg-gray-400 rounded-md transition" phx-click="close-photo">
                  <.icon name="hero-x-mark" class="font-bold text-white w-8 h-8 hover:bg-gray-900" />
                </button>
              </div>

            </div>
          </div>
      <% end %>

    <Layouts.flash_group flash={@flash} />
    <Layouts.modal_reject_registration show_modal_reject_registration={@show_modal_reject_registration} />
    <Layouts.modal_accept_registration show_modal_accept_registration={@show_modal_accept_registration} req_registration={@req_registration} />
     <Layouts.modal_delete show_modal_delete={@show_modal_delete} />
    """
  end

end

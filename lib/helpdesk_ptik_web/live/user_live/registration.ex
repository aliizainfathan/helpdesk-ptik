defmodule HelpdeskPtikWeb.UserLive.Registration do
  use HelpdeskPtikWeb, :live_view

  alias HelpdeskPtik.Accounts
  alias HelpdeskPtik.Accounts.User
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtik.Siakad
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.RegistrationRequest
  alias HelpdeskPtik.Verification
  alias HelpdeskPtik.Gallery.Minio
  alias HelpdeskPtik.Mailer
  alias HelpdeskPtik.Helpdesk.Email
  alias HelpdeskPtikWeb.Helper.HelperTask

  @impl true
  def render(assigns) do
    ~H"""

    <div class="relative min-h-screen overflow-x-hidden bg-slate-100 lg:h-screen lg:overflow-hidden font-poppins dark:bg-gray-900">
        <!-- decoration -->
         <div
              class="pointer-events-none absolute -left-32 -top-32
                    size-105 rounded-full
                    bg-blue-100/50"
            >
            </div>
          <div
            class="pointer-events-none absolute -right-32 -top-40
                  size-125 rounded-full
                  bg-blue-100/60"
          >

          <div
            class="pointer-events-none absolute -bottom-40 -left-20
                  size-100 rounded-full
                  bg-blue-50/40"
          >
          </div>

          <div
            class="pointer-events-none absolute -bottom-32 -right-32
                  size-112.5 rounded-full
                  bg-blue-100/40"
          >
          </div>

           <div
            class="pointer-events-none absolute -bottom-130 right-290
                  size-112.5 rounded-full
                  bg-blue-100/40"
          >
          </div>

          <div
            class="pointer-events-none absolute -left-220 -bottom-160
                  size-112.5 rounded-full
                  bg-blue-100/40"
          >
          </div>

          </div>
          <div
            class="pointer-events-none absolute right-[38%] top-10
                  grid grid-cols-5 gap-3 opacity-50"
          >
            <%= for _ <- 1..25 do %>
              <span class="size-1.5 rounded-full bg-blue-200"></span>
            <% end %>
          </div>

        <div class="relative z-10 min-h-screen lg:grid lg:grid-cols-2">
          <!--- content information --->
          <div class="flex min-h-screen items-center px-6 py-6 sm:px-10 lg:px-6 xl:px-16">
            <div class="mx-auto w-full max-w-2xl">
              <div class="flex items-center gap-4">
                  <div
                    class="flex size-12 items-center justify-center
                          rounded-2xl bg-blue-600
                          shadow-lg shadow-blue-600/20"
                  >
                    <.icon name="hero-lifebuoy" class="size-8 text-white" />
                  </div>

                  <div>
                    <h2 class="text-xl font-bold tracking-tight text-blue-950 dark:text-white">
                      Helpdesk <span class="text-blue-600">PTIK</span>
                    </h2>

                    <p class="text-sm font-medium text-slate-500 dark:text-white">
                      UPT TIK PUSAT KOMPUTER - UTM
                    </p>
                  </div>
                </div>
                <div>
                  <div class="mt-2">
                    <h1 class="mt-4 text-5xl font-bold leading-tight text-blue-950 sm:text-3xl dark:text-white">
                      Selamat Datang di
                      <span class="block text-blue-600">
                        Helpdesk PTIK
                      </span>
                    </h1>

                    <p class="mt-3 max-w-sm text-base leading-7 text-slate-500 sm:text-md dark:text-white">
                      Solusi cepat dan mudah untuk setiap kendala
                      teknologi informasi di lingkungan
                      Universitas Trunojoyo Madura.
                    </p>
                  </div>
                  <div class="mt-4 flex justify-center gap-4 max-w-auto">
                    <div>
                      <div
                        class="flex size-11 items-center justify-center
                              rounded-2xl bg-blue-100"
                      >
                        <.icon name="hero-bolt" class="size-6 text-blue-600" />
                      </div>

                      <p class="mt-3 text-sm font-bold text-blue-950 dark:text-blue-600">
                        Respon Cepat
                      </p>

                      <p class="mt-1 text-xs text-slate-500 dark:text-white">
                        Penanganan tiket dengan prioritas
                      </p>
                    </div>
                    <div>
                      <div
                        class="flex size-11 items-center justify-center
                              rounded-2xl bg-blue-100"
                      >
                        <.icon name="hero-shield-check" class="size-6 text-blue-600" />
                      </div>

                      <p class="mt-3 text-sm font-bold text-blue-950 dark:text-blue-600">
                        Profesional
                      </p>

                      <p class="mt-1 text-xs text-slate-500 dark:text-white">
                        Oleh tim teknisi yang berpengalaman.
                      </p>
                    </div>
                    <div>
                      <div
                        class="flex size-11 items-center justify-center
                              rounded-2xl bg-blue-100"
                      >
                        <.icon name="hero-user-group" class="size-6 text-blue-600" />
                      </div>

                      <p class="mt-3 text-sm font-bold text-blue-950 dark:text-blue-600">
                        Terintegrasi
                      </p>

                      <p class="mt-1 text-xs text-slate-500 dark:text-white">
                        Terintegrasi dengan akun kampus.
                      </p>
                    </div>
                  </div>
                </div>
                <div class="hidden sm:flex items-center justify-start mt-6">
                  <img
                    src={~p"/images/remote-worker.svg"}
                    alt="Ilustrasi Helpdesk PTIK"
                    class="h-auto w-full max-w-sm drop-shadow-sm"
                  />
                </div>
            </div>
          </div>

          <!--- content login --->
          <div class="flex items-center justify-center px-6 py-6 sm:px-10 lg:px-6 xl:px-16">
            <%= cond do %>
            <% @step == 0 -> %>
              <Layouts.registration_intro  />
            <% @step == 1 -> %>
              <Layouts.profile_verification
                verification_status={@verification_status} verification_data={@verification_data} form={@form} />
            <% @step == 2 -> %>
              <Layouts.store_data_registration verification_status={@verification_status} form={@form}
                registration_status={@registration_status} store_account_status={@store_account_status}
                registration_data={@registration_data} otp_error={@otp_error} can_resend={@can_resend} resend_seconds={@resend_seconds} />
            <% @step == 3 -> %>
              <Layouts.upload_ktm verification_status={@verification_status} form={@form}
                registration_status={@registration_status} uploads={@uploads} registration_data={@registration_data}
                verification_data={@verification_data} status_verify_regist={@status_verify_regist} status_create_regist={@status_create_regist}
                status_upload_ktm={@status_upload_ktm} />
            <% end %>
          </div>
        </div>
      </div>
      <Layouts.flash_group flash={@flash} />
      <Layouts.show_photo_modal show_photo_modal={@show_photo_modal} uploads={@uploads} />
    """
  end

  @impl true
  def mount(_params, _session, %{assigns: %{current_scope: %{user: user}}} = socket)
      when not is_nil(user) do
    {:ok, redirect(socket, to: HelpdeskPtikWeb.UserAuth.signed_in_path(socket))}
  end

  def mount(_params, _session, socket) do
    changeset = Accounts.change_user_email(%User{}, %{}, validate_unique: false)

    {:ok,
      socket
        |> assign(:step, 0)
        |> assign(:form, %{})
        |> assign(:registration_started, false)
        |> assign(:registration_data, nil)
        |> assign_form(changeset)
        |> assign(:verification_status, :form)
        |> assign(:verification_data, nil)
        |> assign(:registration_status, nil)
        |> assign(:store_account_status, nil)
        |> assign(:email_verification, nil)
        |> assign(:otp_error, nil)
        |> assign(:resend_seconds, 0)
        |> assign(:can_resend, false)
        |> assign(:show_photo_modal, false)
        |> assign(:status_verify_regist, nil)
        |> assign(:status_create_regist, nil)
        |> assign(:status_upload_ktm, nil)
        |> allow_upload(:photo,
       accept: ~w(.jpg .jpeg .png .webp),
       max_entries: 1,
       max_file_size: 10_000_000
     )
    }
  end

  @impl true
  def handle_event("save", %{"user" => user_params}, socket) do
    case Accounts.register_user(user_params) do
      {:ok, user} ->
        {:ok, _} =
          Accounts.deliver_login_instructions(
            user,
            &url(~p"/users/log-in/#{&1}")
          )

        {:noreply,
         socket
         |> put_flash(
           :info,
           "An email was sent to #{user.email}, please access it to confirm your account."
         )
         |> push_navigate(to: ~p"/users/log-in")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign_form(socket, changeset)}
    end
  end

  def handle_event("validate", params , socket) do
     {:noreply,
        socket
        |> assign(:form, params)}
  end

  def handle_event("next-page", _, socket) do
    next_step = socket.assigns.step + 1

    {:noreply,
    push_patch(socket, to: ~p"/users/register?step=#{next_step}")}
  end

  @impl true
  def handle_event("previous-page", _, socket) do
    previous_step = max(socket.assigns.step - 1, 0)

    {:noreply,
      push_patch(
        socket,
        to:
          if previous_step == 0 do
            ~p"/users/register"
          else
            ~p"/users/register?step=#{previous_step}"
          end
      )
    }
  end

  @impl true
  def handle_event("start-verification-user", params, socket) do

      verification_data = %{
        "name" =>  params["name"],
        "nim" => params["nim"],
        "birth_date"=> params["birth_date"],
        "parent_name" => params["parent_name"],
      }

      socket =
        socket
          |> assign(:verification_status, :loading)
          |> assign(:verification_data, verification_data)

      Process.send_after(self(), {:verify_student, verification_data}, 2000)

      {:noreply, socket}
  end

  @impl true
  def handle_event("back-form-verif", _, socket) do
    {:noreply, socket
      |> assign(:verification_status, :form)
      |> assign(:verification_data, nil)
      |> assign(:registration_status, :verified)
    }
  end


  @impl true
  def handle_event("create-account", params, socket) do
    verification_data = socket.assigns.verification_data

    password = params["password"]
    confirm_password = params["confirm_password"]

    if password != confirm_password do
      {:noreply,
      put_flash(socket, :error, "Confirm Password tidak sesuai dengan Password!")}
    else
      params =
        params
        |> Map.put("name", verification_data["name"])
        |> Map.put("nim", verification_data["nim"])
        |> Map.put("show_req", false)
        |> Map.put("faculty", verification_data["faculty"])
        |> Map.put("study_program", verification_data["study_program"])
        |> Map.put("password", Pbkdf2.hash_pwd_salt(password))

      email =
        params["email"]
        |> String.trim()
        |> String.downcase()

      nim = params["nim"]

      existing_request = Helpdesk.get_request_registration(email)
      existing_request_nim = Helpdesk.get_request_registration_nim(nim)

      verification = Helpdesk.get_email_verification_otp(email)

      existing_email =
        if existing_request_nim do
          existing_request_nim.email
          |> String.trim()
          |> String.downcase()
        end

      cond do
        not is_nil(existing_request_nim) and
            existing_email != email ->

          {:noreply,
          socket
          |> put_flash(
            :error,
            "NIM ini sudah digunakan untuk registrasi dengan email lain.
            Silakan gunakan email yang sebelumnya didaftarkan."
          )}

        not is_nil(existing_request) and
            not is_nil(existing_request.ktm_key) and
            not is_nil(existing_request_nim) ->

          {:noreply,
          socket
          |> assign(:registration_data, existing_request)
          |> assign(:email_verification, verification)
          |> assign(:registration_status, :success_upload_ktm)
          |> assign(:status_upload_ktm, :pending)
          |> push_patch(to: ~p"/users/register?step=3")}

        not is_nil(existing_request) and
            not is_nil(verification) and
            not is_nil(verification.verified_at) and
            not is_nil(existing_request_nim) ->

          {:noreply,
          socket
          |> assign(:registration_data, existing_request)
          |> assign(:email_verification, verification)
          |> assign(:registration_status, :account_completed)
          |> assign(:status_create_regist, :success)
          |> assign(:store_account_status, :upload_ktm)
          |> push_patch(to: ~p"/users/register?step=3")}

        not is_nil(existing_request) and
            not is_nil(existing_request_nim) ->

          send_registration_otp(socket, params)

        true ->

          changeset =
            %RegistrationRequest{}
            |> RegistrationRequest.changeset(params)

          case Ecto.Changeset.apply_action(changeset, :insert) do
            {:ok, _data} ->
              send_registration_otp(socket, params)

            {:error, changeset} ->
              {:noreply,
              socket
              |> put_flash(:error, "Mohon periksa kembali inputan Anda.")
              |> assign(:form, to_form(changeset))}
          end
      end
    end
  end

  @impl true
  def handle_event("verify-account", params, socket) do
    otp =
      [
        params["otp-1"],
        params["otp-2"],
        params["otp-3"],
        params["otp-4"],
        params["otp-5"],
        params["otp-6"]
      ]
      |> Enum.join()

    verification = socket.assigns.email_verification

    result_verify = Verification.verify_code(verification, otp)

    IO.inspect(result_verify, label: "HASIL VERIFIKASI OTP")

    case result_verify do
      {:ok, verified} ->

        existing_request =
          Helpdesk.get_request_registration(verified.email)
        result =
          case existing_request do
            nil ->
              Helpdesk.register_user(socket.assigns.registration_data)

            registration ->
              {:ok, registration}
          end

        IO.inspect(result, label: "HASIL PENYIMPANAN REGISTRASI")

        case result do
          {:ok, data} ->

            if not is_nil(data.ktm_key) do
              {:noreply,
              socket
              |> assign(:email_verification, verified)
              |> assign(:registration_data, data)
              |> assign(:registration_status, :success_upload_ktm)
              |> assign(:status_upload_ktm, :pending)
              |> push_patch(to: ~p"/users/register?step=3")}
            else
              {:noreply,
              socket
              |> assign(:email_verification, verified)
              |> assign(:registration_data, data)
              |> assign(:registration_status, :account_completed)
              |> assign(:status_create_regist, :success)
              |> assign(:store_account_status, :upload_ktm)
              |> push_patch(to: ~p"/users/register?step=3")
              |> put_flash(:info, "Code berhasil diverifikasi, silahkan melanjutkan proses upload KTM.")
            }
            end

          {:error, changeset} ->
            {:noreply,
            socket
            |> assign(:registration_changeset, changeset)
            |> put_flash(:error, "Data registrasi gagal disimpan.")}
        end

      {:error, :invalid_code} ->
        {:noreply,
        socket
        |> assign(:otp_error, "Kode OTP tidak sesuai!")}

      {:error, :expired_code} ->
        {:noreply,
        socket
        |> assign(:otp_error, "Kode OTP sudah kedaluwarsa. Silakan kirim ulang.")}

      {:error, :too_many_attempts} ->
        {:noreply,
        socket
        |> assign(:otp_error, "Batas percobaan OTP sudah tercapai.")}

      {:error, :already_verified} ->
        registration =
          Helpdesk.get_request_registration(verification.email)

        if registration do
          {:noreply,
          socket
          |> assign(:registration_data, registration)
          |> assign(:registration_status, :account_completed)
          |> assign(:status_create_regist, :success)
          |> push_patch(to: ~p"/users/register?step=3")}
        else
          {:noreply,
          socket
          |> put_flash(:error, "Data registrasi belum ditemukan.")}
        end

      {:error, reason} ->
        IO.inspect(reason, label: "ERROR VERIFIKASI OTP")

        {:noreply,
        socket
        |> assign(:otp_error, "Verifikasi gagal: #{inspect(reason)}")
        |> put_flash(:error, "Verifikasi OTP gagal. Silakan periksa kembali.")}
    end
  end


  @impl true
  def handle_event("resend-otp", _, socket) do
    verification = socket.assigns.email_verification
    case Verification.resend_code(verification) do
      {:ok, _code} ->
        Process.send_after(self(), :countdown_resend, 1_000)
        {:noreply,
        socket
        |> assign(:resend_seconds, 60)
        |> assign(:can_resend, false)
        |> assign(:otp_error, nil)}
      {:error, :cooldown} ->
          {:noreply,
            assign(socket, :otp_error, "Silakan tunggu 60 detik sebelum meminta OTP baru.")
          }

        {:error, reason} ->
          {:noreply,
            socket
            |> assign(:otp_error, "Gagal mengirim OTP: #{inspect(reason)}")
            |> put_flash(:error, "Pengiriman OTP gagal.")
          }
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
  def handle_event("show-entry-photo-ktm", _, socket) do
    {:noreply,
      socket
        |> assign(:show_photo_modal, true)
    }
  end

  @impl true
  def handle_event("close-show-photo-modal", _, socket) do
    {:noreply,
      socket
        |> assign(:show_photo_modal, false)
    }
  end


  @impl true
  def handle_event("upload-ktm", _params, socket) do
    email = socket.assigns.registration_data.email
    request_registration = Helpdesk.get_request_registration(email)
    entries = socket.assigns.uploads.photo.entries

    cond do
      Enum.empty?(entries) ->
        {:noreply,
        socket
        |> put_flash(:error, "Upload foto KTM terlebih dahulu sebelum submit!")
        |> push_patch(to: ~p"/users/register?step=3")}

      is_nil(request_registration) ->
        {:noreply,
        put_flash(socket, :error, "Data pendaftaran tidak ditemukan.")}

      true ->
        upload_entries =
          consume_uploaded_entries(socket, :photo, fn %{path: path}, entry ->
            extension = Path.extname(entry.client_name)
            filename = "#{Ecto.UUID.generate()}#{extension}"
            object_key = "ktm/#{filename}"

            case Minio.upload(path, object_key) do
              {:ok, _response} ->
                {:ok, object_key}

              {:error, reason} ->
                {:postpone, reason}
            end
          end)

        case upload_entries do
          [object_key] when is_binary(object_key) ->
            case Helpdesk.update_registration_request(
                  request_registration,
                  %{
                    ktm_key: object_key,
                    status: "pending",
                    show_req: true
                  }
                ) do
              {:ok, _updated_request} ->
                send_email(email)

                data_request = Helpdesk.get_registration_request()

                Phoenix.PubSub.broadcast(
                  HelpdeskPtik.PubSub,
                  "admin:registration_requests",
                  {:registration_request, data_request}
                )

                admin_users = Helpdesk.list_users_by_role("admin")
                Enum.each(admin_users, fn admin ->
                  notif_data = %{
                    type: "Permintaan Register Akun",
                    ticket_id: nil,
                    message: "Permintaan register akun baru dengan email #{email} telah dikirim dan menunggu persetujuan admin."
                  }

                  case Helpdesk.insert_notifications(notif_data, admin.id) do
                    {:ok, notif_admin} ->
                      Phoenix.PubSub.broadcast(
                        HelpdeskPtik.PubSub,
                        HelperTask.notifications_admin(admin.id),
                        {:notifications, notif_admin}
                      )

                    {:error, changeset} ->
                     {:error, changeset}
                  end
                end)


                {:noreply,
                socket
                |> assign(:registration_status, :success_upload_ktm)
                |> assign(:status_upload_ktm, :pending)
                |> put_flash(:info, "KTM berhasil diupload dan pengajuan berhasil dikirim!")
                |> push_patch(to: ~p"/users/register?step=3")}

              {:error, changeset} ->
                IO.inspect(changeset, label: "Gagal update registration request")

                {:noreply,
                put_flash(socket, :error, "Foto KTM berhasil diupload, tetapi gagal menyimpan data pendaftaran. Silakan coba kembali.")}
            end

          _ ->
            {:noreply,
            socket
            |> put_flash(:error, "Gagal mengupload foto KTM. Silakan coba kembali.")
            |> push_patch(to: ~p"/users/register?step=3")}
        end
    end
  end


  @impl true
  def handle_info(:countdown_resend, socket) do
    second = socket.assigns.resend_seconds
    cond do
      second > 1 ->
        Process.send_after(self(), :countdown_resend, 1_000)

        {:noreply,
          socket
            |> assign(:resend_seconds, second - 1)
        }
      second <= 1 ->
        {:noreply,
          socket
          |> assign(:resend_seconds, 0)
          |> assign(:can_resend, true)}
        true ->
          {:noreply, socket}
    end
  end

  @impl true
  def handle_info({:verify_student, verification_data}, socket) do
    # verif data
      case Siakad.verify_student(verification_data) do
        {:ok, student} ->
          {:noreply,
            socket
              |> assign(:verification_status, :success)
              |> assign(:verification_data, student)
              |> assign(:registration_status, :verified)
              |> assign(:store_account_status, :create)
              |> assign(:status_verify_regist, :success)
              |> assign(:registration_data, nil)

          }

        {:error, reason} ->
          {:noreply,
            socket
              |> assign(:verification_status, :error)
              |> put_flash(:error, reason)
          }
      end
  end

  @impl true
  def handle_params(%{"step" => step}, _uri, socket) do
    step = String.to_integer(step)
    current_step = socket.assigns.step

    can_access =
      step <= current_step or allowed_params(
        step,
        socket.assigns.registration_status
      )

    if can_access do
      {:noreply, assign(socket, :step, step)}
    else
      {:noreply,
        socket
        |> put_flash(:error, "Selesaikan langkah sebelumnya terlebih dahulu.")
        |> assign(:step, 1)
        |> push_patch(to: ~p"/users/register?step=1")}
    end
  end

  @impl true
  def handle_params(_params, _uri, socket) do
    {:noreply, assign(socket, :step, 0)}
  end

  defp allowed_params(step, regis_sts) do
    case {step, regis_sts} do
      {0, _} -> true
      {1, _} -> true

      {2, status} when status in [:verified, :account_completed, :success_upload_ktm] ->
        true

      {3, status} when status in [:account_completed, :success_upload_ktm] ->
        true

      _ ->
        false
    end
  end

  defp assign_form(socket, %Ecto.Changeset{} = changeset) do
    form = to_form(changeset, as: "user")
    assign(socket, form: form)
  end

  defp send_email(email) do
    email
      |> Email.send_email_verif_account()
      |> Mailer.deliver()
  end

  defp send_registration_otp(socket, params) do
    email =
      params["email"]
      |> String.trim()
      |> String.downcase()

    params = Map.put(params, "email", email)

    registration_result =
      case Helpdesk.get_request_registration(email) do
        nil ->
          Helpdesk.register_user(params)

        registration ->
          {:ok, registration}
      end

    case registration_result do
      {:ok, _registration} ->
        case Verification.create_verification(email) do
          {:ok, verification} ->
            Process.send_after(self(), :countdown_resend, 1_000)

            {:noreply,
            socket
            |> assign(:email_verification, verification)
            |> assign(:registration_data, params)
            |> assign(:registration_status, :verified)
            |> assign(:store_account_status, :verify)
            |> assign(:otp_error, nil)
            |> assign(:resend_seconds, 60)
            |> assign(:can_resend, false)}

          {:error, reason} ->
            {:noreply,
            socket
            |> assign(:registration_data, params)
            |> assign(:otp_error, inspect(reason))
            |> put_flash(:error, inspect(reason))}
        end

      {:error, changeset} ->
        {:noreply,
        socket
        |> assign(:registration_data, params)
        |> assign(:form, to_form(changeset))
        |> put_flash(:error, "Gagal menyimpan data registrasi.")}
    end
  end
end

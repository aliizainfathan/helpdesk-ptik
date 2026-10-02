defmodule HelpdeskPtikWeb.UserLive.Registration do
  use HelpdeskPtikWeb, :live_view

  alias HelpdeskPtik.Accounts
  alias HelpdeskPtik.Accounts.User
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtik.Siakad
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Helpdesk.Email
  alias HelpdeskPtik.Mailer
  alias HelpdeskPtik.RegistrationRequest

  @impl true
  def render(assigns) do
    ~H"""

    <div class="relative min-h-screen overflow-x-hidden bg-slate-100 lg:h-screen lg:overflow-hidden font-poppins dark:bg-gray-900">
        <!-- decoration -->
         <div
              class="pointer-events-none absolute -left-32 -top-32
                    size-[420px] rounded-full
                    bg-blue-100/50"
            >
            </div>
          <div
            class="pointer-events-none absolute -right-32 -top-40
                  size-[500px] rounded-full
                  bg-blue-100/60"
          >

          <div
            class="pointer-events-none absolute -bottom-40 -left-20
                  size-[400px] rounded-full
                  bg-blue-50/40"
          >
          </div>

          <div
            class="pointer-events-none absolute -bottom-32 -right-32
                  size-[450px] rounded-full
                  bg-blue-100/40"
          >
          </div>

           <div
            class="pointer-events-none absolute -bottom-130 right-290
                  size-[450px] rounded-full
                  bg-blue-100/40"
          >
          </div>

          <div
            class="pointer-events-none absolute -left-220 -bottom-160
                  size-[450px] rounded-full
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
              <Layouts.upload_ktm />
            <% end %>
          </div>
        </div>
      </div>
      <Layouts.flash_group flash={@flash} />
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
        |> assign(:step, 2)
        |> assign(:form, %{})
        |> assign(:registration_started, false)
        |> assign_form( changeset)
        |> assign(:verification_status, :form)
        |> assign(:verification_data, nil)
        |> assign(:registration_status, nil)
        |> assign(:store_account_status, nil)
        |> assign(:otp_error, nil)
        |> assign(:resend_seconds, 0)
        |> assign(:can_resend, false)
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

  def handle_event("previous-page", _, socket) do
     previous_page = socket.assigns.step - 1

     if (previous_page == 0) do
       {:noreply,
        socket
          |> assign(step: 0)
          |> push_patch(to: ~p"/users/register")}
     else
      {:noreply,
        push_patch(socket, to: ~p"/users/register?step=#{previous_page}")}
     end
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
    params =
      params
        |> Map.put("name", socket.assigns.verification_data["name"])
        |> Map.put("nim", socket.assigns.verification_data["nim"])

    if params["confirm_password"] != params["password"] do
      {:noreply, socket
        |> put_flash(:error, "Confirm Password tidak sesuai dengan Password!")
      }
    else
      changeset =
        %RegistrationRequest{}
        |> RegistrationRequest.changeset(params)
        |> Map.put(:action, :insert)

      case Ecto.Changeset.apply_action(changeset, :insert) do
        {:ok, _data} ->
          Process.send_after(self(), :countdown_resend, 1_000)
          {:noreply,
            socket
            |> assign(:registration_data, params)
            |> assign(:registration_status, :verified)
            |> assign(:store_account_status, :verify)
            |> assign(:otp_error, nil)
            |> assign(:resend_seconds, 60)
            |> assign(:can_resend, false)

          }

        {:error, changeset} ->
          {:noreply,
          socket
          |> put_flash(:error, "Mohon periksa kembali inputan Anda.")
          |> assign(:form, to_form(changeset))}
      end
    end
  end

  @impl true
  def handle_event("verify-account", params, socket) do
    
  end

  @impl true
  def handle_event("resend-otp", _, socket) do
    Process.send_after(self(), :countdown_resend, 1_000)
    {:noreply,
    socket
    |> assign(:resend_seconds, 60)
    |> assign(:can_resend, false)
    |> assign(:otp_error, nil)}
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

    if allowed_params(step, socket.assigns.registration_status) do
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
      {0, nil} -> true
      {1, nil} -> true
      {2, :verified} -> true
      {2, :account_completed} -> true
      {3, :account_completed} -> true
      {3, :upload_ktm} -> true
      _ -> false
    end
  end

  defp assign_form(socket, %Ecto.Changeset{} = changeset) do
    form = to_form(changeset, as: "user")
    assign(socket, form: form)
  end
end

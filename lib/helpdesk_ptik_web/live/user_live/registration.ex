defmodule HelpdeskPtikWeb.UserLive.Registration do
  use HelpdeskPtikWeb, :live_view

  alias HelpdeskPtik.Accounts
  alias HelpdeskPtik.Accounts.User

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
            <div class="bg-white py-10 px-13 rounded-md shadow-md
              shadow-blue-400/50 dark:bg-gray-800 dark:shadow-gray-500/50 max-w-md">
              <div class="flex items-center justify-center flex-col">
                <div class="flex size-12 items-center justify-center
                          rounded-2xl bg-blue-600
                          shadow-lg shadow-blue-600/20"
                  >
                  <.icon name="hero-lifebuoy" class="size-8 text-white" />
                </div>
                <div class="flex items-center justify-center flex-col">
                    <h2 class="text-xl font-bold tracking-tight text-blue-950 dark:text-white">
                      Helpdesk <span class="text-blue-600">PTIK</span>
                    </h2>

                    <p class="text-[10px] font-medium text-slate-500 dark:text-white">
                      UPT TIK PUSAT KOMPUTER - UTM
                    </p>
                </div>
              </div>

              <div class="flex items-center justify-center">
                <div class="w-full mt-10">
                  <h2 class="font-semibold">Buat Akun Baru</h2>
                  <p class="text-xs max-w-md">Isi data lengkap anda untuk melanjutkan pendaftaran dan pastikan data
                  sesuai dengan informasi profile SIAKAD.</p>
                </div>
              </div>

              <.form for={@form} id="registration_form" phx-submit="save" phx-change="validate">
                <.input
                  field={@form[:fullname]}
                  type="text"
                  label= "Full Name"
                  autocomplete="fullname"
                  spellcheck="false"
                  required
                />
                <div class="w-full flex gap-2">
                  <div class="flex-1">
                    <.input
                    field={@form[:nim]}
                    type="text"
                    label="NIM"
                    autocomplete="nim"
                    spellcheck="false"
                    required
                    />
                  </div>

                  <div class="flex-1">
                    <.input
                    field={@form[:datebirth]}
                    type="text"
                    label="Date of Birth"
                    required
                    />

                  </div>
                </div>
                 <.input
                  field={@form[:name_parent]}
                  type="text"
                  label="Full Name Parent"
                  autocomplete="name_parent"
                  spellcheck="false"
                  required
                />
                <.input
                  field={@form[:password]}
                  type="password"
                  label="Password"
                  autocomplete="password"
                  spellcheck="false"
                  required
                />

                <.button phx-disable-with="Creating account..." class="btn btn-primary w-full">
                  Create an account
                </.button>
              </.form>

              <div class="flex items-center justify-center">
                <div class="relative my-6 flex items-center justify-center w-[300px]">
                  <div class="absolute inset-x-0 h-px bg-gray-200"></div>

                  <span class="relative bg-white px-4 text-xs font-medium text-gray-400 dark:bg-gray-800">
                    Sudah punya akun? <.link navigate={~p"/users/log-in"}>Masuk di sini</.link>
                  </span>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    """
  end

  @impl true
  def mount(_params, _session, %{assigns: %{current_scope: %{user: user}}} = socket)
      when not is_nil(user) do
    {:ok, redirect(socket, to: HelpdeskPtikWeb.UserAuth.signed_in_path(socket))}
  end

  def mount(_params, _session, socket) do
    changeset = Accounts.change_user_email(%User{}, %{}, validate_unique: false)

    {:ok, assign_form(socket, changeset), temporary_assigns: [form: nil]}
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

  def handle_event("validate", %{"user" => user_params}, socket) do
    changeset = Accounts.change_user_email(%User{}, user_params, validate_unique: false)
    {:noreply, assign_form(socket, Map.put(changeset, :action, :validate))}
  end

  defp assign_form(socket, %Ecto.Changeset{} = changeset) do
    form = to_form(changeset, as: "user")
    assign(socket, form: form)
  end
end

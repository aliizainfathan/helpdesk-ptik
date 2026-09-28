defmodule HelpdeskPtikWeb.UserLive.Login do
  use HelpdeskPtikWeb, :live_view

  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Layouts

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
            <div class="bg-white py-10 px-13 rounded-md shadow-md shadow-blue-400/50 dark:bg-gray-800 dark:shadow-gray-500/50">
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
                <div class="w-[300px] mt-10">
                  <h2 class="font-semibold">Masuk ke Akun Anda</h2>
                  <p class="text-xs max-w-md">Gunakan akun Google
                  Workspace Universitas Trunojoyo untuk mengakses Helpdesk PTIK.</p>
                </div>
              </div>

              <div class="flex items-center justify-center hover:cursor-pointer">
                <.link navigate={~p"/auth/google"}
                class="flex w-[300px] items-center justify-between mt-4 rounded-full bg-blue-100 hover:bg-blue-200
                 hover:ring-2 hover:ring-blue-300 focus:outline-none border px-4 py-2 dark:bg-gray-200 dark:text-black dark:hover:bg-gray-300
                 dark:hover:ring-gray-500">
                  <div class="flex gap-2 items-center">
                    <img src={~p"/images/google.png"}
                    alt="Logo Google"
                    class="size-6"
                    />
                    <p class="font-semibold text-sm">Login dengan Akun UTM</p>
                  </div>
                  <.icon name="hero-arrow-long-right" class="flex items-center" />
                </.link>
              </div>

              <div class="flex items-center justify-center">
                <div class="relative my-6 flex items-center justify-center w-[300px]">
                  <div class="absolute inset-x-0 h-px bg-gray-200"></div>

                  <span class="relative bg-white px-4 text-xs font-medium text-gray-400 dark:bg-gray-800">
                  ATAU
                  </span>
                </div>
              </div>

                <.form
                  :let={f}
                  for={@form}
                    id="login_form_password"
                    action={~p"/users/log-in"}
                    phx-submit="submit_password"
                    phx-trigger-action={@trigger_submit}
                  >
                <div class="max-w-sm flex items-center justify-center">
                  <div class="w-[300px] ">
                    <.input
                      readonly={!!@current_scope}
                      field={f[:email]}
                      type="email"
                      label="Email"
                      autocomplete="username"
                      spellcheck="false"
                      required
                    />
                    <.input
                      field={@form[:password]}
                      type="password"
                      label="Password"
                      autocomplete="current-password"
                        spellcheck="false"
                    />

                    <div class="flex items-center justify-between">
                      <label class="text-xs font-semibold flex items-center gap-2">
                        <input type="checkbox" name={@form[:remember_me].name}
                          value="true"
                          class="rounded border-gray-300
                          text-blue-600
                          focus:ring-blue-500" />
                          Ingat saya
                      </label>
                      <.link navigate={~p"/lupapassword"} class="text-xs text-blue-600 dark:text-blue-400">
                      Lupa password?
                      </.link>
                    </div>
                  </div>
                </div>

                <div class="flex flex-col items-center justify-center mt-4">
                  <div class="text-xs flex justify-between min-w-0 gap-2">
                    <p>Don't have an Account?</p>
                    <.link navigate={~p"/users/register"} class="text-blue-600 dark:text-blue-400"> Sign Up </.link>
                  </div>
                  <.button class="btn bg-blue-100 btn-soft w-[300px] mt-2 hover:ring-2 hover:ring-blue-300
                  hover:bg-blue-300 border-1 border-gray-900 dark:bg-gray-200 dark:text-black dark:hover:bg-gray-300
                  dark:hover:ring-gray-500">
                  Log in
                    <.icon name="hero-arrow-long-right" class="flex items-center size-5" />
                  </.button>
                </div>
                </.form>
            </div>
          </div>
        </div>
      </div>
      <Layouts.flash_group flash={@flash} />
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    email =
      Phoenix.Flash.get(socket.assigns.flash, :email) ||
        get_in(socket.assigns, [:current_scope, Access.key(:user), Access.key(:email)])

    form = to_form(%{"email" => email}, as: "user")

    {:ok, assign(socket, form: form, trigger_submit: false)}
  end

  @impl true
  def handle_event("submit_password", _params, socket) do
    {:noreply, assign(socket, :trigger_submit, true)}
  end

  def handle_event("submit_magic", %{"user" => %{"email" => email}}, socket) do
    if user = Accounts.get_user_by_email(email) do
      Accounts.deliver_login_instructions(
        user,
        &url(~p"/users/log-in/#{&1}")
      )
    end

    info =
      "If your email is in our system, you will receive instructions for logging in shortly."

    {:noreply,
     socket
     |> put_flash(:info, info)}
  end

  defp local_mail_adapter? do
    Application.get_env(:helpdesk_ptik, HelpdeskPtik.Mailer)[:adapter] == Swoosh.Adapters.Local
  end
end

defmodule HelpdeskPtikWeb.UserLive.ResetPassword do
  use HelpdeskPtikWeb, :live_view

  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtik.PasswordReset


 @impl true
  def mount(_params, _session, socket) do
    {:ok,
    socket
    |> assign(:step, 0)
    |> assign(:form, to_form(%{"email" => ""}, as: :reset_password))
    |> assign(:email, "")
    |> assign(:verification, nil)
    |> assign(:can_resend, false)
    |> assign(:resend_seconds, 0)}
  end

  @impl true
  def handle_event("send_otp", %{"reset_password" => params}, socket) do
    email =
      params
      |> Map.get("email", "")
      |> String.trim()
      |> String.downcase()

    if email == "" do
      {:noreply,
      socket
      |> put_flash(:error, "Alamat email wajib diisi.")}
    else
      case PasswordReset.create_reset_code(email) do
        {:ok, verification} ->
          {:noreply,
          socket
          |> assign(:step, 1)
          |> assign(:email, email)
          |> assign(:verification, verification)
          |> assign(:can_resend, false)
          |> assign(:resend_seconds, 60)
          |> schedule_resend_countdown()
          |> put_flash(:info, "Kode OTP berhasil dikirim ke email kamu.")}

        {:error, :user_not_found} ->
          {:noreply,
          put_flash(socket, :error, "Email tidak ditemukan.")}

        {:error, :password_not_available} ->
          {:noreply,
          put_flash(socket, :error, "Akun ini tidak memiliki password untuk direset.")}

        {:error, :cooldown} ->
          {:noreply,
          put_flash(socket, :error, "Silakan tunggu sebelum meminta kode OTP kembali.")}

        {:error, reason} ->
          require Logger
          Logger.error("Gagal mengirim OTP reset password: #{inspect(reason)}")

          {:noreply,
          put_flash(socket, :error, "Gagal mengirim kode OTP. Silakan coba kembali.")}
      end
    end
  end

  @impl true
  def handle_event("verify_otp", params, socket) do
    otp =
      1..6
      |> Enum.map(fn index ->
        Map.get(params, "otp-#{index}", "")
      end)
      |> Enum.join()

    verification = socket.assigns.verification

    cond do
      is_nil(verification) ->
        {:noreply,
        socket
        |> put_flash(:error, "Silakan minta kode OTP terlebih dahulu.")
        |> assign(:step, 0)}

      String.length(otp) != 6 or not Regex.match?(~r/^\d{6}$/, otp) ->
        {:noreply,
        put_flash(socket, :error, "Masukkan enam digit kode OTP.")}

      true ->
        case PasswordReset.verify_code(verification, otp) do
          {:ok, updated_verification} ->
            form =
              to_form(
                %{
                  "password" => "",
                  "password_confirmation" => ""
                },
                as: :reset_password
              )

            {:noreply,
            socket
            |> assign(:step, 2)
            |> assign(:verification, updated_verification)
            |> assign(:form, form)
            |> assign(:can_resend, false)
            |> assign(:resend_seconds, 0)
            |> put_flash(:info, "Email berhasil diverifikasi. Silakan buat password baru.")}

          {:error, :invalid_code} ->
            updated_verification =
              PasswordReset.get_latest_reset_code(verification.user_id)

            {:noreply,
            socket
            |> assign(:verification, updated_verification)
            |> put_flash(:error, "Kode OTP yang kamu masukkan salah.")}

          {:error, :expired_code} ->
            {:noreply,
            put_flash(socket, :error, "Kode OTP sudah kedaluwarsa. Silakan kirim ulang kode.")}

          {:error, :too_many_attempts} ->
            {:noreply,
            put_flash(socket, :error, "Batas percobaan OTP telah tercapai. Silakan kirim ulang kode.")}

          {:error, :already_used} ->
            {:noreply,
            put_flash(socket, :error, "Kode OTP sudah digunakan. Silakan minta kode baru.")}

          {:error, :already_verified} ->
            {:noreply,
            socket
            |> assign(:step, 2)
            |> put_flash(:info, "Email sudah diverifikasi. Silakan buat password baru.")}

          {:error, _reason} ->

            {:noreply,
            put_flash(socket, :error, "Terjadi kesalahan saat memverifikasi OTP.")}
        end
    end
  end

  @impl true
  def handle_event("resend_otp", _params, socket) do
    verification = socket.assigns.verification

    if is_nil(verification) do
      {:noreply,
      socket
      |> assign(:step, 0)
      |> put_flash(:error, "Silakan masukkan email terlebih dahulu.")}
    else
      case PasswordReset.resend_code(verification) do
        {:ok, updated_verification} ->
          {:noreply,
          socket
          |> assign(:verification, updated_verification)
          |> assign(:can_resend, false)
          |> assign(:resend_seconds, 60)
          |> schedule_resend_countdown()
          |> put_flash(:info, "Kode OTP baru berhasil dikirim.")}

        {:error, :cooldown} ->
          {:noreply,
          put_flash(socket, :error, "Tunggu beberapa saat sebelum mengirim ulang OTP.")}

        {:error, :user_not_found} ->
          {:noreply,
          put_flash(socket, :error, "Akun tidak ditemukan.")}

        {:error, reason} ->
          require Logger
          Logger.error("Gagal mengirim ulang OTP: #{inspect(reason)}")

          {:noreply,
          put_flash(socket, :error, "Gagal mengirim ulang kode OTP.")}
      end
    end
  end

  @impl true
  def handle_event("back_to_email", _params, socket) do
    form =
      to_form(
        %{"email" => socket.assigns.email},
        as: :reset_password
      )

    {:noreply,
    socket
    |> assign(:step, 0)
    |> assign(:form, form)}
  end

  @impl true
  def handle_event("reset_password", %{"reset_password" => params}, socket) do
    password = Map.get(params, "password", "")
    confirmation = Map.get(params, "password_confirmation", "")

    verification = socket.assigns.verification

    cond do
      is_nil(verification) ->
        {:noreply,
        socket
        |> assign(:step, 0)
        |> put_flash(:error, "Silakan lakukan verifikasi email terlebih dahulu.")}

      password == "" or confirmation == "" ->
        {:noreply,
        put_flash(socket, :error, "Semua kolom password wajib diisi.")}

      String.length(password) < 12 ->
        {:noreply,
        put_flash(socket, :error, "Password minimal harus 12 karakter.")}

      password != confirmation ->
        {:noreply,
        put_flash(socket, :error, "Konfirmasi password tidak cocok.")}

      true ->
        case PasswordReset.reset_password(verification, password) do
          {:ok, _user} ->
            {:noreply,
            socket
            |> assign(:step, 0)
            |> assign(:verification, nil)
            |> assign(:email, "")
            |> assign(:form, to_form(%{"email" => ""}, as: :reset_password))
            |> put_flash(
              :info,
              "Password berhasil diperbarui. Silakan login menggunakan password baru."
            )
            |> push_navigate(to: ~p"/users/log-in")}

          {:error, :already_used} ->
            {:noreply,
            put_flash(socket, :error, "Kode OTP sudah digunakan. Silakan ulangi proses reset password.")}

          {:error, :not_verified} ->
            {:noreply,
            put_flash(socket, :error, "Email belum diverifikasi.")}

          {:error, :expired_code} ->
            {:noreply,
            socket
            |> assign(:step, 1)
            |> put_flash(:error, "Kode OTP sudah kedaluwarsa. Silakan minta kode baru.")}

          {:error, :invalid_password} ->
            {:noreply,
            put_flash(socket, :error, "Password minimal harus 12 karakter.")}

          {:error, reason} ->
            require Logger
            Logger.error("Gagal reset password: #{inspect(reason)}")

            {:noreply,
            put_flash(socket, :error, "Gagal memperbarui password. Silakan coba kembali.")}
        end
    end
  end

  defp schedule_resend_countdown(socket) do
    Process.send_after(self(), :tick_resend, 1000)
    socket
  end

  @impl true
  def handle_info(:tick_resend, socket) do
    seconds = socket.assigns.resend_seconds

    if socket.assigns.step == 1 and seconds > 0 do
      next_seconds = seconds - 1

      socket =
        socket
        |> assign(:resend_seconds, next_seconds)
        |> assign(:can_resend, next_seconds == 0)

      if next_seconds > 0 do
        schedule_resend_countdown(socket)
      end

      {:noreply, socket}
    else
      {:noreply,
      socket
      |> assign(:resend_seconds, 0)
      |> assign(:can_resend, true)}
    end
  end


  @impl true
  def render(assigns) do
    ~H"""
    <div class="relative min-h-screen overflow-x-hidden bg-slate-100 font-poppins dark:bg-gray-900 lg:h-screen lg:overflow-hidden">

      <%!-- DECORATION --%>
      <div class="pointer-events-none absolute -left-32 -top-32 size-105 rounded-full bg-blue-100/50"></div>
      <div class="pointer-events-none absolute -right-32 -top-40 size-125 rounded-full bg-blue-100/60"></div>
      <div class="pointer-events-none absolute -bottom-40 -left-20 size-100 rounded-full bg-blue-50/40"></div>
      <div class="pointer-events-none absolute -bottom-32 -right-32 size-112.5 rounded-full bg-blue-100/40"></div>
      <div class="pointer-events-none absolute -bottom-130 right-290 size-112.5 rounded-full bg-blue-100/40"></div>
      <div class="pointer-events-none absolute -left-220 -bottom-160 size-112.5 rounded-full bg-blue-100/40"></div>

      <div class="pointer-events-none absolute right-[38%] top-10 grid grid-cols-5 gap-3 opacity-50">
        <%= for _ <- 1..25 do %>
          <span class="size-1.5 rounded-full bg-blue-200"></span>
        <% end %>
      </div>

      <div class="relative z-10 min-h-screen lg:grid lg:grid-cols-2">

        <div class="flex min-h-screen items-center px-6 py-6 sm:px-10 lg:px-6 xl:px-16">
          <div class="mx-auto w-full max-w-2xl">

            <div class="flex items-center gap-4">
              <div class="flex size-12 items-center justify-center rounded-2xl bg-blue-600 shadow-lg shadow-blue-600/20">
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

            <div class="mt-2">
              <h1 class="mt-4 text-5xl font-bold leading-tight text-blue-950 sm:text-3xl dark:text-white">
                Lupa
                <span class="block text-blue-600">
                  Password?
                </span>
              </h1>

              <p class="mt-3 max-w-sm text-base leading-7 text-slate-500 dark:text-white">
                Jangan khawatir. Pulihkan akses akun Helpdesk PTIK
                dengan mudah melalui verifikasi email.
              </p>
            </div>

            <div class="mt-6 flex justify-center gap-4">
              <div>
                <div class="flex size-11 items-center justify-center rounded-2xl bg-blue-100">
                  <.icon name="hero-envelope" class="size-6 text-blue-600" />
                </div>
                <p class="mt-3 text-sm font-bold text-blue-950 dark:text-blue-600">
                  Verifikasi Email
                </p>
                <p class="mt-1 text-xs text-slate-500 dark:text-white">
                  Kode dikirim langsung ke email.
                </p>
              </div>

              <div>
                <div class="flex size-11 items-center justify-center rounded-2xl bg-blue-100">
                  <.icon name="hero-shield-check" class="size-6 text-blue-600" />
                </div>
                <p class="mt-3 text-sm font-bold text-blue-950 dark:text-blue-600">
                  Aman
                </p>
                <p class="mt-1 text-xs text-slate-500 dark:text-white">
                  Verifikasi sebelum reset password.
                </p>
              </div>

              <div>
                <div class="flex size-11 items-center justify-center rounded-2xl bg-blue-100">
                  <.icon name="hero-lock-closed" class="size-6 text-blue-600" />
                </div>
                <p class="mt-3 text-sm font-bold text-blue-950 dark:text-blue-600">
                  Terlindungi
                </p>
                <p class="mt-1 text-xs text-slate-500 dark:text-white">
                  Buat password baru yang aman.
                </p>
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

        <div class="flex items-center justify-center px-6 py-10 sm:px-10 lg:px-6 xl:px-16">

          <%= cond do %>
            <% @step == 0 -> %>
              <Layouts.reset_password_email form={@form} />

           <% @step == 1 -> %>
            <Layouts.reset_password_otp
              email={@email}
              can_resend={@can_resend}
              resend_seconds={@resend_seconds}
            />

            <% @step == 2 -> %>
              <Layouts.reset_password_new form={@form} />
          <% end %>

        </div>
      </div>
    </div>

    <Layouts.flash_group flash={@flash} />
    """
  end


end

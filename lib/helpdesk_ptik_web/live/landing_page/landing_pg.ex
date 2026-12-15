defmodule HelpdeskPtikWeb.Live.LandingPage.LandingPg do
  use HelpdeskPtikWeb, :live_view

  @impl true
  def mount(_params, _sessions, socket) do
    {:ok, socket
      |> assign(:show_mobile_menu, false)
      |> assign(:show_modal_learn_more, false)
      |> assign(:open_faq, nil)
    }
  end

  @impl true
  def handle_event("toggle-mobile-menu", _, socket) do
    {:noreply, socket
      |> update(:show_mobile_menu, &(!&1))
    }
  end

   @impl true
  def handle_event("open-modal-learn-more", _, socket) do
    {:noreply, socket
      |> assign(:show_modal_learn_more, true)
    }
  end

  @impl true
  def handle_event("close-modal-learn-more", _, socket) do
    {:noreply, socket
      |> assign(:show_modal_learn_more, false)
    }
  end

  @impl true
  def handle_event("toggle_faq", %{"id" => id}, socket) do
    open_faq =
      if socket.assigns.open_faq == id do
        nil
      else
        id
      end

    {:noreply, assign(socket, :open_faq, open_faq)}
  end

  @impl true
  def handle_event("navigate-section", %{"target" => target}, socket)
      when target in ["beranda", "layanan", "panduan", "faq"] do
    {:noreply,
    socket
    |> assign(:show_mobile_menu, false)
    |> push_event("scroll_to_section", %{id: target})}
  end

  @impl true
  def render(assigns) do
    ~H"""
      <div
        id="landing-page"
        phx-hook="ScrollNavigation"
        class="w-full bg-white dark:bg-gray-950 font-poppins transition-colors duration-300">
        <div
          id="main-navbar"
          phx-hook="StickyNavbar"
          class="sticky top-0 z-50 flex h-16 w-full items-center justify-between
            border-b border-gray-200 dark:border-gray-800
            bg-gray-50 dark:bg-gray-900 px-4 md:px-10 shadow
            transition-all duration-300 ease-in-out"
        >
          <div class="relative flex h-full w-full items-center justify-end lg:hidden">
            <div class="absolute left-1/2 flex -translate-x-1/2 items-center gap-2">
              <div class="flex size-9 items-center justify-center rounded-lg bg-blue-600">
                <.icon name="hero-lifebuoy" class="size-5 text-white" />
              </div>

              <div class="flex flex-col">
                <span class="text-sm font-bold tracking-wide text-gray-900 dark:text-white">
                  HELPDESK
                </span>
                <span class="text-[10px] text-gray-500 dark:text-gray-400">
                  UPT TIK
                </span>
              </div>
            </div>

            <div class="relative">
              <button
                type="button"
                phx-click="toggle-mobile-menu"
                aria-label="Toggle navigation menu"
                aria-expanded={@show_mobile_menu}
                class="flex size-10 items-center justify-center rounded-lg
                  text-gray-700 hover:bg-gray-100
                  dark:text-gray-200 dark:hover:bg-gray-800 transition-colors"
              >
                <.icon name="hero-ellipsis-vertical" class="size-6" />
              </button>

              <div
                :if={@show_mobile_menu}
                class="absolute right-0 top-full z-60 mt-2 w-56
                  rounded-xl border border-gray-200 bg-white p-2
                  shadow-xl dark:border-gray-700 dark:bg-gray-900"
              >
                <button
                  type="button"
                  phx-click="navigate-section"
                  phx-value-target="beranda"
                  class="flex w-full items-center gap-3 rounded-lg px-3 py-3 text-sm
                    text-gray-700 hover:bg-gray-100 dark:text-gray-200 dark:hover:bg-gray-800 transition-colors"
                >
                  <.icon name="hero-home" class="size-5" />
                  Beranda
                </button>

                <button
                  type="button"
                  phx-click="navigate-section"
                  phx-value-target="layanan"
                  class="flex w-full items-center gap-3 rounded-lg px-3 py-3 text-sm
                    text-gray-700 hover:bg-gray-100 dark:text-gray-200 dark:hover:bg-gray-800 transition-colors"
                >
                  <.icon name="hero-information-circle" class="size-5" />
                  Layanan
                </button>

                <button
                  type="button"
                  phx-click="navigate-section"
                  phx-value-target="panduan"
                  class="flex w-full items-center gap-3 rounded-lg px-3 py-3 text-sm
                    text-gray-700 hover:bg-gray-100 dark:text-gray-200 dark:hover:bg-gray-800 transition-colors"
                >
                  <.icon name="hero-newspaper" class="size-5" />
                  Panduan
                </button>

                <button
                  type="button"
                  phx-click="navigate-section"
                  phx-value-target="faq"
                  class="flex w-full items-center gap-3 rounded-lg px-3 py-3 text-sm
                    text-gray-700 hover:bg-gray-100 dark:text-gray-200 dark:hover:bg-gray-800 transition-colors"
                >
                  <.icon name="hero-phone" class="size-5" />
                  FAQ
                </button>

                <div class="my-1 border-t border-gray-200 dark:border-gray-700"></div>

                <.link
                  href={~p"/users/log-in"}
                  class="flex items-center gap-3 rounded-lg px-3 py-3 text-sm
                    text-blue-600 dark:text-blue-400 hover:bg-blue-50 dark:hover:bg-gray-800 transition-colors"
                >
                  <.icon name="hero-user" class="size-5" />
                  Masuk
                </.link>

                <.link
                  href={~p"/users/register"}
                  class="flex items-center gap-3 rounded-lg px-3 py-3 text-sm
                    text-blue-600 dark:text-blue-400 hover:bg-blue-50 dark:hover:bg-gray-800 transition-colors"
                >
                  <.icon name="hero-user-plus" class="size-5" />
                  Daftar
                </.link>
              </div>
            </div>
          </div>

          <div class="hidden lg:flex h-full w-full justify-between items-stretch gap-4">
            <div class="flex shrink-0 items-center gap-3">
              <div class="flex size-9 items-center justify-center rounded-lg bg-blue-600">
                <.icon name="hero-lifebuoy" class="size-5 text-white" />
              </div>

              <div class="flex flex-col">
                <span class="text-md font-semibold text-gray-900 dark:text-white">
                  HELPDESK
                </span>
                <span class="text-xs text-gray-500 dark:text-gray-400">
                  UPT TIK
                </span>
              </div>

              <div class="h-7 w-px bg-gray-300 dark:bg-gray-700"></div>

              <span class="text-xs text-gray-500 dark:text-gray-400">
                Universitas Trunodjoyo Madura
              </span>
            </div>

            <div class="flex h-full items-stretch gap-4">
              <button
                type="button"
                phx-click="navigate-section"
                phx-value-target="beranda"
                class="relative flex items-center gap-1 px-2 text-xs font-semibold
                hover:text-blue-600 dark:hover:text-blue-400 transition-colors"
              >
                <.icon name="hero-home" class="size-4" />
                <span>Beranda</span>
              </button>

              <button
                type="button"
                phx-click="navigate-section"
                phx-value-target="layanan"
                class="relative flex items-center gap-1 px-2 text-xs font-medium
                   hover:text-blue-600 dark:hover:text-blue-400 transition-colors"
              >
                <.icon name="hero-information-circle" class="size-4" />
                <span>Layanan</span>
              </button>

              <button
                type="button"
                phx-click="navigate-section"
                phx-value-target="panduan"
                class="relative flex items-center gap-1 px-2 text-xs font-medium
                  hover:text-blue-600 dark:hover:text-blue-400 transition-colors"
              >
                <.icon name="hero-newspaper" class="size-4" />
                <span>Panduan</span>
              </button>

              <button
                type="button"
                phx-click="navigate-section"
                phx-value-target="faq"
                class="relative flex items-center gap-1 px-2 text-xs font-medium
                  hover:text-blue-600 dark:hover:text-blue-400 transition-colors"
              >
                <.icon name="hero-phone" class="size-4" />
                <span>FAQ</span>
              </button>
            </div>

            <div class="flex shrink-0 items-center gap-2">
              <.link
                href={~p"/users/log-in"}
                class="flex items-center gap-1 rounded-xl bg-blue-500 px-3 py-2
                  text-xs text-white hover:bg-blue-600 transition-colors"
              >
                <.icon name="hero-user" class="size-4" />
                Masuk
              </.link>

              <.link
                href={~p"/users/register"}
                class="flex items-center gap-1 rounded-xl border border-gray-300
                  px-3 py-2 text-xs text-gray-700 hover:bg-gray-100
                  dark:border-gray-700 dark:text-gray-200 dark:hover:bg-gray-800 transition-colors"
              >
                <.icon name="hero-user-plus" class="size-4" />
                Daftar
              </.link>
            </div>
          </div>
        </div>

        <section id="beranda" class="relative isolate overflow-hidden bg-linear-to-br from-white via-blue-50 to-blue-100 dark:from-gray-950 dark:via-gray-900 dark:to-blue-950 transition-colors duration-300">
          <div class="pointer-events-none absolute inset-0 -z-10">
            <div class="absolute -left-32 -top-20 h-80 w-80 rounded-full bg-blue-200/40 dark:bg-blue-500/10 blur-3xl"></div>

            <div class="absolute -right-20 top-10 h-96 w-96 rounded-full bg-blue-300/30 dark:bg-blue-500/10 blur-3xl"></div>

            <div class="absolute right-[35%] top-24 h-20 w-20 rounded-full border border-blue-300/40 dark:border-blue-400/20"></div>

            <div class="absolute right-20 bottom-10 h-12 w-12 rounded-full bg-blue-300/20 dark:bg-blue-400/10"></div>

            <div
              class="absolute right-0 top-0 h-full w-1/2 opacity-20 dark:opacity-10"
              style="background-image: radial-gradient(#3b82f6 1px, transparent 1px); background-size: 24px 24px;"
            >
            </div>

            <div class="absolute -right-16 top-8 h-80 w-80 rounded-[42%_58%_63%_37%/45%_42%_58%_55%] bg-blue-300 dark:bg-blue-600/20 blur-2xl"></div>

            <div class="absolute right-12 top-20 h-64 w-64 rounded-[58%_42%_38%_62%/48%_55%_45%_52%] bg-linear-to-br from-blue-200/30 via-blue-300/20 to-indigo-200/10 dark:from-blue-500/10 dark:via-indigo-500/10 dark:to-indigo-400/5 blur-xl"></div>

            <div class="absolute right-32 top-36 h-40 w-40 rounded-full bg-white/30 dark:bg-white/5 blur-3xl"></div>
          </div>

          <div class="relative mx-auto grid max-w-7xl items-center gap-10 px-6 py-16 md:py-24 lg:grid-cols-2">
            <div>
              <span class="inline-flex items-center rounded-full bg-blue-100 dark:bg-blue-900/40 px-4 py-2 text-sm font-medium text-blue-700 dark:text-blue-300 shadow-xs gap-2">
                <.icon name="hero-megaphone" class="size-5"/>
                Pusat Layanan Teknologi Informasi
              </span>

              <h1 class="mt-6 text-4xl font-bold leading-tight text-slate-900 dark:text-gray-100 md:text-5xl">
                Ada Kendala Teknologi?
                <span class="text-blue-600 dark:text-blue-400">
                  Kami Siap Membantu.
                </span>
              </h1>

              <p class="mt-5 max-w-xl text-slate-600 dark:text-gray-400">
                Laporkan kendala teknologi informasi,
                dapatkan bantuan teknisi, dan pantau
                proses penanganannya dalam satu platform.
              </p>

              <div class="w-full flex flex-wrap items-center mt-5 gap-3">
                <.link
                  href={~p"/tickets"}
                  class="flex gap-2 bg-blue-500 dark:bg-blue-600 shadow-xs items-center text-white rounded-2xl px-4 py-2.5 text-sm hover:bg-blue-600 dark:hover:bg-blue-500 transition-colors"
                >
                  <.icon name="hero-ticket" class="size-5" />
                  <span>Buat Ticket</span>
                  <.icon name="hero-arrow-right" class="size-4" />
                </.link>

                <button
                  type="button"
                  class="flex gap-2 shadow-xs items-center text-gray-900 dark:text-gray-200 rounded-2xl px-4 py-2.5 text-sm border border-gray-300 dark:border-gray-700 hover:bg-gray-50 dark:hover:bg-gray-800 transition-colors"
                >
                  <.icon name="hero-magnifying-glass" class="size-5" />
                  <span>Lacak Ticket</span>
                </button>
              </div>
            </div>

            <div class="relative flex w-full items-center justify-center lg:justify-end">
              <img
                src={~p"/images/laptop-lp.png"}
                alt="Laptop device"
                class="h-auto w-full max-w-md object-contain sm:max-w-lg lg:max-w-xl xl:max-w-2xl drop-shadow-[0_20px_30px_rgba(30,64,175,0.12)] dark:drop-shadow-[0_20px_35px_rgba(0,0,0,0.4)]"
              />
            </div>
          </div>
        </section>

        <section id="layanan" class="w-full py-5 px-6 md:px-10 lg:px-15 flex flex-col items-center justify-center gap-5 bg-white dark:bg-gray-950 transition-colors duration-300">
          <div class="inline-flex items-center rounded-full bg-blue-100 dark:bg-blue-900/40 px-4 py-2 text-xs font-medium text-blue-700 dark:text-blue-300 shadow-xs gap-2">
            <.icon name="hero-squares-2x2" class="size-4" />
            <span>Kategori Layanan</span>
          </div>

          <div class="flex items-center flex-col min-w-0 text-center gap-1">
            <span class="text-xl font-bold text-gray-900 dark:text-gray-100">Pusat Bantuan Teknologi</span>
            <span class="text-xs text-gray-600 dark:text-gray-400">Pilih kategori layanan sesuai dengan kendala yang Anda alami.</span>
          </div>

          <div class="grid grid-cols-2 md:grid-cols-3 lg:grid-cols-5 gap-4 w-full">
            <div class="flex items-stretch gap-3 bg-blue-50 dark:bg-blue-950/30 p-4 rounded-2xl w-full shadow-sm border border-blue-200 dark:border-blue-900 transition-all duration-300 ease-in-out hover:shadow-md hover:scale-[1.02]">
              <div class="flex flex-1 flex-col min-w-0">
                <div class="bg-blue-200 dark:bg-blue-900/70 text-blue-500 dark:text-blue-300 rounded-full p-2.5 shrink-0 self-start">
                  <.icon name="hero-computer-desktop" class="size-8"/>
                </div>
                <span class="text-sm font-semibold mt-2 text-gray-800 dark:text-gray-100">Hardware</span>
                <span class="text-xs text-gray-600 dark:text-gray-400 line-clamp-2 mt-1">
                  Permasalahan perangkat komputer dan periferal.
                </span>
              </div>
              <div class="flex items-end shrink-0">
                <.link href={~p"/users/log-in"} class="flex items-center justify-center bg-blue-200 dark:bg-blue-900/70 text-blue-500 dark:text-blue-300 border border-blue-500 dark:border-blue-700 rounded-full p-2 transition-colors hover:bg-blue-500 dark:hover:bg-blue-600 hover:text-white">
                  <.icon name="hero-arrow-right" class="size-4"/>
                </.link>
              </div>
            </div>

            <div class="flex items-stretch gap-3 bg-purple-50 dark:bg-purple-950/30 p-4 rounded-2xl w-full shadow-sm border border-purple-200 dark:border-purple-900 transition-all duration-300 ease-in-out hover:shadow-md hover:scale-[1.02]">
              <div class="flex flex-1 flex-col min-w-0">
                <div class="bg-purple-200 dark:bg-purple-900/70 text-purple-500 dark:text-purple-300 rounded-full p-2.5 shrink-0 self-start">
                  <.icon name="hero-code-bracket-square" class="size-8"/>
                </div>
                <span class="text-sm font-semibold mt-2 text-gray-800 dark:text-gray-100">Software</span>
                <span class="text-xs text-gray-600 dark:text-gray-400 line-clamp-2 mt-1">
                  Aplikasi dan sistem informasi.
                </span>
              </div>
              <div class="flex items-end shrink-0">
                <.link href={~p"/users/log-in"} class="flex items-center justify-center bg-purple-200 dark:bg-purple-900/70 text-purple-500 dark:text-purple-300 border border-purple-500 dark:border-purple-700 rounded-full p-2 transition-colors hover:bg-purple-500 dark:hover:bg-purple-600 hover:text-white">
                  <.icon name="hero-arrow-right" class="size-4"/>
                </.link>
              </div>
            </div>

            <div class="flex items-stretch gap-3 bg-green-50 dark:bg-green-950/30 p-4 rounded-2xl w-full shadow-sm border border-green-200 dark:border-green-900 transition-all duration-300 ease-in-out hover:shadow-md hover:scale-[1.02]">
              <div class="flex flex-1 flex-col min-w-0">
                <div class="bg-green-200 dark:bg-green-900/70 text-green-500 dark:text-green-300 rounded-full p-2.5 shrink-0 self-start">
                  <.icon name="hero-wifi" class="size-8"/>
                </div>
                <span class="text-sm font-semibold mt-2 text-gray-800 dark:text-gray-100">Jaringan</span>
                <span class="text-xs text-gray-600 dark:text-gray-400 line-clamp-2 mt-1">
                  Jaringan dan koneksi internet.
                </span>
              </div>
              <div class="flex items-end shrink-0">
                <.link href={~p"/users/log-in"} class="flex items-center justify-center bg-green-200 dark:bg-green-900/70 text-green-500 dark:text-green-300 border border-green-500 dark:border-green-700 rounded-full p-2 transition-colors hover:bg-green-500 dark:hover:bg-green-600 hover:text-white">
                  <.icon name="hero-arrow-right" class="size-4"/>
                </.link>
              </div>
            </div>

            <div class="flex items-stretch gap-3 bg-orange-50 dark:bg-orange-950/30 p-4 rounded-2xl w-full shadow-sm border border-orange-200 dark:border-orange-900 transition-all duration-300 ease-in-out hover:shadow-md hover:scale-[1.02]">
              <div class="flex flex-1 flex-col min-w-0">
                <div class="bg-orange-200 dark:bg-orange-900/70 text-orange-500 dark:text-orange-300 rounded-full p-2.5 shrink-0 self-start">
                  <.icon name="hero-academic-cap" class="size-8"/>
                </div>
                <span class="text-sm font-semibold mt-2 text-gray-800 dark:text-gray-100">SIAKAD</span>
                <span class="text-xs text-gray-600 dark:text-gray-400 line-clamp-2 mt-1">
                  Sistem akademik mahasiswa.
                </span>
              </div>
              <div class="flex items-end shrink-0">
                <.link href={~p"/users/log-in"} class="flex items-center justify-center bg-orange-200 dark:bg-orange-900/70 text-orange-500 dark:text-orange-300 border border-orange-500 dark:border-orange-700 rounded-full p-2 transition-colors hover:bg-orange-500 dark:hover:bg-orange-600 hover:text-white">
                  <.icon name="hero-arrow-right" class="size-4"/>
                </.link>
              </div>
            </div>

            <div class="flex items-stretch gap-3 bg-violet-50 dark:bg-violet-950/30 p-4 rounded-2xl w-full shadow-sm border border-violet-200 dark:border-violet-900 transition-all duration-300 ease-in-out hover:shadow-md hover:scale-[1.02]">
              <div class="flex flex-1 flex-col min-w-0">
                <div class="bg-violet-200 dark:bg-violet-900/70 text-violet-500 dark:text-violet-300 rounded-full p-2.5 shrink-0 self-start">
                  <.icon name="hero-user-group" class="size-8"/>
                </div>
                <span class="text-sm font-semibold mt-2 text-gray-800 dark:text-gray-100">Akun & Akses</span>
                <span class="text-xs text-gray-600 dark:text-gray-400 line-clamp-2 mt-1">
                  Akses akun & layanan digital.
                </span>
              </div>
              <div class="flex items-end shrink-0">
                <.link href={~p"/users/log-in"} class="flex items-center justify-center bg-violet-200 dark:bg-violet-900/70 text-violet-500 dark:text-violet-300 border border-violet-500 dark:border-violet-700 rounded-full p-2 transition-colors hover:bg-violet-500 dark:hover:bg-violet-600 hover:text-white">
                  <.icon name="hero-arrow-right" class="size-4"/>
                </.link>
              </div>
            </div>
          </div>
        </section>
        <section id="panduan" class="py-5 px-6 md:px-10 lg:px-15 mt-5 bg-white dark:bg-gray-950 transition-colors duration-300">
          <div class="w-full flex flex-col lg:flex-row gap-7 sm:gap-5 lg:gap-10 items-center">
            <div class="flex flex-col justify-start items-start gap-2 lg:w-70 sm:w-full">
              <div class="inline-flex items-center rounded-full bg-blue-100 dark:bg-blue-900/40 px-4 py-2 text-xs font-medium text-blue-700 dark:text-blue-300 shadow-xs gap-2">
                <.icon name="hero-squares-2x2" class="size-4" />
                <span>Cara Kerja</span>
              </div>

              <div class="flex flex-col min-w-0 mt-2">
                <span class="font-bold text-xl text-gray-900 dark:text-gray-100">Proses Layanan yang Mudah</span>
                <span class="text-sm text-gray-600 dark:text-gray-400">Ikuti langkah-langkah sederhana untuk mendapatkan bantuan.</span>
              </div>

              <button
                type="button"
                phx-click="open-modal-learn-more"
                class="text-xs bg-blue-500 dark:bg-blue-600 rounded-xl px-3 py-2 text-white hover:bg-blue-600 dark:hover:bg-blue-500 transition-colors"
              >
                <span>Pelajari lebih lanjut</span>
                <.icon name="hero-arrow-right" class="size-3" />
              </button>
            </div>

            <div class="relative flex-1 grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5 lg:gap-10">
              <div class="absolute inset-x-0 top-1/2 -translate-y-1/2 h-0.5 bg-gray-300 dark:bg-gray-700 z-0 hidden lg:block"></div>

              <div class="relative flex flex-col bg-blue-50 dark:bg-gray-900 border border-transparent dark:border-gray-800 rounded-2xl w-full px-3 pb-4 pt-7 items-center justify-center z-1 shadow-xs transition-colors">
                <div class="absolute bg-blue-600 dark:bg-blue-500 text-white px-3 py-0.5 w-fit h-fit text-md rounded-full -top-3 border-3 border-white dark:border-gray-950 ring-1 ring-blue-300 dark:ring-blue-800">1</div>
                <div class="inline-flex items-center justify-center rounded-full text-blue-600 dark:text-blue-400 bg-blue-100 dark:bg-blue-900/50 p-2 w-fit">
                  <.icon name="hero-ticket" class="size-6" />
                </div>
                <span class="font-semibold text-sm mt-2 text-gray-900 dark:text-gray-100">Buat Ticket</span>
                <span class="text-xs text-gray-600 dark:text-gray-400 text-center">Sampaikan kendala Anda melalui sistem Helpdesk.</span>
              </div>

              <div class="relative flex flex-col bg-blue-50 dark:bg-gray-900 border border-transparent dark:border-gray-800 rounded-2xl w-full px-3 pb-4 pt-7 items-center justify-center z-1 shadow-xs transition-colors">
                <div class="absolute bg-blue-600 dark:bg-blue-500 text-white px-2.5 py-0.5 w-fit h-fit text-md rounded-full -top-3 border-3 border-white dark:border-gray-950 ring-1 ring-blue-300 dark:ring-blue-800">2</div>
                <div class="inline-flex items-center justify-center rounded-full text-blue-600 dark:text-blue-400 bg-blue-100 dark:bg-blue-900/50 p-2 w-fit">
                  <.icon name="hero-cog-8-tooth" class="size-6" />
                </div>
                <span class="font-semibold text-sm mt-2 text-gray-900 dark:text-gray-100">Penanganan Oleh Teknisi</span>
                <span class="text-xs text-gray-600 dark:text-gray-400 text-center">Tim UPT TIK akan segera menangani ticket Anda.</span>
              </div>

              <div class="relative flex flex-col bg-blue-50 dark:bg-gray-900 border border-transparent dark:border-gray-800 rounded-2xl w-full px-3 pb-4 pt-7 items-center justify-center z-1 shadow-xs transition-colors">
                <div class="absolute bg-blue-600 dark:bg-blue-500 text-white px-2.5 py-0.5 w-fit h-fit text-md rounded-full -top-3 border-3 border-white dark:border-gray-950 ring-1 ring-blue-300 dark:ring-blue-800">3</div>
                <div class="inline-flex items-center justify-center rounded-full text-blue-600 dark:text-blue-400 bg-blue-100 dark:bg-blue-900/50 p-2 w-fit">
                  <.icon name="hero-check-circle" class="size-6" />
                </div>
                <span class="font-semibold text-sm mt-2 text-gray-900 dark:text-gray-100">Masalah Selesai</span>
                <span class="text-xs text-gray-600 dark:text-gray-400 text-center">Dapatkan notifikasi dan konfirmasi penyelesaian.</span>
              </div>
            </div>
          </div>

          <div class="relative w-full rounded-lg bg-blue-50 dark:bg-gray-900 border border-transparent dark:border-gray-800 shadow px-5 md:px-10 py-4 mt-5 flex justify-between items-center flex-col lg:flex-row gap-4 overflow-hidden transition-colors">
            <div class="absolute inset-0 w-full z-0 pointer-events-none">
              <div class="absolute h-50 w-50 bg-blue-300/40 dark:bg-blue-500/10 rounded-full -left-25 -top-3"></div>
              <div class="absolute h-50 w-50 bg-blue-300/40 dark:bg-indigo-500/10 rounded-full -right-10 -bottom-3"></div>
            </div>

            <div class="flex items-start gap-2 z-1">
              <.icon name="hero-bolt" class="size-8 text-blue-600 dark:text-blue-400" />
              <div class="flex flex-col gap-1">
                <span class="text-md font-semibold text-gray-900 dark:text-gray-100">24/7</span>
                <span class="text-xs text-gray-600 dark:text-gray-400">Layanan Sepenuh Waktu</span>
              </div>
            </div>

            <div class="h-px w-full bg-gray-300 dark:bg-gray-700 z-1 lg:h-9 lg:w-px"></div>

            <div class="flex items-start gap-2 z-1">
              <.icon name="hero-clock" class="size-8 text-blue-600 dark:text-blue-400" />
              <div class="flex flex-col gap-1">
                <span class="text-md font-semibold text-gray-900 dark:text-gray-100">Kurang dari 1 Jam</span>
                <span class="text-xs text-gray-600 dark:text-gray-400">Rata-rata Waktu Respons</span>
              </div>
            </div>

            <div class="h-px w-full bg-gray-300 dark:bg-gray-700 z-1 lg:h-9 lg:w-px"></div>

            <div class="flex items-start gap-2 z-1">
              <.icon name="hero-shield-check" class="size-8 text-blue-600 dark:text-blue-400" />
              <div class="flex flex-col gap-1">
                <span class="text-md font-semibold text-gray-900 dark:text-gray-100">98%</span>
                <span class="text-xs text-gray-600 dark:text-gray-400">Tingkat Penyelesaian</span>
              </div>
            </div>

            <div class="h-px w-full bg-gray-300 dark:bg-gray-700 z-1 lg:h-9 lg:w-px"></div>

            <div class="flex items-start gap-2 z-1">
              <.icon name="hero-user-group" class="size-8 text-blue-600 dark:text-blue-400" />
              <div class="flex flex-col gap-1">
                <span class="text-md font-semibold text-gray-900 dark:text-gray-100">Ribuan</span>
                <span class="text-xs text-gray-600 dark:text-gray-400">Pengguna Layanan</span>
              </div>
            </div>
          </div>
        </section>

        <section id="faq" class="py-10 px-6 md:px-12 lg:px-15 mt-5 bg-blue-50/30 dark:bg-gray-950 overflow-hidden transition-colors duration-300">
          <div class="relative flex flex-col lg:flex-row items-center justify-between gap-8">
            <div class="flex flex-col gap-3 justify-start items-start w-full lg:w-[55%] z-10">
              <div class="inline-flex items-center rounded-full bg-blue-100 dark:bg-blue-900/40 px-4 py-2 text-xs font-medium text-blue-700 dark:text-blue-300 shadow-xs gap-2">
                <.icon name="hero-phone" class="size-4" />
                <span>FAQ</span>
              </div>

              <div class="flex flex-col gap-1">
                <span class="text-2xl font-bold text-gray-900 dark:text-gray-100">Pertanyaan yang Sering Diajukan</span>
                <span class="text-xs text-gray-600 dark:text-gray-400">Temukan jawaban atas pertanyaan umum seputar layanan Helpdesk UPT TIK.</span>
              </div>

              <div class="flex flex-col gap-2 w-full lg:w-[90%] mt-2">
                <div class="bg-white dark:bg-gray-900 border border-transparent dark:border-gray-800 w-full text-xs rounded-xl shadow-sm px-3 py-2.5 transition hover:shadow-md dark:hover:border-gray-700">
                  <div class="flex justify-between items-center">
                    <span class="font-medium text-gray-800 dark:text-gray-200">Bagaimana cara membuat ticket?</span>
                    <button type="button"
                      phx-click="toggle_faq"
                      phx-value-id="1"
                      class="text-gray-500 dark:text-gray-400 hover:text-blue-600 dark:hover:text-blue-400 transition">
                      <.icon
                        name={if @open_faq == "1", do: "hero-chevron-up", else: "hero-chevron-down"}
                        class="size-4 transition-transform duration-300"
                      />
                    </button>
                  </div>
                  <div class={[
                    "grid transition-[grid-template-rows] duration-300 ease-in-out",
                    if(@open_faq == "1", do: "grid-rows-[1fr]", else: "grid-rows-[0fr]")
                  ]}>
                    <div class="overflow-hidden min-h-0">
                      <p class="text-xs text-gray-500 dark:text-gray-400 leading-relaxed pt-2">
                        Kamu dapat membuat ticket dengan menekan tombol
                        Buat Ticket, kemudian mengisi formulir yang tersedia
                        sesuai dengan kendala yang dialami.
                      </p>
                    </div>
                  </div>
                </div>

                <div class="bg-white dark:bg-gray-900 border border-transparent dark:border-gray-800 w-full text-xs rounded-xl shadow-sm px-3 py-2.5 transition hover:shadow-md dark:hover:border-gray-700">
                  <div class="w-full flex justify-between items-center">
                    <span class="font-medium text-gray-800 dark:text-gray-200">Berapa lama proses penanganan ticket?</span>
                    <button type="button"
                      phx-click="toggle_faq"
                      phx-value-id="2"
                      class="text-gray-500 dark:text-gray-400 hover:text-blue-600 dark:hover:text-blue-400 transition">
                      <.icon
                        name={if @open_faq == "2", do: "hero-chevron-up", else: "hero-chevron-down"}
                        class="size-4 transition-transform duration-300"
                      />
                    </button>
                  </div>
                  <div class={[
                    "grid transition-[grid-template-rows] duration-300 ease-in-out",
                    if(@open_faq == "2", do: "grid-rows-[1fr]", else: "grid-rows-[0fr]")
                  ]}>
                    <div class="overflow-hidden min-h-0">
                      <p class="text-xs text-gray-500 dark:text-gray-400 leading-relaxed pt-2">
                        Waktu penanganan bergantung pada jenis dan tingkat
                        kesulitan kendala. Kamu dapat memantau perkembangan
                        ticket melalui fitur Lacak Ticket.
                      </p>
                    </div>
                  </div>
                </div>

                <div class="bg-white dark:bg-gray-900 border border-transparent dark:border-gray-800 w-full text-xs rounded-xl shadow-sm px-3 py-2.5 transition hover:shadow-md dark:hover:border-gray-700">
                  <div class="flex justify-between items-center">
                    <span class="font-medium text-gray-800 dark:text-gray-200">Apakah bisa meminta pendampingan langsung?</span>
                    <button type="button"
                      phx-click="toggle_faq"
                      phx-value-id="3"
                      class="text-gray-500 dark:text-gray-400 hover:text-blue-600 dark:hover:text-blue-400 transition">
                      <.icon
                        name={if @open_faq == "3", do: "hero-chevron-up", else: "hero-chevron-down"}
                        class="size-4 transition-transform duration-300"
                      />
                    </button>
                  </div>
                  <div class={[
                    "grid transition-[grid-template-rows] duration-300 ease-in-out",
                    if(@open_faq == "3", do: "grid-rows-[1fr]", else: "grid-rows-[0fr]")
                  ]}>
                    <div class="overflow-hidden min-h-0">
                      <p class="text-xs text-gray-500 dark:text-gray-400 leading-relaxed pt-2">
                        Bisa. Silakan sampaikan kebutuhan pendampingan
                        melalui ticket agar petugas dapat mengarahkan
                        proses bantuan yang sesuai.
                      </p>
                    </div>
                  </div>
                </div>

                <div class="bg-white dark:bg-gray-900 border border-transparent dark:border-gray-800 w-full text-xs rounded-xl shadow-sm px-3 py-2.5 transition hover:shadow-md dark:hover:border-gray-700">
                  <div class="flex justify-between items-center">
                    <span class="font-medium text-gray-800 dark:text-gray-200">Bagaimana cara melampirkan bukti masalah?</span>
                    <button type="button"
                      phx-click="toggle_faq"
                      phx-value-id="4"
                      class="text-gray-500 dark:text-gray-400 hover:text-blue-600 dark:hover:text-blue-400 transition">
                      <.icon
                        name={if @open_faq == "4", do: "hero-chevron-up", else: "hero-chevron-down"}
                        class="size-4 transition-transform duration-300"
                      />
                    </button>
                  </div>
                  <div class={[
                    "grid transition-[grid-template-rows] duration-300 ease-in-out",
                    if(@open_faq == "4", do: "grid-rows-[1fr]", else: "grid-rows-[0fr]")
                  ]}>
                    <div class="overflow-hidden min-h-0">
                      <p class="text-xs text-gray-500 dark:text-gray-400 leading-relaxed pt-2">
                        Kamu dapat melampirkan screenshot, foto, atau
                        dokumen pendukung melalui bagian lampiran
                        pada formulir pembuatan ticket.
                      </p>
                    </div>
                  </div>
                </div>
              </div>
            </div>

            <div class="relative items-center justify-center w-full lg:w-[45%] hidden sm:hidden min-h-50 lg:min-h-50 lg:block">
              <div class="absolute w-85 h-85 lg:w-110 lg:h-110 rounded-full bg-blue-300/20 dark:bg-blue-500/10 blur-[80px]"></div>

              <div class="absolute top-10 right-10 w-40 h-40 rounded-full bg-indigo-300/20 dark:bg-indigo-500/10 blur-[60px]"></div>

              <div class="absolute right-10 top-8 w-16 h-16 rounded-full border border-blue-200/50 dark:border-blue-400/20"></div>

              <div class="absolute bottom-8 left-10 w-10 h-10 rounded-full bg-blue-200/40 dark:bg-blue-400/20 blur-sm"></div>

              <div class="relative z-10 w-full flex justify-center items-center">
                <img
                  src={~p"/images/technician-ilustrator.png"}
                  alt="Ilustrasi Teknisi Helpdesk"
                  class="w-full max-w-140 h-auto object-contain drop-shadow-[0_20px_25px_rgba(30,64,175,0.12)] transition-transform duration-700 hover:scale-[1.04] hover:-rotate-1"
                />
              </div>

              <div class="absolute bottom-12 right-8 z-20 h-3 w-3 rounded-full bg-blue-400 dark:bg-blue-500 shadow-[0_0_20px_rgba(59,130,246,0.6)]"></div>
            </div>
          </div>

          <div class="w-full rounded-lg text-white px-5 md:px-10 py-4 mt-5 bg-linear-to-tr from-blue-600/90 via-blue-700 to-blue-600/80 dark:from-blue-800 dark:via-blue-900 dark:to-indigo-950 flex justify-between flex-col lg:flex-row gap-4 items-start lg:items-center shadow-sm dark:shadow-blue-950/30">
            <div class="flex gap-3 items-center">
              <div class="w-auto h-auto shrink-0">
                <.icon name="hero-phone" class="size-8" />
              </div>
              <div class="flex flex-col gap-1">
                <span class="text-md font-bold">Butuh Bantuan Sekarang?</span>
                <span class="text-xs text-blue-100 dark:text-blue-200">
                  Jangan ragu untuk menghubungi kami melalui sistem ticket atau datang langsung ke UPT TIK.
                </span>
              </div>
            </div>

            <div class="flex items-center justify-end w-full lg:w-auto">
              <button
                type="button"
                class="rounded-lg bg-white dark:bg-gray-100 text-gray-900 text-xs px-3 py-2 hover:bg-blue-50 dark:hover:bg-gray-200 transition-colors flex items-center gap-2 shadow-sm"
              >
                <span>Buat Ticket Sekarang</span>
                <.icon name="hero-arrow-right" class="size-3" />
              </button>
            </div>
          </div>
        </section>

        <section class="w-full">
          <div class="flex flex-col items-start justify-between gap-10 bg-linear-to-br from-blue-900 via-blue-950 to-blue-800 px-6 py-10 text-white transition-colors duration-300 dark:from-gray-950 dark:via-gray-900 dark:to-blue-950 sm:px-10 lg:flex-row lg:px-15">

            <div class="flex items-center gap-3">
              <div>
                <img
                  src={~p"/images/logo-utm.jpeg"}
                  alt="logo-utm"
                  class="size-13 rounded-lg object-cover"
                />
              </div>

              <div class="flex flex-col justify-center">
                <span class="text-sm font-semibold leading-tight text-white">
                  HELPDESK UPT TIK
                </span>
                <span class="text-xs text-blue-200 dark:text-gray-400">
                  Universitas Trunojoyo Madura
                </span>
              </div>
            </div>

            <div class="flex flex-wrap items-start gap-12 sm:gap-20">

              <div class="flex flex-col gap-2">
                <span class="text-sm font-semibold text-white">
                  Tautan Cepat
                </span>

                <div class="flex flex-col gap-2 text-xs text-blue-200 dark:text-gray-400">
                  <button type="button" phx-click="navigate-section" phx-value-target="beranda"
                    class="text-left transition-colors hover:text-white">
                    Beranda
                  </button>

                  <button type="button" phx-click="navigate-section" phx-value-target="layanan"
                    class="text-left transition-colors hover:text-white">
                    Layanan
                  </button>

                  <button type="button" phx-click="navigate-section" phx-value-target="panduan"
                    class="text-left transition-colors hover:text-white">
                    Panduan
                  </button>

                  <button type="button" phx-click="navigate-section" phx-value-target="faq"
                    class="text-left transition-colors hover:text-white">
                    FAQ
                  </button>
                </div>
              </div>

              <div class="flex flex-col gap-2">
                <span class="text-sm font-semibold text-white">
                  Kontak Kami
                </span>

                <div class="flex flex-col gap-3 text-xs text-blue-200 dark:text-gray-400">
                  <div class="flex items-center gap-2">
                    <.icon name="hero-envelope" class="size-4 shrink-0" />
                    <span>@trunojoyo.ac.id</span>
                  </div>

                  <div class="flex items-center gap-2">
                    <.icon name="hero-phone" class="size-4 shrink-0" />
                    <span>0821-2229-8686</span>
                  </div>

                  <div class="flex items-center gap-2">
                    <.icon name="hero-map-pin" class="size-4 shrink-0" />
                    <span>Jl. Raya Telang, Bangkalan</span>
                  </div>
                </div>
              </div>
            </div>

            <div class="flex flex-col gap-5">
              <span class="text-sm font-semibold text-white">
                Ikuti Kami
              </span>

              <div class="flex items-center gap-4">
                <button
                  type="button"
                  aria-label="YouTube"
                  class="flex items-center justify-center text-blue-200 transition-colors hover:text-red-400 dark:text-gray-400 dark:hover:text-red-400"
                >
                  <iconify-icon
                    icon="ant-design:youtube-filled"
                    width="24"
                    height="24"
                  ></iconify-icon>
                </button>

                <button
                  type="button"
                  aria-label="Instagram"
                  class="flex items-center justify-center text-blue-200 transition-colors hover:text-purple-300 dark:text-gray-400 dark:hover:text-purple-400"
                >
                  <iconify-icon
                    icon="simple-icons:instagram"
                    width="24"
                    height="24"
                  ></iconify-icon>
                </button>

                <button
                  type="button"
                  phx-click={JS.navigate("https://tik.trunojoyo.ac.id")}
                  aria-label="Website UPT TIK"
                  class="flex items-center justify-center text-blue-200 transition-colors hover:text-white dark:text-gray-400 dark:hover:text-white"
                >
                  <iconify-icon
                    icon="mdi:web"
                    width="24"
                    height="24"
                  ></iconify-icon>
                </button>
              </div>
            </div>
          </div>

          <div class="flex w-full flex-col items-start justify-between gap-2 border-t border-blue-800 bg-blue-950 px-6 py-4 text-[10px] text-blue-100 transition-colors duration-300 dark:border-gray-800 dark:bg-gray-950 dark:text-gray-400 sm:px-10 lg:flex-row lg:px-15">
            <span>
              &copy; UPT TIK Universitas Trunojoyo Madura. All rights reserved.
            </span>

            <span>Helpdesk v1.0</span>
          </div>
        </section>
      </div>


      <Layouts.flash_group flash={@flash} />
      <Layouts.modal_learn_more show_modal_learn_more={@show_modal_learn_more} />
    """
  end
end

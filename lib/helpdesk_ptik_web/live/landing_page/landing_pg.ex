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
  def render(assigns) do
    ~H"""
      <div class="w-full bg-white font-poppins">
        <div
          id="main-navbar"
          phx-hook="StickyNavbar"
          class="sticky top-0 z-50
            flex h-16 w-full items-center justify-between
            border-b border-gray-200 bg-gray-50 px-10 shadow
            transition-all duration-300 ease-in-out
            dark:border-gray-900 dark:bg-gray-800"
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
                      dark:text-white dark:hover:bg-gray-700"
              >
                <.icon name="hero-ellipsis-vertical" class="size-6" />
              </button>

              <div
                :if={@show_mobile_menu}
                class="absolute right-0 top-full mt-2 z-60 w-56
                      rounded-xl border border-gray-200 bg-white p-2
                      shadow-xl dark:border-gray-700 dark:bg-gray-800"
              >
                <.link href="#beranda" class="flex items-center gap-3 rounded-lg px-3 py-3 text-sm hover:bg-gray-100 dark:text-white dark:hover:bg-gray-700">
                  <.icon name="hero-home" class="size-5" />
                  Beranda
                </.link>

                <.link href="#layanan" class="flex items-center gap-3 rounded-lg px-3 py-3 text-sm hover:bg-gray-100 dark:text-white dark:hover:bg-gray-700">
                  <.icon name="hero-information-circle" class="size-5" />
                  Layanan
                </.link>

                <.link href="#panduan" class="flex items-center gap-3 rounded-lg px-3 py-3 text-sm hover:bg-gray-100 dark:text-white dark:hover:bg-gray-700">
                  <.icon name="hero-newspaper" class="size-5" />
                  Panduan
                </.link>

                <.link href="#faq" class="flex items-center gap-3 rounded-lg px-3 py-3 text-sm hover:bg-gray-100 dark:text-white dark:hover:bg-gray-700">
                  <.icon name="hero-phone" class="size-5" />
                  FAQ
                </.link>

                <div class="my-1 border-t border-gray-200 dark:border-gray-700"></div>

                <.link href={~p"/users/log-in"} class="flex items-center gap-3 rounded-lg px-3 py-3 text-sm text-blue-600 hover:bg-blue-50 dark:hover:bg-gray-700">
                  <.icon name="hero-user" class="size-5" />
                  Masuk
                </.link>

                <.link href={~p"/users/register"} class="flex items-center gap-3 rounded-lg px-3 py-3 text-sm text-blue-600 hover:bg-blue-50 dark:hover:bg-gray-700">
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
                <span class="text-md font-semibold text-black dark:text-white">
                  HELPDESK
                </span>
                <span class="text-xs">UPT TIK</span>
              </div>

              <div class="h-7 w-px bg-gray-400"></div>

              <span class="text-xs text-gray-400">
                Universitas Trunodjoyo Madura
              </span>
            </div>

            <div class="flex h-full items-stretch gap-4">
              <button class="relative flex items-center gap-1 px-2 text-xs
                            font-semibold text-blue-600
                            after:absolute after:bottom-0 after:left-0
                            after:h-0.5 after:w-full after:bg-blue-600">
                <.icon name="hero-home" class="size-4" />
                <span>Beranda</span>
              </button>

              <button class="relative flex items-center gap-1 px-2 text-xs text-gray-600">
                <.icon name="hero-information-circle" class="size-4" />
                <span>Layanan</span>
              </button>

              <button class="relative flex items-center gap-1 px-2 text-xs text-gray-600">
                <.icon name="hero-newspaper" class="size-4" />
                <span>Panduan</span>
              </button>

              <button class="relative flex items-center gap-1 px-2 text-xs text-gray-600">
                <.icon name="hero-phone" class="size-4" />
                <span>FAQ</span>
              </button>
            </div>

            <div class="flex shrink-0 items-center gap-2">
              <.link href={~p"/users/log-in"}
                class="flex items-center gap-1 rounded-xl bg-blue-500 px-3 hover:bg-blue-600 py-2 text-xs text-white">
                <.icon name="hero-user" class="size-4" />
                Masuk
              </.link>

              <.link href={~p"/users/register"}
                class="flex items-center gap-1 rounded-xl border border-gray-400 px-3 py-2 text-xs hover:bg-gray-100 dark:border-gray-600 dark:text-white">
                <.icon name="hero-user-plus" class="size-4" />
                Daftar
              </.link>
            </div>
          </div>
        </div>

        <section class="relative isolate overflow-hidden bg-linear-to-br
        from-white via-blue-50 to-blue-100">
          <div class="pointer-events-none absolute inset-0 -z-10">
            <div class="absolute -left-32 -top-20
                        h-80 w-80 rounded-full
                        bg-blue-200/40 blur-3xl">
            </div>

            <div class="absolute -right-20 top-10
                        h-96 w-96 rounded-full
                        bg-blue-300/30 blur-3xl">
            </div>

            <div class="absolute right-[35%] top-24
                        h-20 w-20 rounded-full
                        border border-blue-300/40">
            </div>

            <div class="absolute right-20 bottom-10
                        h-12 w-12 rounded-full
                        bg-blue-300/20">
            </div>

            <div class="absolute right-0 top-0 h-full w-1/2 opacity-20"
              style="background-image: radial-gradient(#3b82f6 1px, transparent 1px);
                    background-size: 24px 24px;"
            >
            </div>

            <div
              class="absolute -right-16 top-8
                    h-80 w-80 rounded-[42%_58%_63%_37%/45%_42%_58%_55%]
                    bg-blue-300 blur-2xl">
            </div>

            <div
              class="absolute right-12 top-20
                    h-64 w-64 rounded-[58%_42%_38%_62%/48%_55%_45%_52%]
                    bg-linear-to-br from-blue-200/30
                    via-blue-300/20 to-indigo-200/10 blur-xl">
            </div>

            <div
              class="absolute right-32 top-36
                    h-40 w-40 rounded-full
                    bg-white/30 blur-3xl">
            </div>

          </div>

          <div class="relative mx-auto grid max-w-7xl items-center gap-10 px-6 py-24
              lg:grid-cols-2">
            <div>
              <span class="inline-flex items-center rounded-full bg-blue-100 px-4 py-2
                  text-sm font-medium text-blue-700 shadow-xs gap-2">
                <.icon name="hero-megaphone" class="size-5"/>
                Pusat Layanan Teknologi Informasi
              </span>

              <h1 class="mt-6 text-4xl font-bold
                leading-tight text-slate-900 md:text-5xl">
                Ada Kendala Teknologi?
                <span class="text-blue-600">
                  Kami Siap Membantu.
                </span>
              </h1>

              <p class="mt-5 max-w-xl text-slate-600">
                Laporkan kendala teknologi informasi,
                dapatkan bantuan teknisi, dan pantau
                proses penanganannya dalam satu platform.
              </p>

              <div class="w-full flex items-center mt-2 gap-2">
                <.link href={~p"/tickets"} class="flex gap-1 bg-blue-500 shadow-xs items-center text-white rounded-2xl
                  px-3 py-2 text-sm hover:bg-blue-600">
                  <.icon name="hero-ticket" class="size-5" />
                  <span>Buat Ticket</span>
                  <.icon name="hero-arrow-right" class="size-4" />
                </.link>
                <button class="flex gap-1 shadow-xs items-center text-gray-900 rounded-2xl
                  px-3 py-2 text-sm border border-black hover:bg-gray-50">
                  <.icon name="hero-magnifying-glass" class="size-5" />
                  <span>Lacak Ticket</span>
                </button>
              </div>
            </div>

           <div class="relative flex w-full items-center justify-center lg:justify-end">
            <img
              src={~p"/images/laptop-lp.png"}
              alt="Laptop device"
              class="h-auto w-full max-w-md object-contain
                    sm:max-w-lg
                    lg:max-w-xl
                    xl:max-w-2xl"
            />
          </div>

          </div>
        </section>

        <section class="w-full py-5 px-15 flex flex-col items-center justify-center gap-5">
          <div class="inline-flex items-center rounded-full bg-blue-100 px-4 py-2
                  text-xs font-medium text-blue-700 shadow-xs gap-2">
            <.icon name="hero-squares-2x2" class="size-4" />
            <span>Kategori Layanan</span>
          </div>
          <div class="flex items-center flex-col min-w-0">
            <span class="text-xl font-bold">Pusat Bantuan Teknologi</span>
            <span class="text-xs">Pilih kategori layanan sesuai dengan kendala yang anda alami.</span>
          </div>

          <div class="grid grid-cols-2 lg:grid-cols-5 md:grid-cols-3 sm:grid-cols-2 gap-4 w-full">
            <div class="flex items-stretch gap-3 bg-blue-50 p-4 rounded-2xl w-full shadow-sm border border-blue-200 transition-all duration-300 ease-in-out hover:shadow-md hover:scale-[1.02] cursor-pointer">
              <div class="flex flex-1 flex-col min-w-0">
                <div class="bg-blue-200 text-blue-500 rounded-full p-2.5 shrink-0 self-start">
                  <.icon name="hero-computer-desktop" class="size-8"/>
                </div>
                <span class="text-sm font-semibold mt-2 text-gray-800">
                  Hardware
                </span>
                <span class="text-xs text-gray-600 line-clamp-2 mt-1">
                  Permasalahan perangkat komputer dan periferal.
                </span>
              </div>
              <div class="flex items-end shrink-0">
                <.link href={~p"/users/log-in"} class="flex items-center justify-center bg-blue-200 text-blue-500 border border-blue-500 rounded-full p-2 transition-colors hover:bg-blue-500 hover:text-white">
                  <.icon name="hero-arrow-right" class="size-4"/>
                </.link>
              </div>

            </div>

            <div class="flex items-stretch gap-3 bg-purple-50 p-4 rounded-2xl w-full shadow-sm border border-purple-200 transition-all duration-300 ease-in-out hover:shadow-md hover:scale-[1.02] cursor-pointer">
              <div class="flex flex-1 flex-col min-w-0">
                <div class="bg-purple-200 text-purple-500 rounded-full p-2.5 shrink-0 self-start">
                  <.icon name="hero-code-bracket-square" class="size-8"/>
                </div>
                <span class="text-sm font-semibold mt-2 text-gray-800">
                  Software
                </span>
                <span class="text-xs text-gray-600 line-clamp-2 mt-1">
                  Aplikasi dan sistem informasi.
                </span>
              </div>
              <div class="flex items-end shrink-0">
                <.link href={~p"/users/log-in"} class="flex items-center justify-center bg-purple-200 text-purple-500 border border-purple-500 rounded-full p-2 transition-colors hover:bg-purple-500 hover:text-white">
                  <.icon name="hero-arrow-right" class="size-4"/>
                </.link>
              </div>

            </div>

            <div class="flex items-stretch gap-3 bg-green-50 p-4 rounded-2xl w-full shadow-sm border border-green-200 transition-all duration-300 ease-in-out hover:shadow-md hover:scale-[1.02] cursor-pointer">
              <div class="flex flex-1 flex-col min-w-0">
                <div class="bg-green-200 text-green-500 rounded-full p-2.5 shrink-0 self-start">
                  <.icon name="hero-wifi" class="size-8"/>
                </div>
                <span class="text-sm font-semibold mt-2 text-gray-800">
                  Jaringan
                </span>
                <span class="text-xs text-gray-600 line-clamp-2 mt-1">
                  Jaringan dan koneksi internet
                </span>
              </div>
              <div class="flex items-end shrink-0">
                <.link href={~p"/users/log-in"} class="flex items-center justify-center bg-green-200 text-green-500 border border-green-500 rounded-full p-2 transition-colors hover:bg-green-500 hover:text-white">
                  <.icon name="hero-arrow-right" class="size-4"/>
                </.link>
              </div>

            </div>

            <div class="flex items-stretch gap-3 bg-orange-50 p-4 rounded-2xl w-full shadow-sm border border-orange-200 transition-all duration-300 ease-in-out hover:shadow-md hover:scale-[1.02] cursor-pointer">
              <div class="flex flex-1 flex-col min-w-0">
                <div class="bg-orange-200 text-orange-500 rounded-full p-2.5 shrink-0 self-start">
                  <.icon name="hero-academic-cap" class="size-8"/>
                </div>
                <span class="text-sm font-semibold mt-2 text-gray-800">
                  SIAKAD
                </span>
                <span class="text-xs text-gray-600 line-clamp-2 mt-1">
                  Sistem akademik mahasiswa.
                </span>
              </div>
              <div class="flex items-end shrink-0">
                <.link href={~p"/users/log-in"} class="flex items-center justify-center bg-orange-200 text-orange-500 border border-orange-500 rounded-full p-2 transition-colors hover:bg-orange-500 hover:text-white">
                  <.icon name="hero-arrow-right" class="size-4"/>
                </.link>
              </div>

            </div>

            <div class="flex items-stretch gap-3 bg-violet-50 p-4 rounded-2xl w-full shadow-sm border border-violet-200 transition-all duration-300 ease-in-out hover:shadow-md hover:scale-[1.02] cursor-pointer">
              <div class="flex flex-1 flex-col min-w-0">
                <div class="bg-violet-200 text-violet-500 rounded-full p-2.5 shrink-0 self-start">
                  <.icon name="hero-user-group" class="size-8"/>
                </div>
                <span class="text-sm font-semibold mt-2 text-gray-800">
                  Akun & Akses
                </span>
                <span class="text-xs text-gray-600 line-clamp-2 mt-1">
                  Akses akun & layanan digital.
                </span>
              </div>
              <div class="flex items-end shrink-0">
                <.link href={~p"/users/log-in"} class="flex items-center justify-center bg-violet-200 text-violet-500 border border-violet-500 rounded-full p-2 transition-colors hover:bg-violet-500 hover:text-white">
                  <.icon name="hero-arrow-right" class="size-4"/>
                </.link>
              </div>

            </div>
          </div>
        </section>
        <section class="py-5 px-15 mt-5">
          <div class="w-full flex flex-col lg:flex-row sm:flex-col gap-7 sm:gap-5 lg:gap-10 items-center">
            <div class="flex flex-col justify-start items-start gap-2 lg:w-70 sm:w-full">
              <div class="inline-flex items-center rounded-full bg-blue-100 px-4 py-2 text-xs font-medium text-blue-700 shadow-xs gap-2">
                <.icon name="hero-squares-2x2" class="size-4" />
                <span>Cara Kerja</span>
              </div>

              <div class="flex flex-col min-w-0 mt-2">
                <span class="font-bold text-xl">Proses Layanan yang Mudah</span>
                <span class="text-sm text-gray-600">Ikuti langkah - langkah sederhana untuk mendapatkan bantuan.</span>
              </div>
              <button phx-click="open-modal-learn-more" class="text-xs bg-blue-500 rounded-xl px-3 py-2 text-white hover:bg-blue-600">
                <span>Pelajari lebih lanjut</span>
                <.icon name="hero-arrow-right" class="size-3" />
              </button>
            </div>

            <div class="relative flex-1 grid grid-cols-1 lg:grid-cols-3 md:grid-cols-2 sm:grid-cols-1 gap-5 sm:gap-5 lg:gap-10">
              <div class="absolute inset-x-0 top-1/2 -translate-y-1/2 h-0.5 bg-gray-300 z-0 hidden lg:block"></div>
              <div class="relative flex flex-col bg-blue-50 rounded-2xl w-fit px-3 pb-4 pt-7 items-center justify-center z-1 shadow-xs">
                <div class="absolute bg-blue-600 text-white px-3 py-0.5 w-fit h-fit text-md rounded-full -top-3 border-3 border-white ring-1 ring-blue-300">1</div>
                <div class="inline-flex items-center justify-center rounded-full text-blue-600 bg-blue-100 p-2 w-fit">
                  <.icon name="hero-ticket" class="size-6" />
                </div>
                <span class="font-semibold text-sm mt-2">Buat Ticket</span>
                <span class="text-xs text-gray-600 text-center">Siapkan kendala anda melalui sistem helpdesk.</span>
              </div>
              <div class="relative flex flex-col bg-blue-50 rounded-2xl w-fit px-3 pb-4 pt-7 items-center justify-center z-1 shadow-xs">
                <div class="absolute bg-blue-600 text-white px-2.5 py-0.5 w-fit h-fit text-md rounded-full -top-3 border-3 border-white ring-1 ring-blue-300">2</div>
                <div class="inline-flex items-center justify-center rounded-full text-blue-600 bg-blue-100 p-2 w-fit">
                  <.icon name="hero-cog-8-tooth" class="size-6" />
                </div>
                <span class="font-semibold text-sm mt-2">Penanganan Oleh Teknisi</span>
                <span class="text-xs text-gray-600 text-center">Tim UPT TIK akan segera menangani ticket anda.</span>
              </div>
              <div class="relative flex flex-col bg-blue-50 rounded-2xl w-fit px-3 pb-4 pt-7 items-center justify-center z-1 shadow-xs">
              <div class="absolute bg-blue-600 text-white px-2.5 py-0.5 w-fit h-fit text-md rounded-full -top-3 border-3 border-white ring-1 ring-blue-300">3</div>
                <div class="inline-flex items-center justify-center rounded-full text-blue-600 bg-blue-100 p-2 w-fit">
                  <.icon name="hero-check-circle" class="size-6" />
                </div>
                <span class="font-semibold text-sm mt-2">Masalah Selesai</span>
                <span class="text-xs text-gray-600 text-center">Dapatkan Notifikasi dan konfirmasi penyelesaian.</span>
              </div>
            </div>
          </div>
          <div class="relative w-full rounded-lg bg-blue-50 shadow px-10 py-4 mt-5 flex justify-between items-center overflow-hidden flex-col sm:flex-col lg:flex-row gap-2">

            <div class="absolute w-full z-0">
              <div class="absolute h-50 w-50 bg-blue-300/40 rounded-full -left-25 -top-3"></div>
              <div class="absolute h-50 w-50 bg-blue-300/40 rounded-full -right-10 -bottom-3"></div>
            </div>

            <div class="flex items-start gap-2 z-1">
              <.icon name="hero-bolt" class="size-8 text-blue-600" />
              <div class="flex flex-col gap-1">
                <span class="text-md font-semibold">24/7</span>
                <span class="text-xs">Layanan Sepenuh Waktu</span>
              </div>
            </div>

            <div class="h-px w-full bg-gray-300 z-1 lg:h-9 lg:w-px"></div>

            <div class="flex items-start gap-2 z-1">
              <.icon name="hero-clock" class="size-8 text-blue-600" />
              <div class="flex flex-col gap-1">
                <span class="text-md font-semibold">Kurang dari 1 Jam</span>
                <span class="text-xs">Rata - Rata Waktu Response</span>
              </div>
            </div>

            <div class="h-px w-full bg-gray-300 z-1 lg:h-9 lg:w-px"></div>

            <div class="flex items-start gap-2 z-1">
              <.icon name="hero-shield-check" class="size-8 text-blue-600" />
              <div class="flex flex-col gap-1">
                <span class="text-md font-semibold">98%</span>
                <span class="text-xs">Tingkat Penyelesaian</span>
              </div>
            </div>

            <div class="h-px w-full bg-gray-300 z-1 lg:h-9 lg:w-px"></div>

            <div class="flex items-start gap-2">
              <.icon name="hero-user-group" class="size-8 text-blue-600" />
              <div class="flex flex-col gap-1">
                <span class="text-md font-semibold">Ribuan</span>
                <span class="text-xs">Penggun Layanan</span>
              </div>
            </div>
          </div>
        </section>

        <section class="py-10 px-6 md:px-12 lg:px-15 mt-5 bg-blue-50/30 overflow-hidden">
          <div class="relative flex flex-col lg:flex-row items-center justify-between gap-8">
            <div class="flex flex-col gap-3 justify-start items-start w-full lg:w-[55%] z-10">
              <div class="inline-flex items-center rounded-full bg-blue-100 px-4 py-2 text-xs font-medium text-blue-700 shadow-xs gap-2">
                <.icon name="hero-phone" class="size-4" />
                <span>FAQ</span>
              </div>
              <div class="flex flex-col gap-1">
                <span class="text-2xl font-bold text-gray-900">Pertanyaan yang Sering Diajukan</span>
                <span class="text-xs text-gray-600">Temukan jawaban atas pertanyaan umum seputar layanan Helpdesk UPT TIK.</span>
              </div>

              <div class="flex flex-col gap-2 w-full lg:w-[90%] mt-2">
                <div class="bg-white w-full text-xs rounded-xl shadow-sm px-3 py-2.5 transition hover:shadow-md">
                  <div class="flex justify-between items-center">
                    <span class="font-medium text-gray-800">Bagaimana cara membuat ticket?</span>
                    <button type="button"
                      phx-click="toggle_faq"
                      phx-value-id="1"
                      class="text-gray-500 hover:text-blue-600 transition">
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
                      <p class="text-xs text-gray-500 leading-relaxed pt-2">
                        Kamu dapat membuat ticket dengan menekan tombol
                        Buat Ticket, kemudian mengisi formulir yang tersedia
                        sesuai dengan kendala yang dialami.
                      </p>
                    </div>
                  </div>
                </div>

                <div class="bg-white w-full text-xs rounded-xl shadow-sm px-3 py-2.5 transition hover:shadow-md">
                  <div class="w-full flex justify-between">
                    <span class="font-medium text-gray-800">Berapa lama proses penanganan ticket?</span>
                    <button type="button"
                      phx-click="toggle_faq"
                      phx-value-id="2"
                      class="text-gray-500 hover:text-blue-600 transition">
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
                      <p class="text-xs text-gray-500 leading-relaxed pt-2">
                        Waktu penanganan bergantung pada jenis dan tingkat
                        kesulitan kendala. Kamu dapat memantau perkembangan
                        ticket melalui fitur Lacak Ticket.
                      </p>
                    </div>
                  </div>
                </div>

                <div class="bg-white w-full text-xs rounded-xl shadow-sm px-3 py-2.5 transition hover:shadow-md">
                  <div class="flex justify-between items-center">
                    <span class="font-medium text-gray-800">Apakah bisa meminta pendampingan langsung?</span>
                    <button type="button"
                      phx-click="toggle_faq"
                      phx-value-id="3"
                      class="text-gray-500 hover:text-blue-600 transition">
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
                      <p class="text-xs text-gray-500 leading-relaxed pt-2">
                        Bisa. Silakan sampaikan kebutuhan pendampingan
                        melalui ticket agar petugas dapat mengarahkan
                        proses bantuan yang sesuai.
                      </p>
                    </div>
                  </div>
                </div>
                <div class="bg-white w-full text-xs rounded-xl shadow-sm px-3 py-2.5 transition hover:shadow-md">
                  <div class="flex justify-between items-center ">
                    <span class="font-medium text-gray-800">Bagaimana cara melampirkan bukti masalah?</span>
                    <button type="button"
                      phx-click="toggle_faq"
                      phx-value-id="4"
                      class="text-gray-500 hover:text-blue-600 transition">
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
                      <p class="text-xs text-gray-500 leading-relaxed pt-2">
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

              <div class="absolute w-85 h-85 lg:w-110 lg:h-110
                          rounded-full bg-blue-300/20 blur-[80px]">
              </div>

              <div class="absolute top-10 right-10 w-40 h-40
                          rounded-full bg-indigo-300/20 blur-[60px]">
              </div>

              <div class="absolute right-10 top-8
                          w-16 h-16 rounded-full border border-blue-200/50">
              </div>

              <div class="absolute bottom-8 left-10
                          w-10 h-10 rounded-full bg-blue-200/40 blur-sm">
              </div>

              <div class="relative z-10 w-full flex justify-center
                          items-center">

                <img
                  src={~p"/images/technician-ilustrator.png"}
                  alt="Ilustrasi Teknisi Helpdesk"
                  class="w-full max-w-140 h-auto object-contain
                        drop-shadow-[0_20px_25px_rgba(30,64,175,0.12)]
                        transition-transform duration-700
                        hover:scale-[1.04] hover:-rotate-1"
                />

              </div>

              <div class="absolute bottom-12 right-8 z-20
                          h-3 w-3 rounded-full bg-blue-400
                          shadow-[0_0_20px_rgba(59,130,246,0.6)]">
              </div>

            </div>
          </div>

          <div class="w-full rounded-lg text-white px-10 py-3 mt-5 bg-linear-to-tr from-blue-600/90 via-blue-700 to-blue-600/80 flex justify-between
            flex-col lg:flex-row sm:flex-col gap-4 items-start sm:items-start lg:items-center">
            <div class="flex gap-2 items-center justify-between">
              <div class="w-auto h-auto">
                <.icon name="hero-phone" class="size-8" />
              </div>
              <div class="flex flex-col">
                <span class="text-md font-bold">Butuh Bantuan Sekarang?</span>
                <span class="text-xs">Jangan ragu untuk menghubungi kami melalui sistem ticket atau datang langsung ke UPT TIK.</span>
              </div>
            </div>
            <div class="flex items-center justify-end w-full">
              <button class="rounded-lg bg-white text-gray-900 text-xs px-2 py-2">
                <span>Buat Ticket Sekarang</span>
                <.icon name="hero-arrow-right" class="size-3" />
              </button>
            </div>
          </div>
        </section>

        <section class="w-full">
          <div class="flex py-10 px-15 bg-linear-to-br from-blue-900 via-blue-950 to-blue-800 text-white flex-col items-start sm:flex-col lg:flex-row justify-between
            gap-10">
            <div class="flex items-center gap-3">
              <div>
                <img src={~p"/images/logo-utm.jpeg"} alt="logo-utm" class="size-13">
              </div>
              <div class="flex flex-col justify-center">
                <span class="text-sm font-semibold leading-tight">HELPDESK UPT TIK</span>
                <span class="text-xs">Universitas Trunodjoyo Madura</span>
              </div>
            </div>

            <div class="flex gap-20 items-start">
              <div class="flex flex-col gap-1">
                <span class="text-sm font-semibold">Tautan Cepat</span>
                <div class="flex flex-col gap-1 text-xs">
                  <a href="#" class="">Beranda</a>
                  <a href="#" class="">Layanan</a>
                  <a href="#" class="">Panduan</a>
                  <a href="#" class="">FAQ</a>
                </div>
              </div>

              <div class="flex flex-col gap-1">
                <span class="text-sm font-semibold">Kontak Kami</span>
                <div class="flex flex-col gap-2 text-xs">
                  <div class="flex gap-2">
                    <.icon name="hero-envelope" class="size-4" />
                    <span class="">@trunojoyo.ac.id</span>
                  </div>
                  <div class="flex gap-2">
                    <.icon name="hero-phone" class="size-4" />
                    <span class="">0821-2229-8686</span>
                  </div>
                  <div class="flex gap-2">
                    <.icon name="hero-map-pin" class="size-4" />
                    <span class="">Jl. Raya Telang, Bangkalan</span>
                  </div>
                </div>
              </div>
            </div>


            <div class="flex flex-col gap-5">
              <span class="text-sm font-semibold">Ikuti Kami</span>

              <div class="flex items-center gap-4">
                <a
                  href="#"
                  aria-label="YouTube"
                  class="flex items-center justify-center text-gray-500 hover:text-red-600 transition-colors"
                >
                  <iconify-icon
                    icon="ant-design:youtube-filled"
                    width="24"
                    height="24"
                  ></iconify-icon>
                </a>

                <a
                  href="#"
                  aria-label="Instagram"
                  class="flex items-center justify-center text-gray-500 hover:text-purple-600 transition-colors"
                >
                  <iconify-icon
                    icon="simple-icons:instagram"
                    width="24"
                    height="24"
                  ></iconify-icon>
                </a>

                 <a
                  href="https://tik.trunojoyo.ac.id"
                  aria-label="Instagram"
                  class="flex items-center justify-center text-gray-500 hover:text-gray-200 transition-colors"
                >
                  <iconify-icon
                    icon="mdi:web"
                    width="24"
                    height="24"
                  ></iconify-icon>
                </a>
              </div>
            </div>
          </div>
          <div class="w-full flex justify-between items-start bg-blue-950 px-15 py-4 text-gray-100 text-[10px] flex-col sm:flex-col lg:flex-row gap-2">
            <span>&copy; UPT TIK Universitas Trunojoyo Madura. All rights reserved.</span>
            <span>Helpdesk v1.0</span>
          </div>
        </section>
      </div>


      <Layouts.flash_group flash={@flash} />
      <Layouts.modal_learn_more show_modal_learn_more={@show_modal_learn_more} />
    """
  end
end

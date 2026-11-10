defmodule HelpdeskPtikWeb.Live.LandingPage.LandingPg do
  use HelpdeskPtikWeb, :live_view

  def mount(_params, _sessions, socket) do
    {:ok, socket}
  end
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

        <section class="relative isolate overflow-hidden bg-gradient-to-br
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
                    bg-gradient-to-br from-blue-200/30
                    via-bluex-300/20 to-indigo-200/10 blur-xl">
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
                <button class="flex gap-1 bg-blue-500 shadow-xs items-center text-white rounded-2xl
                  px-3 py-2 text-sm hover:bg-blue-600">
                  <.icon name="hero-ticket" class="size-5" />
                  <span>Buat Ticket</span>
                  <.icon name="hero-arrow-right" class="size-4" />
                </button>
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
            <div class="flex items-stretch gap-3 bg-blue-50 p-3 rounded-2xl w-full shadow-sm border border-blue-200">
              <div class="flex flex-1 flex-col min-w-0">
                <div class="bg-blue-200 text-blue-500 rounded-full p-2 shrink-0 self-start">
                  <.icon name="hero-computer-desktop" class="size-8"/>
                </div>
                <span class="text-sm font-semibold mt-2">
                  Hardware
                </span>
                <span class="text-xs text-gray-600 line-clamp-2">
                  Permasalahan perangkat komputer dan periferal.
                </span>
              </div>
              <div class="flex items-end shrink-0">
                <div class="bg-blue-200 text-blue-500 border border-blue-500 rounded-full px-1">
                  <.link href={~p"/users/log-in"}>
                    <.icon name="hero-arrow-right" class="size-4"/>
                  </.link>
                </div>
              </div>
            </div>

            <div class="flex bg-purple-50 p-3 rounded-2xl w-full shadow-sm border border-purple-200 justify-between">
              <div class="flex flex-1 flex-col">
                <div class="bg-purple-200 text-purple-500 rounded-full p-2 shrink-0 self-start">
                  <.icon name="hero-code-bracket-square" class="size-8"/>
                </div>
                <span class="text-sm font-semibold mt-2">Software</span>
                <span class="text-xs text-gray-600 line-clamp-2">Aplikasi dan sistem informasi.</span>
              </div>
              <div class="h-auto flex items-end shrink-0">
                <div class="bg-purple-200 text-purple-500 border border-purple-500 rounded-full px-1 shrink-0">
                  <.link href={~p"/users/log-in"}>
                    <.icon name="hero-arrow-right" class="size-4" />
                  </.link>
                </div>
              </div>
            </div>

            <div class="flex bg-green-50 p-3 rounded-2xl w-full shadow-sm border border-green-200 justify-between">
              <div class="flex flex-1 flex-col">
                <div class="bg-green-200 text-green-500 rounded-full p-2 shrink-0 self-start">
                  <.icon name="hero-wifi" class="size-8"/>
                </div>
                <span class="text-sm font-semibold mt-2">Network</span>
                <span class="text-xs text-gray-600 line-clamp-2">Jaringan dan koneksi internet.</span>
              </div>
              <div class="h-auto flex items-end shrink-0">
                <div class="bg-green-200 text-green-500 border border-green-500 rounded-full px-1 shrink-0">
                  <.link href={~p"/users/log-in"}>
                    <.icon name="hero-arrow-right" class="size-4" />
                  </.link>
                </div>
              </div>
            </div>

            <div class="flex bg-orange-50 p-3 rounded-2xl w-full shadow-sm border border-orange-200 justify-between">
              <div class="flex flex-1 flex-col">
                <div class="bg-orange-200 text-orange-500 rounded-full p-2 shrink-0 self-start">
                  <.icon name="hero-academic-cap" class="size-8"/>
                </div>
                <span class="text-sm font-semibold mt-2">SIAKAD</span>
                <span class="text-xs text-gray-600 line-clamp-2">Sistem Akademik Mahasiswa.</span>
              </div>
              <div class="h-auto flex items-end shrink-0">
                <div class="bg-orange-200 text-orange-500 border border-orange-500 rounded-full px-1 shrink-0">
                  <.link href={~p"/users/log-in"}>
                    <.icon name="hero-arrow-right" class="size-4" />
                  </.link>
                </div>
              </div>
            </div>

            <div class="flex bg-violet-50 p-3 rounded-2xl w-full shadow-sm border border-violet-200 justify-between">
              <div class="flex flex-1 flex-col">
                <div class="bg-violet-200 text-violet-500 rounded-full p-2 shrink-0 self-start">
                  <.icon name="hero-users" class="size-8"/>
                </div>
                <span class="text-sm font-semibold mt-2">Akun & Akses</span>
                <span class="text-xs text-gray-600 line-clamp-2">Akses akun dan layanan digital.</span>
              </div>
              <div class="h-auto flex items-end shrink-0">
                <div class="bg-violet-200 text-violet-500 border border-violet-500 rounded-full px-1 shrink-0">
                  <.link href={~p"/users/log-in"}>
                    <.icon name="hero-arrow-right" class="size-4" />
                  </.link>
                </div>
              </div>
            </div>
          </div>
        </section>
        <section class="py-5 px-15 mt-5">
          <div class="w-full flex flex-col lg:flex-row sm:flex-col gap-10 items-center">
            <div class="flex flex-col justify-start items-start gap-2 lg:w-70 sm:w-full">
              <div class="inline-flex items-center rounded-full bg-blue-100 px-4 py-2 text-xs font-medium text-blue-700 shadow-xs gap-2">
                <.icon name="hero-squares-2x2" class="size-4" />
                <span>Cara Kerja</span>
              </div>

              <div class="flex flex-col min-w-0 mt-2">
                <span class="font-bold text-xl">Proses Layanan yang Mudah</span>
                <span class="text-sm text-gray-600">Ikuti langkah - langkah sederhana untuk mendapatkan bantuan.</span>
              </div>
              <button class="text-xs bg-blue-500 rounded-xl px-3 py-2 text-white hover:bg-blue-600">
                <span>Pelajari lebih lanjut</span>
                <.icon name="hero-arrow-right" class="size-3" />
              </button>
            </div>

            <div class="relative flex-1 grid grid-cols-1 lg:grid-cols-3 md:grid-cols-2 sm:grid-cols-1 gap-10">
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

        <section class="py-5 px-15 mt-5">
          <div class="flex flex-col sm:flex-col md:flex-row lg:flex-row">
            <div class="flex flex-col gap-2 justify-start items-start w-full sm:w-full lg:w-[60%]">
              <div class="inline-flex items-center rounded-full bg-blue-100 px-4 py-2 text-xs font-medium text-blue-700 shadow-xs gap-2">
                <.icon name="hero-phone" class="size-4" />
                <span>FAQ</span>
              </div>
              <div class="flex flex-col">
                <span class="text-xl font-bold">Pertanyaan yang Sering Diajukan</span>
                <span class="text-xs">Temukan jawaban atas pertanyaan umum seputar layanan Helpdesk UPT TIK.</span>
              </div>
              <div class="flex flex-col gap-1 w-full sm:w-full lg:w-[80%]">
                <div class="flex justify-between items-center bg-white w-full text-xs rounded-lg shadow-sm px-2 py-1">
                  <span>Bagaimana cara membuat ticket?</span>
                  <button><.icon name="hero-chevron-down" class="size-3"/></button>
                </div>
                <div class="flex justify-between items-center bg-white w-full text-xs rounded-lg shadow-sm px-2 py-1">
                  <span>Berapa lama proses penanganan ticket?</span>
                  <button><.icon name="hero-chevron-down" class="size-3"/></button>
                </div>
                <div class="flex justify-between items-center bg-white w-full text-xs rounded-lg shadow-sm px-2 py-1">
                  <span>Apakah bisa meminta pendampingan langsung?</span>
                  <button><.icon name="hero-chevron-down" class="size-3"/></button>
                </div>
                <div class="flex justify-between items-center bg-white w-full text-xs rounded-lg shadow-sm px-2 py-1">
                  <span>Bagaimana cara melampirkan bukti masalah?</span>
                  <button><.icon name="hero-chevron-down" class="size-3"/></button>
                </div>
              </div>
            </div>
            <div class="relative flex items-center justify-center lg:justify-end p-5">
              <img
                src={~p"/images/technician-ilustrator.png"}
                alt="Laptop device"
                class="h-auto w-full hidden object-contain
                      sm:max-w-md
                      sm:block
                      lg:max-w-lg
                      lg:block"
              />
              
            </div>
          </div>
        </section>
      </div>


      <Layouts.flash_group flash={@flash} />
    """
  end
end

defmodule HelpdeskPtikWeb.Live.LandingPage.LandingPg do
  use HelpdeskPtikWeb, :live_view

  def mount(_params, _sessions, socket) do
    {:ok, socket}
  end
  def render(assigns) do
    ~H"""
      <div class="w-full bg-white font-poppins">
          <div class="relative flex h-16 w-full items-center justify-between
            border-b border-gray-200 bg-gray-50 px-10 shadow
            dark:border-gray-900 dark:bg-gray-800">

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
                  text-sm font-medium text-blue-700 shadow-xs">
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
      </div>


      <Layouts.flash_group flash={@flash} />
    """
  end
end

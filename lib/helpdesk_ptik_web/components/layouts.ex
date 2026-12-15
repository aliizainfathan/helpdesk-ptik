defmodule HelpdeskPtikWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by your application.
  """
  alias HelpdeskPtikWeb.Helper.HelperTask
  use HelpdeskPtikWeb, :html
  alias HelpdeskPtikWeb.Helper.Style

  # Embed all files in layouts/* within this module.
  # The default root.html.heex file contains the HTML
  # skeleton of your application, namely HTML headers
  # and other static content.
  embed_templates "layouts/*"

  @doc """
  Renders your app layout.

  This function is typically invoked from every template,
  and it often contains your application menu, sidebar,
  or similar.

  ## Examples

      <Layouts.app flash={@flash}>
        <h1>Content</h1>
      </Layouts.app>

  """
  attr :flash, :map, required: true, doc: "the map of flash messages"

  attr :current_scope, :map,
    default: nil,
    doc: "the current [scope](https://phoenix.hexdocs.pm/scopes.html)"

  attr :show_notification, :boolean, default: false

  slot :inner_block, required: true
  attr :current_path, :string, default: "/"
  attr :sidebar_collapsed, :boolean, default: false
  attr :mobile_sidebar_open, :boolean, default: false

  def app(assigns) do
    ~H"""
    <header class="navbar px-4 sm:px-6 lg:px-8">
      <div class="flex-1">
        <a href="/" class="flex-1 flex w-fit items-center gap-2">
          <img src={~p"/images/logo.svg"} width="36" />
          <span class="text-sm font-semibold">v{Application.spec(:phoenix, :vsn)}</span>
        </a>
      </div>
      <div class="flex-none">
        <ul class="flex flex-column px-1 space-x-4 items-center">
          <li>
            <a href="https://phoenixframework.org/" class="btn btn-ghost">Website</a>
          </li>
          <li>
            <a href="https://github.com/phoenixframework/phoenix" class="btn btn-ghost">GitHub</a>
          </li>
          <li>
            <.theme_toggle />
          </li>
          <li>
            <a href="https://phoenix.hexdocs.pm/overview.html" class="btn btn-primary">
              Get Started <span aria-hidden="true">&rarr;</span>
            </a>
          </li>
        </ul>
      </div>
    </header>

    <main class="px-4 py-20 sm:px-6 lg:px-8">
      <div class="mx-auto max-w-2xl space-y-4">
        {render_slot(@inner_block)}
      </div>
    </main>

    <.flash_group flash={@flash} />
    """
  end

  @doc """
  Shows the flash group with standard titles and content.

  ## Examples

      <.flash_group flash={@flash} />
  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :id, :string, default: "flash-group", doc: "the optional id of flash container"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title={gettext("We can't find the internet")}
        phx-disconnected={
          show(".phx-client-error #client-error")
          |> JS.remove_attribute("hidden", to: ".phx-client-error #client-error")
        }
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>

      <.flash
        id="server-error"
        kind={:error}
        title={gettext("Something went wrong!")}
        phx-disconnected={
          show(".phx-server-error #server-error")
          |> JS.remove_attribute("hidden", to: ".phx-server-error #server-error")
        }
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        {gettext("Attempting to reconnect")}
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end

  @doc """
  Provides dark vs light theme toggle based on themes defined in app.css.

  See <head> in root.html.heex which applies the theme before page load.
  """
  def theme_toggle(assigns) do
    ~H"""
    <div class="card relative flex flex-row items-center border-2 border-base-300 bg-base-300 rounded-full">
      <div class="absolute w-1/3 h-full rounded-full border border-base-200 bg-base-100 brightness-200 left-0 [[data-theme=light]_&]:left-1/3 [[data-theme=dark]_&]:left-2/3 [[data-theme-source=system]_&]:!left-0 transition-[left]" />

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="system"
      >
        <.icon name="hero-computer-desktop-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="light"
      >
        <.icon name="hero-sun-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>

      <button
        class="flex p-2 cursor-pointer w-1/3"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="dark"
      >
        <.icon name="hero-moon-micro" class="size-4 opacity-75 hover:opacity-100" />
      </button>
    </div>
    """
  end

  def sidebar(assigns) do
    ~H"""
    <aside
      class={[
        "fixed inset-y-0 left-0 z-50 flex flex-col",
        "border-r border-gray-200 bg-white dark:bg-slate-950 dark:border-gray-700",
        "transition-all duration-300 ease-in-out",

        # Desktop
        "hidden lg:flex",
        @sidebar_collapsed && "lg:w-16",
        !@sidebar_collapsed && "lg:w-60",

        # Mobile
        "max-lg:flex max-lg:w-72",
        if(@mobile_sidebar_open,
          do: "max-lg:translate-x-0",
          else: "max-lg:-translate-x-full"
        )
      ]}
    >
      <!-- Logo -->
      <div class="flex h-16 items-center px-5 border-b border-gray-200 dark:border-gray-700 justify-between">
        <div :if={!@sidebar_collapsed} class="flex items-center gap-2">
          <div class="flex size-9 items-center justify-center rounded-lg bg-blue-600">
            <.icon name="hero-lifebuoy" class="size-5 text-white" />
          </div>

          <div>
            <h1 class="text-lg font-bold tracking-wide text-gray-950 dark:text-white ">
              HELPDESK
            </h1>
            <p class="text-[10px] uppercase tracking-widest text-gray-400">
              UPT TIK
            </p>
          </div>
        </div>

        <button
          type="button"
          phx-click="toggle-sidebar"
          aria-label="Toggle sidebar"
          class="hidden lg:flex size-9 shrink-0 items-center justify-center
                rounded-lg text-slate-950 hover:bg-slate-200
                dark:text-white"
        >
          <.icon
            name={
              if @sidebar_collapsed,
                do: "hero-chevron-double-right",
                else: "hero-chevron-double-left"
            }
            class="size-5"
          />
        </button>

        <button
          type="button"
          phx-click="close-mobile-sidebar"
          aria-label="close button sidebar"
          class="flex lg:hidden size-9 shrink-0 items-center justify-center
                rounded-lg text-slate-950 hover:bg-slate-200
                dark:text-white"
        >
          <.icon
            name="hero-x-mark"
            class="size-5"
          />
        </button>
      </div>

      <!-- Navigation -->
      <nav class="flex-1 overflow-y-auto p-2">
        <p :if={!@sidebar_collapsed}
          class="px-3 mb-2 text-[11px] font-semibold uppercase tracking-wider text-gray-400">
          Menu
        </p>
        <div class="space-y-1">
          <%= if @current_user.role == "user" do %>

            <.link
              href={~p"/dashboard"}
              title={if @sidebar_collapsed, do: "Dashboard", else: nil}
              class={["group flex items-center gap-3 rounded-lg px-3 py-2.5
                    text-sm font-medium transition",
                    Style.active_path(@current_path, "/dashboard")]}
            >
                <.icon
                  name="hero-home-solid"
                  class="size-5 group-hover:text-blue-600 dark:group-hover:text-blue-400 shrink-0"
                />
                <span :if={!@sidebar_collapsed}>Dashboard</span>
            </.link>
            <.link
              href={~p"/tickets"}
              title={if @sidebar_collapsed, do: "Tiket", else: nil}
              class={["group flex items-center gap-3 rounded-lg px-3 py-2.5
                    text-sm font-medium transition",
                    Style.active_path(@current_path, "/tickets")]}
            >
              <.icon
                name="hero-ticket-solid"
                class="size-5 group-hover:text-blue-600 dark:group-hover:text-blue-400 shrink-0"
              />
              <span :if={!@sidebar_collapsed}>Tiket</span>
            </.link>
            <.link
              href={~p"/archive"}
              title={if @sidebar_collapsed, do: "Arsip Tiket", else: nil}
              class={["group flex items-center gap-3 rounded-lg px-3 py-2.5
                    text-sm font-medium transition",
                    Style.active_path(@current_path, "/archive")]}
            >
              <.icon
                name="hero-archive-box-solid"
                class="size-5  group-hover:text-blue-600 dark:group-hover:text-blue-400 shrink-0"
              />
              <span :if={!@sidebar_collapsed}>Arsip Tiket</span>
            </.link>

            <p class="px-3 mt-4 mb-2 text-[11px] font-semibold uppercase tracking-wider text-gray-400">
              Pengaturan Akun
            </p>

            <.link
              href={~p"/profile"}
              title={if @sidebar_collapsed, do: "Profil Pengguna", else: nil}
              class={["group flex items-center gap-3 rounded-lg px-3 py-2.5
                    text-sm font-medium transition",
                    Style.active_path(@current_path, "/profile")]}
          >
            <iconify-icon
              icon="bxs:user-account"
              width="25"
              height="25"
              class="group-hover:text-blue-600 dark:group-hover:text-blue-400 shrink-0"
            ></iconify-icon>
              <span :if={!@sidebar_collapsed}>Profil Pengguna</span>
          </.link>

          <% else %>

          <.link
              href={~p"/technician/dashboard"}
              title={if @sidebar_collapsed, do: "Dashboard", else: nil}
              class={["group flex items-center gap-3 rounded-lg px-3 py-2.5
                    text-sm font-medium transition",
                    Style.active_path(@current_path, "/technician/dashboard")]}
          >
              <.icon
                name="hero-home-solid"
                class="size-5 group-hover:text-blue-600 dark:group-hover:text-blue-400 shrink-0"
              />
              <span :if={!@sidebar_collapsed}>Dashboard</span>
          </.link>

          <.link
              href={~p"/technician/tickets"}
              title={if @sidebar_collapsed, do: "Tiket", else: nil}
              class={["group flex items-center gap-3 rounded-lg px-3 py-2.5
                    text-sm font-medium transition",
                    Style.active_path(@current_path, "/technician/tickets")]}
          >
              <.icon
                name="hero-ticket-solid"
                class="size-5 group-hover:text-blue-600 dark:group-hover:text-blue-400 shrink-0"
              />
              <span :if={!@sidebar_collapsed}>Tiket</span>
          </.link>
          <.link
              href={~p"/technician/archive"}
              title={if @sidebar_collapsed, do: "Arsip Tiket", else: nil}
              class={["group flex items-center gap-3 rounded-lg px-3 py-2.5
                    text-sm font-medium transition",
                    Style.active_path(@current_path, "/technician/archive")]}
          >
              <.icon
                name="hero-archive-box-solid"
                class="size-5 shrink-0"
              />
              <span :if={!@sidebar_collapsed}>Arsip Tiket</span>
          </.link>

          <p :if={!@sidebar_collapsed} class="px-3 mt-4 mb-2 text-[11px] font-semibold uppercase tracking-wider text-gray-400">
              Pengaturan Akun
          </p>

          <.link
              href={~p"/technician/profile"}
              title={if @sidebar_collapsed, do: "Profil Pengguna", else: nil}
              class={["group flex items-center gap-3 rounded-lg px-3 py-2.5
                    text-sm font-medium transition",
                    Style.active_path(@current_path, "/technician/profile")]}
          >
            <iconify-icon
              icon="bxs:user-account"
              width="25"
              height="25"
              class="shrink-0"
            ></iconify-icon>
              <span :if={!@sidebar_collapsed}>Profil Pengguna</span>
          </.link>


        <% end %>
        </div>
      </nav>

      <!-- Bottom -->
      <div :if={!@sidebar_collapsed} class="border-t border-gray-200 p-3 dark:border-gray-700">
        <!-- Theme -->
        <div class="flex items-center justify-between rounded-lg px-3 py-2 mb-2 bg-gray-50 dark:bg-gray-950">
          <div class="flex items-center gap-3">
            <.icon
              name="hero-sun-solid"
              class="size-5 dark:hidden"
            />

            <.icon
              name="hero-moon-solid"
              class="hidden size-5 dark:block"
            />

            <span class="text-sm dark:text-gray-400">
              Tema
            </span>
          </div>

          <.theme_toggle />
        </div>

        <!-- User -->
        <div
          class="flex items-center gap-3 rounded-lg p-3
                bg-gray-50 dark:bg-gray-900">
          <div
            class="flex size-9 sm:size-10 shrink-0 items-center justify-center
              rounded-full bg-blue-100 text-blue-600
              dark:bg-blue-900/50 dark:text-blue-400"
          >
            <span class="text-sm sm:text-base font-bold">
              <%= HelperTask.initials_name(@current_user.name) %>
            </span>
          </div>

          <div class="hidden min-w-0 flex-1 sm:block
            max-w-28 md:max-w-40 lg:max-w-48
            xl:max-w-60 2xl:max-w-72">

            <p
              title={@current_user.name}
              class="truncate text-xs sm:text-sm font-semibold
                text-gray-900 dark:text-white"
            >
              <%= @current_user.name %>
            </p>

            <p class="truncate text-[10px] sm:text-[11px]
              text-gray-500 dark:text-gray-400"
            >
              <%= case @current_user.role do %>
                <% "admin" -> %> Admin
                <% "user" -> %> User
                <% "technician" -> %> Teknisi
                <% _ -> %> Tidak Diketahui
              <% end %>
            </p>

          </div>
          <.link
            href={~p"/users/log-out"}
            method="delete"
            class="flex size-8 items-center justify-center rounded-lg
                  text-gray-400 hover:bg-red-50 hover:text-red-600
                  dark:hover:bg-red-950/30 dark:hover:text-red-400
                  transition"
            title="Log out"
          >
            <.icon name="hero-arrow-right-start-on-rectangle-solid" class="size-5" />
          </.link>
        </div>
      </div>
    </aside>
    """
  end


  def sidebar_admin(assigns) do
    ~H"""
    <aside
      class={[
        "fixed inset-y-0 left-0 z-50 flex flex-col overflow-y-auto",
        "border-r border-gray-200 bg-gray-900",
        "dark:border-gray-800 dark:bg-gray-950",
        "transition-all duration-300 ease-in-out",
        "hidden lg:flex",
        if(@sidebar_collapsed, do: "lg:w-16", else: "lg:w-60"),
        "max-lg:flex max-lg:w-72",
        if(@mobile_sidebar_open,
          do: "max-lg:translate-x-0",
          else: "max-lg:-translate-x-full"
        )
      ]}
    >
      <!-- Logo -->
      <div class="flex h-16 shrink-0 items-center justify-between border-b border-gray-700 px-4 dark:border-gray-800">
        <div :if={!@sidebar_collapsed} class="flex min-w-0 items-center gap-3">
          <div class="flex size-9 shrink-0 items-center justify-center rounded-lg bg-blue-600">
            <.icon name="hero-lifebuoy" class="size-5 text-white"/>
          </div>

          <div class="min-w-0">
            <h1 class="text-lg font-bold tracking-wide text-white">
              HELPDESK
            </h1>
            <p class="whitespace-nowrap text-[10px] uppercase tracking-widest text-gray-400">
              UPT TIK Admin Panel
            </p>
          </div>
        </div>

        <button
          type="button"
          phx-click="toggle-sidebar"
          aria-label="Toggle sidebar"
          class={[
            "hidden lg:flex size-9 shrink-0 items-center justify-center",
            "rounded-lg text-white transition hover:bg-gray-800",
            if(@sidebar_collapsed, do: "mx-auto", else: "")
          ]}
        >
          <.icon
            name={
              if @sidebar_collapsed,
                do: "hero-chevron-double-right",
                else: "hero-chevron-double-left"
            }
            class="size-5"
          />
        </button>

        <button
          type="button"
          phx-click="close-mobile-sidebar"
          aria-label="Close sidebar"
          class="flex lg:hidden size-9 shrink-0 items-center justify-center rounded-lg text-white hover:bg-gray-800"
        >
          <.icon name="hero-x-mark" class="size-5"/>
        </button>
      </div>

      <!-- Navigation -->
      <nav class="flex-1 px-3 py-5">
        <p
          :if={!@sidebar_collapsed}
          class="mb-2 px-3 text-[11px] font-semibold uppercase tracking-wider text-gray-400"
        >
          Menu
        </p>

        <div class="space-y-1">
          <.link
            href={~p"/admin/dashboard"}
            title={if @sidebar_collapsed, do: "Dashboard", else: nil}
            class={[
              "group flex items-center gap-3 rounded-lg px-3 py-2.5",
              "text-sm font-medium transition",
              if(@sidebar_collapsed, do: "justify-center", else: ""),
              Style.active_path_admin(@current_path, "/admin/dashboard")
            ]}
          >
            <.icon name="hero-home" class="size-5 shrink-0"/>
            <span :if={!@sidebar_collapsed}>Dashboard</span>
          </.link>

          <.link
            href={~p"/admin/tickets"}
            title={if @sidebar_collapsed, do: "Tiket", else: nil}
            class={[
              "group flex items-center gap-3 rounded-lg px-3 py-2.5",
              "text-sm font-medium transition",
              if(@sidebar_collapsed, do: "justify-center", else: ""),
              Style.active_path_admin(@current_path, "/admin/tickets")
            ]}
          >
            <.icon name="hero-ticket" class="size-5 shrink-0"/>
            <span :if={!@sidebar_collapsed}>Tiket</span>
          </.link>

           <.link
            href={~p"/admin/category"}
            title={if @sidebar_collapsed, do: "Kategori", else: nil}
            class={[
              "group flex items-center gap-3 rounded-lg px-3 py-2.5",
              "text-sm font-medium transition",
              if(@sidebar_collapsed, do: "justify-center", else: ""),
              Style.active_path_admin(@current_path, "/admin/categories")
            ]}
          >
            <.icon name="hero-folder" class="size-5 shrink-0"/>
            <span :if={!@sidebar_collapsed}>Kategori</span>
          </.link>


          <p
            :if={!@sidebar_collapsed}
            class="mb-2 mt-5 px-3 text-[11px] font-semibold uppercase tracking-wider text-gray-400"
          >
            Managemen Pengguna
          </p>

          <.link
            href={~p"/admin/users"}
            title={if @sidebar_collapsed, do: "Pengguna", else: nil}
            class={[
              "group flex items-center gap-3 rounded-lg px-3 py-2.5",
              "text-sm font-medium transition",
              if(@sidebar_collapsed, do: "justify-center", else: ""),
              Style.active_path_admin(@current_path, "/admin/users")
            ]}
          >
            <.icon name="hero-users" class="size-5 shrink-0"/>
            <span :if={!@sidebar_collapsed}>Pengguna</span>
          </.link>

          <.link
            href={~p"/admin/registration"}
            title={if @sidebar_collapsed, do: "Registrasi", else: nil}
            class={[
              "group flex items-center gap-3 rounded-lg px-3 py-2.5",
              "text-sm font-medium transition",
              if(@sidebar_collapsed, do: "justify-center", else: ""),
              Style.active_path_admin(@current_path, "/admin/registration")
            ]}
          >
            <.icon name="hero-user-group" class="size-5 shrink-0"/>
            <span :if={!@sidebar_collapsed}>Registrasi</span>
          </.link>

          <p :if={!@sidebar_collapsed} class="px-3 mt-4 mb-2 text-[11px] font-semibold uppercase tracking-wider text-gray-400">
              Pengaturan Akun
          </p>

          <.link
              href={~p"/admin/profile"}
              title={if @sidebar_collapsed, do: "Profil Pengguna", else: nil}
              class={[
              "group flex items-center gap-3 rounded-lg px-3 py-2.5",
              "text-sm font-medium transition",
              if(@sidebar_collapsed, do: "justify-center", else: ""),
              Style.active_path_admin(@current_path, "/admin/profile")
            ]}
          >
            <iconify-icon
              icon="bxs:user-account"
              width="25"
              height="25"
              class="flex items-center justify-center shrink-0"
            ></iconify-icon>
              <span :if={!@sidebar_collapsed}>Profil</span>
          </.link>
        </div>
      </nav>

      <div :if={!@sidebar_collapsed} class="shrink-0 border-t border-gray-700 p-3 dark:border-gray-800">

        <!-- Theme -->
        <div
          :if={!@sidebar_collapsed}
          class="mb-2 flex items-center justify-between rounded-lg bg-gray-800 px-3 py-2"
        >
          <div class="flex items-center gap-3">
            <.icon name="hero-sun" class="size-5 text-white dark:hidden"/>
            <.icon name="hero-moon" class="hidden size-5 text-white dark:block"/>
            <span class="text-sm text-white">Theme</span>
          </div>

          <.theme_toggle/>
        </div>

        <div
          :if={@sidebar_collapsed}
          class="mb-2 flex justify-center rounded-lg bg-gray-800 py-2"
        >
          <.theme_toggle/>
        </div>

        <div class={[
          "flex items-center gap-3 rounded-lg bg-gray-800 p-3",
          if(@sidebar_collapsed, do: "justify-center px-1")
        ]}>
          <div class="flex size-9 shrink-0 items-center justify-center rounded-full border border-blue-200 bg-blue-100 text-blue-600 dark:bg-blue-900/50 dark:text-blue-400">
            <.icon name="hero-user" class="size-5"/>
          </div>

          <div :if={!@sidebar_collapsed} class="min-w-0 flex-1">
            <p class="truncate text-sm font-semibold text-white">
              {if @current_user && is_binary(@current_user.name),
                do: String.capitalize(@current_user.name),
                else: "Administrator"}
            </p>

            <p class="truncate text-xs text-gray-300 dark:text-gray-400">
              {if @current_user && is_binary(@current_user.role),
                do: String.capitalize(@current_user.role),
                else: "Admin"}
            </p>
          </div>

          <.link
            href={~p"/users/log-out"}
            method="delete"
            class={[
              "flex size-8 shrink-0 items-center justify-center rounded-lg",
              "text-gray-400 transition hover:bg-red-50 hover:text-red-600",
              "dark:hover:bg-red-950/30 dark:hover:text-red-400"
            ]}
            title="Log out"
          >
            <.icon name="hero-arrow-right-start-on-rectangle" class="size-5"/>
          </.link>
        </div>
      </div>
    </aside>
    """
  end


  def navbar(assigns) do
    ~H"""
    <header
      class={[
        "sticky top-0 z-30 flex h-16 w-full min-w-0 items-center justify-between",
        "gap-2 border-b border-gray-200 bg-white px-3 sm:px-5 lg:px-7",
        "dark:border-gray-800 dark:bg-gray-950",
        "transition-[margin] duration-300 ease-in-out"
      ]}
    >
      <div class="flex min-w-0 flex-1 items-center gap-3">

        <button
          type="button"
          phx-click="toggle-mobile-sidebar"
          aria-label="Open sidebar"
          class="flex lg:hidden size-10 shrink-0 items-center justify-center
                rounded-xl text-gray-600 hover:bg-gray-100 hover:text-blue-600
                dark:text-gray-300 dark:hover:bg-gray-800 transition"
        >
          <.icon name="hero-bars-3" class="size-6" />
        </button>

        <div class="min-w-0">
          <h2 class="truncate text-base sm:text-lg font-semibold
                    text-gray-900 dark:text-white">
            {@title}
          </h2>

          <p class="hidden sm:block truncate text-xs
                    text-gray-500 dark:text-gray-400">
            {@description}
          </p>
        </div>
      </div>

      <div class="flex shrink-0 items-center gap-2 sm:gap-3">
        <button
          type="button"
          phx-click="notification-button"
          aria-label="Notifications"
          class="relative flex size-9 shrink-0 items-center justify-center
                rounded-lg text-gray-500 hover:bg-gray-100
                hover:text-gray-700 dark:text-gray-400
                dark:hover:bg-gray-900 dark:hover:text-white transition"
        >
          <.icon name="hero-bell" class="size-5" />

          <%= if Enum.any?(@all_notifications_user, fn n -> is_nil(n.read_at) end) do %>
            <span class="absolute right-2 top-2 size-1.5 rounded-full bg-red-500">
            </span>
          <% end %>
        </button>

        <div class="hidden sm:block h-6 w-px shrink-0
          bg-gray-200 dark:bg-gray-800">
        </div>

        <div class="relative min-w-0">
          <button
            type="button"
            phx-click="open-profile"
            aria-label="Buka menu profil"
            class="group flex w-full min-w-0 shrink items-center justify-start gap-2
                  rounded-lg text-left transition-colors"
          >
            <div class="flex size-9 sm:size-10 shrink-0 items-center justify-center
              rounded-full bg-blue-100 text-blue-600
              ring-1 ring-blue-200/50 transition-colors
              group-hover:bg-blue-200
              dark:bg-blue-900/50 dark:text-blue-400
              dark:ring-blue-800 dark:group-hover:bg-blue-900">
              <span class="text-sm sm:text-base font-bold">
                <%= HelperTask.initials_name(@current_user.name) %>
              </span>
            </div>

            <div class="hidden min-w-0 flex-1 sm:flex sm:flex-col
              sm:items-start sm:justify-center
              max-w-28 md:max-w-40 lg:max-w-48
              xl:max-w-60 2xl:max-w-72 text-left">

              <p
                title={@current_user.name}
                class="w-full truncate text-left text-xs sm:text-sm font-semibold
                      text-gray-900 dark:text-white"
              >
                <%= @current_user.name %>
              </p>

              <p class="w-full truncate text-left text-[10px] sm:text-[11px]
                        text-gray-500 dark:text-gray-400">
                <%= case @current_user.role do %>
                  <% "admin" -> %> Admin
                  <% "user" -> %> User
                  <% "technician" -> %> Teknisi
                  <% _ -> %> Tidak diketahui
                <% end %>
              </p>
            </div>
          </button>

          <div class={["right-0 top-full mt-2 z-50 w-72 overflow-hidden
            rounded-xl border border-gray-200 bg-white shadow-xl shadow-gray-900/5
            dark:border-gray-800 dark:bg-gray-950", @show_profile && "absolute",
              !@show_profile && "hidden"]}>

            <div class="flex items-center gap-3 px-4 py-3">
              <div class="flex size-10 shrink-0 items-center justify-center
                rounded-full bg-blue-100 text-sm font-bold text-blue-600
                dark:bg-blue-950 dark:text-blue-400">
                <%= HelperTask.initials_name(@current_user.name) %>
              </div>

              <div class="flex min-w-0 flex-col">
                <span class="truncate text-sm font-semibold text-gray-900 dark:text-gray-100">
                  <%= @current_user.name %>
                </span>
                <span class="truncate text-xs text-gray-500 dark:text-gray-400">
                  <%= @current_user.email %>
                </span>
                <span class="mt-1 w-fit rounded-md bg-blue-50 px-1.5 py-0.5
                            text-[10px] font-medium text-blue-600
                            dark:bg-blue-950 dark:text-blue-400">
                  <%= String.capitalize(@current_user.role || "User") %>
                </span>
              </div>
            </div>

            <div class="border-t border-gray-100 dark:border-gray-800"></div>

            <div class="p-2">
              <% profile_path =
              case @current_user && @current_user.role do
                "admin" -> ~p"/admin/profile"
                "technician" -> ~p"/technician/profile"
                _ -> ~p"/profile"
              end %>
              <.link
                href={profile_path}
                method="get"
                class="group flex w-full items-center gap-3 rounded-lg px-3 py-1
                      text-xs font-medium text-gray-600 transition-colors
                      hover:bg-blue-50 hover:text-blue-600
                      dark:text-gray-300 dark:hover:bg-blue-950/30 dark:hover:text-blue-400"
              >
                <.icon name="hero-user"
                  class="size-4 text-gray-400 transition-colors
                        group-hover:text-blue-500"
                />
                <span>Profil</span>
              </.link>
            </div>

            <div class="p-2">
              <.link
                href={~p"/users/log-out"}
                method="delete"
                class="group flex w-full items-center gap-3 rounded-lg px-3 py-1
                      text-xs font-medium text-gray-600 transition-colors
                      hover:bg-red-50 hover:text-red-600
                      dark:text-gray-300 dark:hover:bg-red-950/30 dark:hover:text-red-400"
              >
                <.icon
                  name="hero-arrow-right-start-on-rectangle"
                  class="size-4 text-gray-400 transition-colors
                        group-hover:text-red-500"
                />
                <span>Keluar dari Akun</span>
              </.link>
            </div>

          </div>

        </div>

      </div>
    </header>

    <.notifications
      notifications={@notifications}
      all_notifications_user={@all_notifications_user}
      show_notifications={@show_notifications}
      show_all_notifications={@show_all_notifications}
    />
    """
  end


  def notifications(assigns) do
    ~H"""
      <%= if @show_notifications do %>
        <div
          class="fixed inset-x-2 top-16 z-50 mx-auto w-auto max-w-95
            sm:inset-x-auto sm:right-4 sm:top-14 sm:mx-0 sm:w-90
            max-h-[calc(100dvh-5rem)]
            flex flex-col overflow-hidden
            rounded-xl border border-gray-200 bg-white shadow-xl
            dark:border-gray-700 dark:bg-gray-900"
        >


          <div class="flex shrink-0 items-center justify-between gap-3
            border-b border-gray-200 px-4 py-3
            dark:border-gray-700">

            <div class="flex min-w-0 items-center gap-2.5">
              <div class="flex size-9 shrink-0 items-center justify-center
                rounded-lg bg-blue-50 text-blue-600
                dark:bg-blue-950 dark:text-blue-400">
                <.icon name="hero-bell" class="size-5"/>
              </div>

              <div class="min-w-0">
                <p class="text-sm font-semibold text-gray-900 dark:text-white">
                  Notifikasi
                </p>

                <p class="text-[11px] text-gray-500 dark:text-gray-400">
                  Kamu punya
                  {Enum.count(@all_notifications_user, fn n -> is_nil(n.read_at) end)}
                  notifikasi belum dibaca!
                </p>
              </div>
            </div>

            <button
              type="button"
              phx-click="close-notifications"
              aria-label="Close notifications"
              class="flex size-8 shrink-0 items-center justify-center
                rounded-lg text-gray-400 transition
                hover:bg-gray-100 hover:text-gray-700
                dark:hover:bg-gray-800 dark:hover:text-gray-200">
              <.icon name="hero-x-mark" class="size-5"/>
            </button>
          </div>

          <div class="min-h-0 flex-1 overflow-y-auto overscroll-contain">

            <% display_notifications =
                if @show_all_notifications do
                  @notifications
                else
                  Enum.take(@notifications, 3)
                end
            %>

            <%= if Enum.empty?(@notifications) do %>

              <div class="flex flex-col items-center justify-center px-5 py-10">
                <div class="flex size-12 items-center justify-center
                  rounded-full bg-gray-100 text-gray-400
                  dark:bg-gray-800">
                  <.icon name="hero-bell-slash" class="size-6"/>
                </div>

                <p class="mt-3 text-sm font-medium text-gray-700
                  dark:text-gray-200">
                  Belum ada notifikasi
                </p>

                <p class="mt-1 text-xs text-gray-500 dark:text-gray-400">
                  Notifikasi terbaru akan muncul di sini.
                </p>
              </div>

            <% else %>

              <%= for notification <- display_notifications do %>

                <div
                  class="group grid grid-cols-[36px_minmax(0,1fr)_auto]
                    items-start gap-3 border-b border-gray-100
                    px-3 py-3 transition hover:bg-blue-50/70
                    dark:border-gray-800 dark:hover:bg-gray-800/70"
                >

                  <div class={[
                    "mt-0.5 flex size-9 shrink-0 items-center justify-center
                    rounded-full border shadow-sm",
                    Style.notification_bg_color(notification.type)
                  ]}>
                    <.icon
                      name={Style.icon_notification(notification.type)}
                      class="size-4"
                    />
                  </div>

                  <button
                    type="button"
                    phx-click="read-notification"
                    phx-value-id={notification.id}
                    phx-value-ticket-id={notification.ticket_id}
                    class="min-w-0 w-full text-left"
                  >
                    <div class="flex min-w-0 items-center gap-2">
                      <p class="min-w-0 truncate text-xs font-semibold
                        text-gray-900 dark:text-gray-100">
                        {notification.type}
                      </p>

                      <%= if is_nil(notification.read_at) do %>
                        <span class="size-1.5 shrink-0 rounded-full bg-blue-500"></span>
                      <% end %>
                    </div>

                    <p class="mt-1 line-clamp-3 wrap-break-word text-xs
                      leading-relaxed text-gray-500 dark:text-gray-400">
                      {notification.message}
                    </p>

                    <p class="mt-1.5 text-[10px] text-gray-400">
                      <% {tanggal, jam} = HelperTask.convert_utc_datetime(notification.inserted_at) %>
                      <span><%= tanggal %>, <%= jam %> WIB</span>
                    </p>
                  </button>

                  <button
                    type="button"
                    phx-click="modal_delete_notification"
                    phx-value-id={notification.id}
                    aria-label="Delete notification"
                    class="flex size-7 shrink-0 items-center justify-center
                      rounded-md text-gray-400 transition
                      hover:bg-red-50 hover:text-red-500
                      dark:hover:bg-red-950
                      sm:invisible sm:opacity-0
                      sm:group-hover:visible sm:group-hover:opacity-100"
                  >
                    <.icon name="hero-trash" class="size-4"/>
                  </button>

                </div>

              <% end %>

            <% end %>

          </div>

          <%= if Enum.any?(@notifications) do %>
            <div class="flex shrink-0 justify-center border-t
              border-gray-200 bg-white px-3 py-3
              dark:border-gray-700 dark:bg-gray-900">

              <button
                type="button"
                phx-click="all-notifications"
                class="inline-flex items-center gap-1.5 rounded-md
                  px-3 py-1.5 text-xs font-medium text-blue-600
                  transition hover:bg-blue-50 hover:text-blue-700
                  dark:text-blue-400 dark:hover:bg-blue-950"
              >
                <%= if @show_all_notifications do %>
                  <.icon name="hero-chevron-double-up" class="size-3.5"/>
                  Show less
                <% else %>
                  <.icon name="hero-chevron-double-down" class="size-3.5"/>
                  View all notifications
                <% end %>
              </button>
            </div>
          <% end %>

        </div>
      <% end %>
      """

  end

  def modal_delete(assigns) do
  ~H"""
    <%= if @show_modal_delete do %>
      <div class="fixed inset-0 z-100 flex items-center justify-center bg-black/50 p-4 backdrop-blur-sm">

        <div class="relative w-full max-w-md overflow-hidden rounded-xl border border-gray-200 bg-white shadow-2xl dark:border-gray-800 dark:bg-gray-950">

          <div class="flex items-center gap-3 border-b border-gray-200 px-5 py-4 dark:border-gray-800">

            <div class="flex size-10 shrink-0 items-center justify-center rounded-lg bg-red-100 text-red-600 dark:bg-red-500/10 dark:text-red-400">
              <.icon name="hero-trash" class="size-5" />
            </div>

            <div class="flex-1">
              <h3 class="text-base font-semibold text-gray-900 dark:text-white">
                Hapus Notifikasi?
              </h3>
              <p class="mt-0.5 text-xs text-gray-500 dark:text-gray-400">
                Konfirmasi penghapusan notifikasi.
              </p>
            </div>

            <button
              type="button"
              phx-click="cancel"
              class="rounded-lg p-2 text-gray-400 transition hover:bg-gray-100 hover:text-gray-700 dark:hover:bg-gray-800 dark:hover:text-white"
            >
              <.icon name="hero-x-mark" class="size-5" />
            </button>
          </div>

          <div class="p-5">

            <div class="rounded-lg border border-red-200 bg-red-50 p-3 dark:border-red-900/50 dark:bg-red-500/5">
              <div class="flex gap-2">
                <.icon name="hero-exclamation-triangle" class="mt-0.5 size-5 shrink-0 text-red-600 dark:text-red-400" />

                <p class="text-xs leading-relaxed text-red-700 dark:text-red-300">
                  Apakah Anda yakin ingin menghapus notifikasi ini? Notifikasi yang telah dihapus tidak dapat dikembalikan.
                </p>
              </div>
            </div>

          </div>

          <div class="flex items-center justify-end gap-2 border-t border-gray-200 bg-gray-50 px-5 py-4 dark:border-gray-800 dark:bg-gray-900/50">

            <button
              type="button"
              phx-click="cancel"
              class="rounded-lg border border-gray-300 bg-white px-4 py-2 text-sm font-medium text-gray-700 transition hover:bg-gray-100 dark:border-gray-700 dark:bg-gray-800 dark:text-gray-300 dark:hover:bg-gray-700"
            >
              Batal
            </button>

            <button
              type="button"
              phx-click="delete_notification"
              class="inline-flex items-center justify-center gap-2 rounded-lg border border-red-600 bg-red-600 px-4 py-2 text-sm font-medium text-white shadow-sm transition hover:bg-red-700"
            >
              <.icon name="hero-trash" class="size-4" />
              Hapus Notifikasi
            </button>

          </div>

        </div>
      </div>
    <% end %>
  """

  end

  def modal_edit_ticket(assigns) do
    ~H"""
      <%= if (@show_modal_edit) do %>
        <div class="fixed inset-0 z-50 bg-gray-950/40 backdrop-blur-[2px] flex items-center justify-center">
          <div class="w-full flex flex-col gap-2 relative px-5 py-4 max-w-lg rounded-lg bg-white shadow-2xl dark:bg-gray-900 dark:text-white animate-[modal-in_0.2s_ease-out] transition">
            <div class="-m-3 mb-3 px-3 py-3 flex w-auto items-center text-white justify-between rounded-t-lg">
              <div class="flex gap-2 items-start">
                <div class="bg-blue-100 text-blue-600 rounded-lg p-2 w-fit h-fit">
                  <.icon name="hero-pencil-square" class="font-gray-900 text-lg" />
                </div>
                <div class="flex flex-col items-start">
                  <p class="font-bold text-lg text-gray-900 dark:text-white">Edit Ticket</p>
                  <span class="text-xs text-gray-900 dark:text-white">Ubah detail isi ticket dan sesuaikan.</span>
                </div>
              </div>
              <button type="button" phx-click="close-modal-edit-ticket" class="text-gray-900 dark:text-white
                hover:bg-gray-200 hover:rounded-md dark:hover:bg-gray-700">
                <.icon name="hero-x-mark" class="text-lg "/>
              </button>
            </div>
            <form phx-submit="edit_ticket" phx-change="validate">
              <div>
                <label for="title" class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300">
                  Judul (Subject) <span class="text-red-500">*</span>
                </label>
                <input type="text" name="title" id="title"
                class="w-full rounded-lg border border-gray-300 bg-white px-3 py-2
                text-gray-900 outline-none transition placeholder:text-gray-400 focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                dark:border-gray-700 dark:bg-gray-800 dark:text-white
                dark:placeholder:text-gray-500 placeholder:text-sm"
                placeholder="Enter yout ticket title"
                required value={@edit_ticket_data.title}>
              </div>
              <div>
                <label for="category_id" class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300">
                  Category <span class="text-red-500">*</span>
                </label>
                <select
                  id="category_id"
                  name="category_id"
                  required
                  class="w-full rounded-lg border border-gray-300 bg-white px-3 py-2 text-sm
                        text-gray-900 outline-none transition
                        focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                        dark:border-gray-700 dark:bg-gray-800 dark:text-white">

                  <option
                    value="1"
                    selected={@edit_ticket_data.category_id == 1}
                  >
                    Hardaware
                  </option>

                  <option
                    value="2"
                    selected={@edit_ticket_data.category_id == 2}
                  >
                    Software
                  </option>

                  <option
                    value="3"
                    selected={@edit_ticket_data.category_id == 3}

                  >
                    Network
                  </option>

                  <option
                    value="4"
                    selected={@edit_ticket_data.category_id == 4}
                  >
                    Siakad
                  </option>


                  <option
                    value="5"
                    selected={@edit_ticket_data.category_id == 5}
                  >
                    Akun & Akses
                  </option>
                </select>
              </div>
              <div>
                <label
                  for="priority"
                  class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300"
                >
                  Priority <span class="text-red-500">*</span>
                </label>

                <select
                  id="priority"
                  name="priority"
                  required
                  class="w-full rounded-lg border border-gray-300 bg-white px-3 py-2 text-sm
                        text-gray-900 outline-none transition
                        focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                        dark:border-gray-700 dark:bg-gray-800 dark:text-white"
                >

                  <option
                    value="low"
                    selected={@edit_ticket_data.priority == "low"}
                  >
                    Low
                  </option>

                  <option
                    value="medium"
                    selected={@edit_ticket_data.priority == "medium"}
                  >
                    Medium
                  </option>

                  <option
                    value="high"
                    selected={@edit_ticket_data.priority == "high"}
                  >
                    High
                  </option>

                  <option
                    value="urgent"
                    selected={@edit_ticket_data.priority == "urgent"}
                  >
                    Urgent
                  </option>
                </select>
              </div>

              <%= if(@current_user.role == "technician") do %>
              <div>
                <label
                  for="status"
                  class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300"
                >
                  Status <span class="text-red-500">*</span>
                </label>

                <select
                  id="status"
                  name="status"
                  required
                  class="w-full rounded-lg border border-gray-300 bg-white px-3 py-2 text-sm
                        text-gray-900 outline-none transition
                        focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                        dark:border-gray-700 dark:bg-gray-800 dark:text-white"
                >

                  <option
                    value="open"
                    selected={@edit_ticket_data.status == "open"}
                  >
                    Open
                  </option>

                  <option
                    value="on_progress"
                    selected={@edit_ticket_data.status == "on_progress"}
                  >
                    On Progress
                  </option>

                  <option
                    value="done"
                    selected={@edit_ticket_data.status == "done"}
                  >
                    Done
                  </option>
                </select>
              </div>
              <% end %>
              <div>
                  <label
                    for="description"
                    class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300"
                  >
                    Description <span class="text-red-500">*</span>
                  </label>

                    <textarea
                      id="description"
                      name="description"
                      rows="5"
                      placeholder="Describe your problem..."
                      class="w-full resize-none rounded-lg border border-gray-300 bg-white px-3 py-2 text-sm
                            text-gray-900 outline-none transition
                            placeholder:text-gray-400
                            focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                            dark:border-gray-700 dark:bg-gray-800 dark:text-white
                            dark:placeholder:text-gray-500"
                    ><%= @edit_ticket_data.description %></textarea>
            </div>

            <input type="text" value={@edit_ticket_data.id} name="ticket_id" class="hidden">

            <div class="flex items-center justify-end gap-2 mt-2">
              <button type="button" phx-click="close-modal-edit-ticket" class="text-sm bg-gray-200 text-gray-900 rounded-md shadow-sm px-5 py-2
              border border-gray-400 hover:bg-gray-300 transition">
                Batal
              </button>
              <button type="submit" class="flex justify-center items-center gap-1 text-sm bg-blue-400 text-white rounded-md shadow-sm px-5 py-2
              border border-sky-400 hover:bg-blue-500 transition">
                <.icon name="hero-document-check" />Simpan
              </button>
            </div>
            </form>
          </div>
        </div>
      <% end %>
    """
  end

  def modal_archive_ticket(assigns) do
    ~H"""
    <div
      :if={@show_modal_archive && @archive_ticket_data}
      class="fixed inset-0 z-50 flex items-center justify-center
            bg-gray-950/40 backdrop-blur-[2px] p-4"
    >
      <div class="relative w-full max-w-sm rounded-xl bg-white p-6 shadow-2xl
        dark:bg-gray-900">

        <div class="flex justify-center">
          <div class="rounded-full bg-amber-100 p-3 border border-amber-300
                      dark:bg-amber-950 dark:border-amber-800">
            <.icon name="hero-archive-box-arrow-down"
              class="size-10 text-amber-600"/>
          </div>
        </div>

        <div class="mt-4 text-center">
          <h3 class="text-lg font-semibold text-gray-900 dark:text-white">
            Arsipkan tiket?
          </h3>

          <p class="mt-2 text-sm text-gray-600 dark:text-gray-400">
            Apakah kamu yakin ingin mengarsipkan tiket
            <span class="font-semibold text-gray-900 dark:text-white">
              #<%= @archive_ticket_data.ticket_number %>
            </span>?
          </p>

          <p class="mt-2 text-xs leading-relaxed text-gray-500 dark:text-gray-400">
            Tiket akan dipindahkan dari daftar aktivitas dan tidak lagi
            ditampilkan pada daftar tiket aktif. Data tiket tetap tersimpan
            dan dapat diakses melalui arsip.
          </p>
        </div>

        <div class="mt-6 flex gap-2">
          <button
            type="button"
            phx-click="close-modal-archive"
            class="flex-1 rounded-lg border border-gray-300 bg-gray-100
                  px-4 py-2 text-sm font-medium text-gray-700
                  hover:bg-gray-200 dark:bg-gray-800 dark:text-gray-200
                  dark:border-gray-700"
          >
            Batal
          </button>

          <button
            type="button"
            phx-click="archive-ticket-submit"
            phx-value-id={@archive_ticket_data.id}
            class="flex-1 rounded-lg bg-blue-500 px-4 py-2 text-sm
                  font-medium text-white hover:bg-blue-600"
          >
            Arsipkan
          </button>
        </div>

        <button
          type="button"
          phx-click="close-modal-archive"
          class="absolute right-4 top-4 rounded-md p-1
                text-gray-400 hover:bg-gray-100 hover:text-gray-700
                dark:hover:bg-gray-800"
        >
          <.icon name="hero-x-mark" class="size-5"/>
        </button>
      </div>
    </div>
    """
  end

  def modal_restore_ticket(assigns) do
    ~H"""
      <%= if(@show_modal_restore) do %>
        <div class="fixed inset-0 z-50 flex items-center justify-center
            bg-gray-950/40 backdrop-blur-[2px] p-4">
          <div
            class="relative w-full max-w-sm rounded-lg bg-white p-6 shadow-2xl
                  dark:bg-gray-900"
          >
            <div class="flex justify-center">
              <div class="rounded-full bg-amber-100 p-3 border border-amber-300
                          dark:bg-amber-950 dark:border-amber-800">
                <.icon name="hero-archive-box-arrow-down"
                  class="size-10 text-amber-600"/>
              </div>
            </div>

            <div class="mt-4 text-center">
              <h3 class="text-lg font-semibold text-gray-900 dark:text-white">
                Kembalikan tiket ke daftar aktif?
              </h3>

              <p class="mt-2 text-sm text-gray-600 dark:text-gray-400">
                Apakah kamu yakin ingin mengarsipkan tiket
                <span class="font-semibold text-gray-900 dark:text-white">
                  #<%= @ticket_data.ticket_number %>
                </span>?
              </p>

              <p class="mt-2 text-xs leading-relaxed text-gray-500 dark:text-gray-400">
                Tiket akan dipindahkan dari daftar arsip dan kembali ditampilkan
                pada daftar tiket aktif. Data tiket tetap tersimpan dan dapat
                diakses melalui daftar tiket aktif.
              </p>
            </div>

            <div class="mt-6 flex gap-2">
              <button
                type="button"
                phx-click="close-modal-restore"
                class="flex-1 rounded-lg border border-gray-300 bg-gray-100
                      px-4 py-2 text-sm font-medium text-gray-700
                      hover:bg-gray-200 dark:bg-gray-800 dark:text-gray-200
                      dark:border-gray-700"
              >
                Batal
              </button>

              <button
                type="button"
                phx-click="restore-ticket-submit"
                phx-value-id={@ticket_data.id}
                class="flex-1 rounded-lg bg-blue-500 px-4 py-2 text-sm
                      font-medium text-white hover:bg-blue-600"
              >
                Kembalikan
              </button>
            </div>

            <button
                type="button"
                phx-click="close-modal-restore"
                class="absolute right-4 top-4 rounded-md p-1
                      text-gray-400 hover:bg-gray-100 hover:text-gray-700
                      dark:hover:bg-gray-800"
              >
                <.icon name="hero-x-mark" class="size-5"/>
              </button>
          </div>


        </div>
      <% end %>
    """
  end

  def modal_delete_ticket_for_user(assigns) do
    ~H"""
      <%= if @show_modal_delete_ticket && @delete_ticket_data do %>
        <div class="fixed inset-0 z-100 flex items-center justify-center
          bg-black/50 p-4 backdrop-blur-sm">

          <div class="w-full max-w-md overflow-hidden rounded-2xl
            border border-gray-200 bg-white shadow-2xl
            dark:border-gray-800 dark:bg-gray-950">

            <div class="flex items-center justify-between border-b
             border-gray-200 px-5 py-4 dark:border-gray-800">

              <h3 class="font-semibold text-gray-900 dark:text-white">
                Hapus Tiket
              </h3>

              <button
                type="button"
                phx-click="close-modal-delete-ticket"
                class="rounded-lg p-2 text-gray-400 hover:bg-gray-100
                hover:text-gray-700 dark:hover:bg-gray-800"
              >
                <.icon name="hero-x-mark" class="size-5" />
              </button>
            </div>

            <div class="p-6 text-center">

              <div class="mx-auto mb-4 flex size-14 items-center
                justify-center rounded-full bg-red-100
                text-red-600 dark:bg-red-950/40 dark:text-red-400">
                <.icon name="hero-trash" class="size-7" />
              </div>

              <h4 class="text-lg font-semibold text-gray-900 dark:text-white">
                Yakin ingin menghapus tiket ini?
              </h4>

              <p class="mt-2 text-sm text-gray-500 dark:text-gray-400">
                Tiket
                <span class="font-semibold text-gray-800 dark:text-gray-200">
                  {@delete_ticket_data.ticket_number}
                </span>
                akan dipindahkan ke daftar tiket yang dihapus.
              </p>

              <p class="mt-3 text-xs text-red-500">
                Data tiket tidak dihapus permanen dan masih tersimpan di database.
              </p>
            </div>

            <div class="flex justify-end gap-3 border-t border-gray-200
                bg-gray-50 px-5 py-4 dark:border-gray-800
                dark:bg-gray-900">

              <button
                type="button"
                phx-click="close-modal-delete-ticket"
                class="rounded-lg border border-gray-300 px-4 py-2
                      text-sm font-medium text-gray-700
                      hover:bg-gray-100 dark:border-gray-700
                      dark:text-gray-300 dark:hover:bg-gray-800"
              >
                Batal
              </button>

              <button
                type="button"
                phx-click="delete-ticket-submit"
                phx-value-id={@delete_ticket_data.id}
                class="rounded-lg bg-red-600 px-4 py-2 text-sm
                      font-medium text-white hover:bg-red-700"
              >
                Ya, Hapus Tiket
              </button>
            </div>

          </div>
        </div>
      <% end %>
    """
  end

  def modal_cancel_ticket(assigns) do
    ~H"""
    <%= if @modal_cancel_ticket && @cancel_ticket_data do %>
      <div
        class="fixed inset-0 z-50 flex items-center justify-center
              bg-gray-950/40 backdrop-blur-[2px] p-4"
      >
        <div class="relative w-full max-w-sm rounded-xl bg-white p-6 shadow-2xl
          dark:bg-gray-900">

          <div class="flex justify-center">
            <div class="rounded-full border border-red-300 bg-red-100 p-3
                        dark:border-red-800 dark:bg-red-950">
              <.icon name="hero-x-circle" class="size-10 text-red-600"/>
            </div>
          </div>

          <div class="mt-4 text-center">
            <h3 class="text-lg font-semibold text-gray-900 dark:text-white">
              Batalkan tiket?
            </h3>

            <p class="mt-2 text-sm text-gray-600 dark:text-gray-400">
              Apakah kamu yakin ingin membatalkan tiket
              <span class="font-semibold text-gray-900 dark:text-white">
                #<%= @cancel_ticket_data.ticket_number %>
              </span>?
            </p>

            <p class="mt-2 text-xs leading-relaxed text-gray-500 dark:text-gray-400">
              Tiket yang dibatalkan tidak dapat diproses kembali.
              Data tiket tetap tersimpan dan dapat diakses melalui riwayat tiket.
            </p>
          </div>

          <div class="mt-6 flex gap-2">
            <button
              type="button"
              phx-click="close-modal-cancel-ticket"
              class="flex-1 rounded-lg border border-gray-300 bg-gray-100
                    px-4 py-2 text-sm font-medium text-gray-700
                    hover:bg-gray-200 dark:bg-gray-800 dark:text-gray-200
                    dark:border-gray-700"
            >
              Kembali
            </button>

            <button
              type="button"
              phx-click="cancel-ticket-submit"
              phx-value-id={@cancel_ticket_data.id}
              class="flex-1 rounded-lg bg-red-600 px-4 py-2 text-sm
                    font-medium text-white hover:bg-red-700"
            >
              Ya, Batalkan
            </button>
          </div>

          <button
            type="button"
            phx-click="close-modal-cancel-ticket"
            class="absolute right-4 top-4 rounded-md p-1
                  text-gray-400 hover:bg-gray-100 hover:text-gray-700
                  dark:hover:bg-gray-800"
          >
            <.icon name="hero-x-mark" class="size-5"/>
          </button>

        </div>
      </div>
    <% end %>
    """
  end

  def modal_feedback(assigns) do
    ~H"""
    <%= if @show_modal_feedback do %>

      <div class="fixed inset-0 z-50 flex items-center justify-center
        bg-gray-950/40 backdrop-blur-[2px]
        p-3 sm:p-5 lg:p-8">

        <div class="relative flex w-full max-w-5xl flex-col
            min-h-[calc(100dvh-9rem)] sm:min-h-[85vh]
            overflow-hidden rounded-2xl
            bg-white shadow-2xl dark:bg-gray-900
            border border-gray-100 dark:border-blue-900">

          <!-- Header -->
          <div class="flex shrink-0 items-center justify-between
            border-b border-gray-100 dark:border-blue-900
            px-4 py-4 sm:px-6 sm:py-5 lg:px-8">

            <div class="flex min-w-0 items-center gap-3">
              <div class="flex size-10 shrink-0 items-center justify-center
                rounded-xl bg-blue-600 text-blue-50">
                <.icon name="hero-chat-bubble-left-right-solid"
                  class="size-8" />
              </div>

              <div class="min-w-0">
                <h2 class="text-base font-bold text-gray-900 sm:text-lg dark:text-white">
                  Komentar Pengguna
                </h2>
                <p class="mt-0.5 text-xs text-gray-500 sm:text-sm">
                  Daftar komentar terbaru dari tiket helpdesk
                </p>
              </div>
            </div>

            <button
              type="button"
              phx-click="close-modal-feedback"
              class="ml-3 flex size-9 shrink-0 items-center justify-center
                rounded-lg text-gray-400 transition
                hover:bg-gray-100 hover:text-gray-700"
            >
              <.icon name="hero-x-mark" class="size-5" />
            </button>
          </div>

          <!-- Content -->
          <div class="min-h-0 flex-1 overflow-y-auto
            px-4 py-3 sm:px-6 sm:py-5 lg:px-8">

            <%= for {comment, index} <- Enum.with_index(@technician_comment) do %>
              <div class={[
                "w-full flex flex-col sm:flex-col lg:flex-row justify-between px-2 gap-1 mb-3 py-2",
                if(rem(index + 1, 5) != 0, do: "border-b border-gray-200 dark:border-blue-900", else: "border-0")
              ]}>
                <div class="flex items-start gap-3 w-full sm:w-full lg:w-[80%] min-w-0">
                  <div class="bg-blue-200 text-blue-600 shadow rounded-full flex items-center justify-center p-1 shrink-0">
                    <.icon name="hero-user-solid" class="size-8" />
                  </div>

                  <div class="flex flex-col gap-1 flex-1 min-w-0">
                    <div class="flex items-center gap-1 min-w-0 flex-wrap">
                      <span class="text-sm font-semibold">
                        <%= comment.name_user %>
                      </span>

                      <span class="text-[10px] rounded-full bg-blue-100 text-blue-600 font-semibold px-1 shrink-0">
                        <%= String.capitalize(comment.role_user) %>
                      </span>
                    </div>

                    <div class="flex items-center gap-1.5 mt-0.5">
                      <%= for indeks <- 1..5 do %>
                        <iconify-icon
                          icon="solar:star-bold"
                          width="15"
                          height="15"
                          class={[
                            "shrink-0",
                            if(indeks <= comment.rating,
                              do: "text-amber-400",
                              else: "text-gray-200"
                            )
                          ]}
                        />
                      <% end %>
                    </div>

                    <div class="w-full min-w-0">
                      <p class="text-xs whitespace-normal wrap-break-word">
                        "<%= comment.comment %>"
                      </p>
                    </div>

                  </div>
                </div>

                <div class="flex flex-col justify-center items-end sm:items-end lg:item-center gap-1">
                  <div class="flex gap-1 items-start shrink-0">
                    <.icon name="hero-calendar-days" class="size-4" />
                    <span class="text-xs"><%= Calendar.strftime(comment.inserted_at, "%d %b %Y") %></span>
                  </div>
                  <div class="text-xs rounded-lg w-fit h-fit shrink-0 bg-green-200 text-green-700 px-2 py-1 font-semibold">
                    <span><%= if comment.ticket_status == "done", do: "Ticket Selesai" %></span>
                  </div>
                </div>
              </div>
            <% end %>

          </div>

          <!-- Footer -->
          <div class="flex shrink-0 items-center justify-end
            border-t border-gray-100 dark:bg-gray-900 dark:border-blue-900
            bg-white px-4 py-3 sm:px-6 sm:py-4 lg:px-8">
            <div class="flex w-full flex-row gap-3
            bg-white p-4 items-center justify-between dark:bg-gray-900">

              <!-- Showing Information -->
              <p class="text-xs sm:text-sm text-gray-500 dark:text-gray-400 whitespace-nowrap">
                Showing
                <span class="font-semibold text-gray-800 dark:text-white">
                  <%= if @count_comment == 0 do %>
                    0
                  <% else %>
                    <%= (@page - 1) * @per_page + 1 %>-<%= min(@per_page * @page, @count_comment) %>
                  <% end %>
                </span>
                of
                <span class="font-semibold text-gray-800 dark:text-white">
                  <%= @count_comment %>
                </span>
                ulasan
              </p>

              <div class="flex items-center gap-1.5">

                <button
                  type="button"
                  phx-click="change-page"
                  phx-value-page={@page - 1}
                  disabled={@page == 1}
                  class="flex size-8 items-center justify-center rounded-lg
                        border border-gray-200 text-gray-500
                        hover:bg-gray-100 disabled:cursor-not-allowed
                        disabled:opacity-40 dark:border-gray-700
                        dark:text-gray-400 dark:hover:bg-gray-800"
                >
                  <.icon name="hero-chevron-left" class="size-4"/>
                </button>

                <%= for page <- HelperTask.pagination_pages(@page, @count_pages) do %>
                  <button
                    type="button"
                    phx-click="change-page"
                    phx-value-page={page}
                    class={[
                      "flex size-8 items-center justify-center rounded-lg",
                      "border text-xs font-medium transition",
                      if(page == @page,
                        do: "border-blue-600 bg-blue-600 text-white",
                        else: "border-gray-200 bg-white text-gray-600 hover:bg-gray-100 dark:border-gray-700 dark:bg-gray-900 dark:text-gray-400 dark:hover:bg-gray-800"
                      )
                    ]}
                  >
                    <%= page %>
                  </button>
                <% end %>

                <button
                  type="button"
                  phx-click="change-page"
                  phx-value-page={@page + 1}
                  disabled={@page >= @count_pages or @count_pages == 0}
                  class="flex size-8 items-center justify-center rounded-lg
                        border border-gray-200 text-gray-500
                        hover:bg-gray-100 disabled:cursor-not-allowed
                        disabled:opacity-40 dark:border-gray-700
                        dark:text-gray-400 dark:hover:bg-gray-800"
                >
                  <.icon name="hero-chevron-right" class="size-4"/>
                </button>

              </div>
            </div>


            <button
              type="button"
              phx-click="close-modal-feedback"
              class="rounded-xl bg-blue-600 px-5 py-2.5
                    text-sm font-semibold text-white
                    transition hover:bg-blue-700
                    focus:outline-none focus:ring-4 focus:ring-blue-100"
            >
              Tutup
            </button>
          </div>

        </div>
      </div>
    <% end %>
    """
  end

  def modal_log_ticket(assigns) do
    ~H"""
      <%= if @show_modal_log_ticket do %>

      <div class="fixed inset-0 z-50 flex items-center justify-center
                  bg-gray-950/40 backdrop-blur-[2px]
                  p-3 sm:p-5 lg:p-8">

        <div class="relative flex w-full max-w-2xl flex-col
                    min-h-[calc(100dvh-9rem)] sm:min-h-[85vh]
                    overflow-hidden rounded-2xl
                    bg-white shadow-2xl dark:bg-gray-900
                    border border-gray-100 dark:border-blue-900">

          <!-- Header -->
          <div class="flex shrink-0 items-center justify-between
                      border-b border-gray-100 dark:border-blue-900
                      px-4 py-4 sm:px-6 sm:py-5 lg:px-8">

            <div class="flex min-w-0 items-center gap-3">
              <div class="flex size-10 shrink-0 items-center justify-center
                          rounded-xl bg-blue-600 text-blue-50">
                <.icon name="hero-clipboard-document-list-solid"
                      class="size-8" />
              </div>

              <div class="min-w-0">
                <h2 class="text-base font-bold text-gray-900 sm:text-lg dark:text-white">
                  Log Ticket
                </h2>
                <p class="mt-0.5 text-xs text-gray-500 sm:text-sm dark:text-gray-400">
                  Daftar log aktivitas dari ticket terkini.
                </p>
              </div>
            </div>

            <button
              type="button"
              phx-click="close-modal-log-ticket"
              class="ml-3 flex size-9 shrink-0 items-center justify-center
                    rounded-lg text-gray-400 transition
                    hover:bg-gray-100 hover:text-gray-700"
            >
              <.icon name="hero-x-mark" class="size-5" />
            </button>
          </div>

          <!-- Content -->

          <div class="min-h-0 flex-1 overflow-y-auto
                      px-4 py-3 sm:px-6 sm:py-5 lg:px-8">

            <%= for {activity, index} <- Enum.with_index(@history_ticket_modal) do %>
              <div class={[
                "w-full flex flex-col sm:flex-col lg:flex-row justify-between px-2 gap-1 mb-3 py-3",
                if(rem(index + 1, 5) != 0 and index < length(@history_ticket_modal) - 1, do: "border-b border-gray-200 dark:border-blue-900", else: "border-0")
              ]}>
                <div class="flex items-start gap-3 w-full sm:w-full lg:w-[80%] min-w-0">
                  <div class={["shadow rounded-full flex items-center justify-center p-1 shrink-0", Style.color_log_ticket(activity.label)]}>
                    <.icon name={Style.icon_log_ticket(activity.label)} class="size-8" />
                  </div>

                  <div class="flex flex-col gap-1 flex-1 min-w-0">
                    <div class="flex items-center gap-1 min-w-0 flex-wrap">
                      <span class="text-sm font-semibold">
                        <%= if(activity.title == nil, do: "Tidak ada Judul", else: String.capitalize(activity.label)) %>
                      </span>
                    </div>

                    <div class="w-full min-w-0">
                      <p class="text-xs whitespace-normal wrap-break-word">
                        "<%= activity.description %>"
                      </p>
                    </div>

                  </div>
                </div>

                <div class="flex flex-col justify-center items-end sm:items-end lg:item-center gap-1">
                  <div class="flex gap-1 items-start shrink-0">
                    <.icon name="hero-calendar-days" class="size-4" />
                    <span class="text-xs"><%= Calendar.strftime(activity.inserted_at, "%d %b %Y") %></span>
                  </div>
                  <div class="flex items-start justify-end shrink-0 pt-0.5">
                    <span class={[
                      "rounded-full w-fit h-fit px-2.5 py-1",
                      "text-[10px] sm:text-[11px] font-medium",
                      "whitespace-nowrap shrink-0",
                      Style.color_log_ticket(activity.label)
                    ]}>
                      <%= if(activity.label == nil,
                        do: "Tidak memiliki label",
                        else: String.capitalize(activity.label)
                      ) %>
                    </span>
                  </div>
                </div>
              </div>
            <% end %>

          </div>

          <!-- Footer -->
          <div class="flex shrink-0 items-center justify-end
            border-t border-gray-100 dark:bg-gray-900 dark:border-blue-900
            bg-white px-4 py-3 sm:px-6 sm:py-4 lg:px-8">
            <div class="flex w-full flex-row gap-3
            bg-white p-4 items-center justify-between dark:bg-gray-900">

              <!-- Showing Information -->
              <p class="text-xs sm:text-sm text-gray-500 dark:text-gray-400 whitespace-nowrap">
                Showing
                <span class="font-semibold text-gray-800 dark:text-white">
                  <%= if @count_activity == 0 do %>
                    0
                  <% else %>
                    <%= (@page - 1) * @per_page + 1 %>-<%= min(@per_page * @page, @count_activity) %>
                  <% end %>
                </span>
                of
                <span class="font-semibold text-gray-800 dark:text-white">
                  <%= @count_activity %>
                </span>
                aktivitas
              </p>

              <div class="flex items-center gap-1.5">

                <button
                  type="button"
                  phx-click="change-page"
                  phx-value-page={@page - 1}
                  disabled={@page == 1}
                  class="flex size-8 items-center justify-center rounded-lg
                        border border-gray-200 text-gray-500
                        hover:bg-gray-100 disabled:cursor-not-allowed
                        disabled:opacity-40 dark:border-gray-700
                        dark:text-gray-400 dark:hover:bg-gray-800"
                >
                  <.icon name="hero-chevron-left" class="size-4"/>
                </button>

                <%= for page <- HelperTask.pagination_pages(@page, @count_pages) do %>
                  <button
                    type="button"
                    phx-click="change-page"
                    phx-value-page={page}
                    class={[
                      "flex size-8 items-center justify-center rounded-lg",
                      "border text-xs font-medium transition",
                      if(page == @page,
                        do: "border-blue-600 bg-blue-600 text-white",
                        else: "border-gray-200 bg-white text-gray-600 hover:bg-gray-100 dark:border-gray-700 dark:bg-gray-900 dark:text-gray-400 dark:hover:bg-gray-800"
                      )
                    ]}
                  >
                    <%= page %>
                  </button>
                <% end %>

                <button
                  type="button"
                  phx-click="change-page"
                  phx-value-page={@page + 1}
                  disabled={@page >= @count_pages or @count_pages == 0}
                  class="flex size-8 items-center justify-center rounded-lg
                        border border-gray-200 text-gray-500
                        hover:bg-gray-100 disabled:cursor-not-allowed
                        disabled:opacity-40 dark:border-gray-700
                        dark:text-gray-400 dark:hover:bg-gray-800"
                >
                  <.icon name="hero-chevron-right" class="size-4"/>
                </button>

              </div>
            </div>


            <button
              type="button"
              phx-click="close-modal-log-ticket"
              class="rounded-xl bg-blue-600 px-5 py-2.5
                    text-sm font-semibold text-white
                    transition hover:bg-blue-700
                    focus:outline-none focus:ring-4 focus:ring-blue-100"
            >
              Tutup
            </button>
          </div>

        </div>
      </div>
    <% end %>
    """
  end



  def registration_intro(assigns) do
    ~H"""
    <div class="w-full max-w-md max-h-180 rounded-2xl border
      border-slate-200 bg-white px-7 py-10 shadow-xl
      shadow-slate-200/50 dark:border-gray-700 dark:bg-gray-800
      dark:shadow-black/20 sm:px-9">

      <div class="flex flex-col items-center justify-center">
        <div class="flex size-14 items-center justify-center
          rounded-2xl bg-blue-600 shadow-lg shadow-blue-600/20">
          <.icon name="hero-lifebuoy" class="size-7 text-white" />
        </div>

        <div class="mt-2 flex flex-col items-center justify-center">
          <h2 class="text-xl font-bold tracking-tight text-blue-950 dark:text-white">
            Helpdesk <span class="text-blue-600 dark:text-blue-400">PTIK</span>
          </h2>

          <p class="text-xs font-medium text-slate-500 dark:text-gray-400">
            UPT TIK PUSAT KOMPUTER - UTM
          </p>
        </div>
      </div>

      <div class="mt-8 flex w-full flex-col items-center justify-center gap-2 text-center">
        <h2 class="text-sm font-semibold text-slate-900 dark:text-white">
          Registrasi Alternatif Mahasiswa
        </h2>

        <p class="max-w-md text-xs leading-5 text-slate-500 dark:text-gray-400">
          Jika Anda memiliki kendala login menggunakan akun kampus,
          Anda dapat melakukan registrasi menggunakan akun pribadi
          dengan verifikasi data Mahasiswa UTM.
        </p>
      </div>

      <div class="mt-6 w-full">
        <div class="flex gap-3 rounded-xl border border-blue-200
          bg-blue-50 px-4 py-3 dark:border-blue-900/50
          dark:bg-blue-900/20">

          <div class="flex shrink-0 items-start">
            <.icon name="hero-information-circle"
              class="size-5 text-blue-600 dark:text-blue-400" />
          </div>

          <div class="text-xs leading-5 text-blue-700 dark:text-blue-300">
            <p>
              Pastikan Anda menyiapkan data diri yang sesuai dengan
              data SIAKAD dan foto KTM untuk proses verifikasi.
            </p>
          </div>
        </div>
      </div>

      <.button
        phx-click="next-page"
        class="btn btn-info mt-3 w-full"
      >
        <span class="text-xs font-semibold">
          Mulai Registrasi
        </span>
      </.button>

      <div class="mt-6 flex items-center justify-center">
        <div class="relative flex w-full items-center justify-center">
          <div class="absolute inset-x-0 h-px bg-slate-200 dark:bg-gray-700"></div>

          <span class="relative bg-white px-4 text-xs font-medium
            text-gray-400 dark:bg-gray-800 dark:text-gray-500">
            Sudah punya akun?

            <.link
              navigate={~p"/users/log-in"}
              class="font-semibold text-blue-600 transition
                hover:text-blue-700 hover:underline
                dark:text-blue-400 dark:hover:text-blue-300"
            >
              Masuk di sini
            </.link>
          </span>
        </div>
      </div>

    </div>
    """
  end


  def profile_verification(assigns) do
    ~H"""
    <%= case @verification_status do %>
      <% :form -> %>
        <div class="bg-white py-10 px-13 rounded-md shadow-md max-h-180
          shadow-blue-400/50 dark:bg-gray-800 dark:shadow-gray-500/50 max-w-md">

          <div class="flex items-center justify-between w-full">
            <button type="button" phx-click="previous-page" class="text-xs hover:cursor-pointer font-semibold
              text-blue-400 dark:text-blue-400">
              <.icon name="hero-arrow-left" class="size-3 text-blue-400 dark:text-blue-400" />
              <span>Kembali</span>
            </button>
            <p class="text-xs text-gray-400 font-semibold dark:text-gray-400">Langkah 1 dari 3</p>
          </div>

          <div class="w-full flex items-center justify-center mt-5">
            <div class="shrink-0 w-full flex items-center flex-col h-20">
              <div class="flex items-center justify-between w-70 mt-4">
                <div class="absolute h-0.5 bg-gray-200 dark:bg-gray-700 w-70"></div>
                <div class="relative bg-blue-500 w-fit rounded-full px-3 py-0.5 text-white">
                  <span>1</span>
                </div>

                <div class="relative bg-gray-200 dark:bg-gray-700 w-fit rounded-full px-2.5 py-0.5 text-black dark:text-gray-300">
                  <span>2</span>
                </div>
                <div class="relative bg-gray-200 dark:bg-gray-700 w-fit rounded-full px-2.5 py-0.5 text-black dark:text-gray-300">
                  <span>3</span>
                </div>
              </div>
              <div class="relative flex items-center text-xs w-full h-full font-semibold text-gray-700 dark:text-gray-300">
                <span class="absolute bottom-3 left-1">Data Mahasiswa</span>
                <span class="absolute bottom-3 right-39">Akun</span>
                <span class="absolute bottom-3 right-8">KTM</span>
              </div>
            </div>
          </div>

          <div class="w-full mt-2 flex flex-col mb-2">
            <span class="text-md font-semibold text-gray-900 dark:text-white">Verifikasi Data Mahasiswa</span>
            <span class="text-xs text-gray-600 dark:text-gray-400">Masukkan data diri anda sesuai dengan SIAKAD UTM. Data
            akan dicocokkan secara otomatis.</span>
          </div>

          <form id="form-verification-user"
            phx-submit="start-verification-user" phx-change="validate">
            <div class="w-full flex flex-col mt-2 mb-1 gap-2">
              <div class="text-xs w-full flex flex-col gap-1">
                <div class="flex gap-1 text-gray-700 dark:text-gray-300">
                  <label for="name">Nama Lengkap</label>
                  <span class="text-red-600">*</span>
                </div>
                <div class="relative flex items-center">
                  <div class="absolute w-5 left-2 border-r border-gray-200 dark:border-gray-600">
                    <.icon name="hero-user" class="text-gray-500 dark:text-gray-400 size-4" />
                  </div>
                  <input type="text"
                    name="name"
                    id="name"
                    autocomplete="name"
                    spellcheck="false"
                    required
                    class="w-full h-8 pl-9 border border-gray-400 dark:border-gray-600 rounded-md
                    bg-white dark:bg-gray-700 text-gray-900 dark:text-white
                    placeholder:text-gray-400 dark:placeholder:text-gray-500
                    focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                    focus:outline-0 hover:ring-2 hover:border-sky-500 hover:ring-sky-500/20"
                    value={Map.get(@form, "name", "")}>
                </div>
              </div>

              <div class="text-xs w-full flex flex-col gap-1">
                <div class="flex gap-1 text-gray-700 dark:text-gray-300">
                  <label for="nim">NIM (Nomor Induk Mahasiswa)</label>
                  <span class="text-red-600">*</span>
                </div>
                <div class="relative flex items-center">
                  <div class="absolute w-5 left-2 border-r border-gray-200 dark:border-gray-600">
                    <.icon name="hero-tag" class="text-gray-500 dark:text-gray-400 size-4" />
                  </div>
                  <input type="text"
                    name="nim"
                    id="nim"
                    autocomplete="nim"
                    spellcheck="false"
                    required
                    class="w-full h-8 pl-9 border border-gray-400 dark:border-gray-600 rounded-md
                    bg-white dark:bg-gray-700 text-gray-900 dark:text-white
                    placeholder:text-gray-400 dark:placeholder:text-gray-500
                    focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                    focus:outline-0 hover:ring-2 hover:border-sky-500 hover:ring-sky-500/20"
                    value={Map.get(@form, "nim", "")}>
                </div>
              </div>

              <div class="text-xs w-full flex flex-col gap-1">
                <div class="flex gap-1 text-gray-700 dark:text-gray-300">
                  <label for="birth_date">Tanggal Lahir</label>
                  <span class="text-red-600">*</span>
                </div>
                <div class="relative flex items-center">
                  <div class="absolute w-5 left-2 border-r border-gray-200 dark:border-gray-600">
                    <.icon name="hero-calendar-days" class="text-gray-500 dark:text-gray-400 size-4" />
                  </div>
                  <input type="date"
                    name="birth_date"
                    id="birth_date"
                    autocomplete="birth_date"
                    spellcheck="false"
                    required
                    class="w-full h-8 pl-9 pr-2 border border-gray-400 dark:border-gray-600 rounded-md
                    bg-white dark:bg-gray-700 text-gray-900 dark:text-white
                    focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                    focus:outline-0 hover:ring-2 hover:border-sky-500 hover:ring-sky-500/20"
                    value={Map.get(@form, "birth_date", "")}>
                </div>
              </div>

              <div class="text-xs w-full flex flex-col gap-1">
                <div class="flex gap-1 text-gray-700 dark:text-gray-300">
                  <label for="parent_name">Nama Orang Tua / Wali</label>
                  <span class="text-red-600">*</span>
                </div>
                <div class="relative flex items-center">
                  <div class="absolute w-5 left-2 border-r border-gray-200 dark:border-gray-600">
                    <.icon name="hero-user" class="text-gray-500 dark:text-gray-400 size-4" />
                  </div>
                  <input type="text"
                    name="parent_name"
                    id="parent_name"
                    autocomplete="parent_name"
                    spellcheck="false"
                    required
                    class="w-full h-8 pl-9 border border-gray-400 dark:border-gray-600 rounded-md
                    bg-white dark:bg-gray-700 text-gray-900 dark:text-white
                    placeholder:text-gray-400 dark:placeholder:text-gray-500
                    focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                    focus:outline-0 hover:ring-2 hover:border-sky-500 hover:ring-sky-500/20"
                    value={Map.get(@form, "parent_name", "")}>
                </div>
              </div>
            </div>

            <button type="submit"
              class="btn w-full mt-3 bg-blue-500 text-white rounded-md
              border-blue-400 hover:bg-blue-600">
              Verifikasi Data
            </button>
          </form>

          <div class="w-full flex items-center justify-start gap-2 text-xs mt-3 text-gray-600 dark:text-gray-400">
            <div>
              <.icon name="hero-shield-exclamation" class="size-5 text-blue-500 dark:text-blue-400" />
            </div>
            <span>
              Data anda akan diverifikasi dengan sistem SIAKAD UTM.
              Proses ini aman dan terjaga kerahasiaannya.
            </span>
          </div>
        </div>

      <% :loading -> %>
        <div class="bg-white py-10 px-13 rounded-md shadow-md max-h-180
          shadow-blue-400/50 dark:bg-gray-800 dark:shadow-gray-500/50 max-w-md">

          <div class="flex items-center justify-between w-full">
            <button type="button" phx-click="previous-page" class="text-xs hover:cursor-pointer font-semibold
              text-blue-400 dark:text-blue-400">
              <.icon name="hero-arrow-left" class="size-3 text-blue-400 dark:text-blue-400" />
              <span>Kembali</span>
            </button>
            <p class="text-xs text-gray-400 font-semibold dark:text-gray-400">Langkah 1 dari 3</p>
          </div>

          <div class="w-full flex items-center justify-center mt-5">
            <div class="shrink-0 w-full flex items-center flex-col h-20">
              <div class="flex items-center justify-between w-70 mt-4">
                <div class="absolute h-0.5 bg-gray-200 dark:bg-gray-700 w-70"></div>
                <div class="relative bg-blue-500 w-fit rounded-full px-3 py-0.5 text-white">
                  <span>1</span>
                </div>

                <div class="relative bg-gray-200 dark:bg-gray-700 w-fit rounded-full px-2.5 py-0.5 text-black dark:text-gray-300">
                  <span>2</span>
                </div>
                <div class="relative bg-gray-200 dark:bg-gray-700 w-fit rounded-full px-2.5 py-0.5 text-black dark:text-gray-300">
                  <span>3</span>
                </div>
              </div>
              <div class="relative flex items-center text-xs w-full h-full font-semibold text-gray-700 dark:text-gray-300">
                <span class="absolute bottom-3 left-1">Data Mahasiswa</span>
                <span class="absolute bottom-3 right-39">Akun</span>
                <span class="absolute bottom-3 right-8">KTM</span>
              </div>
            </div>
          </div>

          <div class="flex items-center justify-center flex-col max-w-xs mt-7 gap-2">
            <span class="text-xl font-semibold text-gray-900 dark:text-white">Memverifikasi Data</span>
            <span class="text-xs text-center text-gray-600 dark:text-gray-400">
              Data anda sedang dicocokkan dengan data SIAKAD UTM. Mohon tunggu,
              proses ini biasanya hanya membutuhkan waktu beberapa saat.
            </span>
          </div>

          <div class="mt-10 bg-blue-100 dark:bg-blue-900/30 w-full rounded-md px-3 py-2 flex items-center gap-2">
            <div class="w-fit bg-blue-300 dark:bg-blue-800 rounded-full px-2 py-2">
              <.icon name="hero-shield-check" class="size-6 text-blue-800 dark:text-blue-300" />
            </div>
            <div class="flex justify-start items-start flex-col gap-1">
              <span class="text-sm font-semibold text-blue-900 dark:text-blue-200">Verifikasi SIAKAD</span>
              <span class="text-xs text-blue-700 dark:text-blue-300">Sedang memeriksa kecocokan data Mahasiswa...</span>
            </div>
            <div class="w-fit rounded-full px-2 py-2">
              <div class="size-6 rounded-full border-[3px] border-blue-200 dark:border-blue-800 border-t-blue-600 dark:border-t-blue-400 animate-spin"></div>
            </div>
          </div>

          <div class="w-full flex items-center justify-center gap-2 text-xs mt-5 text-gray-600 dark:text-gray-400">
            <div>
              <.icon name="hero-information-circle" class="size-5 text-blue-500 dark:text-blue-400" />
            </div>
            <span>
              Jangan tutup atau refresh halaman ini.
            </span>
          </div>
        </div>

      <% :success -> %>
        <div class="bg-white py-10 px-13 rounded-md shadow-md max-h-180
          shadow-blue-400/50 dark:bg-gray-800 dark:shadow-gray-500/50 max-w-md">

          <div class="flex items-center justify-between w-full">
            <button type="button" phx-click="previous-page" class="text-xs hover:cursor-pointer font-semibold
              text-blue-400 dark:text-blue-400">
              <.icon name="hero-arrow-left" class="size-3 text-blue-400 dark:text-blue-400" />
              <span>Kembali</span>
            </button>
            <p class="text-xs text-gray-400 font-semibold dark:text-gray-400">Langkah 1 dari 3</p>
          </div>

          <div class="w-full flex items-center justify-center mt-5">
            <div class="shrink-0 w-full flex items-center flex-col h-20">
              <div class="flex items-center justify-between w-70 mt-4">
                <div class="absolute h-0.5 bg-gray-200 dark:bg-gray-700 w-70"></div>
                <div class="relative bg-blue-500 w-fit rounded-full px-3 py-0.5 text-white">
                  <span>1</span>
                </div>

                <div class="relative bg-gray-200 dark:bg-gray-700 w-fit rounded-full px-2.5 py-0.5 text-black dark:text-gray-300">
                  <span>2</span>
                </div>
                <div class="relative bg-gray-200 dark:bg-gray-700 w-fit rounded-full px-2.5 py-0.5 text-black dark:text-gray-300">
                  <span>3</span>
                </div>
              </div>
              <div class="relative flex items-center text-xs w-full h-full font-semibold text-gray-700 dark:text-gray-300">
                <span class="absolute bottom-3 left-1">Data Mahasiswa</span>
                <span class="absolute bottom-3 right-39">Akun</span>
                <span class="absolute bottom-3 right-8">KTM</span>
              </div>
            </div>
          </div>

          <div class="flex w-full mt-5 gap-2 bg-green-100 rounded-md px-5 py-3 border border-green-600 dark:bg-green-900/30 dark:border-green-800">
            <div class="w-fit h-fit rounded-full">
              <.icon name="hero-check-badge" class="text-green-800 dark:text-green-400 size-7"/>
            </div>
            <div class="flex-1 flex flex-col">
              <span class="font-semibold text-sm text-green-800 dark:text-green-300">Data berhasil diverifikasi!</span>
              <span class="font-semibold text-xs text-green-600 dark:text-green-400">Data mahasiswa anda sesuai dengan data SIAKAD UTM.</span>
            </div>
          </div>

          <div class="mt-5 bg-gray-100 dark:bg-gray-700/60 w-full rounded-md px-4 py-3">
            <div class="w-full text-xs font-semibold mb-4 text-gray-900 dark:text-white">
              <.icon name="hero-user-circle" class="size-5" />
              <span>Data Mahasiswa</span>
            </div>
            <div class="w-full flex justify-start items-start gap-1 text-xs text-gray-700 dark:text-gray-300">
              <div class="flex flex-col gap-3 w-[40%]">
                <span>Nama</span>
                <span>Nim</span>
                <span>Program Studi</span>
                <span class="flex items-center">Status</span>
              </div>
              <div class="flex-1 flex flex-col gap-3 text-gray-900 dark:text-white">
                <span><%= @verification_data["name"] %></span>
                <span><%= @verification_data["nim"] %></span>
                <span><%= @verification_data["study_program"] %></span>
                <span class="block px-2 py-1 bg-green-300 dark:bg-green-900/60 text-green-800 dark:text-green-300 rounded-md w-fit"><%= @verification_data["status"] %></span>
              </div>
            </div>
          </div>

          <button phx-click="next-page"
            class="btn w-full mt-3 bg-blue-500 text-white rounded-md
            border-blue-400 hover:bg-blue-600">
            Lanjutkan
          </button>

          <div class="w-full flex items-center justify-center gap-2 text-xs mt-5 text-gray-600 dark:text-gray-400">
            <div>
              <.icon name="hero-information-circle" class="size-5 text-blue-500 dark:text-blue-400" />
            </div>
            <span>
              Jangan tutup atau refresh halaman ini.
            </span>
          </div>
        </div>

      <% _ -> %>
        <div class="bg-white py-10 px-13 rounded-md shadow-md max-h-180
          shadow-blue-400/50 dark:bg-gray-800 dark:shadow-gray-500/50 max-w-md">

          <div class="flex items-center justify-between w-full">
            <button type="button" phx-click="back-form-verif" class="text-xs hover:cursor-pointer font-semibold
              text-blue-400 dark:text-blue-400">
              <.icon name="hero-arrow-left" class="size-3 text-blue-400 dark:text-blue-400" />
              <span>Kembali</span>
            </button>
            <p class="text-xs text-gray-400 font-semibold dark:text-gray-400">Langkah 1 dari 3</p>
          </div>

          <div class="w-full flex items-center justify-center mt-5">
            <div class="shrink-0 w-full flex items-center flex-col h-20">
              <div class="flex items-center justify-between w-70 mt-4">
                <div class="absolute h-0.5 bg-gray-200 dark:bg-gray-700 w-70"></div>
                <div class="relative bg-blue-500 w-fit rounded-full px-3 py-0.5 text-white">
                  <span>1</span>
                </div>

                <div class="relative bg-gray-200 dark:bg-gray-700 w-fit rounded-full px-2.5 py-0.5 text-black dark:text-gray-300">
                  <span>2</span>
                </div>
                <div class="relative bg-gray-200 dark:bg-gray-700 w-fit rounded-full px-2.5 py-0.5 text-black dark:text-gray-300">
                  <span>3</span>
                </div>
              </div>
              <div class="relative flex items-center text-xs w-full h-full font-semibold text-gray-700 dark:text-gray-300">
                <span class="absolute bottom-3 left-1">Data Mahasiswa</span>
                <span class="absolute bottom-3 right-39">Akun</span>
                <span class="absolute bottom-3 right-8">KTM</span>
              </div>
            </div>
          </div>

          <div class="flex w-full mt-5 gap-2 bg-red-100 rounded-md px-5 py-3 border border-red-600 dark:bg-red-900/30 dark:border-red-800">
            <div class="w-fit h-fit rounded-full">
              <.icon name="hero-x-circle" class="text-red-600 dark:text-red-400 size-7"/>
            </div>
            <div class="flex-1 flex flex-col">
              <span class="font-semibold text-sm text-red-600 dark:text-red-300">Data gagal diverifikasi!</span>
              <span class="font-semibold text-xs text-red-800 dark:text-red-400">Data mahasiswa anda tidak sesuai dengan data SIAKAD UTM.</span>
            </div>
          </div>

          <div class="mt-5 bg-gray-100 dark:bg-gray-700/60 w-full rounded-md px-6 py-5 text-xs text-gray-700 dark:text-gray-300">
            <span>Silahkan kembali ke form verifikasi dan periksa
            kembali data mahasiswa anda sebelum submit!</span>
          </div>

          <div class="w-full flex items-center justify-center gap-2 text-xs mt-5 text-gray-600 dark:text-gray-400">
            <div>
              <.icon name="hero-information-circle" class="size-5 text-blue-500 dark:text-blue-400" />
            </div>
            <span>
              Jangan tutup atau refresh halaman ini.
            </span>
          </div>
        </div>
    <% end %>
    """
  end

  def store_data_registration(assigns) do
    ~H"""
    <%= if(@registration_status == :verified and @store_account_status == :create) do %>
      <div class="bg-white py-10 px-13 rounded-md shadow-md max-h-180
        shadow-blue-400/50 dark:bg-gray-800 dark:shadow-gray-500/50 max-w-md">
        <div class="flex items-center justify-between w-full">
          <button type="button" phx-click="previous-page" class="text-xs hover:cursor-pointer font-semibold
            text-blue-400">
            <.icon name="hero-arrow-left" class="size-3 bg-blue-400" />
            <span>Kembali</span>
          </button>
          <p class="text-xs text-gray-400 dark:text-gray-400 font-semibold">Langkah 2 dari 3</p>
        </div>

        <div class="w-full flex items-center justify-center mt-5">
          <div class="shrink-0 w-full flex items-center flex-col h-20">
            <div class="flex items-center justify-between w-70 mt-4">
              <div class="absolute h-0.5 bg-gray-200 dark:bg-gray-600 w-70"></div>
              <div class="relative bg-green-500 w-fit rounded-full px-2 py-1 text-white">
                <.icon name="hero-check" />
              </div>

              <div class="relative bg-blue-500 w-fit rounded-full px-2.5 py-0.5 text-white">
                <span>2</span>
              </div>
              <div class="relative bg-gray-200 dark:bg-gray-700 w-fit rounded-full px-2.5 py-0.5 text-black dark:text-white">
                <span>3</span>
              </div>
            </div>
            <div class="relative flex items-center text-xs w-full h-full font-semibold text-gray-700 dark:text-gray-300">
              <span class="absolute bottom-3 left-1">Data Mahasiswa</span>
              <span class="absolute bottom-3 right-39">Akun</span>
              <span class="absolute bottom-3 right-8">KTM</span>
            </div>
          </div>
        </div>

        <div class="w-full mt-2 flex flex-col mb-2">
          <span class="text-md font-semibold text-gray-900 dark:text-white">Buat Akun</span>
          <span class="text-xs text-gray-600 dark:text-gray-400">Gunakan email pribadi yang aktif untuk menerima notifikasi akun anda.</span>
        </div>

        <form id="form-create-account"
          phx-submit="create-account" phx-change="validate">
          <div class="w-full flex flex-col mt-2 mb-1 gap-2">
            <div class="text-xs w-full flex flex-col gap-1">
              <div class="flex gap-1 text-gray-700 dark:text-gray-300">
                <label for="name">Email Pribadi</label>
                <span class="text-red-600">*</span>
              </div>
              <div class="relative flex items-center">
                <div class="absolute w-5 left-2 border-r border-gray-200 dark:border-gray-600">
                  <.icon name="hero-envelope" class="size-4 text-gray-500 dark:text-gray-400" />
                </div>
                <input type="email"
                  name="email"
                  id="email"
                  autocomplete="email"
                  spellcheck="false"
                  required
                  class="w-full h-8 pl-9 border border-gray-400 dark:border-gray-600 rounded-md
                  bg-white dark:bg-gray-700 text-gray-900 dark:text-white
                  focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                  focus:outline-0 hover:ring-2 hover:border-sky-500 hover:ring-sky-500/20"
                  value={Map.get(@form, "email", "")}>
              </div>
            </div>

            <div class="text-xs w-full flex flex-col gap-1">
              <div class="flex gap-1 text-gray-700 dark:text-gray-300">
                <label for="password">Password</label>
                <span class="text-red-600">*</span>
              </div>
              <div class="relative flex items-center">
                <div class="absolute w-5 left-2 border-r border-gray-200 dark:border-gray-600">
                  <.icon name="hero-lock-closed" class="size-4 text-gray-500 dark:text-gray-400" />
                </div>
                <input type="password"
                  name="password"
                  id="password"
                  autocomplete="password"
                  spellcheck="false"
                  required
                  class="w-full h-8 pl-9 border border-gray-400 dark:border-gray-600 rounded-md
                  bg-white dark:bg-gray-700 text-gray-900 dark:text-white
                  focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                  focus:outline-0 hover:ring-2 hover:border-sky-500 hover:ring-sky-500/20"
                  value={Map.get(@form, "password", "")}>
              </div>
            </div>

            <div class="text-xs w-full flex flex-col gap-1">
              <div class="flex gap-1 text-gray-700 dark:text-gray-300">
                <label for="confirm_password">Confirm Password</label>
                <span class="text-red-600">*</span>
              </div>
              <div class="relative flex items-center">
                <div class="absolute w-5 left-2 border-r border-gray-200 dark:border-gray-600">
                  <.icon name="hero-lock-closed" class="size-4 text-gray-500 dark:text-gray-400" />
                </div>
                <input type="password"
                  name="confirm_password"
                  id="confirm_password"
                  autocomplete="confirm_password"
                  spellcheck="false"
                  required
                  class="w-full h-8 pl-9 pr-2 border border-gray-400 dark:border-gray-600 rounded-md
                  bg-white dark:bg-gray-700 text-gray-900 dark:text-white
                  focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                  focus:outline-0 hover:ring-2 hover:border-sky-500 hover:ring-sky-500/20"
                  value={Map.get(@form, "confirm_password", "")}>
              </div>
            </div>
          </div>

          <button type="submit"
            class="btn w-full mt-3 bg-blue-500 text-white rounded-md
            border-blue-400 hover:bg-blue-600">
            Daftar Akun
          </button>
        </form>

        <div class="w-full flex items-center justify-start gap-2 text-xs mt-3 text-gray-600 dark:text-gray-400">
          <div>
            <.icon name="hero-shield-exclamation" class="size-5 bg-blue-500" />
          </div>
          <span>
            Email ini digunakan untuk login dan menerima notifikasi ticket, bukan untuk verifikasi mahasiswa.
          </span>
        </div>
      </div>
    <% else %>
      <%= if(@registration_data["email"] != nil and @store_account_status == :verify) do %>
        <div class="bg-white py-10 px-13 rounded-md shadow-md max-h-180
          shadow-blue-400/50 dark:bg-gray-800 dark:shadow-gray-500/50 max-w-md">
          <div class="flex items-center justify-between w-full">
            <button type="button" phx-click="previous-page" class="text-xs hover:cursor-pointer font-semibold
              text-blue-400">
              <.icon name="hero-arrow-left" class="size-3 bg-blue-400" />
              <span>Kembali</span>
            </button>
            <p class="text-xs text-gray-400 dark:text-gray-400 font-semibold">Langkah 2 dari 3</p>
          </div>

          <div class="w-full flex items-center justify-center mt-5">
            <div class="shrink-0 w-full flex items-center flex-col h-20">
              <div class="flex items-center justify-between w-70 mt-4">
                <div class="absolute h-0.5 bg-gray-200 dark:bg-gray-600 w-70"></div>
                <div class="relative bg-green-500 w-fit rounded-full px-2 py-1 text-white">
                  <.icon name="hero-check" />
                </div>

                <div class="relative bg-blue-500 w-fit rounded-full px-2.5 py-0.5 text-white">
                  <span>2</span>
                </div>
                <div class="relative bg-gray-200 dark:bg-gray-700 w-fit rounded-full px-2.5 py-0.5 text-black dark:text-white">
                  <span>3</span>
                </div>
              </div>
              <div class="relative flex items-center text-xs w-full h-full font-semibold text-gray-700 dark:text-gray-300">
                <span class="absolute bottom-3 left-1">Data Mahasiswa</span>
                <span class="absolute bottom-3 right-39">Akun</span>
                <span class="absolute bottom-3 right-8">KTM</span>
              </div>
            </div>
          </div>

          <div class="w-full mt-2 flex items-center justify-center flex-col mb-2">
            <div class="rounded-full w-fit p-2 bg-blue-200 dark:bg-blue-900/40">
              <.icon name="hero-envelope" class="bg-blue-500" />
            </div>
            <span class="text-md font-semibold text-gray-900 dark:text-white">Verifikasi Email</span>
            <span class="text-xs text-gray-600 dark:text-gray-400">Kami telah mengirimkan kode verifikasi ke</span>
            <span class="text-xs font-semibold text-gray-800 dark:text-gray-200"><%= @registration_data["email"] %></span>
          </div>

          <form id="verify-account"
            phx-submit="verify-account" class="mt-3">
            <div class="w-full">
              <span class="text-xs text-gray-700 dark:text-gray-300">Masukkan Kode OTP</span>
            </div>
            <div id="otp-container" class="w-full flex items-center justify-center mt-2 mb-1 gap-2" phx-update="ignore">
              <%= for index <- 1..6 do %>
                <input
                  id={"otp-#{index}"}
                  name={"otp-#{index}"}
                  type="text"
                  inputmode="numeric"
                  maxlength="1"
                  autocomplete={if index == 1, do: "one-time-code", else: "off"}
                  class="h-12 w-13 rounded-md border border-gray-300 dark:border-gray-600
                    bg-gray-50 dark:bg-gray-700 text-center text-xl font-semibold
                    text-gray-900 dark:text-white shadow-sm outline-none transition
                    hover:ring-2 hover:border-sky-500 hover:ring-sky-500/20
                    focus:ring-2 focus:border-sky-500 focus:ring-sky-500/20"
                  phx-hook="OtpInput" />
              <% end %>
            </div>

            <%= if(@can_resend) do %>
              <button
                type="button"
                phx-click="resend-otp"
                class="text-xs font-medium text-blue-600 dark:text-blue-400 w-full flex items-center justify-center
                  hover:text-blue-700 dark:hover:text-blue-300 hover:underline hover:cursor-pointer mt-2"
              >
                Kirim ulang kode
              </button>
            <% else %>
              <div class="text-xs flex items-center justify-center gap-1 text-gray-500 dark:text-gray-400 mt-2">
                Kirim ulang kode dalam
                <span class="font-semibold text-blue-600 dark:text-blue-400">
                  {@resend_seconds} detik
                </span>
              </div>
            <% end %>

            <button type="submit"
              class="btn w-full mt-3 bg-blue-500 text-white rounded-md
              border-blue-400 hover:bg-blue-600">
              Verifikasi Email
            </button>
          </form>

          <div class="w-full flex items-center justify-start gap-2 text-xs mt-3 text-gray-600 dark:text-gray-400">
            <div>
              <.icon name="hero-information-circle" class="size-5 bg-blue-500" />
            </div>
            <span>
              Kode verifikasi berlaku selama 5 menit, jangan bagikan code ini kepada orang lain.
            </span>
          </div>
        </div>
      <% end %>
    <% end %>
    """
  end

  def upload_ktm(assigns) do
    ~H"""
      <%= if(@registration_status == :account_completed) do %>
        <div class="bg-white py-10 px-13 rounded-md shadow-md max-h-180
          shadow-blue-400/50 dark:bg-gray-800 dark:shadow-gray-500/50 max-w-md">
          <div class="flex items-center justify-between w-full">
            <button type="button" phx-click="previous-page" class="text-xs hover:cursor-pointer font-semibold
              text-blue-400">
              <.icon name="hero-arrow-left" class="size-3 bg-blue-400" />
              <span>Kembali</span>
            </button>
            <p class="text-xs text-gray-400 font-semibold dark:text-gray-400">Langkah 3 dari 3</p>
          </div>

          <div class="w-full flex items-center justify-center mt-5">
            <div class="shrink-0 w-full flex items-center flex-col h-20">
              <div class="flex items-center justify-between w-70 mt-4">
                <div class="absolute h-0.5 bg-gray-200 w-70 dark:bg-gray-600"></div>
                <div class="relative bg-green-500 w-fit rounded-full px-2 py-1 text-white">
                  <.icon name="hero-check" />
                </div>

                <div class="relative bg-green-500 w-fit rounded-full px-2 py-1 text-white">
                  <.icon name="hero-check" />
                </div>
                <div class="relative bg-blue-500 w-fit rounded-full px-2.5 py-0.5 text-white">
                  <span>3</span>
                </div>
              </div>
              <div class="relative flex items-center text-xs w-full h-full font-semibold
                text-gray-700 dark:text-gray-200">
                <span class="absolute bottom-3 left-1">Data Mahasiswa</span>
                <span class="absolute bottom-3 right-39">Akun</span>
                <span class="absolute bottom-3 right-8">KTM</span>
              </div>
            </div>
          </div>

          <div class="w-full mt-2 flex flex-col mb-2">
            <span class="text-md font-semibold text-gray-800 dark:text-gray-100">Verifikasi KTM</span>
            <span class="text-xs text-gray-600 dark:text-gray-300">Upload foto KTM anda dengan jelas, pastikan seluruh informasi terlihat dengan baik</span>
          </div>

          <form id="form-upload-ktm"
            phx-submit="upload-ktm" phx-change="validate">
            <div class="group relative mt-4 mb-1 flex w-full flex-col gap-2 rounded-md border border-dashed border-blue-300 bg-blue-50 hover:cursor-pointer hover:border-blue-500 hover:bg-blue-200 dark:border-blue-700 dark:bg-gray-700 dark:hover:border-blue-500 dark:hover:bg-gray-600">
              <.live_file_input
                upload={@uploads.photo}
                class="absolute inset-0 z-10 h-full w-full cursor-pointer opacity-0"
              />

              <div class="flex flex-col items-center justify-center text-center p-5 text-xs text-gray-400 group-hover:text-blue-500 dark:text-gray-400 dark:group-hover:text-blue-400">
                <.icon name="hero-cloud-arrow-up" class="h-8 w-8 bg-blue-400 group-hover:bg-blue-500 dark:bg-blue-400" />
                <p>Klik untuk upload atau drag & drop</p>
                <p>Format: JPG, JPEG, PNG, dan WEBP | Maks 10 MB.</p>
              </div>
            </div>

            <%= if(@uploads.photo.entries != []) do %>
              <div class="relative w-full flex flex-col mt-4 mb-1 gap-2
              border border-gray-300 rounded-md bg-gray-50 py-2 px-4
              dark:border-gray-600 dark:bg-gray-700">
                <%= for entry <- @uploads.photo.entries do %>
                  <div class="w-full flex gap-3">
                    <div class="h-40 w-60 shrink-0 overflow-hidden rounded-md border border-gray-500/20 dark:border-gray-500">
                      <.live_img_preview entry={entry} class="h-full w-full object-cover" />
                    </div>
                    <div class="w-auto h-auto flex items-start justify-end gap-1 text-bold">
                      <button type="button" phx-click="show-entry-photo-ktm" class="p-1 rounded-md
                      bg-gray-200 hover:cursor-pointer hover:text-yellow-500
                      dark:bg-gray-600 dark:text-gray-200 dark:hover:bg-gray-500" title="detail-photo">
                        <.icon name="hero-eye" class="h-5 w-5" />
                      </button>
                      <button type="button" phx-click="reset-photo" phx-value-ref={entry.ref} class="p-1 rounded-md
                      bg-gray-200 hover:cursor-pointer hover:text-red-500
                      dark:bg-gray-600 dark:text-gray-200 dark:hover:bg-gray-500" title="undo-upload">
                        <.icon name="hero-trash" class="h-5 w-5" />
                      </button>
                    </div>
                  </div>
                <% end %>
              </div>
            <% end %>

            <div class="w-full flex items-center justify-end">
              <button type="submit"
                class="btn w-40 mt-3 bg-blue-500 text-white rounded-md
                border-blue-400 hover:bg-blue-600 dark:border-blue-500 dark:hover:bg-blue-600">
                Kirim Registrasi
              </button>
            </div>
          </form>
        </div>
      <% end %>

      <%= if(@registration_status == :success_upload_ktm) do %>
        <div class="bg-white py-10 px-13 rounded-md shadow-md max-h-180
          shadow-blue-400/50 dark:bg-gray-800 dark:shadow-gray-500/50 max-w-md">

          <div class="w-full flex justify-center items-center">
            <div class="w-fit h-fit rounded-full bg-green-600 p-2 text-white">
              <.icon name="hero-check" class="size-10"/>
            </div>
          </div>

          <div class="w-full mt-2 flex flex-col mb-4 items-center gap-3">
            <span class="text-md font-semibold text-gray-800 dark:text-gray-100">Registrasi Berhasil Dikirim</span>
            <span class="text-xs text-left text-gray-600 dark:text-gray-300">Data anda telah kami terima dan sedang dalam proses verifikasi oleh tim PTIK. Anda akan mendapatkan
            informasi melalui email pribadi.</span>
          </div>

          <div class="w-full rounded-md bg-blue-50 border border-blue-100 text-xs px-4 py-3
            dark:bg-gray-700 dark:border-gray-600">
            <div class="w-full font-semibold text-gray-800 dark:text-gray-100"><span>Status Verifikasi</span></div>
            <div class="flex mt-4">
              <div class="w-30 flex flex-col gap-3 text-gray-500 h-auto dark:text-gray-300">
                <div class="flex items-center justify-start px-2 py-1">
                  <span>Data SIAKAD</span>
                </div>
                <div class="flex items-center justify-start px-2 py-1">
                  <span>Akun</span>
                </div>
                <div class="flex items-center justify-start px-2 py-1">
                  <span>KTM</span>
                </div>
              </div>
              <div class="flex flex-1 flex-col gap-3">
                <%= if (@status_verify_regist == :success) do %>
                    <div class="w-50 px-2 py-1 flex items-center gap-1 rounded-lg bg-green-300 text-green-600 dark:bg-green-900/50 dark:text-green-300">
                      <.icon name="hero-check" class="size-4" />
                      <span>Selesai</span>
                    </div>
                <% else %>
                    <div class="w-50 px-2 py-1 flex items-center gap-1 rounded-lg bg-red-300 text-red-600 dark:bg-red-900/50 dark:text-red-300">
                      <.icon name="hero-x-mark" class="size-4" />
                      <span>Gagal</span>
                    </div>
                <% end %>
                <%= if (@status_create_regist == :success) do %>
                  <div class="w-50 px-2 py-1 flex items-center gap-1 rounded-lg bg-green-300 text-green-600 dark:bg-green-900/50 dark:text-green-300">
                    <.icon name="hero-check" class="size-4" />
                    <span>Selesai</span>
                  </div>
                <% else %>
                    <div class="w-50 px-2 py-1 flex items-center gap-1 rounded-lg bg-red-300 text-red-600 dark:bg-red-900/50 dark:text-red-300">
                      <.icon name="hero-x-mark" class="size-4" />
                      <span>Gagal</span>
                    </div>
                <% end %>
                <%= case @status_upload_ktm do %>
                  <% :success -> %>
                    <div class="w-50 px-2 py-1 flex items-center gap-1 rounded-lg bg-green-300 text-green-600 dark:bg-green-900/50 dark:text-green-300">
                      <.icon name="hero-check" class="size-4" />
                      <span>Selesai</span>
                    </div>
                  <% :pending -> %>
                    <div class="w-50 px-2 py-1 flex items-center gap-1 rounded-lg bg-orange-300 text-orange-600 dark:bg-orange-900/50 dark:text-orange-300">
                      <.icon name="hero-arrow-path" class="size-4" />
                      <span>Menunggu Verifikasi</span>
                    </div>
                  <% _ -> %>
                    <div class="w-50 px-2 py-1 flex items-center gap-1 rounded-lg bg-red-300 text-red-600 dark:bg-red-900/50 dark:text-red-300">
                      <.icon name="hero-x-mark" class="size-4" />
                      <span>Gagal</span>
                    </div>
                <% end %>
              </div>
            </div>
          </div>

          <div class="w-full p-5 py-4 bg-blue-50 border-blue-100 text-blue-400
            flex gap-2 justify-start items-center text-xs mt-5 rounded-md
            dark:bg-blue-950/40 dark:border-blue-900 dark:text-blue-300">
            <.icon name="hero-envelope" class="size-8" />
            <span>Kami akan mengirimkan informasi lebih lanjut melalui email dalam 1 x 24 jam.</span>
          </div>

          <div class="w-full flex items-center">
              <.link
                href={~p"/"}
                class="btn mt-3 bg-blue-500 text-white rounded-md
                  border-blue-400 hover:bg-blue-600 w-full dark:border-blue-500 dark:hover:bg-blue-600"
              >
                Kembali ke Beranda
              </.link>
          </div>
        </div>
      <% end %>
    """
  end


  def show_photo_modal(assigns) do
    ~H"""
      <%= if(@show_photo_modal) do %>
        <div class="fixed inset-0 z-50 flex items-center justify-center bg-gray-950/40 backdrop-blur-[2px] p-6">
          <div class="flex items-start justify-center gap-3">
            <div class="relative w-full max-w-lg overflow-hidden
                rounded-lg bg-white shadow-2xl
                dark:bg-gray-900 flex justify-center">
                  <%= if(@uploads.photo.entries != []) do %>
                    <%= for entry <- @uploads.photo.entries do %>
                      <.live_img_preview entry={entry} class="h-full w-full object-cover" />
                    <% end %>
                  <% end %>
            </div>
            <div class="group h-fit w-fit rounded-md hover:bg-gray-200 text-white
              flex item-center justify-center hover:text-gray-900
              hover:cursor-pointer">
              <button type="button" phx-click="close-show-photo-modal" class="group-hover:cursor-pointer">
                <.icon name="hero-x-mark" class="size-7" />
              </button>
            </div>
          </div>
        </div>
      <% end %>
    """
  end


  def modal_reject_registration(assigns) do
    ~H"""
      <%= if @show_modal_reject_registration do %>
        <div class="fixed inset-0 z-100 flex items-center justify-center bg-black/50 p-4 backdrop-blur-sm">

          <div class="relative w-full max-w-md overflow-hidden rounded-xl border border-gray-200 bg-white shadow-2xl dark:border-gray-800 dark:bg-gray-950">

            <div class="flex items-center gap-3 border-b border-gray-200 px-5 py-4 dark:border-gray-800">

              <div class="flex size-10 shrink-0 items-center justify-center rounded-lg bg-red-100 text-red-600 dark:bg-red-500/10 dark:text-red-400">
                <.icon name="hero-exclamation-triangle" class="size-5" />
              </div>

              <div class="flex-1">
                <h3 class="text-base font-semibold text-gray-900 dark:text-white">
                  Tolak Registrasi?
                </h3>
                <p class="mt-0.5 text-xs text-gray-500 dark:text-gray-400">
                  Konfirmasi penolakan pengajuan registrasi.
                </p>
              </div>

              <button
                type="button"
                phx-click="close_modal_reject"
                class="rounded-lg p-2 text-gray-400 transition hover:bg-gray-100 hover:text-gray-700 dark:hover:bg-gray-800 dark:hover:text-white"
              >
                <.icon name="hero-x-mark" class="size-5" />
              </button>
            </div>

            <form phx-submit="confirm-reject-registration">

              <div class="space-y-4 p-5">

                <div class="rounded-lg border border-red-200 bg-red-50 p-3 dark:border-red-900/50 dark:bg-red-500/5">
                  <div class="flex gap-2">
                    <.icon name="hero-information-circle" class="mt-0.5 size-5 shrink-0 text-red-600 dark:text-red-400" />

                    <p class="text-xs leading-relaxed text-red-700 dark:text-red-300">
                      Registrasi yang ditolak tidak dapat melanjutkan proses pendaftaran. Pastikan alasan penolakan disampaikan dengan jelas.
                    </p>
                  </div>
                </div>

                <div class="space-y-2">
                  <label
                    for="reason"
                    class="block text-sm font-medium text-gray-700 dark:text-gray-300"
                  >
                    Alasan Penolakan
                    <span class="text-red-500">*</span>
                  </label>

                  <textarea
                    id="reason"
                    name="reason"
                    rows="4"
                    required
                    minlength="5"
                    placeholder="Contoh: KTM tidak sesuai dengan data mahasiswa..."
                    class="w-full resize-none rounded-lg border border-gray-300 bg-white px-3 py-2.5 text-sm text-gray-900 outline-none transition placeholder:text-gray-400 focus:border-red-500 focus:ring-2 focus:ring-red-500/20 dark:border-gray-700 dark:bg-gray-900 dark:text-white dark:placeholder:text-gray-500"
                  ></textarea>

                  <p class="text-xs text-gray-400">
                    Jelaskan alasan penolakan agar pemohon mengetahui kekurangan dokumennya.
                  </p>
                </div>

              </div>
              <div class="flex items-center justify-end gap-2 border-t border-gray-200 bg-gray-50 px-5 py-4 dark:border-gray-800 dark:bg-gray-900/50">

                <button
                  type="button"
                  phx-click="close_modal_reject"
                  class="rounded-lg border border-gray-300 bg-white px-4 py-2 text-sm font-medium text-gray-700 transition hover:bg-gray-100 dark:border-gray-700 dark:bg-gray-800 dark:text-gray-300 dark:hover:bg-gray-700"
                >
                  Batal
                </button>

                <button
                  type="submit"
                  class="inline-flex items-center justify-center gap-2 rounded-lg border border-red-600 bg-red-600 px-4 py-2 text-sm font-medium text-white shadow-sm transition hover:bg-red-700"
                >
                  <.icon name="hero-x-circle" class="size-4" />
                  Tolak Registrasi
                </button>

              </div>
            </form>

          </div>
        </div>
      <% end %>
    """

  end

  def modal_accept_registration(assigns) do
    ~H"""
      <%= if @show_modal_accept_registration do %>
        <div class="fixed inset-0 z-100 flex items-center justify-center bg-black/50 p-4 backdrop-blur-sm">

          <div class="relative w-full max-w-md overflow-hidden rounded-xl border border-gray-200 bg-white shadow-2xl dark:border-gray-800 dark:bg-gray-950">

            <div class="flex items-center gap-3 border-b border-gray-200 px-5 py-4 dark:border-gray-800">

              <div class="flex size-10 shrink-0 items-center justify-center rounded-lg bg-green-100 text-green-600 dark:bg-green-500/10 dark:text-green-400">
                <.icon name="hero-check-circle" class="size-5" />
              </div>

              <div class="flex-1">
                <h3 class="text-base font-semibold text-gray-900 dark:text-white">
                  Setujui Registrasi?
                </h3>
                <p class="mt-0.5 text-xs text-gray-500 dark:text-gray-400">
                  Konfirmasi persetujuan pengajuan akun.
                </p>
              </div>

              <button
                type="button"
                phx-click="close_modal_accept"
                class="rounded-lg p-2 text-gray-400 transition hover:bg-gray-100 hover:text-gray-700 dark:hover:bg-gray-800 dark:hover:text-white"
              >
                <.icon name="hero-x-mark" class="size-5" />
              </button>
            </div>

            <div class="space-y-4 p-5">

              <div class="rounded-lg border border-green-200 bg-green-50 p-3 dark:border-green-900/50 dark:bg-green-500/5">
                <div class="flex gap-2">
                  <.icon name="hero-information-circle" class="mt-0.5 size-5 shrink-0 text-green-600 dark:text-green-400" />

                  <p class="text-xs leading-relaxed text-green-700 dark:text-green-300">
                    Anda akan menyetujui pengajuan registrasi ini. Akun pengguna akan dibuat dan dapat digunakan untuk mengakses layanan Helpdesk.
                  </p>
                </div>
              </div>

              <div class="space-y-3">

                <h4 class="text-sm font-semibold text-gray-800 dark:text-gray-200">
                  Informasi Pemohon
                </h4>

                <div class="rounded-lg border border-gray-200 bg-gray-50 p-4 dark:border-gray-800 dark:bg-gray-900">
                  <div class="space-y-3">

                    <div class="flex flex-col gap-1">
                      <span class="text-xs text-gray-500 dark:text-gray-400">
                        Nama Lengkap
                      </span>
                      <span class="text-sm font-medium text-gray-900 dark:text-white">
                        <%= @req_registration.name %>
                      </span>
                    </div>

                    <div class="border-t border-gray-200 dark:border-gray-800"></div>

                    <div class="flex flex-col gap-1">
                      <span class="text-xs text-gray-500 dark:text-gray-400">
                        NIM
                      </span>
                      <span class="text-sm font-medium text-gray-900 dark:text-white">
                        <%= @req_registration.nim %>
                      </span>
                    </div>

                    <div class="border-t border-gray-200 dark:border-gray-800"></div>

                    <div class="flex flex-col gap-1">
                      <span class="text-xs text-gray-500 dark:text-gray-400">
                        Email
                      </span>
                      <span class="break-all text-sm font-medium text-gray-900 dark:text-white">
                        <%= @req_registration.email %>
                      </span>
                    </div>

                  </div>
                </div>

              </div>
            </div>

            <div class="flex items-center justify-end gap-2 border-t border-gray-200 bg-gray-50 px-5 py-4 dark:border-gray-800 dark:bg-gray-900/50">

              <button
                type="button"
                phx-click="close_modal_accept"
                class="rounded-lg border border-gray-300 bg-white px-4 py-2 text-sm font-medium text-gray-700 transition hover:bg-gray-100 dark:border-gray-700 dark:bg-gray-800 dark:text-gray-300 dark:hover:bg-gray-700"
              >
                Batal
              </button>

              <button
                type="button"
                phx-click="approve_registration"
                phx-value-id={@req_registration.id}
                class="inline-flex items-center justify-center gap-2 rounded-lg border border-green-600 bg-green-600 px-4 py-2 text-sm font-medium text-white shadow-sm transition hover:bg-green-700"
              >
                <.icon name="hero-check-circle" class="size-4" />
                Setujui Registrasi
              </button>

            </div>

          </div>
        </div>
      <% end %>
    """

  end


  def modal_ticket_note(assigns) do
    ~H"""
      <%= if(@show_modal_ticket_note) do %>
        <div class="fixed inset-0 z-50 flex items-center justify-center bg-gray-950/40 backdrop-blur-[2px] p-10">
          <div
            class="relative w-full max-w-xl rounded-lg bg-white p-6 shadow-2xl
                  dark:bg-gray-900"
          >
            <form phx-submit="save-resolution-summary">
            <div class="w-full border-b border-gray-200 pb-5">
              <div class="flex gap-3 items-center justify-start">
                <div class="w-fit h-fit rounded-lg p-2 text-blue-600 bg-blue-50">
                  <.icon name="hero-clipboard-document-list" class="size-9"/>
                </div>
                <div class="flex flex-col w-full h-full items-start justify-start">
                  <span class="font-bold text-lg">
                    Catat Tindakan
                  </span>
                  <span class="text-xs">
                    Dokumentasikan tindakan yang telah dilakukan selama proses penanganan ticket ini.
                  </span>
                </div>
              </div>
              <div class="flex flex-col mt-4 gap-1">
                <span class="dark:text-white text-xs">
                  Nomor ticket:
                </span>
                <div class="flex gap-1 items-center bg-blue-100 rounded-full w-fit px-2 py-1 text-blue-600">
                  <iconify-icon
                      icon="fluent:ticket-diagonal-16-filled"
                      width="15"
                      height="15"
                    ></iconify-icon>
                  <span class="dark:text-white text-xs font-semibold">
                    <%= @ticket.ticket_number %>
                  </span>
                </div>
              </div>
              <div class="flex flex-col mt-4 gap-1">
                <div class="flex gap-1 items-start">
                  <span class="dark:text-white text-sm font-semibold">
                    Deskripsi Tindakan
                  </span>
                  <span class="text-red-600">*</span>
                </div>
                <textarea
                  id="resolution"
                  name="resolution"
                  rows="5"
                  placeholder="Contoh: Memeriksa akun pengguna, mengganti password, dan memastikan pengguna berhasil login kembali."
                  class="w-full resize-none rounded-lg border border-gray-300 bg-white px-3 py-2 text-sm
                        text-gray-900 outline-none transition
                        placeholder:text-gray-400
                        focus:border-sky-500 focus:ring-2 focus:ring-sky-500/20
                        dark:border-gray-700 dark:bg-gray-800 dark:text-white
                        dark:placeholder:text-gray-500"
                ></textarea>

                <div class="w-full flex items-center gap-1">
                  <.icon name="hero-information-circle-solid" class="size-5 bg-blue-600 text-white" />
                  <span class="text-xs text-gray-500">Jelaskan langkah penanganan secara singkat dan hasilnya.</span>
                </div>

              </div>
            </div>
            <div class="w-full flex items-center justify-end gap-2 mt-4">
              <button type="button" phx-click="close-modal-ticket-note" class="text-sm bg-gray-200 text-gray-900 rounded-lg
              shadow-sm px-4 py-1 border border-gray-400 hover:bg-gray-300 hover:cursor-pointer transition">
                Batal
              </button>
              <button type="submit"
                class="gap-1 text-sm bg-blue-500 text-white rounded-lg shadow-sm px-4 py-1
                border border-blue-500 hover:bg-blue-600 hover:cursor-pointer transition">
                Simpan Tindakan
              </button>
            </div>
            <button
                type="button"
                phx-click="close-modal-ticket-note"
                class="absolute shrink-0 rounded-md p-1 top-0 right-1 hover:bg-gray-100
                      dark:hover:bg-gray-800 hover:cursor-pointer"
              >
                <.icon name="hero-x-mark" class="size-6 text-2xl" />
            </button>
          </form>
          </div>
        </div>
      <% end %>
    """
  end

  def modal_delete_attachment(assigns) do
    ~H"""
      <%= if @show_modal_delete_attachment do %>
        <div class="fixed inset-0 z-50 flex items-center justify-center bg-gray-950/40 backdrop-blur-[2px] p-6">
          <div class="relative w-full max-w-md overflow-hidden
               rounded-lg bg-white shadow-2xl
               dark:bg-gray-900 flex justify-center p-6">
            <div class="bg-white flex flex-col justify-center items-center gap-2 dark:bg-gray-900">
              <div class="flex size-14 justify-center shrink-0 items-center bg-red-200 rounded-full">
                <.icon name="hero-trash" class="text-red-500 size-9" />
              </div>

              <p class="font-bold text-lg">Peringatan Hapus!</p>
              <p class="text-sm text-left">Apakah kamu yakin akan menghapus lampiran "<span class="font-semibold"><%= @attachment_data["filename"] %>"</span>, tindakan tidak bisa dibatalkan.</p>
              <div class="w-full gap-2 flex justify-center">
                <button type="button" phx-click="cancel-delete-attachment" class="flex-1 bg-gray-100 rounded-sm shadow-md p-2 hover:bg-gray-200 dark:bg-gray-800 dark:hover:bg-gray-700">Cancel</button>
                <button type="button" phx-click="confirm-delete-attachment" class="flex-1 bg-red-400 rounded-sm shadow-md p-2 hover:bg-red-500">Yes</button>
              </div>
            </div>
          </div>
        </div>
      <% end %>
    """
  end

def show_photo_attachment(assigns) do
  ~H"""
    <%= if @show_photo  do %>
         <div
            class="fixed inset-0 z-50 flex items-center justify-center bg-black/70 p-6"
          >
            <div
                class="relative max-w-5xl max-h-[90vh] flex gap-4"
              >
              <img
                src={@photo_url}
                alt="ticket_attachment"
                class="max-w-[85vh] rounded-lg object-contain shadow-2xl"
              />
              <div class="w-full">
                <button class="flex items-start hover:cursor-pointer hover:bg-gray-200 hover:rounded-md transition" phx-click="close-photo">
                  <.icon name="hero-x-mark" class="text-white size-6 hover:bg-gray-900" />
                </button>
              </div>

            </div>
          </div>
      <% end %>
    """
  end


  def modal_detail_ticket_session(assigns) do
    ~H"""
    <%= if @show_modal_detail_session do %>
      <div
        class="fixed inset-0 z-50 flex items-center justify-center
              bg-gray-950/40 backdrop-blur-[2px]
              p-3 sm:p-5 md:p-6"
      >
        <div
          class="relative w-full max-w-lg max-h-[90dvh]
                overflow-hidden flex flex-col"
        >
          <div
            class="flex flex-col w-full min-h-0 overflow-y-auto
              bg-white rounded-xl border border-gray-200
              dark:border-blue-900 dark:bg-gray-800
              px-4 py-4 sm:px-5 sm:py-5 gap-4 shadow-xl"
          >
            <div class="min-w-0 w-full flex items-start justify-between gap-3">
              <div class="flex items-center gap-3 min-w-0">
                <div class="shrink-0 bg-blue-50 text-blue-500
                            rounded-lg p-2 dark:bg-blue-950/50">
                  <.icon name="hero-calendar-days-solid" class="size-6 sm:size-7"/>
                </div>

                <div class="flex flex-col min-w-0 text-gray-900 dark:text-white">
                  <span class="font-semibold text-sm sm:text-base">
                    Detail Sesi Pendampingan
                  </span>
                  <span class="text-xs text-gray-500 dark:text-gray-400">
                    Informasi jadwal dan pelaksanaan sesi
                  </span>
                </div>
              </div>

              <div class="shrink-0">
                <span class={[
                  "inline-flex items-center justify-center whitespace-nowrap rounded-full px-2.5 py-1.5 text-[10px] sm:text-xs",
                  Style.color_status_monitoring(@current_ticket_session.status)
                ]}>
                   <%= case @current_ticket_session.status do %>
                      <% "requested" -> %>
                        Menunggu Konfirmasi
                      <% "scheduled" -> %>
                        Terjadwal
                      <% "resolved" -> %>
                          Selesai
                      <% _ -> %>
                        Belum Terjadwal
                    <% end %>
                </span>
              </div>
            </div>

            <hr class="border-gray-200 dark:border-gray-600">

            <div class="flex flex-col gap-3 rounded-xl
              bg-gray-50 dark:bg-gray-900
              border border-gray-100 dark:border-gray-700
              px-3 py-3 sm:px-4 sm:py-4">

              <span class="text-[10px] sm:text-xs font-semibold tracking-wider
                text-gray-500 dark:text-gray-400">
                JADWAL PENDAMPINGAN
              </span>

              <% {tanggal, bulan, tahun} =
                HelperTask.convert_date_slice(@current_ticket_session.scheduled_at) %>

              <div class="flex items-center gap-3 sm:gap-4">
                <%!-- Tanggal --%>
                <div class="shrink-0 flex flex-col items-center justify-center
                            w-17 sm:w-19 min-h-22
                            bg-blue-100 dark:bg-gray-700
                            rounded-xl px-2 py-3">
                  <span class="text-[10px] font-semibold uppercase
                              text-gray-600 dark:text-gray-300">
                    <%= bulan %>
                  </span>

                  <span class="text-2xl sm:text-3xl font-bold text-blue-600
                              dark:text-blue-400 leading-tight">
                    <%= tanggal %>
                  </span>

                  <span class="text-xs text-gray-600 dark:text-gray-300">
                    <%= tahun %>
                  </span>
                </div>

                <div class="flex-1 min-w-0 flex flex-col gap-3">
                  <div class="flex items-start gap-2 min-w-0">
                    <iconify-icon
                      icon="andrsrxn:clock"
                      width="20"
                      height="20"
                      class="text-blue-500 mt-0.5"
                    ></iconify-icon>

                    <span class="text-xs sm:text-sm text-gray-700
                                dark:text-gray-200 wrap-break-word">
                      <%= HelperTask.convert_time_to_format_wib(@current_ticket_session.started_at) %>
                      -
                      <%= HelperTask.convert_time_to_format_wib(@current_ticket_session.ended_at) %>
                      WIB
                    </span>
                  </div>

                  <div class="flex items-start gap-2 min-w-0">
                    <iconify-icon
                      icon="andrsrxn:map-pin"
                      width="20"
                      height="20"
                      class="text-blue-500 mt-0.5"
                    ></iconify-icon>

                    <span class="text-xs sm:text-sm text-gray-700
                      dark:text-gray-200 wrap-break-word">
                      <%= String.upcase(@current_ticket_session.method) %>
                      -
                      <%= String.upcase(@current_ticket_session.location) %>
                    </span>
                  </div>

                  <%= if @current_ticket_session.method == "remote" do %>
                    <%= if @current_ticket_session.meeting_url != nil do %>
                      <div class="flex items-start gap-2 min-w-0">
                        <iconify-icon
                          icon="heroicons:link-16-solid"
                          width="20"
                          height="20"
                          class="text-blue-500 mt-0.5"
                        ></iconify-icon>

                        <span class="text-xs sm:text-sm text-gray-700
                          dark:text-gray-200 wrap-break-word">
                          <%= @current_ticket_session.meeting_url %>
                        </span>
                      </div>
                    <% else %>
                      <div class="flex items-start gap-2 min-w-0">
                        <iconify-icon
                          icon="heroicons:link-16-solid"
                          width="20"
                          height="20"
                          class="text-blue-500 mt-0.5"
                        ></iconify-icon>

                        <span class="text-xs sm:text-sm text-gray-700
                          dark:text-gray-200 wrap-break-word">
                          Meeting URL tidak tersedia
                        </span>
                      </div>
                    <% end %>
                  <% end %>
                </div>
              </div>
            </div>

            <div class="flex flex-col gap-3">
              <span class="font-semibold text-sm text-gray-900 dark:text-white">
                Informasi Lainnya
              </span>

              <div class="flex items-start gap-3">
                <div class="shrink-0 size-9 bg-gray-100 dark:bg-gray-700
                    rounded-lg flex items-center justify-center">
                  <iconify-icon
                      icon="garden:ticket-stroke-20"
                      width="20"
                      height="20"
                      class="size-5 text-gray-600 dark:text-gray-300"
                    ></iconify-icon>
                </div>

                <div class="flex-1 min-w-0 flex flex-col gap-0.5">
                  <span class="text-sm font-semibold text-gray-800 dark:text-white">
                    Nomor Ticket
                  </span>

                  <span class="text-xs text-gray-500 dark:text-gray-400 wrap-break-word">
                    <%= @current_ticket_session.ticket_number %>
                  </span>
                </div>
              </div>

              <div class="flex items-start gap-3">
                <div class="shrink-0 size-9 bg-gray-100 dark:bg-gray-700
                    rounded-lg flex items-center justify-center">
                 <iconify-icon
                      icon="andrsrxn:user"
                      width="20"
                      height="20"
                      class="size-5 text-gray-600 dark:text-gray-300"
                    ></iconify-icon>
                </div>

                <div class="flex-1 min-w-0 flex flex-col gap-0.5">
                  <span class="text-sm font-semibold text-gray-800 dark:text-white">
                    Teknisi Pendamping
                  </span>

                  <span class="text-xs text-gray-500 dark:text-gray-400 wrap-break-word">
                    <%= @current_ticket_session.name_technician %>
                  </span>
                </div>
              </div>

              <div class="flex items-start gap-3">
                <div class="shrink-0 size-9 bg-gray-100 dark:bg-gray-700
                    rounded-lg flex items-center justify-center">
                    <iconify-icon
                      icon="akar-icons:tag"
                      width="20"
                      height="20"
                      class="size-5 text-gray-600 dark:text-gray-300"
                    ></iconify-icon>
                </div>

                <div class="flex-1 min-w-0 flex flex-col gap-0.5">
                  <span class="text-sm font-semibold text-gray-800 dark:text-white">
                    Status Sesi
                  </span>

                  <span class="text-xs text-gray-500 dark:text-gray-400">
                    <%= case @current_ticket_session.status do %>
                      <% "requested" -> %>
                        Menunggu Konfirmasi
                      <% "scheduled" -> %>
                        Sesi Telah Terjadwal
                      <% "resolved" -> %>
                        Sesi Telah Selesai
                      <% _ -> %>
                        Status tidak diketahui
                    <% end %>
                  </span>
                </div>
              </div>

              <div class="flex items-start gap-3">
                <div class="shrink-0 size-9 bg-gray-100 dark:bg-gray-700
                    rounded-lg flex items-center justify-center">
                  <iconify-icon
                      icon="gg:notes"
                      width="20"
                      height="20"
                      class="size-5 text-gray-600 dark:text-gray-300"
                    ></iconify-icon>
                </div>

                <div class="flex-1 min-w-0 flex flex-col gap-0.5">
                  <span class="text-sm font-semibold text-gray-800 dark:text-white">
                    Catatan
                  </span>

                  <span class="text-xs text-gray-500 dark:text-gray-400 wrap-break-word">
                    <%= if @current_ticket_session && @current_ticket_session.notes not in [nil, ""], do: @current_ticket_session.notes, else: "-" %>
                  </span>
                </div>
              </div>
              <div class="flex items-start gap-3">
                <div class="shrink-0 size-9 bg-gray-100 dark:bg-gray-700
                    rounded-lg flex items-center justify-center">
                  <iconify-icon
                      icon="coolicons:target-arrow-fill-sharp"
                      width="20"
                      height="20"
                      class="size-5 text-gray-600 dark:text-gray-300"
                    ></iconify-icon>
                </div>

                <div class="flex-1 min-w-0 flex flex-col gap-0.5">
                  <span class="text-sm font-semibold text-gray-800 dark:text-white">
                    Tujuan Sesi
                  </span>

                  <span class="text-xs text-gray-500 dark:text-gray-400 wrap-break-word">
                    <%= @current_ticket_session.goals %>
                  </span>
                </div>
              </div>
            </div>

            <hr class="border-gray-200 dark:border-gray-600">

            <div class="w-full flex items-center justify-end">
              <button
                class="w-full sm:w-fit flex items-center justify-center
                      bg-gray-500 text-white text-sm font-medium
                      rounded-lg px-5 py-2.5
                      hover:bg-gray-600 transition-colors"
                phx-click="close-modal-detail-session"
                type="button"
              >
                Tutup
              </button>
            </div>
          </div>
        </div>
      </div>
    <% end %>
    """
  end


  def settings_sidebar_action_technician(assigns) do
    ~H"""
      <div
        id="technician-actions-overlay"
        class={[
          "fixed inset-0 z-50 flex items-start justify-end",
          "bg-black/20 p-3 sm:p-6",
          if(@show_technician_actions_ticket, do: "flex", else: "hidden")
        ]}
      >
        <div
          id="technician-actions-sidebar"
          class={[
            "w-90 max-w-[calc(100vw-1.5rem)] h-full min-w-0",
            "flex flex-col gap-3 rounded-xl",
            "bg-white dark:bg-gray-900 p-4 shadow-xl",
            "transform transition-transform duration-300 ease-in-out",
            if(@show_technician_actions_ticket,
              do: "translate-x-0",
              else: "translate-x-full"
            )
          ]}
        >
          <div class="flex w-full items-center justify-between border-b border-gray-200 dark:border-gray-700 pb-3">
            <div class="flex min-w-0 items-center gap-2">
              <.icon
                name="hero-cog-6-tooth"
                class="size-7 shrink-0 text-gray-700 dark:text-gray-200"
              />
              <span class="text-base font-semibold text-gray-900 dark:text-white">
                Tindakan Teknisi
              </span>
            </div>

            <button
              type="button"
              phx-click="close-technician-actions-ticket"
              class="flex size-9 shrink-0 items-center justify-center rounded-lg text-gray-500 transition hover:bg-gray-100 dark:hover:bg-gray-700"
            >
              <.icon name="hero-x-mark" class="size-6" />
            </button>
          </div>

          <div class="grid w-full min-w-0 grid-cols-2 items-stretch gap-3 mt-1">

            <button
              type="button"
              phx-click="update-status"
              phx-value-status="on_progress"
              disabled={@ticket.status != "open"}
              class={[
                "group flex min-w-0 min--h-25 items-center gap-2.5",
                "rounded-xl border p-3 text-left",
                "transition-all duration-200",
                "focus:outline-none focus:ring-2 focus:ring-blue-500/30",
                if(@ticket.status != "open",
                  do: "border-gray-200 bg-gray-50 opacity-50 cursor-not-allowed",
                  else: "border-blue-200 bg-blue-50/70 hover:border-blue-400 hover:bg-blue-100 hover:shadow-sm"
                )
              ]}
            >
              <span class="flex size-10 shrink-0 items-center justify-center rounded-xl bg-blue-600 text-white shadow-sm">
                <.icon name="hero-play" class="size-5" />
              </span>

              <span class="flex-1 min-w-0">
                <span class="block wrap-break-word text-sm font-semibold leading-5 text-gray-800">
                  Mulai Penanganan
                </span>
                <span class="mt-1 block wrap-break-word text-xs leading-4 text-gray-500">
                  Proses tiket
                </span>
              </span>
            </button>

            <button
              type="button"
              phx-click="open-modal-edit-ticket"
              phx-value-id={@ticket.id}
              class={[
                "group flex min-w-0 min-h-25 items-center gap-2.5",
                "rounded-xl border border-gray-200 bg-white p-3",
                "text-left transition-all duration-200",
                "hover:border-amber-300 hover:bg-amber-50 hover:shadow-sm",
                "focus:outline-none focus:ring-2 focus:ring-amber-500/30"
              ]}
            >
              <span class="flex size-10 shrink-0 items-center justify-center rounded-xl bg-amber-100 text-amber-600 transition-colors group-hover:bg-amber-200">
                <.icon name="hero-pencil-square" class="size-5" />
              </span>

              <span class="flex-1 min-w-0">
                <span class="block wrap-break-word text-sm font-semibold leading-5 text-gray-800">
                  Edit Ticket
                </span>
                <span class="mt-1 block wrap-break-word text-xs leading-4 text-gray-500">
                  Ubah informasi
                </span>
              </span>
            </button>

            <button
              type="button"
              phx-click="open-modal-ticket-note"
              phx-value-id={@ticket.id}
              class={[
                "group flex min-w-0 min-h-25 items-center gap-2.5",
                "rounded-xl border border-gray-200 bg-white p-3",
                "text-left transition-all duration-200",
                "hover:border-violet-300 hover:bg-violet-50 hover:shadow-sm",
                "focus:outline-none focus:ring-2 focus:ring-violet-500/30"
              ]}
            >
              <span class="flex size-10 shrink-0 items-center justify-center rounded-xl bg-violet-100 text-violet-600 transition-colors group-hover:bg-violet-200">
                <.icon name="hero-document-text" class="size-5" />
              </span>

              <span class="flex-1 min-w-0">
                <%= if(@ticket.resolution_summary == nil) do %>
                  <span class="block wrap-break-word text-sm font-semibold leading-5 text-gray-800">
                    Catat Tindakan
                  </span>
                <% else %>
                  <span class="block wrap-break-word text-sm font-semibold leading-5 text-gray-800">
                    Edit Tindakan
                  </span>
                <% end %>
                <span class="mt-1 block wrap-break-word text-xs leading-4 text-gray-500">
                  Tambah catatan teknis
                </span>
              </span>
            </button>

            <button
              type="button"
              phx-click="update-status"
              phx-value-status="done"
              disabled={@ticket.status != "on_progress"}
              class={[
                "group flex min-w-0 min-h-25 items-center gap-2.5",
                "rounded-xl border p-3 text-left",
                "transition-all duration-200",
                "focus:outline-none focus:ring-2 focus:ring-emerald-500/30",
                if(@ticket.status != "on_progress",
                  do: "border-gray-200 bg-gray-50 opacity-50 cursor-not-allowed",
                  else: "border-emerald-200 bg-emerald-50/70 hover:border-emerald-400 hover:bg-emerald-100 hover:shadow-sm"
                )
              ]}
            >
              <span class="flex size-10 shrink-0 items-center justify-center rounded-xl bg-emerald-600 text-white shadow-sm">
                <.icon name="hero-check-circle" class="size-5" />
              </span>

              <span class="flex-1 min-w-0">
                <span class="block wrap-break-word text-sm font-semibold leading-5 text-gray-800">
                  Tandai Selesai
                </span>
                <span class="mt-1 block wrap-break-word text-xs leading-4 text-gray-500">
                  Selesaikan tiket
                </span>
              </span>
            </button>

          </div>
        </div>
      </div>
    """
  end


def modal_learn_more(assigns) do
  ~H"""
  <%= if @show_modal_learn_more do %>
    <div
      id="modal-learn-more"
      phx-hook="ModalScrollLock"

      phx-mounted={JS.transition(
        {"ease-out duration-200", "opacity-0", "opacity-100"}
      )}
      phx-remove={JS.transition(
        {"ease-in duration-400", "opacity-100", "opacity-0"}
      )}
      class="fixed inset-0 z-80 flex items-center justify-center
             bg-slate-950/60 backdrop-blur-sm p-4 sm:p-6"
    >
      <div
        class="relative w-full max-w-3xl max-h-[90vh] overflow-y-auto
               rounded-3xl bg-white shadow-2xl dark:bg-gray-800"
      >
        <button
          type="button"
          phx-click="close-modal-learn-more"
          class="absolute right-5 top-5 z-10 flex size-9 items-center
                 justify-center rounded-full bg-white/80 text-slate-500
                 hover:bg-slate-100 hover:text-slate-800 transition"
        >
          <.icon name="hero-x-mark" class="size-5"/>
        </button>

        <div class="relative overflow-hidden bg-linear-to-br
            from-blue-700 via-blue-600 to-indigo-700
            px-7 py-10 sm:px-10 sm:py-12">

          <div class="absolute -right-12 -top-12 size-48 rounded-full bg-white/10">
          </div>

          <div class="absolute -bottom-20 right-32 size-52 rounded-full bg-white/5">
          </div>

          <div class="relative z-10 max-w-xl">
            <div class="mb-5 inline-flex items-center gap-2
                rounded-full border border-white/20
                bg-white/10 px-3 py-1.5 text-xs
                font-medium text-blue-50">
              <.icon name="hero-information-circle" class="size-4"/>
              Tentang Layanan
            </div>

            <h2 class="text-2xl sm:text-3xl font-bold
                       leading-tight text-white">
              Butuh Bantuan Teknologi?
              <span class="text-blue-200">
                Kami Siap Membantu.
              </span>
            </h2>

            <p class="mt-4 text-sm sm:text-base leading-relaxed
                      text-blue-100">
              Helpdesk UPT TIK Universitas Trunojoyo Madura
              merupakan platform layanan bantuan teknologi
              informasi untuk memudahkan pelaporan dan
              penanganan kendala secara terstruktur.
            </p>
          </div>
        </div>

        <div class="space-y-9 px-6 py-8 sm:px-10">
          <section>
            <div class="mb-5">
              <span class="text-xs font-semibold uppercase
                           tracking-wider text-blue-600">
                Alur Layanan
              </span>

              <h3 class="mt-1 text-xl font-bold text-slate-800">
                Bagaimana Cara Kerjanya?
              </h3>

              <p class="mt-1 text-sm text-slate-500">
                Hanya dengan tiga langkah mudah untuk mendapatkan
                bantuan teknisi.
              </p>
            </div>

            <div class="grid grid-cols-1 gap-4 sm:grid-cols-3">

              <!-- Step 1 -->
              <div class="rounded-2xl border border-slate-200
                          bg-slate-50/70 p-5">
                <div class="mb-4 flex size-11 items-center
                            justify-center rounded-xl bg-blue-100
                            text-blue-600">
                  <.icon name="hero-ticket" class="size-6"/>
                </div>

                <span class="text-xs font-bold text-blue-600">
                  LANGKAH 01
                </span>

                <h4 class="mt-2 font-bold text-slate-800">
                  Buat Ticket
                </h4>

                <p class="mt-2 text-sm leading-relaxed text-slate-500">
                  Pilih kategori layanan dan jelaskan kendala
                  teknologi yang kamu alami.
                </p>
              </div>

              <div class="rounded-2xl border border-slate-200
                          bg-slate-50/70 p-5">
                <div class="mb-4 flex size-11 items-center
                            justify-center rounded-xl bg-amber-100
                            text-amber-600">
                  <.icon name="hero-cog-6-tooth" class="size-6"/>
                </div>

                <span class="text-xs font-bold text-amber-600">
                  LANGKAH 02
                </span>

                <h4 class="mt-2 font-bold text-slate-800">
                  Proses Penanganan
                </h4>

                <p class="mt-2 text-sm leading-relaxed text-slate-500">
                  Teknisi akan memeriksa laporan dan melakukan
                  penanganan sesuai kendala.
                </p>
              </div>

              <div class="rounded-2xl border border-slate-200
                          bg-slate-50/70 p-5">
                <div class="mb-4 flex size-11 items-center
                            justify-center rounded-xl bg-green-100
                            text-green-600">
                  <.icon name="hero-check-circle" class="size-6"/>
                </div>

                <span class="text-xs font-bold text-green-600">
                  LANGKAH 03
                </span>

                <h4 class="mt-2 font-bold text-slate-800">
                  Selesai
                </h4>

                <p class="mt-2 text-sm leading-relaxed text-slate-500">
                  Pantau status ticket dan dapatkan informasi
                  ketika kendala berhasil diselesaikan.
                </p>
              </div>

            </div>
          </section>

          <section>
            <div class="mb-5">
              <span class="text-xs font-semibold uppercase
                           tracking-wider text-blue-600">
                Jenis Layanan
              </span>

              <h3 class="mt-1 text-xl font-bold text-slate-800">
                Apa yang Bisa Kami Bantu?
              </h3>
            </div>

            <div class="grid grid-cols-2 gap-3 sm:grid-cols-3">

              <div class="flex items-center gap-3 rounded-xl
                          border border-slate-200 p-3 dark:border-gray-700">
                <div class="flex size-10 shrink-0 items-center
                            justify-center rounded-lg bg-blue-50
                            text-blue-600">
                  <.icon name="hero-computer-desktop" class="size-5"/>
                </div>
                <span class="text-sm font-semibold text-slate-700 dark:text-white">
                  Hardware
                </span>
              </div>

              <div class="flex items-center gap-3 rounded-xl
                          border border-slate-200 p-3 dark:border-gray-700">
                <div class="flex size-10 shrink-0 items-center
                            justify-center rounded-lg bg-purple-50
                            text-purple-600">
                  <.icon name="hero-code-bracket" class="size-5"/>
                </div>
                <span class="text-sm font-semibold text-slate-700 dark:text-white">
                  Software
                </span>
              </div>

              <div class="flex items-center gap-3 rounded-xl border border-slate-200 p-3 dark:border-gray-700">
                <div class="flex size-10 shrink-0 items-center justify-center rounded-lg bg-green-50
                  text-green-600">
                  <.icon name="hero-wifi" class="size-5"/>
                </div>
                <span class="text-sm font-semibold text-slate-700 dark:text-white">
                  Jaringan
                </span>
              </div>

              <div class="flex items-center gap-3 rounded-xl border border-slate-200 p-3 dark:border-gray-700">
                <div class="flex size-10 shrink-0 items-center justify-center rounded-lg bg-orange-50
                  text-orange-600">
                  <.icon name="hero-academic-cap" class="size-5"/>
                </div>
                <span class="text-sm font-semibold text-slate-700 dark:text-white">
                  SIAKAD
                </span>
              </div>

              <div class="flex items-center gap-3 rounded-xl
                          border border-slate-200 p-3 col-span-2 sm:col-span-1 darl-border-gray-700">
                <div class="flex size-10 shrink-0 items-center
                            justify-center rounded-lg bg-indigo-50
                            text-indigo-600">
                  <.icon name="hero-users" class="size-5"/>
                </div>
                <span class="text-sm font-semibold text-slate-700 dark:text-white">
                  Akun & Akses
                </span>
              </div>

            </div>
          </section>

          <div class="flex gap-3 rounded-2xl border border-blue-100
                      bg-blue-50 p-4">
            <.icon name="hero-light-bulb" class="mt-0.5 size-5
                shrink-0 text-blue-600"/>

            <div>
              <h4 class="text-sm font-bold text-blue-900">
                Tips sebelum membuat ticket
              </h4>

              <p class="mt-1 text-sm leading-relaxed text-blue-800">
                Pastikan kamu menjelaskan kendala secara detail.
                Sertakan screenshot jika diperlukan agar teknisi
                lebih mudah memahami permasalahan.
              </p>
            </div>
          </div>


          <div class="flex flex-col-reverse gap-3 border-t
            border-slate-100 pt-6 sm:flex-row
            sm:items-center sm:justify-start">

            <button
              type="button"
              phx-click="close-modal-learn-more"
              class="rounded-xl px-5 py-3 text-sm font-semibold
                     text-slate-600 hover:bg-slate-100 transition"
            >
              Tutup
            </button>
          </div>

        </div>
      </div>
    </div>
  <% end %>
  """
end

def modal_reject_mentoring(assigns) do
    ~H"""
      <%= if(@show_modal_reject_mentoring) do %>
        <div class="fixed inset-0 z-50 flex items-center justify-center bg-gray-950/40 backdrop-blur-[2px] p-10">
          <div
            class="relative w-full max-w-md rounded-lg bg-white p-3 shadow-2xl
                  dark:bg-gray-900"
          >
            <div class="flex gap-3 items-start px-4 py-4 border-b border-gray-200">
              <div class="w-fit h-fit bg-red-300 rounded-full p-2 shadow dark:border-white
              dark:text-white size-13 text-red-600">
                <.icon name="hero-trash-solid" class="size-10"/>
              </div>
              <div class="flex-1 flex- flex-col gap-1">
                <div class="flex w-full h-full items-center justify-start">
                  <span class="font-bold text-xl">
                    Tolak atau Batalkan Sesi Mentoring?
                  </span>
                </div>
                <div class="dark:text-white text-xs">
                  Anda akan membatalkan pengajuan sesi pendampingan ini,
                  <span class="font-semibold">
                    Tindakan ini tidak dapat dikembalikan.
                  </span>
                </div>

              </div>
            </div>

            <div class="flex items-center justify-end gap-2 mt-4 w-full">
              <button type="button" phx-click="close-modal-reject-mentoring" class="text-sm bg-gray-200 text-gray-900 rounded-md shadow-sm px-5 py-2
              border border-gray-400 hover:bg-gray-300 transition-colors">
                Cancel
              </button>
              <button type="button" phx-click="reject-mentoring"
                phx-value-id={@current_ticket_session.id}
                class="flex items-center gap-1 text-sm bg-red-500 text-white rounded-md shadow-sm px-5 py-2
                border border-red-500 hover:bg-red-600 transition-colors">
                <.icon name="hero-trash-solid" />
                Batalkan Sesi
              </button>
            </div>

            <button
              type="button"
              phx-click="close-modal-reject-mentoring"
              class="absolute shrink-0 rounded-md p-1 top-0 right-1 hover:bg-gray-100
                    dark:hover:bg-gray-800"
              >
                <.icon name="hero-x-mark" class="size-6 text-2xl" />
            </button>
          </div>
        </div>
      <% end %>
    """
  end


  def modal_add_link_meeting(assigns) do
    ~H"""
    <%= if @show_modal_add_link_meeting do %>
      <div
        class="fixed inset-0 z-50 flex items-center justify-center
        bg-gray-950/50 backdrop-blur-[2px] p-4 sm:p-6"
        phx-window-keydown="close-modal-add-link-meeting"
        phx-key="Escape"
      >
        <div
          class="relative w-full max-w-lg overflow-hidden rounded-xl
                border border-gray-200 bg-white shadow-2xl
                dark:border-gray-700 dark:bg-gray-900"
        >
          <div class="flex items-start gap-3 border-b border-gray-200
              px-5 py-4 dark:border-gray-700">

            <div class="flex size-12 shrink-0 items-center justify-center
                rounded-xl bg-blue-50 text-blue-600
                dark:bg-blue-950 dark:text-blue-400">
              <iconify-icon
                icon="solar:videocamera-record-bold-duotone"
                width="27"
                height="27"
              />
            </div>

            <div class="min-w-0 flex-1">
              <h3 class="text-lg font-bold text-gray-900 dark:text-white">
                Tambahkan Link Meeting
              </h3>

              <p class="mt-1 text-xs leading-relaxed text-gray-500
                  dark:text-gray-400">
                Masukkan informasi meeting agar mahasiswa dapat bergabung
                dalam sesi pendampingan secara online.
              </p>
            </div>

            <button
              type="button"
              phx-click="close-modal-add-link-meeting"
              class="rounded-lg p-1.5 text-gray-400 transition
                    hover:bg-gray-100 hover:text-gray-700
                    dark:hover:bg-gray-800 dark:hover:text-white"
            >
              <.icon name="hero-x-mark" class="size-5" />
            </button>
          </div>

          <div class="space-y-4 px-5 py-5">

            <div class="rounded-lg border border-blue-100 bg-blue-50/70
              dark:border-blue-900 dark:bg-blue-950/30 px-4 py-2">

              <div class="mb-3 flex items-center gap-2">
                <.icon name="hero-calendar-days"
                  class="size-4 text-blue-600 dark:text-blue-400" />

                <span class="text-sm font-semibold text-gray-800
                  dark:text-white">
                  Informasi Sesi Pendampingan
                </span>
              </div>

              <div class="grid grid-cols-2 gap-3">
                <div>
                  <p class="text-xs text-gray-500 dark:text-gray-400">
                    Tanggal
                  </p>
                  <p class="mt-1 text-sm font-medium text-gray-800
                    dark:text-gray-200">
                    <% {tanggal, bulan, tahun} =
                        HelperTask.convert_date_slice(@current_ticket_session.scheduled_at) %>
                    <span><%= tanggal %> <%= bulan %> <%= tahun %></span>
                  </p>
                </div>

                <div>
                  <p class="text-xs text-gray-500 dark:text-gray-400">
                    Waktu
                  </p>
                  <p class="mt-1 text-sm font-medium text-gray-800
                    ark:text-gray-200">
                    <%= HelperTask.convert_time_to_format_wib(@current_ticket_session.started_at) %>
                     -
                    <%= HelperTask.convert_time_to_format_wib(@current_ticket_session.ended_at) %>
                  </p>
                </div>
              </div>
            </div>

            <.form
              for={@meeting_form}
              id="meeting-link-form"
              phx-submit="save-link-meeting"
              class="space-y-4"
            >

              <div>
                <label class="mb-2 block text-sm font-semibold
                  text-gray-800 dark:text-gray-200">
                  Link Meeting
                  <span class="text-red-500">*</span>
                </label>

                <div class="relative">
                  <.icon
                    name="hero-link"
                    class="absolute left-3 top-1/2 size-4
                          -translate-y-1/2 text-gray-400"
                  />

                  <input
                    type="url"
                    name="meeting_url"
                    value={@meeting_form[:meeting_url] || ""}
                    placeholder="https://meet.google.com/xxx-xxxx-xxx"
                    required
                    class="w-full rounded-lg border border-gray-300
                          bg-white py-2.5 pl-10 pr-3 text-sm
                          text-gray-800 outline-none transition
                          placeholder:text-gray-400
                          focus:border-blue-500 focus:ring-2
                          focus:ring-blue-100
                          dark:border-gray-700 dark:bg-gray-800
                          dark:text-white dark:focus:ring-blue-900"
                  />
                </div>

                <p class="mt-1.5 text-xs text-gray-500 dark:text-gray-400">
                  Masukkan link Google Meet, Zoom, atau platform meeting lainnya.
                </p>
              </div>

              <div class="flex items-start gap-2 rounded-lg
                  bg-amber-50 px-3 py-2.5
                  dark:bg-amber-950/30">
                <.icon
                  name="hero-information-circle"
                  class="mt-0.5 size-4 shrink-0 text-amber-600"
                />

                <p class="text-xs leading-relaxed text-amber-800
                    dark:text-amber-300">
                  Pastikan link meeting dapat diakses oleh mahasiswa
                  sebelum menyimpan informasi ini.
                </p>
              </div>

              <div class="flex flex-col-reverse gap-2 border-t
                  border-gray-200 pt-4 sm:flex-row
                  sm:justify-end dark:border-gray-700">

                <button
                  type="button"
                  phx-click="close-modal-add-link-meeting"
                  class="rounded-lg border border-gray-300 px-4 py-2.5
                        text-sm font-medium text-gray-700
                        transition hover:bg-gray-100
                        dark:border-gray-700 dark:text-gray-300
                        dark:hover:bg-gray-800"
                >
                  Batal
                </button>

                <button
                  type="submit"
                  class="flex items-center justify-center gap-2
                        rounded-lg bg-blue-600 px-4 py-2.5
                        text-sm font-semibold text-white shadow-sm
                        transition hover:bg-blue-700
                        focus:ring-2 focus:ring-blue-500
                        focus:ring-offset-2"
                >
                  <.icon name="hero-link" class="size-4" />
                  Simpan Link Meeting
                </button>
              </div>

            </.form>
          </div>
        </div>
      </div>
    <% end %>
    """
  end


  def modal_all_ticket(assigns) do
    ~H"""
      <%= if @show_modal_all_ticket do %>

      <div class="fixed inset-0 z-50 flex items-center justify-center
        bg-gray-950/40 backdrop-blur-[2px]
        p-3 sm:p-5 lg:p-8">

        <div class="relative flex w-full max-w-2xl flex-col
                    min-h-[calc(100dvh-9rem)] sm:min-h-[85vh]
                    overflow-hidden rounded-2xl justify-between
                    bg-white shadow-2xl dark:bg-gray-900
                    border border-gray-100 dark:border-blue-900">
          <div class="w-full">
            <div class="flex shrink-0 items-center justify-between
                        border-b border-gray-100 dark:border-blue-900
                        px-4 py-4 sm:px-6 sm:py-5 lg:px-8">

              <div class="flex min-w-0 items-center gap-3">
                <div class="flex size-10 shrink-0 items-center justify-center
                            rounded-xl bg-blue-600 text-blue-50">
                  <.icon name="hero-ticket-solid"
                        class="size-8" />
                </div>

                <div class="min-w-0">
                  <h2 class="text-base font-bold text-gray-900 sm:text-lg dark:text-white">
                    Semua Ticket Anda
                  </h2>
                  <p class="mt-0.5 text-xs text-gray-500 sm:text-sm dark:text-gray-400">
                    Daftar semua ticket anda.
                  </p>
                </div>
              </div>

              <button
                type="button"
                phx-click="close-modal-all-ticket"
                class="ml-3 flex size-9 shrink-0 items-center justify-center
                      rounded-lg text-gray-400 transition
                      hover:bg-gray-100 hover:text-gray-700"
              >
                <.icon name="hero-x-mark" class="size-5" />
              </button>
            </div>

            <!-- Content -->

            <div class="flex flex-col divide-y divide-gray-100 dark:divide-gray-700">
              <%= for ticket <- @user_ticket do %>
                <div
                  class="group flex items-center gap-3 py-3 px-5 hover:bg-blue-50/40 transition rounded-lg cursor-pointer
                    dark:hover:bg-gray-700"
                  phx-click="show-ticket-detail"
                  phx-value-id={ticket.id}
                >

                  <div class={["size-11 shrink-0 rounded-xl flex items-center justify-center", Style.color_category_ticket(ticket.category_name)]}>

                    <%= case ticket.category_name do %>
                      <% "Hardware" -> %>
                        <iconify-icon icon="tabler:device-3d-camera" class="text-xl"></iconify-icon>

                      <% "Software" -> %>
                        <.icon name="hero-code-bracket-square" class="size-5"/>

                      <% "Network" -> %>
                        <iconify-icon icon="tabler:network" class="text-xl"></iconify-icon>

                      <% "SIAKAD" -> %>
                        <.icon name="hero-document-chart-bar" class="size-5"/>

                      <% _ -> %>
                        <iconify-icon icon="tabler:user-screen" class="size-5"></iconify-icon>
                    <% end %>

                  </div>

                  <div class="flex flex-col flex-1 min-w-0 gap-0.5">

                    <span class="text-[11px] text-blue-600 font-medium dark:text-blue-400">
                      {ticket.ticket_number}
                    </span>

                    <span class="text-xs font-semibold text-gray-800 truncate group-hover:text-blue-600 transition dark:text-gray-400
                      dark:group-hover:text-blue-400">
                      {String.capitalize(ticket.title)}
                    </span>

                  </div>

                  <div class="hidden sm:block min-w-22.5">
                    <span class="inline-flex items-center rounded-full bg-blue-50 text-blue-700 px-2.5 py-1 text-[10px] font-medium
                    ">
                      {String.capitalize(ticket.category_name)}
                    </span>
                  </div>

                  <div class="hidden md:block min-w-18.5 text-center">
                    <span class={[
                      "inline-flex items-center justify-center rounded-full px-2.5 py-1 text-[10px] font-semibold",
                      Style.color_priority(ticket.priority)
                    ]}>
                      <%= case ticket.priority do %>
                        <% "high" -> %> Tinggi
                        <% "medium" -> %> Sedang
                        <% "low" -> %> Rendah
                        <% "urgent" -> %> Penting
                        <% _ -> %> -
                      <% end %>
                    </span>
                  </div>

                  <div class="hidden sm:block min-w-23.5">
                    <span class={[
                      "inline-flex items-center gap-1 rounded-full px-2.5 py-1 text-[10px] font-semibold",
                        Style.color_status(ticket.status)
                    ]}>
                      <.icon
                        name={Style.icon_status(ticket.status)
                        }
                        class="size-3"
                      />

                      <%= case ticket.status do %>
                        <% "open" -> %> Open
                        <% "on_progress" -> %> Diproses
                        <% "done" -> %> Selesai
                        <% _ -> %> -
                      <% end %>
                    </span>
                  </div>

                  <% {tanggal, jam} = HelperTask.convert_utc_datetime(ticket.inserted_at) %>
                  <div class="hidden lg:flex flex-col min-w-18.5 text-right">
                    <span class="text-[10px] font-medium text-gray-600 dark:text-white">
                      <%= tanggal %>
                    </span>
                    <span class="text-[10px] text-gray-400">
                      <%= jam %> WIB
                    </span>
                  </div>

                  <.icon
                    name="hero-chevron-right"
                    class="size-4 shrink-0 text-gray-300 group-hover:text-blue-500 transition"
                  />

                </div>
              <% end %>

              <%= if Enum.empty?(@user_ticket) do %>
                <div class="flex flex-col items-center justify-center py-10 gap-2">
                  <div class="size-12 rounded-full bg-gray-50 flex items-center justify-center">
                    <.icon name="hero-ticket" class="size-6 text-gray-300"/>
                  </div>
                  <span class="text-xs font-semibold text-gray-600">
                    Belum ada tiket
                  </span>
                  <span class="text-[11px] text-gray-400">
                    Tiket yang Anda buat akan muncul di sini.
                  </span>
                </div>
              <% end %>

            </div>
          </div>

          <!-- Footer -->
          <div class="flex shrink-0 items-center justify-end
            border-t border-gray-100 dark:bg-gray-900 dark:border-blue-900
            bg-white px-4 py-3 sm:px-6 sm:py-4 lg:px-8">
            <div class="flex w-full flex-col gap-3
            bg-white p-4 items-start lg:items-center lg:flex-row lg:justify-between dark:bg-gray-900">

              <!-- Showing Information -->
              <p class="text-xs sm:text-sm text-gray-500 dark:text-gray-400 whitespace-nowrap">
                Showing
                <span class="font-semibold text-gray-800 dark:text-white">
                  <%= if @count_ticket == 0 do %>
                    0
                  <% else %>
                    <%= (@page - 1) * @per_page + 1 %>-<%= min(@per_page * @page, @count_ticket) %>
                  <% end %>
                </span>
                of
                <span class="font-semibold text-gray-800 dark:text-white">
                  <%= @count_ticket %>
                </span>
                aktivitas
              </p>

              <div class="flex items-center gap-1.5">

                <button
                  type="button"
                  phx-click="change-page"
                  phx-value-page={@page - 1}
                  disabled={@page == 1}
                  class="flex size-8 items-center justify-center rounded-lg
                        border border-gray-200 text-gray-500
                        hover:bg-gray-100 disabled:cursor-not-allowed
                        disabled:opacity-40 dark:border-gray-700
                        dark:text-gray-400 dark:hover:bg-gray-800"
                >
                  <.icon name="hero-chevron-left" class="size-4"/>
                </button>

                <%= for page <- HelperTask.pagination_pages(@page, @count_pages) do %>
                  <button
                    type="button"
                    phx-click="change-page"
                    phx-value-page={page}
                    class={[
                      "flex size-8 items-center justify-center rounded-lg",
                      "border text-xs font-medium transition",
                      if(page == @page,
                        do: "border-blue-600 bg-blue-600 text-white",
                        else: "border-gray-200 bg-white text-gray-600 hover:bg-gray-100 dark:border-gray-700 dark:bg-gray-900 dark:text-gray-400 dark:hover:bg-gray-800"
                      )
                    ]}
                  >
                    <%= page %>
                  </button>
                <% end %>

                <button
                  type="button"
                  phx-click="change-page"
                  phx-value-page={@page + 1}
                  disabled={@page >= @count_pages or @count_pages == 0}
                  class="flex size-8 items-center justify-center rounded-lg
                        border border-gray-200 text-gray-500
                        hover:bg-gray-100 disabled:cursor-not-allowed
                        disabled:opacity-40 dark:border-gray-700
                        dark:text-gray-400 dark:hover:bg-gray-800"
                >
                  <.icon name="hero-chevron-right" class="size-4"/>
                </button>

              </div>
            </div>


            <button
              type="button"
              phx-click="close-modal-all-ticket"
              class="rounded-xl bg-blue-600 px-5 py-2.5
                    text-sm font-semibold text-white
                    transition hover:bg-blue-700
                    focus:outline-none focus:ring-4 focus:ring-blue-100"
            >
              Tutup
            </button>
          </div>

        </div>
      </div>
    <% end %>
    """
  end


  def modal_all_session_ticket(assigns) do
    ~H"""
    <%= if @show_modal_all_session_ticket do %>
      <div class="fixed inset-0 z-50 flex items-center justify-center
        bg-gray-950/40 backdrop-blur-[2px] p-3 sm:p-5">

        <div class="relative flex flex-col w-full max-w-3xl
          max-h-[90dvh] overflow-hidden rounded-2xl
          bg-white shadow-2xl border border-gray-100
          dark:bg-gray-900 dark:border-blue-900">

          <div class="flex shrink-0 items-center justify-between
            border-b border-gray-100 dark:border-gray-700
            px-4 py-4 sm:px-6">

            <div class="flex min-w-0 items-center gap-3">
              <div class="flex size-11 shrink-0 items-center justify-center
                rounded-xl bg-blue-50 text-blue-600 dark:bg-blue-950 dark:text-white">
                <.icon name="hero-calendar-days-solid" class="size-6"/>
              </div>

              <div class="min-w-0">
                <h2 class="text-sm sm:text-lg font-bold
                  text-gray-900 dark:text-white">
                  Riwayat Sesi Pendampingan
                </h2>

                <p class="mt-0.5 text-[11px] sm:text-xs
                  text-gray-500 dark:text-gray-400">
                  Seluruh sesi pendampingan yang pernah dilakukan.
                </p>
              </div>
            </div>

            <button
              type="button"
              phx-click="close-modal-all-session-ticket"
              class="ml-2 flex size-9 shrink-0 items-center justify-center
                rounded-lg text-gray-400 hover:bg-gray-100
                hover:text-gray-800 dark:hover:bg-gray-700"
            >
              <.icon name="hero-x-mark" class="size-5"/>
            </button>
          </div>

          <div class="shrink-0 px-4 pt-4 sm:px-6">
            <div class="flex flex-col sm:flex-row sm:items-center lg:items-start
              justify-between gap-3 rounded-xl
              border border-blue-100 bg-blue-50/70
              dark:bg-blue-950/30 dark:border-blue-900
              px-4 py-3">

              <div class="min-w-0">
                <span class="text-[10px] font-semibold
                  tracking-wider text-blue-600 dark:text-white">
                  RIWAYAT PENDAMPINGAN TICKET
                </span>
              </div>

              <div class="flex items-center gap-2 shrink-0">
                <div class="flex size-9 items-center justify-center
                  rounded-lg bg-white text-blue-600 dark:bg-gray-800">
                  <.icon name="hero-clipboard-document-list" class="size-5"/>
                </div>

                <div class="flex flex-col">
                  <span class="text-lg font-bold text-gray-900 dark:text-white">
                    <%= @count_session %>
                  </span>
                  <span class="text-[10px] text-gray-500 dark:text-gray-400">
                    Total Sesi
                  </span>
                </div>
              </div>
            </div>
          </div>

          <div class="flex-1 min-h-0 overflow-y-auto px-4 py-4 sm:px-6">

            <%= if Enum.empty?(@user_session) do %>
              <div class="flex flex-col items-center justify-center
                min-h-64 gap-3 text-center">

                <div class="flex size-16 items-center justify-center
                  rounded-full bg-gray-100 dark:bg-gray-800">
                  <.icon name="hero-calendar-days"
                    class="size-8 text-gray-400"/>
                </div>

                <div>
                  <h3 class="text-sm font-semibold text-gray-700
                    dark:text-gray-200">
                    Belum Ada Sesi Pendampingan
                  </h3>

                  <p class="mt-1 text-xs text-gray-400 max-w-xs">
                    Sesi pendampingan yang pernah dilakukan pada ticket
                    ini akan ditampilkan di sini.
                  </p>
                </div>
              </div>

            <% else %>

              <div class="relative flex flex-col gap-4">

                <%= for {session, index} <- Enum.with_index(@user_session, 1) do %>

                  <% {tanggal, bulan, tahun} =
                    HelperTask.convert_date_slice(session.scheduled_at) %>

                  <% {created_date, created_time} =
                    HelperTask.convert_utc_datetime(session.inserted_at) %>

                  <div class="relative flex gap-3 sm:gap-4">

                    <div class="relative flex flex-col items-center shrink-0">

                      <div class={[
                        "relative z-10 flex size-9 sm:size-10 items-center justify-center rounded-full border-4 border-white dark:border-gray-900",
                          Style.color_status_monitoring(session.status)
                      ]}>
                        <%= if session.status == "resolved" do %>
                          <.icon name="hero-check" class="size-4"/>
                        <% else %>
                          <span class="text-xs font-bold">
                            <%= index %>
                          </span>
                        <% end %>
                      </div>

                      <div class="absolute top-9 bottom-4.5
                        w-0.5 bg-blue-100 dark:bg-gray-700">
                      </div>
                    </div>

                    <div
                      class="group flex-1 min-w-0 rounded-xl
                        border border-gray-200 bg-white
                        hover:border-blue-200 hover:shadow-md
                        transition-all dark:bg-gray-800
                        dark:border-gray-700 dark:hover:border-blue-800
                        overflow-hidden cursor-pointer"
                      phx-click="show-session-detail"
                      phx-value-id={session.ticket_id}
                    >

                      <div class="flex flex-col gap-3 p-3 sm:p-4">

                        <div class="flex items-start justify-between gap-2">

                          <div class="min-w-0 flex-1">

                            <div class="flex items-center flex-wrap gap-2 mb-1">
                              <span class="text-[10px] font-semibold
                                uppercase tracking-wider text-blue-600">
                                #<%= session.ticket_number %>
                              </span>

                              <span class="text-[10px] text-gray-400">
                                •
                                <%= created_date %>
                              </span>
                            </div>

                            <h3 class="text-xs sm:text-sm font-bold
                              text-gray-800 dark:text-white">
                              Sesi Pendampingan
                            </h3>

                            <p class="text-[11px] sm:text-xs text-gray-500
                              dark:text-gray-400 mt-1">
                              <%= if session.method == "onsite" do %>
                                Pendampingan secara langsung
                              <% else %>
                                Pendampingan secara daring
                              <% end %>
                            </p>
                          </div>

                          <span class={[
                            "inline-flex items-center gap-1 rounded-full px-2 py-1 text-[9px] sm:text-[10px] font-semibold whitespace-nowrap shrink-0",
                            Style.color_status_monitoring(session.status)
                          ]}>
                            <%= case session.status do %>
                              <% "requested" -> %>
                                <.icon name="hero-clock" class="size-3"/>
                                Menunggu
                              <% "scheduled" -> %>
                                <.icon name="hero-calendar" class="size-3"/>
                                Terjadwal
                              <% "resolved" -> %>
                                <.icon name="hero-check-circle" class="size-3"/>
                                Selesai
                              <% _ -> %>
                                Tidak diketahui
                            <% end %>
                          </span>
                        </div>

                        <div class="grid grid-cols-1 sm:grid-cols-2
                          gap-3 rounded-lg bg-gray-50
                          dark:bg-gray-900 p-3">

                          <div class="flex items-center gap-2 min-w-0">
                            <div class="flex size-8 shrink-0 items-center
                              justify-center rounded-lg bg-blue-100
                              text-blue-600 dark:bg-blue-950">
                              <.icon name="hero-calendar-days" class="size-4"/>
                            </div>

                            <div class="flex flex-col min-w-0">
                              <span class="text-[10px] text-gray-400">
                                Tanggal Pendampingan
                              </span>

                              <span class="text-xs font-semibold
                                text-gray-700 dark:text-gray-200">
                                <%= tanggal %> <%= bulan %> <%= tahun %>
                              </span>
                            </div>
                          </div>

                          <div class="flex items-center gap-2 min-w-0">
                            <div class="flex size-8 shrink-0 items-center
                              justify-center rounded-lg bg-blue-100
                              text-blue-600 dark:bg-blue-950">
                              <.icon name="hero-clock" class="size-4"/>
                            </div>

                            <div class="flex flex-col min-w-0">
                              <span class="text-[10px] text-gray-400">
                                Waktu Pendampingan
                              </span>

                              <span class="text-xs font-semibold
                                text-gray-700 dark:text-gray-200">
                                <%= HelperTask.convert_time_to_format_wib(session.started_at) %>
                                -
                                <%= HelperTask.convert_time_to_format_wib(session.ended_at) %>
                                WIB
                              </span>
                            </div>
                          </div>

                          <div class="flex items-center gap-2 min-w-0">
                            <div class="flex size-8 shrink-0 items-center
                              justify-center rounded-lg bg-blue-100
                              text-blue-600 dark:bg-blue-950">
                              <.icon name="hero-map-pin" class="size-4"/>
                            </div>

                            <div class="flex flex-col min-w-0">
                              <span class="text-[10px] text-gray-400">
                                Metode & Lokasi
                              </span>

                              <span class="text-xs font-semibold
                                text-gray-700 dark:text-gray-200 truncate">
                                <%= String.upcase(session.method || "-") %>
                                -
                                <%= session.location || "-" %>
                              </span>
                            </div>
                          </div>

                          <div class="flex items-center gap-2 min-w-0">
                            <div class="flex size-8 shrink-0 items-center
                              justify-center rounded-lg bg-blue-100
                              text-blue-600 dark:bg-blue-950">
                              <.icon name="hero-user" class="size-4"/>
                            </div>

                            <div class="flex flex-col min-w-0">
                              <span class="text-[10px] text-gray-400">
                                Teknisi Pendamping
                              </span>

                              <span class="text-xs font-semibold
                                text-gray-700 dark:text-gray-200 truncate">
                                <%= session.name_technician || "Belum ditentukan" %>
                              </span>
                            </div>
                          </div>

                        </div>

                        <div class="flex items-center justify-between gap-2">

                          <span class="text-[10px] text-gray-400">
                            Dibuat pukul <%= created_time %> WIB
                          </span>

                          <span class="inline-flex items-center gap-1
                            text-[10px] font-semibold text-blue-600
                            group-hover:text-blue-700">
                            Lihat Detail
                            <.icon name="hero-arrow-right"
                              class="size-3 transition-transform
                              group-hover:translate-x-1"/>
                          </span>

                        </div>

                      </div>
                    </div>
                  </div>

                <% end %>
              </div>
            <% end %>
          </div>

          <div class="shrink-0 flex flex-col sm:flex-row
            items-center justify-between gap-3
            border-t border-gray-100 bg-white
            dark:bg-gray-900 dark:border-gray-700
            px-4 py-3 sm:px-6">

            <p class="text-[11px] sm:text-xs text-gray-500
              dark:text-gray-400">
              Menampilkan
              <span class="font-semibold text-gray-800 dark:text-white">
                <%= if @count_session == 0 do %>
                  0
                <% else %>
                  <%= (@page - 1) * @per_page + 1 %>-<%= min(@per_page * @page, @count_session) %>
                <% end %>
              </span>
              dari
              <span class="font-semibold text-gray-800 dark:text-white">
                <%= @count_session %>
              </span>
              sesi pendampingan
            </p>

            <div class="flex items-center gap-1.5">

              <button
                type="button"
                phx-click="change-page-session"
                phx-value-page={@page - 1}
                disabled={@page <= 1}
                class="flex size-8 items-center justify-center
                  rounded-lg border border-gray-200 text-gray-500
                  hover:bg-gray-100 disabled:opacity-40
                  dark:border-gray-700 dark:hover:bg-gray-800"
              >
                <.icon name="hero-chevron-left" class="size-4"/>
              </button>

              <%= for page <- HelperTask.pagination_pages(@page, @count_pages) do %>
                <button
                  type="button"
                  phx-click="change-page-session"
                  phx-value-page={page}
                  class={[
                    "flex size-8 items-center justify-center rounded-lg",
                    "border text-xs font-medium transition",
                    if(page == @page,
                      do: "border-blue-600 bg-blue-600 text-white",
                      else: "border-gray-200 text-gray-600 hover:bg-gray-100 dark:border-gray-700 dark:text-gray-400 dark:hover:bg-gray-800"
                    )
                  ]}
                >
                  <%= page %>
                </button>
              <% end %>

              <button
                type="button"
                phx-click="change-page-session"
                phx-value-page={@page + 1}
                disabled={@page >= @count_pages or @count_pages == 0}
                class="flex size-8 items-center justify-center
                  rounded-lg border border-gray-200 text-gray-500
                  hover:bg-gray-100 disabled:opacity-40
                  dark:border-gray-700 dark:hover:bg-gray-800"
              >
                <.icon name="hero-chevron-right" class="size-4"/>
              </button>

            </div>

            <button
              type="button"
              phx-click="close-modal-all-session-ticket"
              class="w-full sm:w-auto rounded-lg bg-gray-500
                px-5 py-2 text-xs sm:text-sm font-semibold
                text-white transition hover:bg-gray-600"
            >
              Tutup
            </button>
          </div>

        </div>
      </div>
    <% end %>
    """
  end


  def modal_edit_profile_user(assigns) do
    ~H"""
    <%= if @show_modal_edit_profile do %>
      <div
        id="modal-edit-profile-overlay"
        class="fixed inset-0 z-100 flex items-center justify-center bg-gray-950/40 p-4 backdrop-blur-[2px]"
      >
        <div
          id="modal-edit-profile-content"
          phx-click-away="close_modal_edit_profile"
          class="relative w-full max-w-lg overflow-hidden rounded-xl border border-gray-200 bg-white shadow-2xl dark:border-gray-700 dark:bg-gray-900"
        >
          <div class="flex items-center justify-between border-b border-gray-200 px-5 py-4 dark:border-gray-700">
            <div class="flex items-center gap-3">
              <div class="flex size-10 items-center justify-center rounded-lg bg-blue-50 text-blue-600 dark:bg-blue-950 dark:text-blue-400">
                <.icon name="hero-user-circle" class="size-5"/>
              </div>
              <div>
                <h2 class="text-base font-semibold text-gray-900 dark:text-white">
                  Edit Profil
                </h2>
                <p class="mt-1 text-xs text-gray-500 dark:text-gray-400">
                  Perbarui informasi akun dan kontak Anda.
                </p>
              </div>
            </div>

            <button
              type="button"
              phx-click="close_modal_edit_profile"
              class="rounded-lg p-2 text-gray-400 transition hover:bg-gray-100 hover:text-gray-700 dark:hover:bg-gray-800 dark:hover:text-white"
            >
              <.icon name="hero-x-mark" class="size-5"/>
            </button>
          </div>

          <.form
            for={@profile_form}
            id="edit-profile-form"
            phx-submit="update-profile"
            class="space-y-5 p-5"
          >
            <div>
              <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                Nama Lengkap
              </label>
              <.input
                field={@profile_form[:name]}
                type="text"
                placeholder="Masukkan nama lengkap"
                class="w-full rounded-md border border-gray-300 bg-white px-3 py-2 text-sm text-gray-800 shadow-sm outline-none transition placeholder:text-gray-400 focus:border-blue-500 focus:ring-2 focus:ring-blue-500/20 dark:border-gray-700 dark:bg-gray-950 dark:text-gray-200 dark:placeholder:text-gray-500 dark:focus:border-blue-500"
              />
            </div>

            <div>
              <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                Email
              </label>
              <.input
                field={@profile_form[:email]}
                type="email"
                disabled
                class="w-full rounded-md border border-gray-300 bg-gray-100 px-3 py-2 text-sm text-gray-500 shadow-sm outline-none dark:border-gray-700 dark:bg-gray-800 dark:text-gray-400"
              />
              <p class="mt-1.5 text-[11px] text-gray-500 dark:text-gray-400">
                Email digunakan sebagai identitas akun dan tidak dapat diubah.
              </p>
            </div>

            <%= if @current_user.student_profile do %>
              <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">
                <div>
                  <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                    NIM
                  </label>
                  <.input
                    field={@profile_form[:nim]}
                    type="text"
                    class="w-full rounded-md border border-gray-300 bg-white px-3 py-2 text-sm text-gray-800 shadow-sm outline-none transition focus:border-blue-500 focus:ring-2 focus:ring-blue-500/20 dark:border-gray-700 dark:bg-gray-950 dark:text-gray-200 dark:focus:border-blue-500"
                  />
                </div>

                <div>
                  <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                    Tahun Akademik
                  </label>
                  <.input
                    field={@profile_form[:academic_year]}
                    type="text"
                    class="w-full rounded-md border border-gray-300 bg-white px-3 py-2 text-sm text-gray-800 shadow-sm outline-none transition focus:border-blue-500 focus:ring-2 focus:ring-blue-500/20 dark:border-gray-700 dark:bg-gray-950 dark:text-gray-200 dark:focus:border-blue-500"
                  />
                </div>

                <div class="sm:col-span-2">
                  <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                    Fakultas
                  </label>
                  <.input
                    field={@profile_form[:faculty]}
                    type="text"
                    class="w-full rounded-md border border-gray-300 bg-white px-3 py-2 text-sm text-gray-800 shadow-sm outline-none transition focus:border-blue-500 focus:ring-2 focus:ring-blue-500/20 dark:border-gray-700 dark:bg-gray-950 dark:text-gray-200 dark:focus:border-blue-500"
                  />
                </div>

                <div class="sm:col-span-2">
                  <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                    Program Studi
                  </label>
                  <.input
                    field={@profile_form[:study_program]}
                    type="text"
                    class="w-full rounded-md border border-gray-300 bg-white px-3 py-2 text-sm text-gray-800 shadow-sm outline-none transition focus:border-blue-500 focus:ring-2 focus:ring-blue-500/20 dark:border-gray-700 dark:bg-gray-950 dark:text-gray-200 dark:focus:border-blue-500"
                  />
                </div>
              </div>
            <% end %>

            <div>
              <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                Nomor Telepon
              </label>
              <.input
                field={@profile_form[:phone]}
                type="tel"
                placeholder="Contoh: 08xxxxxxxxxx"
                class="w-full rounded-md border border-gray-300 bg-white px-3 py-2 text-sm text-gray-800 shadow-sm outline-none transition placeholder:text-gray-400 focus:border-blue-500 focus:ring-2 focus:ring-blue-500/20 dark:border-gray-700 dark:bg-gray-950 dark:text-gray-200 dark:placeholder:text-gray-500 dark:focus:border-blue-500"
              />
            </div>

            <!-- Footer -->
            <div class="flex items-center justify-end gap-2 border-t border-gray-100 pt-4 dark:border-gray-700">
              <button
                type="button"
                phx-click="close_modal_edit_profile"
                class="rounded-lg border border-gray-300 px-4 py-2 text-xs font-medium text-gray-600 transition hover:bg-gray-50 dark:border-gray-600 dark:text-gray-300 dark:hover:bg-gray-800"
              >
                Batal
              </button>

              <button
                type="submit"
                class="inline-flex items-center gap-2 rounded-lg bg-blue-600 px-4 py-2 text-xs font-medium text-white transition hover:bg-blue-700"
              >
                <.icon name="hero-check" class="size-4"/>
                Simpan Perubahan
              </button>
            </div>
          </.form>
        </div>
      </div>
    <% end %>
    """
  end


  def modal_edit_profile_technician(assigns) do
    ~H"""
    <%= if @show_modal_edit_profile do %>
      <div
        class="fixed inset-0 z-100 flex items-center justify-center
          bg-black/50 p-4 backdrop-blur-[2px]"
      >
        <div
          class="w-full max-w-2xl overflow-hidden rounded-xl border
            border-gray-200 bg-white shadow-2xl
            dark:border-gray-700 dark:bg-gray-950"
        >

          <div class="flex items-center justify-between border-b
            border-gray-100 px-5 py-4 dark:border-gray-800">

            <div class="flex items-center gap-3">
              <div class="flex size-10 items-center justify-center
                rounded-lg bg-blue-50 text-blue-600
                dark:bg-blue-950 dark:text-blue-400">
                <.icon name="hero-user-circle" class="size-5"/>
              </div>

              <div>
                <h3 class="text-sm font-semibold text-gray-900
                  dark:text-gray-100">
                  Edit Profil Teknisi
                </h3>

                <p class="mt-0.5 text-[11px] text-gray-500 dark:text-gray-400">
                  Perbarui informasi akun dan identitas staf
                </p>
              </div>
            </div>

            <button
              type="button"
              phx-click="close_modal_edit_profile"
              class="flex size-8 items-center justify-center rounded-lg
                text-gray-400 transition hover:bg-gray-100
                hover:text-gray-700 dark:hover:bg-gray-800
                dark:hover:text-gray-200"
            >
              <.icon name="hero-x-mark" class="size-5"/>
            </button>
          </div>

          <.form
            for={@profile_form}
            id="technician-profile-form"
            phx-submit="update-profile"
          >
            <div class="max-h-[70vh] space-y-5 overflow-y-auto p-5">
              <div>
                <div class="mb-3">
                  <h4 class="text-xs font-semibold text-gray-800
                    dark:text-gray-200">
                    Informasi Akun
                  </h4>

                  <p class="mt-1 text-[11px] text-gray-500 dark:text-gray-400">
                    Informasi dasar akun teknisi
                  </p>
                </div>

                <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">

                  <div class="sm:col-span-2">
                    <.input
                      field={@profile_form[:name]}
                      type="text"
                      label="Nama Lengkap"
                      placeholder="Masukkan nama lengkap"
                      required
                    />
                  </div>

                  <div class="sm:col-span-2">
                    <label class="mb-1.5 block text-xs font-medium
                      text-gray-700 dark:text-gray-300">
                      Email
                    </label>

                    <input
                      type="email"
                      value={@current_user.email}
                      readonly
                      class="block w-full rounded-lg border border-gray-200
                        bg-gray-100 px-3 py-2.5 text-xs text-gray-500
                        outline-none dark:border-gray-700
                        dark:bg-gray-900 dark:text-gray-400"
                    />

                    <p class="mt-1 text-[10px] text-gray-400">
                      Email akun tidak dapat diubah melalui halaman profil.
                    </p>
                  </div>

                </div>
              </div>

              <div class="border-t border-gray-100 dark:border-gray-800"></div>
              <div>
                <div class="mb-3">
                  <h4 class="text-xs font-semibold text-gray-800
                    dark:text-gray-200">
                    Informasi Staf
                  </h4>

                  <p class="mt-1 text-[11px] text-gray-500 dark:text-gray-400">
                    Identitas dan informasi pekerjaan teknisi
                  </p>
                </div>

                <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">

                  <.input
                    field={@profile_form[:nip]}
                    type="text"
                    label="NIP (Jika memiliki)"
                    placeholder="Masukkan NIP"
                  />

                  <.input
                    field={@profile_form[:position]}
                    type="text"
                    label="Jabatan"
                    placeholder="Masukkan jabatan"
                  />

                  <.input
                    field={@profile_form[:department]}
                    type="text"
                    label="Departemen"
                    placeholder="Masukkan departemen"
                  />

                  <div class="sm:col-span-2">
                    <.input
                      field={@profile_form[:phone]}
                      type="number"
                      label="Nomor HP"
                      placeholder="Contoh: 08xxxxxxxxxx"
                    />
                  </div>

                </div>
              </div>

              <div class="rounded-lg border border-blue-100 bg-blue-50/70
                p-3 dark:border-blue-900/50 dark:bg-blue-950/30">
                <div class="flex items-start gap-2">
                  <.icon name="hero-information-circle"
                    class="mt-0.5 size-4 shrink-0 text-blue-600
                      dark:text-blue-400"/>

                  <p class="text-[11px] leading-relaxed text-blue-700
                    dark:text-blue-300">
                    Divisi teknis dan keahlian dikelola melalui pengaturan
                    teknisi dan tidak diubah dari formulir profil ini.
                  </p>
                </div>
              </div>

            </div>

            <div class="flex flex-col-reverse gap-2 border-t
              border-gray-100 bg-gray-50/70 px-5 py-4
              dark:border-gray-800 dark:bg-gray-900/50
              sm:flex-row sm:justify-end">

              <button
                type="button"
                phx-click="close_modal_edit_profile"
                class="rounded-lg border border-gray-200 px-4 py-2.5
                  text-xs font-medium text-gray-600 transition
                  hover:bg-gray-100 dark:border-gray-700
                  dark:text-gray-300 dark:hover:bg-gray-800"
              >
                Batal
              </button>

              <button
                type="submit"
                class="inline-flex items-center justify-center gap-2
                  rounded-lg bg-blue-600 px-4 py-2.5 text-xs
                  font-medium text-white transition
                  hover:bg-blue-700"
              >
                <.icon name="hero-check" class="size-4"/>
                Simpan Perubahan
              </button>

            </div>
          </.form>
        </div>
      </div>
    <% end %>
    """
  end

  def modal_edit_profile_admin(assigns) do
    ~H"""
    <%= if @show_modal_edit_profile do %>
      <div class="fixed inset-0 z-100 flex items-center justify-center
        bg-black/50 p-4 backdrop-blur-[2px]">

        <div class="w-full max-w-lg overflow-hidden rounded-xl border
          border-gray-200 bg-white shadow-2xl
          dark:border-gray-700 dark:bg-gray-950">

          <div class="flex items-center justify-between border-b
            border-gray-100 px-5 py-4 dark:border-gray-800">

            <div class="flex items-center gap-3">
              <div class="flex size-10 items-center justify-center
                rounded-lg bg-blue-50 text-blue-600
                dark:bg-blue-950 dark:text-blue-400">
                <.icon name="hero-user-circle" class="size-5"/>
              </div>

              <div>
                <h3 class="text-sm font-semibold text-gray-900
                  dark:text-gray-100">
                  Edit Profil Administrator
                </h3>

                <p class="mt-0.5 text-[11px] text-gray-500 dark:text-gray-400">
                  Perbarui informasi akun administrator.
                </p>
              </div>
            </div>

            <button
              type="button"
              phx-click="close_modal_edit_profile"
              class="flex size-8 items-center justify-center rounded-lg
                text-gray-400 transition hover:bg-gray-100
                hover:text-gray-700 dark:hover:bg-gray-800
                dark:hover:text-gray-200">
              <.icon name="hero-x-mark" class="size-5"/>
            </button>
          </div>

          <.form
            for={@profile_form}
            id="admin-profile-form"
            phx-change="validate-profile"
            phx-submit="save-profile"
          >
            <div class="space-y-5 p-5">

              <div>
                <div class="mb-3">
                  <h4 class="text-xs font-semibold text-gray-800
                    dark:text-gray-200">
                    Informasi Akun
                  </h4>

                  <p class="mt-1 text-[11px] text-gray-500 dark:text-gray-400">
                    Informasi dasar akun administrator.
                  </p>
                </div>

                <div class="space-y-4">

                  <.input
                    field={@profile_form[:name]}
                    type="text"
                    label="Nama Lengkap"
                    placeholder="Masukkan nama lengkap"
                    required
                  />

                  <div>
                    <label class="mb-1.5 block text-xs font-medium
                      text-gray-700 dark:text-gray-300">
                      Email
                    </label>

                    <input
                      type="email"
                      value={@current_user.email}
                      readonly
                      class="block w-full rounded-lg border border-gray-200
                        bg-gray-100 px-3 py-2.5 text-xs text-gray-500
                        outline-none dark:border-gray-700
                        dark:bg-gray-900 dark:text-gray-400"
                    />

                    <p class="mt-1 text-[10px] text-gray-400">
                      Email akun tidak dapat diubah melalui halaman profil.
                    </p>
                  </div>

                </div>
              </div>

              <div class="rounded-lg border border-blue-100 bg-blue-50/70
                p-3 dark:border-blue-900/50 dark:bg-blue-950/30">

                <div class="flex items-start gap-2">
                  <.icon
                    name="hero-information-circle"
                    class="mt-0.5 size-4 shrink-0 text-blue-600
                      dark:text-blue-400"
                  />

                  <p class="text-[11px] leading-relaxed text-blue-700
                    dark:text-blue-300">
                    Perubahan nama akan digunakan sebagai identitas
                    administrator pada sistem Helpdesk PTIK.
                  </p>
                </div>
              </div>

            </div>

            <div class="flex flex-col-reverse gap-2 border-t
              border-gray-100 bg-gray-50/70 px-5 py-4
              dark:border-gray-800 dark:bg-gray-900/50
              sm:flex-row sm:justify-end">

              <button
                type="button"
                phx-click="close_modal_edit_profile"
                class="rounded-lg border border-gray-200 px-4 py-2.5
                  text-xs font-medium text-gray-600 transition
                  hover:bg-gray-100 dark:border-gray-700
                  dark:text-gray-300 dark:hover:bg-gray-800">
                Batal
              </button>

              <button
                type="submit"
                class="inline-flex items-center justify-center gap-2
                  rounded-lg bg-blue-600 px-4 py-2.5 text-xs
                  font-medium text-white transition hover:bg-blue-700">
                <.icon name="hero-check" class="size-4"/>
                Simpan Perubahan
              </button>

            </div>
          </.form>
        </div>
      </div>
    <% end %>
    """
  end

  def modal_delete_ticket(assigns) do
    ~H"""
      <%= if @show_modal_delete_ticket do %>
        <div
          class="fixed inset-0 z-100 flex items-center justify-center bg-gray-950/50 px-4 py-6 backdrop-blur-[2px]"
          phx-click="close-delete-modal"
        >
          <div
            class="w-full max-w-md overflow-hidden rounded-xl border border-gray-200 bg-white shadow-2xl dark:border-gray-800 dark:bg-gray-900"
            phx-click-away="close-delete-modal-ticket"
            phx-click="stop-propagation"
          >

            <div class="flex items-center gap-3 border-b border-gray-100 px-5 py-4 dark:border-gray-800">
              <div class="flex size-10 shrink-0 items-center justify-center rounded-full bg-red-50 dark:bg-red-500/10">
                <.icon name="hero-trash-solid" class="size-5 text-red-600 dark:text-red-400" />
              </div>

              <div class="min-w-0 flex-1">
                <h3 class="text-sm font-semibold text-gray-900 dark:text-white">
                  Hapus Tiket
                </h3>
                <p class="mt-0.5 text-xs text-gray-500 dark:text-gray-400">
                  Konfirmasi penghapusan tiket
                </p>
              </div>

              <button
                type="button"
                phx-click="close-delete-modal-ticket"
                class="rounded-lg p-1.5 text-gray-400 transition hover:bg-gray-100 hover:text-gray-700 dark:hover:bg-gray-800"
              >
                <.icon name="hero-x-mark" class="size-5" />
              </button>
            </div>

            <div class="px-5 py-5">

              <p class="text-sm leading-relaxed text-gray-600 dark:text-gray-300">
                Apakah kamu yakin ingin menghapus tiket ini? Data tiket yang dihapus
                tidak dapat dikembalikan.
              </p>

              <div class="mt-4 rounded-lg border border-gray-200 bg-gray-50 p-3 dark:border-gray-700 dark:bg-gray-800/60">
                <div class="flex items-start justify-between gap-3">
                  <div class="min-w-0">
                    <p class="text-[11px] font-medium uppercase tracking-wide text-gray-400">
                      Nomor Tiket
                    </p>
                    <p class="mt-1 text-sm font-semibold text-gray-800 dark:text-gray-100">
                      {@ticket.ticket_number}
                    </p>
                  </div>

                  <span class="shrink-0 rounded-md bg-red-50 px-2 py-1 text-[10px] font-semibold text-red-600 dark:bg-red-500/10 dark:text-red-400">
                    Akan Dihapus
                  </span>
                </div>

                <div class="mt-3 border-t border-gray-200 pt-3 dark:border-gray-700">
                  <p class="text-[11px] font-medium uppercase tracking-wide text-gray-400">
                    Judul Tiket
                  </p>
                  <p class="mt-1 wrap-break-words text-sm font-medium text-gray-800 dark:text-gray-100">
                    {@ticket.title}
                  </p>
                </div>
              </div>

              <div class="mt-4 flex gap-2 rounded-lg border border-red-100 bg-red-50 px-3 py-2.5 dark:border-red-500/20 dark:bg-red-500/5">
                <.icon name="hero-exclamation-triangle" class="mt-0.5 size-4 shrink-0 text-red-500" />
                <p class="text-xs leading-relaxed text-red-700 dark:text-red-400">
                  Penghapusan tiket juga dapat memengaruhi riwayat aktivitas,
                  percakapan, dan sesi pendampingan terkait.
                </p>
              </div>
            </div>

            <div class="flex items-center justify-end gap-2 border-t border-gray-100 bg-gray-50 px-5 py-4 dark:border-gray-800 dark:bg-gray-950/50">
              <button
                type="button"
                phx-click="close-delete-modal-ticket"
                class="rounded-lg border border-gray-200 bg-white px-4 py-2 text-xs font-semibold text-gray-600 transition hover:bg-gray-100 dark:border-gray-700 dark:bg-gray-900 dark:text-gray-300 dark:hover:bg-gray-800"
              >
                Batal
              </button>

              <button
                type="button"
                phx-click="delete-ticket"
                class="inline-flex items-center gap-2 rounded-lg bg-red-600 px-4 py-2 text-xs font-semibold text-white transition hover:bg-red-700"
              >
                <.icon name="hero-trash" class="size-4" />
                Hapus Tiket
              </button>
            </div>

          </div>
        </div>
      <% end %>
    """
  end

  def modal_delete_registration(assigns) do
    ~H"""
      <%= if @show_modal_delete_registration && @selected_registration do %>
        <div
          class="fixed inset-0 z-100 flex items-center justify-center
                bg-gray-950/50 p-4 backdrop-blur-[2px]"
          phx-window-keydown="close-modal-delete-registration"
          phx-key="Escape"
        >
          <div
            class="w-full max-w-md overflow-hidden rounded-xl
                  border border-gray-200 bg-white shadow-2xl
                  dark:border-gray-800 dark:bg-gray-900"
          >
            <!-- Header -->
            <div class="flex items-start justify-between border-b
                        border-gray-100 px-5 py-4
                        dark:border-gray-800">

              <div class="flex items-center gap-3">
                <div class="flex size-10 items-center justify-center
                            rounded-lg bg-red-50 text-red-600
                            dark:bg-red-950 dark:text-red-400">
                  <.icon name="hero-trash" class="size-5"/>
                </div>

                <div>
                  <h3 class="text-sm font-semibold text-gray-900 dark:text-white">
                    Hapus Registrasi
                  </h3>
                  <p class="mt-0.5 text-xs text-gray-500 dark:text-gray-400">
                    Konfirmasi penghapusan data
                  </p>
                </div>
              </div>

              <button
                type="button"
                phx-click="close-modal-delete-registration"
                class="rounded-md p-1.5 text-gray-400 transition
                      hover:bg-gray-100 hover:text-gray-600
                      dark:hover:bg-gray-800 dark:hover:text-gray-200"
              >
                <.icon name="hero-x-mark" class="size-5"/>
              </button>
            </div>

            <!-- Body -->
            <div class="px-5 py-5">
              <p class="text-sm leading-relaxed text-gray-600 dark:text-gray-300">
                Apakah kamu yakin ingin menghapus data registrasi berikut?
                Data yang sudah dihapus tidak dapat dipulihkan kembali.
              </p>

              <div class="mt-4 rounded-lg border border-gray-200
                          bg-gray-50 p-4 dark:border-gray-800
                          dark:bg-gray-950">

                <div class="space-y-3">
                  <div>
                    <p class="text-[11px] font-medium uppercase
                              tracking-wide text-gray-400">
                      Nama Pengguna
                    </p>
                    <p class="mt-1 text-sm font-semibold text-gray-900 dark:text-white">
                      {@selected_registration.name}
                    </p>
                  </div>

                  <div>
                    <p class="text-[11px] font-medium uppercase
                      tracking-wide text-gray-400">
                      NIM
                    </p>
                    <p class="mt-1 text-sm text-gray-700 dark:text-gray-300">
                      {@selected_registration.nim}
                    </p>
                  </div>

                  <div>
                    <p class="text-[11px] font-medium uppercase
                              tracking-wide text-gray-400">
                      Email
                    </p>
                    <p class="mt-1 break-all text-sm text-gray-700 dark:text-gray-300">
                      {@selected_registration.email}
                    </p>
                  </div>
                </div>
              </div>

              <div class="mt-4 flex items-start gap-2 rounded-lg
                          bg-red-50 px-3 py-2.5
                          dark:bg-red-950/40">
                <.icon name="hero-exclamation-triangle"
                      class="mt-0.5 size-4 shrink-0 text-red-600
                              dark:text-red-400"/>
                <p class="text-xs leading-relaxed text-red-700 dark:text-red-300">
                  Tindakan ini bersifat permanen. Pastikan data registrasi
                  yang dipilih sudah benar.
                </p>
              </div>
            </div>

            <!-- Footer -->
            <div class="flex items-center justify-end gap-2
                        border-t border-gray-100 px-5 py-4
                        dark:border-gray-800">

              <button
                type="button"
                phx-click="close-modal-delete-registration"
                class="rounded-md border border-gray-200 px-4 py-2
                      text-xs font-medium text-gray-600
                      transition hover:bg-gray-100
                      dark:border-gray-700 dark:text-gray-300
                      dark:hover:bg-gray-800"
              >
                Batal
              </button>

              <button
                type="button"
                phx-click="delete-registration"
                class="flex items-center gap-2 rounded-md
                      bg-red-600 px-4 py-2 text-xs font-medium
                      text-white transition hover:bg-red-700"
              >
                <.icon name="hero-trash" class="size-4"/>
                Hapus Registrasi
              </button>
            </div>
          </div>
        </div>
      <% end %>

    """
  end

  def modal_edit_user(assigns) do
    ~H"""
        <%= if @show_edit_user && @selected_user do %>
          <div class="fixed inset-0 z-100 flex items-center justify-center bg-black/50 p-4 backdrop-blur-sm">

            <div class="w-full max-w-xl overflow-hidden rounded-xl border border-gray-200 bg-white shadow-xl dark:border-gray-800 dark:bg-gray-950">

              <%!-- Header --%>
              <div class="flex items-center justify-between border-b border-gray-200 px-5 py-4 dark:border-gray-800">
                <div>
                  <h3 class="text-base font-semibold text-gray-900 dark:text-white">
                    Edit Data Pengguna
                  </h3>
                  <p class="mt-1 text-xs text-gray-500 dark:text-gray-400">
                    Perbarui informasi akun dan profil pengguna.
                  </p>
                </div>

                <button
                  type="button"
                  phx-click="close-user-modal"
                  class="rounded-lg p-2 text-gray-400 transition hover:bg-gray-100 hover:text-gray-700 dark:hover:bg-gray-800 dark:hover:text-white"
                >
                  <.icon name="hero-x-mark" class="size-5" />
                </button>
              </div>

              <form phx-submit="update-user">

                <div class="max-h-[65vh] space-y-5 overflow-y-auto px-5 py-5">
                  <div>
                    <h4 class="mb-3 text-sm font-semibold text-gray-900 dark:text-white">
                      Informasi Akun
                    </h4>

                    <div class="space-y-3">

                      <div>
                        <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                          Nama Lengkap
                        </label>
                        <input
                          type="text"
                          name="user[name]"
                          value={@selected_user.name}
                          required
                          class="w-full rounded-lg border border-gray-200 bg-white px-3 py-2.5 text-sm text-gray-900 outline-none transition focus:border-blue-500 focus:ring-2 focus:ring-blue-500/10 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                        />
                      </div>

                      <div>
                        <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                          Email
                        </label>
                        <input
                          type="email"
                          name="user[email]"
                          value={@selected_user.email}
                          required
                          class="w-full rounded-lg border border-gray-200 bg-white px-3 py-2.5 text-sm text-gray-900 outline-none transition focus:border-blue-500 focus:ring-2 focus:ring-blue-500/10 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                        />
                      </div>

                      <div>
                        <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                          Role Pengguna
                        </label>
                        <select
                          name="user[role]"
                          value={@edit_role}
                          phx-change="change-edit-role"
                          class="w-full rounded-lg border border-gray-200 bg-white px-3 py-2.5 text-sm text-gray-900 outline-none transition focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                        >
                          <option value="user">User</option>
                          <option value="technician">Teknisi</option>
                          <option value="admin">Admin</option>
                        </select>
                      </div>

                    </div>
                  </div>

                  <%!-- Profil Mahasiswa --%>
                  <%= if @selected_user.student_profile do %>
                    <div class="border-t border-gray-200 pt-5 dark:border-gray-800">
                      <div class="mb-3">
                        <h4 class="text-sm font-semibold text-gray-900 dark:text-white">
                          Profil Mahasiswa
                        </h4>
                        <p class="mt-1 text-xs text-gray-500 dark:text-gray-400">
                          Informasi identitas akademik mahasiswa.
                        </p>
                      </div>

                      <div class="grid grid-cols-1 gap-3 sm:grid-cols-2">

                        <div>
                          <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                            NIM
                          </label>
                          <input
                            type="text"
                            name="student_profile[nim]"
                            value={@selected_user.student_profile.nim}
                            class="w-full rounded-lg border border-gray-200 bg-white px-3 py-2.5 text-sm text-gray-900 outline-none focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                          />
                        </div>

                        <div>
                          <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                            Tahun Akademik
                          </label>
                          <input
                            type="text"
                            name="student_profile[academic_year]"
                            value={@selected_user.student_profile.academic_year}
                            class="w-full rounded-lg border border-gray-200 bg-white px-3 py-2.5 text-sm text-gray-900 outline-none focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                          />
                        </div>

                        <div>
                          <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                            Fakultas
                          </label>
                          <input
                            type="text"
                            name="student_profile[faculty]"
                            value={@selected_user.student_profile.faculty}
                            class="w-full rounded-lg border border-gray-200 bg-white px-3 py-2.5 text-sm text-gray-900 outline-none focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                          />
                        </div>

                        <div>
                          <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                            Program Studi
                          </label>
                          <input
                            type="text"
                            name="student_profile[study_program]"
                            value={@selected_user.student_profile.study_program}
                            class="w-full rounded-lg border border-gray-200 bg-white px-3 py-2.5 text-sm text-gray-900 outline-none focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                          />
                        </div>

                        <div class="sm:col-span-2">
                          <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                            Nomor Telepon
                          </label>
                          <input
                            type="text"
                            name="student_profile[phone]"
                            value={@selected_user.student_profile.phone}
                            class="w-full rounded-lg border border-gray-200 bg-white px-3 py-2.5 text-sm text-gray-900 outline-none focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                          />
                        </div>

                      </div>
                    </div>
                  <% end %>

                  <%!-- Profile Staf --%>
                  <%= if @selected_user.staff_profile do %>
                    <div class="border-t border-gray-200 pt-5 dark:border-gray-800">
                      <div class="mb-3">
                        <h4 class="text-sm font-semibold text-gray-900 dark:text-white">
                          Profil Dosen / Staf
                        </h4>
                        <p class="mt-1 text-xs text-gray-500 dark:text-gray-400">
                          Informasi identitas dan kepegawaian.
                        </p>
                      </div>

                      <div class="grid grid-cols-1 gap-3 sm:grid-cols-2">

                        <div>
                          <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                            NIP
                          </label>
                          <input
                            type="text"
                            name="staff_profile[nip]"
                            value={@selected_user.staff_profile.nip}
                            class="w-full rounded-lg border border-gray-200 bg-white px-3 py-2.5 text-sm text-gray-900 outline-none focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                          />
                        </div>

                        <div>
                          <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                            NIDN
                          </label>
                          <input
                            type="text"
                            name="staff_profile[nidn]"
                            value={@selected_user.staff_profile.nidn}
                            class="w-full rounded-lg border border-gray-200 bg-white px-3 py-2.5 text-sm text-gray-900 outline-none focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                          />
                        </div>

                        <div>
                          <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                            Jabatan
                          </label>
                          <input
                            type="text"
                            name="staff_profile[position]"
                            value={@selected_user.staff_profile.position}
                            class="w-full rounded-lg border border-gray-200 bg-white px-3 py-2.5 text-sm text-gray-900 outline-none focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                          />
                        </div>

                        <div>
                          <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                            Unit / Departemen
                          </label>
                          <input
                            type="text"
                            name="staff_profile[department]"
                            value={@selected_user.staff_profile.department}
                            class="w-full rounded-lg border border-gray-200 bg-white px-3 py-2.5 text-sm text-gray-900 outline-none focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                          />
                        </div>

                        <div class="sm:col-span-2">
                          <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                            Nomor Telepon
                          </label>
                          <input
                            type="text"
                            name="staff_profile[phone]"
                            value={@selected_user.staff_profile.phone}
                            class="w-full rounded-lg border border-gray-200 bg-white px-3 py-2.5 text-sm text-gray-900 outline-none focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                          />
                        </div>

                      </div>
                    </div>
                  <% end %>

                </div>

                <div class="flex items-center justify-end gap-2 border-t border-gray-200 bg-gray-50 px-5 py-4 dark:border-gray-800 dark:bg-gray-900/50">

                  <button
                    type="button"
                    phx-click="close-user-modal"
                    class="rounded-lg border border-gray-200 px-4 py-2 text-sm font-medium text-gray-700 transition hover:bg-gray-100 dark:border-gray-700 dark:text-gray-300 dark:hover:bg-gray-800"
                  >
                    Batal
                  </button>

                  <button
                    type="submit"
                    class="inline-flex items-center gap-2 rounded-lg bg-blue-600 px-4 py-2 text-sm font-medium text-white transition hover:bg-blue-700"
                  >
                    <.icon name="hero-check" class="size-4" />
                    Simpan Perubahan
                  </button>

                </div>

              </form>
            </div>
          </div>
        <% end %>

    """

  end

  def modal_delete_user(assigns) do
    ~H"""
      <%= if @show_delete_user && @selected_user do %>
          <div class="fixed inset-0 z-100 flex items-center justify-center bg-black/50 p-4 backdrop-blur-sm">

            <div class="w-full max-w-md overflow-hidden rounded-xl border border-gray-200 bg-white shadow-xl dark:border-gray-800 dark:bg-gray-950">

              <div class="p-6 text-center">

                <div class="mx-auto mb-4 flex size-14 items-center justify-center rounded-full bg-red-100 dark:bg-red-950">
                  <.icon name="hero-trash" class="size-7 text-red-600 dark:text-red-400"/>
                </div>

                <h3 class="text-base font-semibold text-gray-900 dark:text-white">
                  Hapus Pengguna?
                </h3>

                <p class="mt-2 text-sm leading-relaxed text-gray-500 dark:text-gray-400">
                  Apakah Anda yakin ingin menghapus akun
                  <span class="font-semibold text-gray-900 dark:text-white">
                    {@selected_user.name}
                  </span>
                  dari sistem?
                </p>

                <div class="mt-4 rounded-lg border border-red-100 bg-red-50 p-3 text-left dark:border-red-900/50 dark:bg-red-950/30">
                  <div class="flex items-start gap-2">
                    <.icon name="hero-exclamation-triangle" class="mt-0.5 size-4 shrink-0 text-red-600 dark:text-red-400"/>
                    <p class="text-xs leading-relaxed text-red-700 dark:text-red-300">
                      Penghapusan akun dapat memengaruhi data tiket, pesan, dan riwayat aktivitas pengguna.
                    </p>
                  </div>
                </div>

              </div>

              <div class="flex justify-end gap-2 border-t border-gray-200 bg-gray-50 p-4 dark:border-gray-800 dark:bg-gray-900">

                <button
                  type="button"
                  phx-click="close-user-modal"
                  class="rounded-lg border border-gray-300 px-4 py-2 text-sm text-gray-600 hover:bg-gray-100 dark:border-gray-700 dark:text-gray-300 dark:hover:bg-gray-800"
                >
                  Batal
                </button>

                <button
                  type="button"
                  phx-click="delete-user"
                  phx-value-id={@selected_user.id}
                  class="rounded-lg bg-red-600 px-4 py-2 text-sm font-medium text-white hover:bg-red-700"
                >
                  Ya, Hapus
                </button>

              </div>
            </div>
          </div>
        <% end %>
    """
  end

  def modal_create_user(assigns) do
    ~H"""
      <%= if @show_create_user do %>
      <div class="fixed inset-0 z-100 flex items-center justify-center bg-black/50 p-4 backdrop-blur-sm">

        <div class="w-full max-w-2xl overflow-hidden rounded-xl border border-gray-200 bg-white shadow-xl dark:border-gray-800 dark:bg-gray-950">

          <div class="flex items-center justify-between border-b border-gray-200 px-5 py-4 dark:border-gray-800">
            <div>
              <h3 class="text-base font-semibold text-gray-900 dark:text-white">
                Tambah Pengguna
              </h3>
              <p class="mt-1 text-xs text-gray-500 dark:text-gray-400">
                Tambahkan akun dan informasi profil pengguna baru.
              </p>
            </div>

            <button type="button" phx-click="close-user-modal"
              class="rounded-lg p-2 text-gray-400 hover:bg-gray-100 dark:hover:bg-gray-800">
              <.icon name="hero-x-mark" class="size-5"/>
            </button>
          </div>

          <form
            id="create-user-form"
            phx-change="change-create-user"
            phx-submit="save-user"
          >

            <div class="max-h-[75vh] space-y-5 overflow-y-auto p-5">

              <div>
                <div class="mb-3 flex items-center gap-2">
                  <.icon name="hero-user-circle" class="size-5 text-blue-500"/>
                  <h4 class="text-sm font-semibold text-gray-800 dark:text-white">
                    Informasi Akun
                  </h4>
                </div>

                <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">

                  <div class="sm:col-span-2">
                    <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                      Nama Lengkap
                    </label>
                    <input
                        type="text"
                        name="user[name]"
                        value={get_in(@create_user_form, ["user", "name"]) || ""}
                        required
                        placeholder="Masukkan nama lengkap"
                        class="h-10 w-full rounded-lg border border-gray-200 bg-white px-3 text-sm outline-none focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                      />
                  </div>

                  <div class="sm:col-span-2">
                    <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                      Email
                    </label>
                    <input
                      type="email"
                      name="user[email]"
                      value={get_in(@create_user_form, ["user", "email"]) || ""}
                      required
                      placeholder="nama@email.com"
                      class="h-10 w-full rounded-lg border border-gray-200 bg-white px-3 text-sm outline-none focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                    />
                  </div>

                  <div>
                    <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                      Password
                    </label>
                    <input
                      type="password"
                      name="user[password]"
                      value={get_in(@create_user_form, ["user", "password"]) || ""}
                      required
                      minlength="12"
                      placeholder="Minimal 12 karakter"
                      class="h-10 w-full rounded-lg border border-gray-200 bg-white px-3 text-sm outline-none focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                    />
                  </div>

                  <div>
                    <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                      Role Pengguna
                    </label>
                    <select
                      name="user[role]"
                      value={@selected_role}
                      required
                      class="h-10 w-full rounded-lg border border-gray-200 bg-white px-3 text-sm outline-none focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                    >
                      <option value="">Pilih Role</option>
                      <option value="user">Pengguna</option>
                      <option value="technician">Teknisi</option>
                      <option value="admin">Admin</option>
                    </select>
                  </div>

                </div>
              </div>

             <%= if @selected_role == "user" && @selected_profile_type == "" do %>
                <div class="rounded-lg border border-gray-200 p-4 dark:border-gray-700">

                  <div class="mb-3 flex items-center gap-2">
                    <.icon name="hero-identification" class="size-5 text-blue-500"/>
                    <h4 class="text-sm font-semibold text-gray-800 dark:text-white">
                      Jenis Profil Tambahan
                    </h4>
                  </div>

                  <p class="mb-3 text-xs text-gray-500 dark:text-gray-400">
                    Pilih jenis profil yang akan dihubungkan dengan akun pengguna.
                  </p>

                  <div class="grid grid-cols-1 gap-3 sm:grid-cols-2">

                    <label class={[
                      "flex cursor-pointer items-center gap-3 rounded-lg border p-3 transition",
                      if(@selected_profile_type == "student",
                        do: "border-blue-500 bg-blue-50 dark:bg-blue-950/40",
                        else: "border-gray-200 hover:border-blue-300 dark:border-gray-700"
                      )
                    ]}>
                      <input
                        type="radio"
                        name="profile_type"
                        value="student"
                        checked={@selected_profile_type == "student"}
                        class="size-4 accent-blue-600"
                      />
                      <div>
                        <p class="text-xs font-semibold text-gray-800 dark:text-white">
                          Mahasiswa
                        </p>
                        <p class="mt-1 text-[11px] text-gray-500 dark:text-gray-400">
                          Profil akademik mahasiswa.
                        </p>
                      </div>
                    </label>

                    <label class={[
                      "flex cursor-pointer items-center gap-3 rounded-lg border p-3 transition",
                      if(@selected_profile_type == "staff",
                        do: "border-blue-500 bg-blue-50 dark:bg-blue-950/40",
                        else: "border-gray-200 hover:border-blue-300 dark:border-gray-700"
                      )
                    ]}>
                      <input
                        type="radio"
                        name="profile_type"
                        value="staff"
                        checked={@selected_profile_type == "staff"}
                        class="size-4 accent-blue-600"
                      />
                      <div>
                        <p class="text-xs font-semibold text-gray-800 dark:text-white">
                          Dosen / Staff
                        </p>
                        <p class="mt-1 text-[11px] text-gray-500 dark:text-gray-400">
                          Profil kepegawaian.
                        </p>
                      </div>
                    </label>

                  </div>
                </div>
              <% end %>

              <%= if @selected_role == "user" && @selected_profile_type == "student" do %>
                <div class="rounded-lg border border-green-200 bg-green-50/50 p-4 dark:border-green-900 dark:bg-green-950/20">

                  <div class="mb-4 flex items-center gap-2">
                    <div class="rounded-lg bg-green-100 p-2 text-green-600 dark:bg-green-950 dark:text-green-400">
                      <.icon name="hero-academic-cap" class="size-5"/>
                    </div>
                    <div>
                      <h4 class="text-sm font-semibold text-gray-800 dark:text-white">
                        Student Profile
                      </h4>
                      <p class="text-[11px] text-gray-500 dark:text-gray-400">
                        Lengkapi informasi akademik mahasiswa.
                      </p>
                    </div>
                  </div>

                  <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">

                    <div>
                      <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                        NIM
                      </label>
                      <input
                        type="text"
                        name="student_profile[nim]"
                        value={get_in(@create_user_form, ["student_profile", "nim"]) || ""}
                        required
                        placeholder="Masukkan NIM"
                        class="h-10 w-full rounded-lg border border-gray-200 bg-white px-3 text-sm outline-none focus:border-green-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                      />
                    </div>

                    <div>
                      <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                        Fakultas
                      </label>
                      <input
                        type="text"
                        name="student_profile[faculty]"
                        value={get_in(@create_user_form, ["student_profile", "faculty"]) || ""}
                        placeholder="Nama fakultas"
                        class="h-10 w-full rounded-lg border border-gray-200 bg-white px-3 text-sm outline-none focus:border-green-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                      />
                    </div>

                    <div class="sm:col-span-2">
                      <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                        Program Studi
                      </label>
                      <input
                        type="text"
                        name="student_profile[study_program]"
                        value={get_in(@create_user_form, ["student_profile", "study_program"]) || ""}
                        placeholder="Nama program studi"
                        class="h-10 w-full rounded-lg border border-gray-200 bg-white px-3 text-sm outline-none focus:border-green-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                      />
                    </div>

                    <div>
                      <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                        Angkatan
                      </label>
                      <input
                        type="number"
                        name="student_profile[academic_year]"
                        value={get_in(@create_user_form, ["student_profile", "academic_year"]) || ""}
                        placeholder="Contoh: 2024"
                        min="1900"
                        max="2100"
                        class="h-10 w-full rounded-lg border border-gray-200 bg-white px-3 text-sm outline-none focus:border-green-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                      />
                    </div>

                    <div>
                      <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                        Nomor Telepon
                      </label>
                      <input
                        type="tel"
                        name="student_profile[phone]"
                        value={get_in(@create_user_form, ["student_profile", "phone"]) || ""}
                        placeholder="08xxxxxxxxxx"
                        class="h-10 w-full rounded-lg border border-gray-200 bg-white px-3 text-sm outline-none focus:border-green-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                      />
                    </div>

                  </div>
                </div>
              <% end %>

                <%= if (@selected_role in ["admin", "technician"] || (@selected_role == "user" && @selected_profile_type == "staff")) do %>
                <div class="rounded-lg border border-blue-200 bg-blue-50/50 p-4 dark:border-blue-900 dark:bg-blue-950/20">
                  <div class="mb-4 flex items-center gap-2">
                    <div class="rounded-lg bg-blue-100 p-2 text-blue-600 dark:bg-blue-950 dark:text-blue-400">
                      <.icon name="hero-briefcase" class="size-5"/>
                    </div>
                    <div>
                      <h4 class="text-sm font-semibold text-gray-800 dark:text-white">
                        Staff Profile
                      </h4>
                      <p class="text-[11px] text-gray-500 dark:text-gray-400">
                        Lengkapi informasi kepegawaian.
                      </p>
                    </div>
                  </div>

                  <div class="grid grid-cols-1 gap-4 sm:grid-cols-2">

                    <div>
                      <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                        NIP
                      </label>
                      <input
                        type="text"
                        name="staff_profile[nip]"
                        value={get_in(@create_user_form, ["staff_profile", "nip"]) || ""}
                        placeholder="Masukkan NIP"
                        class="h-10 w-full rounded-lg border border-gray-200 bg-white px-3 text-sm outline-none focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                      />
                    </div>

                    <div>
                      <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                        NIDN
                      </label>
                      <input
                        type="text"
                        name="staff_profile[nidn]"
                        value={get_in(@create_user_form, ["staff_profile", "nidn"]) || ""}
                        placeholder="Masukkan NIDN"
                        class="h-10 w-full rounded-lg border border-gray-200 bg-white px-3 text-sm outline-none focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                      />
                    </div>

                    <div>
                      <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                        Jabatan
                      </label>
                      <input
                        type="text"
                        name="staff_profile[position]"
                        value={get_in(@create_user_form, ["staff_profile", "position"]) || ""}
                        placeholder="Contoh: Dosen"
                        class="h-10 w-full rounded-lg border border-gray-200 bg-white px-3 text-sm outline-none focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                      />
                    </div>

                    <div>
                      <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                        Unit / Departemen
                      </label>
                      <input
                        type="text"
                        name="staff_profile[department]"
                        value={get_in(@create_user_form, ["staff_profile", "department"]) || ""}
                        placeholder="Nama unit atau departemen"
                        class="h-10 w-full rounded-lg border border-gray-200 bg-white px-3 text-sm outline-none focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                      />
                    </div>

                    <div class="sm:col-span-2">
                      <label class="mb-1.5 block text-xs font-medium text-gray-700 dark:text-gray-300">
                        Nomor Telepon
                      </label>
                      <input
                        type="tel"
                        name="staff_profile[phone]"
                        value={get_in(@create_user_form, ["staff_profile", "phone"]) || ""}
                        placeholder="08xxxxxxxxxx"
                        class="h-10 w-full rounded-lg border border-gray-200 bg-white px-3 text-sm outline-none focus:border-blue-500 dark:border-gray-700 dark:bg-gray-900 dark:text-white"
                      />
                    </div>

                  </div>
                </div>
              <% end %>

              <%= if @selected_role == "technician" do %>
                <div class="rounded-lg border border-purple-200 bg-purple-50/50 p-4 dark:border-purple-900 dark:bg-purple-950/20">

                  <div class="mb-4 flex items-center gap-2">
                    <div class="rounded-lg bg-purple-100 p-2 text-purple-600 dark:bg-purple-950 dark:text-purple-400">
                      <.icon name="hero-wrench-screwdriver" class="size-5"/>
                    </div>

                    <div>
                      <h4 class="text-sm font-semibold text-gray-800 dark:text-white">
                        Kategori Keahlian Teknisi
                      </h4>
                      <p class="text-[11px] text-gray-500 dark:text-gray-400">
                        Pilih bidang yang menjadi keahlian teknisi.
                      </p>
                    </div>
                  </div>

                  <div class="grid grid-cols-1 gap-3 sm:grid-cols-2">
                    <%= for category <- @categories do %>
                      <label class="flex cursor-pointer items-center gap-3 rounded-lg border border-gray-200 bg-white p-3 transition hover:border-purple-400 dark:border-gray-700 dark:bg-gray-900">

                        <input
                          type="checkbox"
                          name="technician_skills[]"
                          value={category.id}
                          checked={
                            to_string(category.id) in
                              (Map.get(@create_user_form || %{}, "technician_skills", []))
                          }
                          class="size-4 rounded border-gray-300 accent-purple-600"
                        />

                        <div class="min-w-0">
                          <p class="text-xs font-semibold text-gray-800 dark:text-white">
                            {category.name}
                          </p>
                          <p class="mt-0.5 text-[10px] text-gray-500 dark:text-gray-400">
                            Keahlian penanganan tiket
                          </p>
                        </div>

                      </label>
                    <% end %>
                  </div>

                  <div class="mt-3 flex items-start gap-2 rounded-lg bg-purple-100/70 p-3 dark:bg-purple-950/40">
                    <.icon name="hero-information-circle" class="mt-0.5 size-4 shrink-0 text-purple-600 dark:text-purple-400"/>
                    <p class="text-[11px] leading-relaxed text-purple-700 dark:text-purple-300">
                      Pilih satu atau beberapa kategori sesuai kemampuan teknisi.
                      Kategori ini digunakan sebagai acuan penugasan tiket.
                    </p>
                  </div>

                </div>
              <% end %>

              <%= if @selected_role == "user" && @selected_profile_type == "" do %>
                <div class="flex items-start gap-2 rounded-lg bg-gray-50 p-3 dark:bg-gray-900">
                  <.icon name="hero-information-circle" class="mt-0.5 size-4 shrink-0 text-blue-500"/>
                  <p class="text-[11px] leading-relaxed text-gray-500 dark:text-gray-400">
                    Silakan pilih jenis profil mahasiswa atau dosen/staff untuk melengkapi informasi pengguna.
                  </p>
                </div>
              <% end %>

            </div>

            <div class="flex justify-end gap-2 border-t border-gray-200 px-5 py-4 dark:border-gray-800">

              <button
                type="button"
                phx-click="close-user-modal"
                class="rounded-lg border border-gray-300 px-4 py-2 text-sm text-gray-600 hover:bg-gray-100 dark:border-gray-700 dark:text-gray-300 dark:hover:bg-gray-800"
              >
                Batal
              </button>

              <button
                type="submit"
                disabled={@selected_role == "user" && @selected_profile_type == ""}
                class={[
                  "inline-flex items-center gap-2 rounded-lg px-4 py-2 text-sm font-medium text-white",
                  if(@selected_role == "user" && @selected_profile_type == "",
                    do: "cursor-not-allowed bg-gray-400",
                    else: "bg-blue-600 hover:bg-blue-700"
                  )
                ]}
              >
                <.icon name="hero-check" class="size-4"/>
                Simpan Pengguna
              </button>

            </div>

          </form>
        </div>
      </div>
    <% end %>
    """
  end

  def modal_category(assigns) do
    ~H"""
      <%= if @show_category_modal do %>

      <div class="fixed inset-0 z-100 flex items-center justify-center bg-black/50 p-4 backdrop-blur-sm">

        <div class="flex max-h-[90vh] w-full max-w-2xl flex-col overflow-hidden rounded-xl border border-gray-200 bg-white shadow-2xl dark:border-gray-800 dark:bg-gray-950">

          <div class="flex items-center justify-between border-b border-gray-200 px-5 py-4 dark:border-gray-800">
            <div>
              <h3 class="text-base font-semibold text-gray-900 dark:text-white">
                {if @selected_category, do: "Edit Kategori", else: "Tambah Kategori"}
              </h3>

              <p class="mt-1 text-xs text-gray-500">
                Kelola informasi kategori dan teknisi yang bertanggung jawab.
              </p>
            </div>

            <button
              type="button"
              phx-click="close-modal-category"
              class="rounded-lg p-2 text-gray-400 hover:bg-gray-100 dark:hover:bg-gray-800"
            >
              <.icon name="hero-x-mark" class="size-5"/>
            </button>
          </div>

          <.form
            for={@category_form}
            id="category-form"
            phx-submit="save-category"
            phx-change="validate-category"
            class="flex min-h-0 flex-1 flex-col"
          >

            <div class="flex-1 space-y-5 overflow-y-auto p-5">
              <div class="space-y-4">

                <div class="flex items-center gap-2">
                  <.icon name="hero-tag" class="size-4 text-blue-600"/>

                  <h4 class="text-sm font-semibold text-gray-900 dark:text-white">
                    Informasi Kategori
                  </h4>
                </div>

                <div>
                  <label class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300">
                    Nama Kategori
                  </label>

                  <.input
                    field={@category_form[:name]}
                    type="text"
                    placeholder="Contoh: Hardware"
                    required
                  />
                </div>

                <div>
                  <label class="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300">
                    Deskripsi Kategori
                  </label>

                  <.input
                    field={@category_form[:description]}
                    type="textarea"
                    placeholder="Jelaskan kategori layanan..."
                  />
                </div>

              </div>

              <div class="border-t border-gray-100 dark:border-gray-800"></div>

              <div class="space-y-3">
                <div class="flex items-center justify-between gap-3">
                  <div class="flex items-center gap-2">
                    <.icon name="hero-users" class="size-4 text-blue-600"/>

                    <h4 class="text-sm font-semibold text-gray-900 dark:text-white">
                      Teknisi Kategori
                    </h4>
                  </div>

                  <span class="rounded-full bg-blue-50 px-2.5 py-1 text-xs font-medium text-blue-700 dark:bg-blue-950 dark:text-blue-300">
                    {length(@selected_technician_ids)} Teknisi Dipilih
                  </span>
                </div>

                <p class="text-xs leading-relaxed text-gray-500 dark:text-gray-400">
                  Pilih teknisi yang memiliki keahlian pada kategori ini.
                  Hapus pilihan untuk menghapus penugasan teknisi.
                </p>

                <div class="overflow-hidden rounded-xl border border-gray-200 dark:border-gray-800">

                  <div class="border-b border-gray-100 bg-gray-50 px-4 py-3 dark:border-gray-800 dark:bg-gray-900">
                    <p class="text-xs font-semibold text-gray-600 dark:text-gray-300">
                      Daftar Teknisi Tersedia
                    </p>
                  </div>

                  <div class="max-h-64 divide-y divide-gray-100 overflow-y-auto dark:divide-gray-800">

                    <%= if @available_technicians == [] do %>

                      <div class="flex flex-col items-center justify-center px-4 py-8 text-center">
                        <.icon name="hero-user-group" class="size-8 text-gray-300"/>

                        <p class="mt-2 text-sm font-medium text-gray-600 dark:text-gray-300">
                          Belum ada teknisi tersedia
                        </p>

                        <p class="mt-1 text-xs text-gray-400">
                          Tambahkan akun teknisi terlebih dahulu.
                        </p>
                      </div>

                    <% else %>

                      <%= for technician <- @available_technicians do %>

                        <div class="flex items-center justify-between gap-3 px-4 py-3 transition hover:bg-gray-50 dark:hover:bg-gray-900">

                          <div class="flex min-w-0 items-center gap-3">

                            <div class="flex size-9 shrink-0 items-center justify-center rounded-full bg-blue-50 text-sm font-semibold text-blue-600 dark:bg-blue-950 dark:text-blue-300">
                              {technician.name
                                |> to_string()
                                |> String.first()
                                |> case do
                                  nil -> "?"
                                  initial -> String.upcase(initial)
                                end}
                            </div>

                            <div class="min-w-0">
                              <p class="truncate text-sm font-medium text-gray-800 dark:text-gray-200">
                                {technician.name}
                              </p>

                              <p class="truncate text-xs text-gray-500">
                                {technician.email}
                              </p>
                            </div>

                          </div>

                          <button
                            type="button"
                            phx-click="toggle-category-technician"
                            phx-value-id={technician.id}
                            class={[
                              "flex shrink-0 items-center gap-1.5 rounded-lg border px-3 py-1.5 text-xs font-medium transition",
                              if(
                                to_string(technician.id) in @selected_technician_ids,
                                do: "border-blue-200 bg-blue-50 text-blue-700 dark:border-blue-900 dark:bg-blue-950 dark:text-blue-300",
                                else: "border-gray-200 bg-white text-gray-600 hover:bg-gray-50 dark:border-gray-700 dark:bg-gray-950 dark:text-gray-300"
                              )
                            ]}
                          >
                            <%= if to_string(technician.id) in @selected_technician_ids do %>
                              <.icon name="hero-check-circle" class="size-4"/>
                              Dipilih
                            <% else %>
                              <.icon name="hero-plus" class="size-4"/>
                              Tambahkan
                            <% end %>
                          </button>

                        </div>

                      <% end %>

                    <% end %>

                  </div>
                </div>

                <div class="rounded-xl border border-blue-100 bg-blue-50/50 p-4 dark:border-blue-900/50 dark:bg-blue-950/20">

                  <div class="mb-3 flex items-center justify-between">
                    <p class="text-xs font-semibold text-gray-700 dark:text-gray-300">
                      Teknisi yang Ditugaskan
                    </p>

                    <span class="text-xs text-gray-500">
                      {length(@selected_technician_ids)} orang
                    </span>
                  </div>

                  <%= if @selected_technician_ids == [] do %>

                    <div class="flex items-center gap-2 py-2 text-xs text-gray-500">
                      <.icon name="hero-information-circle" class="size-4"/>
                      Belum ada teknisi yang ditugaskan.
                    </div>

                  <% else %>

                    <div class="flex flex-wrap gap-2">

                      <%= for technician <- @available_technicians,
                        to_string(technician.id) in @selected_technician_ids do %>

                        <div class="inline-flex max-w-full items-center gap-2 rounded-lg border border-blue-200 bg-white py-1.5 pl-2.5 pr-1.5 dark:border-blue-900 dark:bg-gray-900">

                          <span class="max-w-40 truncate text-xs font-medium text-gray-700 dark:text-gray-200">
                            {technician.name}
                          </span>

                          <button
                            type="button"
                            phx-click="toggle-category-technician"
                            phx-value-id={technician.id}
                            aria-label={"Hapus #{technician.name}"}
                            class="rounded-md p-1 text-gray-400 hover:bg-red-50 hover:text-red-600 dark:hover:bg-red-950"
                          >
                            <.icon name="hero-x-mark" class="size-3.5"/>
                          </button>

                        </div>

                      <% end %>

                    </div>

                  <% end %>

                </div>

              </div>

            </div>

            <div class="flex shrink-0 justify-end gap-2 border-t border-gray-100 bg-white px-5 py-4 dark:border-gray-800 dark:bg-gray-950">

              <button
                type="button"
                phx-click="close-modal-category"
                class="rounded-lg border border-gray-200 px-4 py-2 text-sm text-gray-600 hover:bg-gray-50 dark:border-gray-700 dark:text-gray-300"
              >
                Batal
              </button>

              <button
                type="submit"
                class="inline-flex items-center gap-2 rounded-lg bg-blue-600 px-5 py-2 text-sm font-medium text-white hover:bg-blue-700"
              >
                <.icon name="hero-check" class="size-4"/>
                {if @selected_category, do: "Simpan Perubahan", else: "Simpan Kategori"}
              </button>

            </div>

          </.form>

        </div>
      </div>

    <% end %>
    """
  end

  def modal_delete_category(assigns) do
    ~H"""
      <%= if @show_delete_modal && @selected_category do %>

      <div class="fixed inset-0 z-100 flex items-center justify-center bg-black/50 p-4 backdrop-blur-sm">

        <div class="w-full max-w-sm rounded-xl bg-white p-6 shadow-2xl dark:bg-gray-950">

          <div class="mx-auto flex size-12 items-center justify-center rounded-full bg-red-50 text-red-600 dark:bg-red-950">
            <.icon name="hero-trash" class="size-6"/>
          </div>

          <h3 class="mt-4 text-center text-base font-semibold text-gray-900 dark:text-white">
            Hapus Kategori?
          </h3>

          <p class="mt-2 text-center text-sm leading-relaxed text-gray-500">
            Apakah kamu yakin ingin menghapus kategori
            <span class="font-semibold text-gray-900 dark:text-white">
              {@selected_category.name}
            </span>?
          </p>

          <div class="mt-6 flex gap-3">

            <button
              type="button"
              phx-click="close-modal-category"
              class="flex-1 rounded-lg border border-gray-200 px-4 py-2 text-sm font-medium text-gray-600 dark:border-gray-700 dark:text-gray-300"
            >
              Batal
            </button>

            <button
              type="button"
              phx-click="delete-category"
              class="flex-1 rounded-lg bg-red-600 px-4 py-2 text-sm font-medium text-white hover:bg-red-700"
            >
              Ya, Hapus
            </button>

          </div>

        </div>
      </div>

    <% end %>
    """
  end


  def reset_password_email(assigns) do
    ~H"""
    <div class="w-full max-w-md rounded-2xl border border-slate-200
      bg-white p-7 shadow-xl shadow-slate-200/50
      dark:border-gray-700 dark:bg-gray-800 dark:shadow-black/20 sm:p-8">

      <div class="mb-6">
        <div class="mb-4 flex size-14 items-center justify-center
          rounded-2xl bg-blue-100 dark:bg-blue-900/40">
          <.icon name="hero-lock-closed"
            class="size-7 text-blue-600 dark:text-blue-400" />
        </div>

        <h2 class="text-xl font-bold text-slate-900 dark:text-white">
          Lupa Password?
        </h2>

        <p class="mt-2 text-xs leading-5 text-slate-500 dark:text-gray-400">
          Masukkan email akun kamu untuk menerima kode verifikasi
          dan mengatur ulang password.
        </p>
      </div>

      <div class="mb-6 flex gap-2">
        <div class="h-1.5 flex-1 rounded-full bg-blue-600"></div>
        <div class="h-1.5 flex-1 rounded-full bg-slate-200 dark:bg-gray-700"></div>
        <div class="h-1.5 flex-1 rounded-full bg-slate-200 dark:bg-gray-700"></div>
      </div>

      <.form for={@form} phx-submit="send_otp" class="space-y-4">

        <div>
          <label class="mb-2 block text-xs font-semibold
            text-slate-700 dark:text-gray-300">
            Alamat Email
          </label>

          <div class="relative">
            <.icon
              name="hero-envelope"
              class="absolute left-3.5 top-1/2 size-4
                -translate-y-1/2 text-slate-400 dark:text-gray-500"
            />

            <.input
              field={@form[:email]}
              type="email"
              placeholder="Masukkan email kamu"
              autocomplete="email"
              required
              class="w-full rounded-xl border border-slate-200
                bg-slate-50 py-3 pl-10 pr-4 text-xs
                text-slate-900 placeholder:text-slate-400
                focus:border-blue-500 focus:ring-blue-500
                dark:border-gray-600 dark:bg-gray-900
                dark:text-white dark:placeholder:text-gray-500"
            />
          </div>
        </div>

        <button
          type="submit"
          class="flex w-full items-center justify-center gap-2
            rounded-xl border border-blue-600 bg-blue-600
            px-4 py-3 text-xs font-semibold text-white
            shadow-lg shadow-blue-600/20 transition
            hover:bg-blue-700 active:scale-[0.98]
            focus:outline-none focus:ring-2 focus:ring-blue-500
            focus:ring-offset-2 focus:ring-offset-white
            dark:border-blue-500 dark:bg-blue-600
            dark:hover:bg-blue-500 dark:focus:ring-offset-gray-800"
        >
          Kirim Kode Verifikasi
          <.icon name="hero-arrow-right" class="size-4" />
        </button>

      </.form>

      <div class="mt-6 border-t border-slate-100 pt-5 dark:border-gray-700">
        <.link
          navigate={~p"/users/log-in"}
          class="flex items-center justify-center gap-2
            text-xs font-medium text-slate-500 transition
            hover:text-blue-600
            dark:text-gray-400 dark:hover:text-blue-400"
        >
          <.icon name="hero-arrow-left" class="size-4" />
          Kembali ke halaman login
        </.link>
      </div>

    </div>
    """
  end

  def reset_password_otp(assigns) do
    ~H"""
    <div class="w-full max-w-md rounded-2xl border border-slate-200
      bg-white px-7 py-8 shadow-xl shadow-slate-200/50
      dark:border-gray-700 dark:bg-gray-800 dark:shadow-black/20
      sm:px-9">

      <div class="flex w-full items-center justify-between">
        <button
          type="button"
          phx-click="back_to_email"
          class="flex items-center gap-1 text-xs font-semibold
            text-blue-600 transition hover:text-blue-700
            dark:text-blue-400 dark:hover:text-blue-300"
        >
          <.icon name="hero-arrow-left" class="size-4" />
          <span>Kembali</span>
        </button>

        <p class="text-xs font-semibold text-gray-400 dark:text-gray-500">
          Langkah 2 dari 3
        </p>
      </div>

      <div class="mt-5 flex w-full items-center justify-center">
        <div class="flex h-20 w-full flex-col items-center">

          <div class="relative mt-4 flex w-70 items-center justify-between">
            <div class="absolute h-0.5 w-full bg-gray-200 dark:bg-gray-700"></div>

            <div class="relative rounded-full bg-green-500 px-2 py-1 text-white">
              <.icon name="hero-check" class="size-4" />
            </div>

            <div class="relative rounded-full bg-blue-600 px-2.5 py-0.5
              text-xs font-semibold text-white">
              2
            </div>

            <div class="relative rounded-full bg-gray-200 px-2.5 py-0.5
              text-xs font-semibold text-gray-600
              dark:bg-gray-700 dark:text-gray-300">
              3
            </div>
          </div>

          <div class="relative flex h-full w-full items-center text-xs font-semibold
            text-gray-500 dark:text-gray-400">
            <span class="absolute bottom-3 left-10">Email</span>

            <span class="absolute bottom-3 left-1/2 -translate-x-1/2
              text-blue-600 dark:text-blue-400">
              Verifikasi
            </span>

            <span class="absolute bottom-3 right-10">Password</span>
          </div>

        </div>
      </div>

      <div class="mb-5 mt-2 flex w-full flex-col items-center justify-center">

        <div class="flex size-14 items-center justify-center rounded-2xl
          bg-blue-100 dark:bg-blue-900/40">
          <.icon name="hero-envelope"
            class="size-7 text-blue-600 dark:text-blue-400" />
        </div>

        <h2 class="mt-4 text-xs font-bold text-gray-900 dark:text-white">
          Verifikasi Email
        </h2>

        <p class="mt-2 text-center text-xs leading-5 text-gray-500 dark:text-gray-400">
          Kami telah mengirimkan kode verifikasi ke
        </p>

        <p class="mt-1 text-xs font-semibold text-blue-600 dark:text-blue-400">
          {@email}
        </p>
      </div>

      <form
        id="reset-password-otp"
        phx-submit="verify_otp"
        class="mt-3"
      >
        <div class="w-full">
          <label class="text-xs font-semibold text-gray-700 dark:text-gray-300">
            Masukkan Kode OTP
          </label>
        </div>

        <div
          id="reset-otp-container"
          class="mt-3 mb-2 flex w-full items-center justify-center gap-2"
          phx-update="ignore"
        >
          <%= for index <- 1..6 do %>
            <input
              id={"otp-#{index}"}
              name={"otp-#{index}"}
              type="text"
              inputmode="numeric"
              maxlength="1"
              autocomplete={if index == 1, do: "one-time-code", else: "off"}
              required
              class="h-12 w-11 rounded-md border border-gray-300
                bg-gray-50 text-center text-sm font-semibold
                text-gray-900 shadow-sm outline-none transition
                placeholder:text-gray-400
                hover:border-blue-500 hover:ring-2 hover:ring-blue-500/20
                focus:border-blue-500 focus:ring-2 focus:ring-blue-500/20
                dark:border-gray-600 dark:bg-gray-900
                dark:text-white dark:placeholder:text-gray-500
                dark:hover:border-blue-500"
              phx-hook="OtpInput"
            />
          <% end %>
        </div>

        <%= if @can_resend do %>
          <button
            type="button"
            phx-click="resend_otp"
            class="mt-3 flex w-full items-center justify-center
              text-xs font-medium text-blue-600 transition
              hover:text-blue-700 hover:underline
              dark:text-blue-400 dark:hover:text-blue-300"
          >
            Kirim ulang kode
          </button>
        <% else %>
          <div class="mt-3 flex items-center justify-center gap-1
            text-xs text-gray-500 dark:text-gray-400">
            Kirim ulang kode dalam

            <span class="font-semibold text-blue-600 dark:text-blue-400">
              {@resend_seconds} detik
            </span>
          </div>
        <% end %>

        <button
          type="submit"
          class="mt-4 flex w-full items-center justify-center gap-2
            rounded-xl border border-blue-600 bg-blue-600
            px-5 py-3 text-xs font-semibold text-white
            shadow-lg shadow-blue-600/20 transition
            hover:bg-blue-700 active:scale-[0.98]
            focus:outline-none focus:ring-2 focus:ring-blue-500
            focus:ring-offset-2 focus:ring-offset-white
            dark:border-blue-500 dark:bg-blue-600
            dark:hover:bg-blue-500 dark:focus:ring-offset-gray-800"
        >
          <.icon name="hero-shield-check" class="size-4" />
          Verifikasi Kode
        </button>
      </form>

      <div class="mt-4 flex w-full items-start gap-2 rounded-xl
        border border-blue-100 bg-blue-50 p-3
        dark:border-blue-900/50 dark:bg-blue-900/20">

        <.icon name="hero-information-circle"
          class="mt-0.5 size-4 shrink-0 text-blue-600 dark:text-blue-400" />

        <p class="text-xs leading-5 text-blue-700 dark:text-blue-300">
          Kode verifikasi berlaku selama 5 menit. Jangan bagikan kode ini kepada orang lain.
        </p>
      </div>

    </div>
    """
  end


  def reset_password_new(assigns) do
    ~H"""
    <div class="w-full max-w-md rounded-2xl border border-slate-200
      bg-white p-7 shadow-xl shadow-slate-200/50
      dark:border-gray-700 dark:bg-gray-800 dark:shadow-black/20">

      <div class="flex w-full items-center justify-between">
        <button
          type="button"
          phx-click="back_to_email"
          class="flex items-center gap-1 text-xs font-semibold
            text-blue-500 transition hover:text-blue-700
            dark:text-blue-400 dark:hover:text-blue-300"
        >
          <.icon name="hero-arrow-left" class="size-4" />
          <span>Kembali</span>
        </button>

        <p class="text-xs font-semibold text-gray-400 dark:text-gray-500">
          Langkah 3 dari 3
        </p>
      </div>

      <div class="mt-5 flex w-full items-center justify-center">
        <div class="flex h-20 w-full flex-col items-center">

          <div class="relative mt-4 flex w-70 items-center justify-between">
            <div class="absolute h-0.5 w-full bg-gray-200 dark:bg-gray-700"></div>

            <div class="relative rounded-full bg-green-500 px-2 py-1 text-white">
              <.icon name="hero-check" class="size-4" />
            </div>

            <div class="relative rounded-full bg-green-500 px-2 py-1 text-white">
              <.icon name="hero-check" class="size-4" />
            </div>

            <div class="relative rounded-full bg-blue-100 px-2.5 py-0.5
              text-xs font-semibold text-blue-600
              dark:bg-blue-900/50 dark:text-blue-300">
              3
            </div>
          </div>

          <div class="relative flex h-full w-full items-center text-xs font-semibold
            text-gray-500 dark:text-gray-400">
            <span class="absolute bottom-3 left-10">Email</span>
            <span class="absolute bottom-3 left-1/2 -translate-x-1/2">Verifikasi</span>
            <span class="absolute bottom-3 right-10 text-blue-600 dark:text-blue-400">
              Password
            </span>
          </div>

        </div>
      </div>

      <div class="mb-6 text-center">
        <div class="mx-auto flex size-14 items-center justify-center
          rounded-2xl bg-blue-100 dark:bg-blue-900/40">
          <.icon name="hero-lock-closed"
            class="size-7 text-blue-600 dark:text-blue-400" />
        </div>

        <h2 class="mt-4 text-xl font-bold text-slate-900 dark:text-white">
          Buat Password Baru
        </h2>

        <p class="mt-2 text-xs leading-5 text-slate-500 dark:text-gray-400">
          Buat password baru untuk mengamankan kembali akun Helpdesk PTIK kamu.
        </p>
      </div>

      <.form for={@form} phx-submit="reset_password" class="space-y-4">

        <div>
          <.input
            field={@form[:password]}
            type="password"
            label="Password Baru"
            placeholder="Masukkan password baru"
            required
          />

          <p class="mt-1 text-xs text-slate-500 dark:text-gray-400">
            Minimal 12 karakter.
          </p>
        </div>

        <div>
          <.input
            field={@form[:password_confirmation]}
            type="password"
            label="Konfirmasi Password"
            placeholder="Masukkan ulang password baru"
            required
          />
        </div>

        <div class="rounded-xl border border-blue-100 bg-blue-50 p-3.5
          dark:border-blue-900/50 dark:bg-blue-900/20">
          <div class="flex items-start gap-3">
            <.icon name="hero-shield-check"
              class="mt-0.5 size-5 shrink-0 text-blue-600 dark:text-blue-400" />

            <div>
              <p class="text-xs font-semibold text-blue-900 dark:text-blue-300">
                Tips keamanan password
              </p>

              <p class="mt-1 text-xs leading-5 text-blue-700 dark:text-blue-400">
                Gunakan kombinasi huruf besar, huruf kecil, angka,
                dan simbol agar password lebih sulit ditebak.
              </p>
            </div>
          </div>
        </div>

        <button
          type="submit"
          class="flex w-full items-center justify-center gap-2
            rounded-xl bg-blue-600 px-5 py-3 text-xs font-semibold
            text-white shadow-lg shadow-blue-600/20
            transition hover:bg-blue-700 active:scale-[0.98]
            focus:outline-none focus:ring-2 focus:ring-blue-500
            focus:ring-offset-2 focus:ring-offset-white
            dark:focus:ring-offset-gray-800"
        >
          <.icon name="hero-check-circle" class="size-4" />
          Simpan Password Baru
        </button>

      </.form>
    </div>
    """
  end
end

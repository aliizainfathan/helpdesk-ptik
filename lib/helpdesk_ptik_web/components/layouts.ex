defmodule HelpdeskPtikWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by your application.
  """
  use HelpdeskPtikWeb, :html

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

  slot :inner_block, required: true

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
      <div class="absolute w-1/3 h-full rounded-full border-1 border-base-200 bg-base-100 brightness-200 left-0 [[data-theme=light]_&]:left-1/3 [[data-theme=dark]_&]:left-2/3 [[data-theme-source=system]_&]:!left-0 transition-[left]" />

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
      class="w-64 shrink-0 flex flex-col
            border-r border-gray-200 bg-white
            dark:border-gray-800 dark:bg-gray-950"
    >
      <!-- Logo -->
      <div class="flex h-16 items-center px-5 border-b border-gray-200 dark:border-gray-800">
        <div class="flex items-center gap-3">
          <div class="flex size-9 items-center justify-center rounded-lg bg-blue-600">
            <.icon name="hero-lifebuoy" class="size-5 text-white" />
          </div>

          <div>
            <h1 class="text-lg font-bold tracking-wide text-gray-900 dark:text-white">
              HELPDESK
            </h1>
            <p class="text-[10px] uppercase tracking-widest text-gray-400">
              UPT TIK
            </p>
          </div>
        </div>
      </div>

      <!-- Navigation -->
      <nav class="flex-1 px-3 py-5">
        <p class="px-3 mb-2 text-[11px] font-semibold uppercase tracking-wider text-gray-400">
          Menu
        </p>

        <div class="space-y-1">
          <.link
            href={~p"/tickets"}
            class="group flex items-center gap-3 rounded-lg px-3 py-2.5
                  text-sm font-medium text-gray-600
                  hover:bg-blue-50 hover:text-blue-600
                  dark:text-gray-400 dark:hover:bg-blue-950/40 dark:hover:text-blue-400
                  transition"
          >
            <.icon
              name="hero-ticket"
              class="size-5 text-gray-400 group-hover:text-blue-600 dark:group-hover:text-blue-400"
            />
            <span>Tickets</span>
          </.link>

          <.link
            href={~p"/categories"}
            class="group flex items-center gap-3 rounded-lg px-3 py-2.5
                  text-sm font-medium text-gray-600
                  hover:bg-blue-50 hover:text-blue-600
                  dark:text-gray-400 dark:hover:bg-blue-950/40 dark:hover:text-blue-400
                  transition"
          >
            <.icon
              name="hero-folder"
              class="size-5 text-gray-400 group-hover:text-blue-600 dark:group-hover:text-blue-400"
            />
            <span>Categories</span>
          </.link>

          <.link
            href={~p"/users"}
            class="group flex items-center gap-3 rounded-lg px-3 py-2.5
                  text-sm font-medium text-gray-600
                  hover:bg-blue-50 hover:text-blue-600
                  dark:text-gray-400 dark:hover:bg-blue-950/40 dark:hover:text-blue-400
                  transition"
          >
            <.icon
              name="hero-users"
              class="size-5 text-gray-400 group-hover:text-blue-600 dark:group-hover:text-blue-400"
            />
            <span>Users</span>
          </.link>
        </div>
      </nav>

      <!-- Bottom -->
      <div class="border-t border-gray-200 p-3 dark:border-gray-800">
        <!-- Theme -->
        <div class="flex items-center justify-between rounded-lg px-3 py-2 mb-2">
          <div class="flex items-center gap-3">
            <.icon
              name="hero-sun"
              class="size-5 text-gray-400 dark:hidden"
            />

            <.icon
              name="hero-moon"
              class="hidden size-5 text-gray-400 dark:block"
            />

            <span class="text-sm text-gray-600 dark:text-gray-400">
              Theme
            </span>
          </div>

          <.theme_toggle />
        </div>

        <!-- User -->
        <div
          class="flex items-center gap-3 rounded-lg p-3
                bg-gray-50 dark:bg-gray-900"
        >
          <div
            class="flex size-9 shrink-0 items-center justify-center
                  rounded-full bg-blue-100 text-blue-600
                  dark:bg-blue-900/50 dark:text-blue-400"
          >
            <.icon name="hero-user" class="size-5" />
          </div>
          <%= if user = get_user(@current_user) %>
          <div class="min-w-0 flex-1">
            <p class="truncate text-sm font-semibold text-gray-900 dark:text-white">
              <%= user.name %>
            </p>

            <p class="truncate text-xs text-gray-500 dark:text-gray-400">
             <%= user.role %>
            </p>
          </div>
          <% end %>

          <.link
            href={~p"/users/log-out"}
            method="delete"
            class="flex size-8 items-center justify-center rounded-lg
                  text-gray-400 hover:bg-red-50 hover:text-red-600
                  dark:hover:bg-red-950/30 dark:hover:text-red-400
                  transition"
            title="Log out"
          >
            <.icon name="hero-arrow-right-start-on-rectangle" class="size-5" />
          </.link>
        </div>
      </div>
    </aside>
    """
  end

 def navbar(assigns) do
  ~H"""
  <header
    class="flex h-16 shrink-0 items-center justify-between
           border-b border-gray-200 bg-white px-6
           dark:border-gray-800 dark:bg-gray-950"
  >
    <!-- Left -->
    <div>
      <h2 class="text-lg font-semibold text-gray-900 dark:text-white">
        {@title}
      </h2>

      <p class="text-xs text-gray-500 dark:text-gray-400">
        Manage your helpdesk tickets
      </p>
    </div>

    <!-- Right -->
    <div class="flex items-center gap-3">
      <!-- Notification -->
      <button
        type="button"
        class="relative flex size-9 items-center justify-center
               rounded-lg text-gray-500
               hover:bg-gray-100 hover:text-gray-700
               dark:text-gray-400 dark:hover:bg-gray-900 dark:hover:text-white
               transition"
      >
        <.icon name="hero-bell" class="size-5" />

        <span
          class="absolute right-2 top-2 size-1.5 rounded-full bg-red-500"
        >
        </span>
      </button>

      <!-- Divider -->
      <div class="h-6 w-px bg-gray-200 dark:bg-gray-800"></div>

      <!-- User -->
      <div class="flex items-center gap-2">
        <div
          class="flex size-8 items-center justify-center rounded-full
                 bg-blue-100 text-blue-600
                 dark:bg-blue-900/50 dark:text-blue-400"
        >
          <.icon name="hero-user" class="size-4" />
        </div>

        <div class="hidden sm:block">
          <p class="text-sm font-medium text-gray-900 dark:text-white">
            <%= elem(@current_user, 0).name %>
          </p>

          <p class="text-[11px] text-gray-500 dark:text-gray-400">
            <%= elem(@current_user, 0).role %>
          </p>
        </div>
      </div>
    </div>
  </header>
  """
  end

  defp get_user({user, _authenticated_at}), do: user
  defp get_user(%HelpdeskPtik.Accounts.User{} = user), do: user
  defp get_user(_), do: nil

end

defmodule HelpdeskPtikWeb.Live.LandingPage.LandingPg do
  use HelpdeskPtikWeb, :live_view

  def mount(_params, _sessions, socket) do
    {:ok, socket}
  end
  def render(assigns) do
    ~H"""
      <div class="w-full bg-gray-50 p-5  border-b border-gray-200 shadow flex justify-between dark:bg-gray-800 dark:border-b-gray-900">
        <div class="flex justify-center gap-2">
          <div class="flex size-9 items-center justify-center rounded-lg bg-blue-600">
            <.icon name="hero-lifebuoy" class="size-5 text-white" />
          </div>
          <div class="flex items-center">
            <h1 class="text-black dark:text-white">HELPDESK</h1>
          </div>
        </div>
        <div class="flex gap-2">
          <.link
            href={~p"/users/register"}
            class="block flex items-center gap-3 rounded-lg px-3 py-2.5
                  text-sm font-medium text-gray-600 bg-gray-150
                  hover:bg-blue-50 hover:text-blue-600
                  dark:text-gray-400 dark:hover:bg-blue-950/40 dark:hover:text-blue-400
                  transition dark:text-white"
          >

            <span>Register</span>
          </.link>

          <.link
            href={~p"/users/log-in"}
            class="block flex items-center gap-3 rounded-lg px-3 py-2.5
                  text-sm font-medium text-white bg-blue-400
                  hover:bg-blue-50 hover:text-blue-600
                  dark:text-gray-400 dark:hover:bg-blue-950/40 dark:hover:text-blue-400
                  transition dark:text-white"
          >

            <span>Login</span>
          </.link>
        </div>
      </div>


      <Layouts.flash_group flash={@flash} />
    """
  end
end

defmodule HelpdeskPtikWeb.Live.Technician.TicketLive.Dashboard do
  alias HelpdeskPtikWeb.Helper.HelperTask
  use HelpdeskPtikWeb, :live_view
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Helper.Style

  @impl true
  def mount(_params, session, socket) do
      current_user =
        if user_token = session["user_token"] do
          case Accounts.get_user_by_session_token(user_token) do
            {user, _timestap} -> user
            nil -> nil
          end

        end

        cond do
          is_nil(current_user) ->
            {:ok, socket
              |> Phoenix.LiveView.put_flash(
                :error,
                "Silakan login terlebih dahulu."
              )
              |> Phoenix.LiveView.redirect(to: ~p"/users/log-in")
            }
          true ->
            case current_user.role do
              "technician" ->

                if connected?(socket) do
                  Phoenix.PubSub.subscribe(HelpdeskPtik.PubSub, "technician:#{current_user.id}")
                end
                 # subscribe pubsub notifications
                if connected?(socket) do
                  Phoenix.PubSub.subscribe(HelpdeskPtik.PubSub, "notifications:technician:#{current_user.id}")
                end

                all_notifications_user = Helpdesk.get_all_notification_by_user(current_user.id)
                notification_user = Helpdesk.get_notifications_by_user(current_user.id)

                sum_rate = Helpdesk.sum_rating(current_user.id)
                technician_ratings = Helpdesk.get_rating_technician(current_user.id)
                rating_chart_labels =
                    Enum.map(technician_ratings, fn feedback ->
                      Calendar.strftime(feedback.inserted_at, "%d %b")
                    end)
                rating_chart_values =
                    Enum.map(technician_ratings, fn feedback -> feedback.rating end)
                average_rating = HelperTask.average_rating(sum_rate.sum_rating, length(technician_ratings))

                rating_distribution = Helpdesk.get_technician_rating_distribution(socket.assigns.current_scope.user.id, 30)

                stats = Helpdesk.get_stats_dashboard_technician(current_user.id)
                IO.inspect(stats, label: "HASIL STATISTIK DASHBOARD")
                count_ticket_done = stats.total_ticket_done
                avg_resolution_hours = stats.avg_resolution_hours
                avg_rating = stats.avg_rating
                count_reviews = stats.total_reviews
                page = 1
                per_page = 5

                {:ok,
                  socket
                    |> assign(:current_user, current_user)
                    |> assign(:ticket, Helpdesk.list_ticket_technician(current_user.id))
                    |> assign(:sidebar_collapsed, false)
                    |> assign(:mobile_sidebar_open, false)
                    |> assign(:notifications, notification_user)
                    |> assign(:all_notifications_user, all_notifications_user)
                    |> assign(:show_notifications, false)
                    |> assign(:show_all_notifications, false)
                    |> assign(:show_profile, false)
                    |> assign(:average_rating, average_rating)
                    |> assign(:total_feedbacks, length(technician_ratings))
                    |> assign(:rating_progress_offset, HelperTask.calculate_rating_offset(average_rating))
                    |> assign(:rating_chart_labels, rating_chart_labels)
                    |> assign(:rating_chart_values, rating_chart_values)
                    |> assign( rating_period: "30")
                    |> assign(:rating_distribution, rating_distribution)
                    |> assign(:count_ticket_done, count_ticket_done)
                    |> assign(:avg_resolution_hours, avg_resolution_hours)
                    |> assign(:avg_rating, avg_rating)
                    |> assign(:count_reviews, count_reviews)
                    |> assign(:technician_comment, Helpdesk.get_comment_technician_limit(current_user.id))
                    |> assign(:recent_activities, Helpdesk.get_all_history_technician_limit(current_user.id))
                    |> assign(:show_modal_feedback, false)
                    |> assign(:page, page)
                    |> assign(:per_page, per_page)
                    |> assign(:count_comment, nil)
                    |> assign(:count_pages, nil)
                }
              _ ->
                {:ok, socket
                  |> put_flash(:error, "Kamu tidak diizinkan untuk mwngakses ticket ini.")
                  |> redirect(to: ~p"/users/log-in")
                }
            end
        end
    end

  @impl true
  def handle_params(_params, uri, socket) do
    {:noreply,
      socket
        |> assign(:current_path, URI.parse(uri).path)}
  end

  @impl true
  def handle_event("toggle-sidebar", _params, socket) do
    {:noreply,
      update(socket, :sidebar_collapsed, fn collapsed ->
        not collapsed
      end)}
  end

  def handle_event("toggle-mobile-sidebar", _params, socket) do
  {:noreply,
   update(socket, :mobile_sidebar_open, &(!&1))}
  end

  def handle_event("close-mobile-sidebar", _params, socket) do
    {:noreply, assign(socket, :mobile_sidebar_open, false)}
  end

  @impl true
  def handle_event("notification-button", _, socket) do
    {:noreply,
      socket
        |> assign(show_notifications: true)}
  end

  @impl true
  def handle_event("close-notifications", _, socket) do
    {:noreply,
      socket
        |> assign(show_notifications: false)
    }
  end

  @impl true
  def handle_event("read-notification", %{"id" => id, "ticket-id" => ticket_id}, socket) do
    technician_id = socket.assigns.current_user.id

    ticket = Helpdesk.get_ticket_for_technician(ticket_id, technician_id)
    Helpdesk.read_notification(id)

    cond do
      is_nil(ticket) ->
        {:noreply,
        socket
        |> put_flash(:error, "Tiket tidak ditemukan atau tidak dapat diakses.")
        |> push_navigate(to: ~p"/technician/tickets")}

      not is_nil(ticket.user_cancelled_at) ->
        {:noreply,
        socket
        |> put_flash(:warning, "Tiket ini sudah dibatalkan oleh pengguna.")
        |> push_navigate(to: ~p"/technician/tickets")}

      not is_nil(ticket.user_deleted_at) ->
        {:noreply,
        socket
        |> put_flash(:warning, "Tiket ini sudah dihapus oleh pengguna.")
        |> push_navigate(to: ~p"/technician/tickets")}

      true ->
        {:noreply,
        socket
        |> push_navigate(to: ~p"/technician/tickets/#{ticket.id}")}
    end
  end

  @impl true
  def handle_event("all-notifications", _, socket) do
    user_id = socket.assigns.current_user.id
    notifications = Helpdesk.get_all_notification_by_user(user_id)

    if socket.assigns.show_all_notifications do
      {:noreply,
        socket
          |> assign(:notifications, notifications)
          |> assign(:show_all_notifications, false)}
    else
      {:noreply,
        socket
          |> assign(:notifications, notifications)
          |> assign(:show_all_notifications, true)}
    end
  end

  @impl true
  def handle_event("modal_delete_notification", %{"id" => id}, socket) do
    {:noreply, socket
    |> assign(:show_modal_delete, true)
    |> assign(:delete_notification_id, id)}
  end

  @impl true
  def handle_event("cancel", _,socket) do
    {:noreply,
      socket
        |> assign(:show_modal_delete, false)
        |> assign(:delete_notification_id, nil)}
  end

  @impl true
  def handle_event("delete_notification", _, socket) do
    notification_id = String.to_integer(socket.assigns.delete_notification_id)
    case Helpdesk.delete_notification(notification_id) do
      {:ok, _notification} ->
      {:noreply,
       socket
       |> update(:notifications, fn notifications ->
         Enum.reject(notifications, fn notification ->
           notification.id == notification_id
         end)
       end)
       |> assign(:show_modal_delete, false)
       |> assign(:delete_notification_id, nil)
       |> put_flash(:info, "Berhasil menghapus notifikasi.")}

    {:error, _changeset} ->
      {:noreply,
       put_flash(socket, :error, "Gagal menghapus notifikasi")}
    end
  end

  @impl true
  def handle_event("change-rating-period", %{"period" => period}, socket) do
    technician_id = socket.assigns.current_user.id

    feedbacks =
      case period do
        "7" -> Helpdesk.get_technician_rating_chart(technician_id, 7)
        "30" -> Helpdesk.get_technician_rating_chart(technician_id, 30)
        "90" -> Helpdesk.get_technician_rating_chart(technician_id, 90)
        "all" -> Helpdesk.get_technician_rating_chart(technician_id, :all)
        _ -> Helpdesk.get_technician_rating_chart(technician_id, 30)
      end

    labels =
      Enum.map(feedbacks, fn item ->
        Calendar.strftime(item.inserted_at, "%d %b")
      end)

    values =
      Enum.map(feedbacks, fn item ->
        item.rating
      end)

    distribution =
      Helpdesk.get_technician_rating_distribution(
        technician_id,
        case period do
          "7" -> 7
          "30" -> 30
          "90" -> 90
          "all" -> :all
          _ -> 30
        end
      )

    {:noreply,
      socket
      |> assign(:rating_period, period)
      |> assign(:rating_chart_labels, labels)
      |> assign(:rating_chart_values, values)
      |> assign(:rating_distribution, distribution)

    }
  end

  @impl true
  def handle_event("open-modal-feedback", _params, socket) do
    case Helpdesk.get_comment_technician(socket.assigns.current_user.id) do
      nil ->
        {:error, socket}

      comment ->
        {paginated_comment, count_comment, count_pages} =
          HelperTask.pagination(comment, socket.assigns.page, socket.assigns.per_page)
        {:noreply,
          socket
            |> assign(:technician_comment, paginated_comment)
            |> assign(:all_technician_comment, comment)
            |> assign(:show_modal_feedback, true)
            |> assign(:count_pages, count_pages)
            |> assign(:count_comment, count_comment)
        }

    end
  end

  @impl true
  def handle_event("close-modal-feedback", _params, socket) do
    {:noreply,
      socket
        |> assign(:show_modal_feedback, false)
        |> assign(:technician_comment,
           Helpdesk.get_comment_technician_limit(socket.assigns.current_user.id)
           )
        |> assign(:all_technician_comment, nil)
    }
  end

  @impl true
  def handle_event("change-page", %{"page" => page}, socket) do
    page = String.to_integer(page)

    {comment, count_comment, count_pages} =
      HelperTask.pagination(socket.assigns.all_technician_comment, page, socket.assigns.per_page)

    {:noreply,
      socket
        |> assign(:page, page)
        |> assign(:technician_comment, comment)
        |> assign(:show_modal_feedback, true)
        |> assign(:count_comment, count_comment)
        |> assign(:count_pages, count_pages)
    }
  end

  @impl true
  def handle_event("open-profile", _, socket) do
    {:noreply, update(socket, :show_profile, &(!&1))}
  end


  @impl true
  def handle_info({:notifications, notifications}, socket) do
    {:noreply,
      socket
      |> update(:notifications, fn notifications_info ->
        [notifications | notifications_info]
      end)
  }
  end


  @impl true
  def handle_info({:feedback, _feedback}, socket) do
    technician_id = socket.assigns.current_user.id

    sum_rate = Helpdesk.sum_rating(technician_id)
    technician_ratings = Helpdesk.get_rating_technician(technician_id)
    rating_chart_labels =
        Enum.map(technician_ratings, fn feedback ->
          Calendar.strftime(feedback.inserted_at, "%d %b")
        end)
    rating_chart_values =
        Enum.map(technician_ratings, fn feedback -> feedback.rating end)
    average_rating = HelperTask.average_rating(sum_rate.sum_rating, length(technician_ratings))

    rating_distribution = Helpdesk.get_technician_rating_distribution(technician_id, 30)

    stats = Helpdesk.get_stats_dashboard_technician(technician_id)

    {:noreply,
      socket
      |> assign(:total_reviews, stats.total_reviews)
      |> assign(:avg_rating, stats.avg_rating)
      |> assign(:total_ticket_done, stats.total_ticket_done)
      |> assign(:avg_resolution_hours, stats.avg_resolution_hours)
      |> assign(:average_rating, average_rating)
      |> assign(:total_feedbacks, length(technician_ratings))
      |> assign(:rating_progress_offset, HelperTask.calculate_rating_offset(average_rating))
      |> assign(:rating_chart_labels, rating_chart_labels)
      |> assign(:rating_chart_values, rating_chart_values)
      |> assign( rating_period: "30")
      |> assign(:rating_distribution, rating_distribution)
      |> assign(:count_ticket_done, stats.total_ticket_done)
      |> assign(:avg_resolution_hours, stats.avg_resolution_hours)
      |> assign(:avg_rating, stats.avg_rating)
      |> assign(:count_reviews, stats.total_reviews)
      |> assign(:technician_comment, Helpdesk.get_comment_technician_limit(technician_id))
    }
  end

  @impl true
  def render(assigns) do
    ~H"""
      <div class={[
        "min-h-screen bg-blue-50/50 text-gray-900 dark:bg-gray-900 dark:text-white font-poppins",
        if(@show_modal_feedback, do: "h-screen overflow-hidden", else: "overflow-auto")
      ]}>
        <Layouts.sidebar
          current_user={@current_user}
          current_path={@current_path}
          sidebar_collapsed={@sidebar_collapsed}
          mobile_sidebar_open={@mobile_sidebar_open}
        />

        <div class={[
          "flex min-h-screen min-w-0 flex-1 flex-col",
          "transition-[margin] duration-300 ease-in-out",
          @sidebar_collapsed && "lg:ml-16",
          !@sidebar_collapsed && "lg:ml-60"
        ]}>

          <Layouts.navbar
            title="Dashboard"
            description="Pantau laporan dan layanan bantuan anda di sini."
            current_user={@current_user}
            notifications={@notifications} all_notifications_user={@all_notifications_user}
            show_notifications={@show_notifications}
            show_all_notifications={@show_all_notifications}
            sidebar_collapsed={@sidebar_collapsed}
            mobile_sidebar_open={@mobile_sidebar_open}
            show_profile={@show_profile}
          />

          <main class="flex-1 min-w-0 w-full overflow-x-hidden">
            <section class="relative w-full min-w-0 bg-linear-to-r from-blue-50 via-blue-100 to-sky-100 px-6 flex flex-col lg:flex-row lg:justify-between overflow-hidden">
              <div class="absolute inset-0 pointer-events-none overflow-hidden">

                <div class="absolute -right-20 -top-36 w105 h-[105
                            rounded-full bg-blue-400/20 blur-[2px]">
                </div>

                <div class="absolute -right-5 -bottom-64 w-120 h-120
                            rounded-full bg-blue-500/15 blur-[1px]">
                </div>

                <div class="absolute right-[35%] -top-16 w-32 h-32
                            rounded-full bg-sky-400/20 blur-sm">
                </div>

                <div class="absolute right-[25%] bottom-14 w-36 h-36
                            rounded-full bg-blue-300/30 blur-sm">
                </div>

                <div class="absolute right-[8%] top-8 w-16 h-16
                            rounded-full bg-indigo-400/15 blur-sm">
                </div>

                <div class="absolute -left-16 -top-20 w-48 h-48
                            rounded-full bg-blue-300/20 blur-xl">
                </div>

              </div>

              <div class="relative flex gap-3 items-center justify-start py-5 w-full lg:w-[60%] z-1">

                <div class="shrink-0 flex items-center justify-center w-12 h-12 rounded-xl bg-white/70 shadow-sm">
                  <iconify-icon
                    icon="solar:widget-2-bold"
                    width="30"
                    height="30"
                    class="text-blue-600">
                  </iconify-icon>
                </div>

                <div class="flex flex-col items-start justify-center gap-1">
                  <span class="text-lg font-bold text-blue-950">
                    Selamat Datang <%= @current_user.name %>!
                  </span>

                  <span class="text-sm text-blue-900/70">
                    Berikut ringkasan performa dan ulasan pengguna Anda hari ini.
                  </span>
                </div>
              </div>

              <div class="relative flex-1 min-h-40 lg:min-h-0 items-center justify-center lg:justify-end pr-0 lg:pr-10 z-1 hidden sm:hidden
              lg:flex">

                <img
                  src={~p"/images/laptop-dashboard.png"}
                  class="relative w-40 lg:w-52 object-contain drop-shadow-xl z-2"
                />

              </div>

            </section>

            <section class="grid grid-cols-2 sm:grid-cols-2 lg:grid-cols-4 gap-4 py-3 px-6">
              <div class="relative overflow-hidden flex items-start w-full min-w-0 rounded-xl shadow p-3 gap-2 dark:border dark:border-gray-700">
                <div class="absolute -right-8 -bottom-12 w-40 h-32 pointer-events-none">

                  <div class="absolute right-0 bottom-0 w-36 h-28
                              rounded-[60%_40%_0_0]
                              bg-linear-to-br from-blue-200/20 to-blue-400/30
                              blur-sm rotate-[-15deg]">
                  </div>

                  <div class="absolute -top-3 left-2 w-20 h-16
                              rounded-full bg-blue-200/30 blur-md">
                  </div>

                  <div class="absolute -top-5 right-4 w-16 h-14
                              rounded-full bg-blue-200/30 blur-md">
                  </div>

                </div>
                <div class="bg-blue-100 rounded-full w-fit h-fit p-1 flex items-center">
                   <.icon name="hero-ticket-solid"
                    class="w-8 h-8 text-blue-600"/>
                </div>

                <div class="flex flex-col gap-1">
                  <span class="text-sm font-semibold">Ticket Diselesaikan</span>
                  <span class="text-lg font-bold"><%= @count_ticket_done %></span>
                </div>
              </div>
              <div class="relative overflow-hidden flex items-start w-full min-w-0 rounded-lg shadow p-3 gap-2 dark:border dark:border-gray-700">
                <div class="absolute -right-8 -bottom-12 w-40 h-32 pointer-events-none">

                  <div class="absolute right-0 bottom-0 w-36 h-28
                              rounded-[60%_40%_0_0]
                              bg-linear-to-br from-orange-200/20 to-orange-400/30
                              blur-sm rotate-[-15deg]">
                  </div>

                  <div class="absolute -top-3 left-2 w-20 h-16
                              rounded-full bg-orange-200/30 blur-md">
                  </div>

                  <div class="absolute -top-5 right-4 w-16 h-14
                              rounded-full bg-orange-200/30 blur-md">
                  </div>

                </div>
                <div class="bg-orange-100 rounded-full w-fit h-fit p-1 flex items-center">
                   <.icon name="hero-clock-solid"
                    class="w-8 h-8 text-orange-600"/>
                </div>

                <div class="flex flex-col gap-1">
                  <span class="text-sm font-semibold">Rata-Rata Penyelesaian</span>
                  <span class="text-lg font-bold"><%= @avg_resolution_hours %></span>
                </div>
              </div>

              <div class="relative overflow-hidden flex items-start w-full min-w-0 rounded-lg shadow p-3 gap-2 dark:border dark:border-gray-700">
                <div class="absolute -right-8 -bottom-12 w-40 h-32 pointer-events-none">

                  <div class="absolute right-0 bottom-0 w-36 h-28
                              rounded-[60%_40%_0_0]
                              bg-linear-to-br from-yellow-200/20 to-yellow-400/30
                              blur-sm rotate-[-15deg]">
                  </div>

                  <div class="absolute -top-3 left-2 w-20 h-16
                              rounded-full bg-yellow-200/30 blur-md">
                  </div>

                  <div class="absolute -top-5 right-4 w-16 h-14
                              rounded-full bg-yellow-200/30 blur-md">
                  </div>

                </div>
                <div class="bg-yellow-100 rounded-full w-fit h-fit p-1 flex items-center">
                  <.icon name="hero-star-solid"
                    class="w-8 h-8 text-amber-400"/>
                </div>

                <div class="flex flex-col gap-1">
                  <span class="text-sm font-semibold">Rating Anda</span>
                  <span class="text-lg font-bold"><%= @avg_rating %> / 5</span>
                </div>
              </div>

              <div class="relative overflow-hidden flex items-start w-full min-w-0 rounded-lg shadow p-3 gap-2 dark:border dark:border-gray-700">
                <div class="absolute -right-8 -bottom-12 w-40 h-32 pointer-events-none">

                  <div class="absolute right-0 bottom-0 w-36 h-28
                              rounded-[60%_40%_0_0]
                              bg-linear-to-br from-green-200/20 to-green-400/30
                              blur-sm rotate-[-15deg]">
                  </div>

                  <div class="absolute -top-3 left-2 w-20 h-16
                              rounded-full bg-green-200/30 blur-md">
                  </div>

                  <div class="absolute -top-5 right-4 w-16 h-14
                              rounded-full bg-green-200/30 blur-md">
                  </div>

                </div>
                <div class="bg-green-100 rounded-full w-fit h-fit p-1 flex items-center">
                  <.icon name="hero-chat-bubble-oval-left-ellipsis-solid"
                    class="w-8 h-8 text-green-600"/>
                </div>

                <div class="flex flex-col gap-1">
                  <span class="text-sm font-semibold">Total Ulasan</span>
                  <span class="text-lg font-bold"><%= @count_reviews %></span>
                </div>
              </div>

            </section>

            <section class="grid grid-cols-1 sm:grid-cols-1 lg:grid-cols-3 py-2 px-6 gap-4">
              <div class="col-span-1 sm:col-span-1 lg:col-span-2 w-full min-w-0 px-4 py-3 bg-white shadow rounded-xl
                dark:bg-gray-800">
                <div class="flex flex-col lg:flex-row lg:justify-between gap-4">
                  <div class="flex items-center gap-3">
                    <div class="w-10 h-10 rounded-xl bg-blue-50 flex items-center justify-center dark:bg-blue-950">
                      <iconify-icon
                        icon="solar:chart-2-bold"
                        width="24"
                        class="text-blue-600"
                      />
                    </div>

                    <div>
                      <h3 class="text-base font-bold text-gray-900 dark:text-white">
                        Performa Rating
                      </h3>

                      <p class="text-xs text-gray-500 mt-1">
                        Perkembangan rating Anda dalam periode terakhir
                      </p>
                    </div>
                  </div>
                  <div class="flex items-center justify-end lg:justify-center">
                    <form phx-change="change-rating-period">
                      <select
                        name="period"
                        value={@rating_period}
                        class="rounded-full p-2 border border-gray-300 text-xs bg-white text-gray-700 outline-none focus:border-blue-500 dark:bg-gray-800 dark:text-white dark:border-gray-700"
                      >
                        <option value="7" selected={@rating_period == "7"}>7 hari terakhir</option>
                        <option value="30" selected={@rating_period == "30"}>30 hari terakhir</option>
                        <option value="90" selected={@rating_period == "90"}>90 hari terakhir</option>
                        <option value="all" selected={@rating_period == :all}>Semua Waktu</option>
                      </select>
                    </form>
                  </div>
                </div>

                <div class="w-full min-w-0 flex flex-col lg:flex-row items-center gap-5">
                  <div class="flex flex-col items-center justify-center
                              w-full lg:w-[38%] shrink-0 py-5">
                    <div class="relative w-40 h-40">

                      <svg
                        viewBox="0 0 220 220"
                        class="w-full h-full -rotate-135"
                        xmlns="http://www.w3.org/2000/svg"
                      >

                        <circle
                          cx="110"
                          cy="110"
                          r="88"
                          fill="none"
                          stroke="#DBEAFE"
                          stroke-width="10"
                          stroke-linecap="round"
                          stroke-dasharray="414.69 552.92"
                        />

                        <circle
                          id="rating-progress"
                          phx-hook="progressRating"
                          data-offset={@rating_progress_offset}
                          cx="110"
                          cy="110"
                          r="88"
                          fill="none"
                          stroke="#3B82F6"
                          stroke-width="10"
                          stroke-linecap="round"
                          stroke-dasharray="414.69 552.92"
                          stroke-dashoffset="414.69"
                          class="transition-[stroke-dashoffset] duration-1000 ease-out"
                        />

                      </svg>

                      <div class="absolute inset-0 flex flex-col items-center justify-center">
                        <span class="text-3xl font-bold tracking-tight text-blue-950 dark:text-white">
                          <%= :erlang.float_to_binary(@average_rating, decimals: 1) %>
                        </span>

                        <span class="text-lg text-gray-500 mt-1">/ 5</span>
                      </div>

                    </div>

                    <%!-- icon stars --%>
                    <div class="flex items-center justify-center gap-1.5 -mt-2">
                      <%= for indeks <- 1..5 do %>
                        <iconify-icon
                          icon="solar:star-bold"
                          width="20"
                          height="20"
                          class={if indeks <= round(@average_rating), do: "text-amber-400", else: "text-gray-200"}
                        />
                      <% end %>
                    </div>

                    <%!-- total feedback --%>
                    <p class="text-sm font-medium text-gray-600 dark:text-gray-400 mt-3">
                      <%= if(@total_feedbacks == 0 or @total_feedbacks == nil) do %>
                        Belum ada ulasan
                      <% else %>
                        Dari <%= @total_feedbacks %> ulasan
                      <% end %>
                    </p>

                  </div>
                 <div class="relative flex-1 min-w-0 w-full
                     h-55 lg:h-65 mt-2">

                     <canvas
                        id="technician-rating-chart"
                        phx-hook="RatingChart"
                        data-labels={Jason.encode!(@rating_chart_labels)}
                        data-values={Jason.encode!(@rating_chart_values)}
                        class="block w-full h-full"
                      >
                      </canvas>
                  </div>


                </div>
              </div>

              <div class="bg-white rounded-2xl border border-slate-100
                  shadow-sm p-3 sm:p-4 dark:bg-gray-800 dark:border-gray-700">
                <div class="flex items-center gap-3 mb-7">
                  <div class="flex items-center justify-center
                              w-10 h-10 rounded-xl bg-amber-50">
                    <.icon name="hero-star-solid"
                          class="w-6 h-6 text-amber-400"/>
                  </div>

                  <div>
                    <h3 class="text-lg font-bold text-slate-900 dark:text-white">
                      Distribusi Rating
                    </h3>
                    <p class="text-xs text-slate-500">
                      Sebaran penilaian dari pengguna
                    </p>
                  </div>
                </div>

                <div class="space-y-5">

                  <%= for item <- @rating_distribution do %>
                    <div class="flex items-center gap-3 sm:gap-4">
                      <div class="w-19 shrink-0">
                        <span class="text-sm font-medium text-slate-700 dark:text-white">
                          {item.rating} Bintang
                        </span>
                      </div>

                      <div class="flex-1 h-3 rounded-full
                                  bg-slate-100 overflow-hidden">

                        <div
                          class="h-full rounded-full bg-blue-500
                                transition-all duration-700 ease-out"
                          style={"width: #{item.percentage}%"}
                        >
                        </div>

                      </div>

                      <div class="w-10 shrink-0 text-right">
                        <span class="text-sm font-bold text-slate-800
                              tabular-nums">
                          {item.percentage}%
                        </span>
                      </div>

                    </div>
                  <% end %>

                </div>

                <div class="mt-6 pt-4 border-t border-slate-100
                            flex items-center justify-between dark:border-gray-700">

                  <span class="text-xs text-slate-500 dark:text-white">
                    Total ulasan
                  </span>

                  <span class="text-sm font-semibold text-slate-700 dark:text-white">
                    {Enum.reduce(@rating_distribution, 0, fn item, acc ->
                      acc + item.count
                    end)} ulasan
                  </span>

                </div>

              </div>
            </section>

            <section class="grid grid-cols-1 sm:grid-cols-1 lg:grid-cols-3 py-2 px-6 gap-4">
              <div class="col-span-1 sm:col-span-1 lg:col-span-2 w-full min-w-0 px-4 py-3 bg-white shadow rounded-xl flex flex-col gap-2
                dark:bg-gray-800">
                <div class="flex justify-between min-w-0 w-full items-center border-b border-gray-200 pb-2 flex-col sm:flex-col lg:flex-row gap-2
                 dark:border-gray-700">
                  <div class="flex gap-2 w-full items-start sm:items-start lg:items-center">
                    <div class="rounded-xl bg-blue-50 p-1">
                      <.icon name="hero-chat-bubble-oval-left-ellipsis-solid"
                        class="w-8 h-8 text-blue-600"/>
                    </div>
                    <span class="text-md font-bold">Ulasan Pengguna Terbaru</span>
                  </div>
                  <button type="button" phx-click="open-modal-feedback" class="flex gap-1 text-blue-600 text-xs w-full items-center justify-end sm:justify-end">
                    <span>Lihat Semua</span>
                    <.icon name="hero-arrow-right" class="size-3"/>
                  </button>
                </div>
                <div class="w-full min-w-0 flex flex-col gap-3">
                <%= for comment <- @technician_comment do %>
                  <div class="w-full flex flex-col sm:flex-col lg:flex-row justify-between px-2 gap-1">
                    <div class="flex items-start gap-3 w-full sm:w-full lg:w-[80%] min-w-0">
                      <div class="bg-blue-200 text-blue-600 shadow rounded-full flex items-center justify-center p-1 shrink-0">
                        <.icon name="hero-user-solid" class="size-8" />
                      </div>

                      <div class="flex flex-col gap-2 flex-1 min-w-0">
                        <div class="flex items-center gap-1 min-w-0 flex-wrap">
                          <span class="text-sm font-semibold">
                            <%= comment.name_user %>
                          </span>

                          <span class="text-[10px] rounded-full bg-blue-100 text-blue-600 font-semibold px-1 shrink-0">
                            <%= String.capitalize(comment.role_user) %>
                          </span>
                        </div>

                        <div class="flex items-center gap-1.5 -mt-2">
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
              </div>
              <div class="bg-white border border-gray-100 rounded-2xl shadow-sm p-5 dark:text-white dark:border-gray-700 dark:bg-gray-800">
                <div class="flex items-center justify-between mb-5">
                  <div class="flex flex-col gap-1">
                    <h3 class="text-sm font-bold text-gray-800 dark:text-white">
                      Aktivitas Terbaru
                    </h3>
                    <p class="text-xs text-gray-400">
                      Pantau perkembangan aktivitas penanganan tiket
                    </p>
                  </div>

                  <div class="flex items-center gap-1.5 rounded-full bg-green-50 px-2.5 py-1">
                    <span class="size-1.5 rounded-full bg-green-500 animate-pulse"></span>
                    <span class="text-[10px] font-semibold text-green-600">
                      Aktivitas
                    </span>
                  </div>
                </div>

                <div class="flex flex-col">
                  <%= if @recent_activities != [] do %>
                    <%= for {activity, index} <- Enum.with_index(@recent_activities) do %>
                      <div class="flex gap-3 relative pb-5 last:pb-0">

                        <div class="flex flex-col items-center shrink-0">
                          <div class={[
                            "size-9 rounded-full flex items-center justify-center",
                            Style.color_log_ticket(activity.label)
                          ]}>
                            <.icon
                              name={Style.icon_log_ticket(activity.label)}
                              class="size-4"
                            />
                          </div>

                          <%= if index < length(@recent_activities) - 1 do %>
                            <div class="w-px flex-1 bg-gray-100 mt-2"></div>
                          <% end %>
                        </div>

                        <%!-- Activity Content --%>
                        <div class="flex items-center justify-between gap-1 min-w-0 flex-1 pt-0.5">

                          <div class="flex flex-col items-start">
                            <span class="text-xs font-semibold text-gray-800 dark:text-white">
                              <%= activity.title %>
                            </span>
                            <p class="text-xs text-gray-500 leading-relaxed wrap-break-word dark:text-gray-400">
                              <%= activity.description %>
                            </p>

                          </div>
                          <% {tanggal, jam} = HelperTask.convert_utc_datetime(activity.inserted_at) %>
                          <div class="flex flex-col min-w-18.5 text-right">
                            <span class="text-[10px] font-medium text-gray-600 dark:text-white">
                              <%= tanggal %>
                            </span>
                            <span class="text-[10px] text-gray-400">
                              <%= jam %> WIB
                            </span>
                          </div>
                        </div>
                      </div>
                    <% end %>
                  <% else %>
                  <div class="flex flex-col items-center justify-center py-10 text-center">
                    <div class="size-12 rounded-2xl bg-blue-50 flex items-center justify-center mb-3">
                      <.icon name="hero-clock" class="size-6 text-blue-400" />
                    </div>

                    <p class="text-sm font-semibold text-gray-700">
                      Belum Ada Aktivitas
                    </p>

                    <p class="text-xs text-gray-400 mt-1 max-w-55">
                      Aktivitas penanganan ticket akan muncul di sini.
                    </p>
                  </div>
                  <% end %>
                </div>
              </div>

            </section>


          </main>
        </div>
      </div>
      <Layouts.flash_group flash={@flash} />
      <Layouts.modal_feedback show_modal_feedback={@show_modal_feedback} technician_comment={@technician_comment} per_page={@per_page} page={@page}
      count_comment={@count_comment} count_pages={@count_pages} />
    """
  end
end

defmodule HelpdeskPtikWeb.Live.User.TicketLive.Index do
  use HelpdeskPtikWeb, :live_view
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtikWeb.Helper.Style
  alias HelpdeskPtikWeb.Helper.HelperTask

  # alias HelpdeskPtik.Helpdesk.Ticket

  @impl true
  def mount(_params, session, socket) do
    IO.inspect(session, label: "SESSION")
    IO.inspect(socket.assigns, label: "ASSIGNS")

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
              "user" ->
                tickets = Helpdesk.list_tickets_user(current_user.id)
                  all_notifications_user = Helpdesk.get_all_notification_by_user(current_user.id)
                  notification_user = Helpdesk.get_notifications_by_user(current_user.id)

                  if connected?(socket) do
                      Phoenix.PubSub.subscribe(
                        HelpdeskPtik.PubSub,
                        "notifications:user:#{current_user.id}"
                      )
                  end

                  if connected?(socket) do
                      Phoenix.PubSub.subscribe(
                        HelpdeskPtik.PubSub,
                        "user:#{socket.assigns.current_scope.user.id}"
                      )
                  end

                  count_ticket_comparison =  Helpdesk.get_ticket_monthly_comparison(current_user.id, "")
                  count_ticket_comparison_on_progress = Helpdesk.get_ticket_monthly_comparison(current_user.id, "on_progress")
                  count_ticket_comparison_done = Helpdesk.get_ticket_monthly_comparison(current_user.id, "done")
                  page = 1
                  per_page = 3

                  filtered_ticket = tickets
                  {filtered_tickets, count_ticket, count_pages} =
                    HelperTask.pagination(filtered_ticket, page, per_page)

                  {:ok,
                    socket
                      |> assign(:current_user, current_user)
                      |> assign(:tickets, tickets)
                      |> assign(:notifications, notification_user)
                      |> assign(:all_notifications_user, all_notifications_user)
                      |> assign(:show_notifications, false)
                      |> assign(:show_all_notifications, false)
                      |> assign(:show_modal_delete, false)
                      |> assign(:show_modal_edit, false)
                      |> assign(:delete_notification_id, nil)
                      |> assign(:edit_ticket_data, nil)
                      |> assign(:sidebar_collapsed, false)
                      |> assign(:mobile_sidebar_open, false)
                      |> assign(:all_ticket, Helpdesk.list_tickets_user(current_user.id))
                      |> assign(:count_ticket_comparison, count_ticket_comparison)
                      |> assign(:count_ticket_comparison_on_progress, count_ticket_comparison_on_progress)
                      |> assign(:count_ticket_comparison_done, count_ticket_comparison_done)
                      |> assign(:filtered_tickets, filtered_tickets)
                      |> assign(:filtered_all_tickets, tickets)
                      |> assign(:search, "")
                      |> assign(:category, "")
                      |> assign(:priority, "")
                      |> assign(:date_range, "")
                      |> assign(:all_tab, true)
                      |> assign(:active_tab, "all")
                      |> assign(:page, page)
                      |> assign(:per_page, per_page)
                      |> assign(:count_pages, count_pages)
                      |> assign(:count_ticket, count_ticket)
                      |> assign(:show_filter, false)
                      |> assign(:active_filter, nil)
                      |> assign(:selected_category, "")
                      |> assign(:selected_priority, "")
                      |> assign(:selected_date_range, "")
                      |> assign(:list_filter, [])
                      |> assign(:open_ticket_menu, nil)
                      |> assign(:show_modal_edit, false)
                      |> assign(:archive_ticket_data, nil)
                      |> assign(:show_modal_archive, false)
                      |> assign(:pin_data, nil)
                      |> assign(:show_profile, false)
                      |> assign(:modal_cancel_ticket, false)
                      |> assign(:cancel_ticket_data, nil)
                      |> assign(:list_category, Helpdesk.list_categories())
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
  def handle_event("toggle-mobile-sidebar", _params, socket) do
  {:noreply,
   update(socket, :mobile_sidebar_open, &(!&1))}
  end

  @impl true
  def handle_event("close-mobile-sidebar", _params, socket) do
    {:noreply, assign(socket, :mobile_sidebar_open, false)}
  end

  @impl true
  def handle_event("toggle-sidebar", _params, socket) do
    {:noreply,
      update(socket, :sidebar_collapsed, fn collapsed ->
        not collapsed
      end)
    }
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

    ticket = Helpdesk.get_ticket_for_user(ticket_id, technician_id)
    Helpdesk.read_notification(id)

    cond do
      is_nil(ticket) ->
        {:noreply,
        socket
        |> put_flash(:error, "Tiket tidak ditemukan atau tidak dapat diakses.")
        |> push_navigate(to: ~p"/tickets")}

      not is_nil(ticket.user_cancelled_at) ->
        {:noreply,
        socket
        |> put_flash(:warning, "Tiket ini sudah dibatalkan oleh pengguna.")
        |> push_navigate(to: ~p"/tickets")}

      not is_nil(ticket.user_deleted_at) ->
        {:noreply,
        socket
        |> put_flash(:warning, "Tiket ini sudah dihapus oleh pengguna.")
        |> push_navigate(to: ~p"/tickets")}

      true ->
        {:noreply,
        socket
        |> push_navigate(to: ~p"/tickets/#{ticket.id}")}
    end
  end

  @impl true
  def handle_event("all-notifications", _, socket) do
    user_id = socket.assigns.current_user.id

    if socket.assigns.show_all_notifications do
      notifications = Helpdesk.get_notifications_by_user(user_id)
      {:noreply,
        socket
          |> assign(:notifications, notifications)
          |> assign(:show_all_notifications, false)}
    else
      notifications = Helpdesk.get_all_notification_by_user(user_id)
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
  def handle_event("close_modal_edit", _, socket) do
    {:noreply,
      socket
        |> assign(:show_modal_edit, false)}
  end

  @impl true
  def handle_event("change-page", %{"page" => page}, socket) do
    page = String.to_integer(page)


    filtered_tickes = socket.assigns.filtered_all_tickets

    {filtered_tickets, count_ticket, count_pages} =
      HelperTask.pagination(filtered_tickes, page, socket.assigns.per_page)

    {:noreply,
      socket
        |> assign(:page, page)
        |> assign(:filtered_tickets, filtered_tickets)
        |> assign(:count_ticket, count_ticket)
        |> assign(:count_pages, count_pages)
    }
  end


  @impl true
  def handle_event("change-tab", %{"status" => status}, socket) do
    {:noreply,
      socket
      |> assign(:active_tab, status)
      |> apply_ticket_filter()
    }
  end



  @impl true
  def handle_event("search", %{"search" => search}, socket) do
    {:noreply,
      socket
      |> assign(:search, String.trim(search))
      |> apply_ticket_filter()
    }
  end



  @impl true
  def handle_event("clear-search", _, socket) do
    {:noreply,
      socket
      |> assign(:search, "")
      |> apply_ticket_filter()
    }
  end


  @impl true
  def handle_event("toggle-filter", _, socket) do
    {:noreply, update(socket, :show_filter, &(!&1))}
  end

  @impl true
  def handle_event("toggle-filter-section", %{"filter" => filter}, socket) do
    active_filter =
      if socket.assigns.active_filter == filter do
        nil
      else
        filter
      end

    {:noreply, assign(socket, :active_filter, active_filter)}
  end

  @impl true
  def handle_event("apply-filter-category", %{"category" => category}, socket) do
    {:noreply, socket
      |> assign(:selected_category, category)
      |> assign(:active_filter, nil)
      |> assign(:list_filter, insert_filter(socket.assigns.list_filter, "category", category))
      |> apply_ticket_filter()
    }
  end

  @impl true
  def handle_event("apply-filter-priority", %{"priority" => priority}, socket) do
    {:noreply, socket
      |> assign(:selected_priority, priority)
      |> assign(:active_filter, nil)
      |> assign(:list_filter, insert_filter(socket.assigns.list_filter, "priority", priority))
      |> apply_ticket_filter()
    }
  end

  @impl true
  def handle_event("apply-filter-date_range", %{"date_range" => date_range}, socket) do
    {:noreply, socket
      |> assign(:selected_date_range, date_range)
      |> assign(:active_filter, nil)
      |> assign(:list_filter, insert_filter(socket.assigns.list_filter, "date_range", date_range))
      |> apply_ticket_filter()
    }
  end


  @impl true
  def handle_event("reset-filter", _, socket) do
    {:noreply,
      socket
      |> assign(:show_filter, false)
      |> assign(:active_filter, nil)
      |> assign(:selected_category, "")
      |> assign(:selected_priority, "")
      |> assign(:selected_date_range, "")
      |> assign(:list_filter, [])
      |> apply_ticket_filter()
    }
  end

  @impl true
  def handle_event("delete-filter", %{"filter" => filter}, socket) do
    updated_list_filter =
      Enum.reject(socket.assigns.list_filter,
        fn {key, _value} -> key == filter end)

    socket =
      case filter do
        "category" -> assign(socket, :selected_category, "")
        "priority" -> assign(socket, :selected_priority, "")
        "date_range" -> assign(socket, :selected_date_range, "")
        _ -> socket
      end

    {:noreply,
      socket
        |> assign(:list_filter, updated_list_filter)
        |> apply_ticket_filter()
    }
  end

  @impl true
  def handle_event("open_ticket_menu", %{"ticket_id" => ticket_id}, socket) do
    ticket_id = String.to_integer(ticket_id)

    open_ticket_menu =
      if socket.assigns.open_ticket_menu == ticket_id do
        nil
      else
        ticket_id
      end

    {:noreply, assign(socket, :open_ticket_menu, open_ticket_menu)}
  end

  @impl true
  def handle_event("show_modal_edit", %{"id" => id}, socket) do
      ticket = Helpdesk.get_ticket_for_user(id, socket.assigns.current_user.id)
      IO.inspect(ticket, label: "=====INI DATA TICKET YANG MAU DIEDIT=====")
      {:noreply,
        socket
          |> assign(:show_modal_edit, true)
          |> assign(:edit_ticket_data, ticket)
        }
  end

  @impl true
  def handle_event("close-modal-edit-ticket", _, socket) do
    {:noreply,
      socket
        |> assign(:show_modal_edit, false)}
  end

  @impl true
  def handle_event("show_modal_archive", %{"id" => id}, socket) do
    ticket = Helpdesk.get_ticket_for_user(id, socket.assigns.current_user.id)
    {:noreply,
      socket
        |> assign(:archive_ticket_data, ticket)
        |> assign(:show_modal_archive, true)}
  end

  @impl true
  def handle_event("close-modal-archive", _, socket) do
    {:noreply, assign(socket, :show_modal_archive, false)}
  end

  @impl true
  def handle_event("archive-ticket-submit", %{"id" => id}, socket) do
    user_id = socket.assigns.current_user.id

    case Helpdesk.add_data_archive_user(id, user_id) do
      {:ok, _ticket} ->
        {:noreply,
        socket
        |> refresh_user_tickets()
        |> put_flash(:info, "Berhasil memindahkan tiket ke arsip!")
        |> assign(:open_ticket_menu, nil)
        |> assign(:show_modal_archive, false)}

      {:error, :not_authorized} ->
        {:noreply,
        socket
        |> put_flash(
          :error,
          "Kamu tidak memiliki akses untuk mengarsipkan tiket ini."
        )
        |> assign(:show_modal_archive, false)}

      {:error, _changeset} ->
        {:noreply,
        put_flash(socket, :error, "Gagal mengarsipkan tiket!")}
    end
  end

  @impl true
  def handle_event("validate", params, socket) do
    {:noreply, assign(socket, :form_params, params)}
  end

  @impl true
  def handle_event("edit_ticket", params, socket) do
    ticket = Helpdesk.get_ticket_for_user(String.to_integer(params["ticket_id"]), socket.assigns.current_user.id)
    user_id = ticket.user_id

    old_category_id = ticket.category_id
    new_category_id = String.to_integer(params["category_id"])

    technician_result =
      if old_category_id != new_category_id do
        case Helpdesk.get_technicians_by_category(params["category_id"]) do
          [] ->
            {:error, :technician_not_found}

          technicians ->
            {:ok, Enum.random(technicians).technician_id}
        end
      else
        {:ok, ticket.technician_id}
      end

    case technician_result do
      {:error, :technician_not_found} ->
        {:noreply,
        socket
        |> put_flash(:error, "Tidak ada teknisi untuk kategori tersebut.")}

      {:ok, technician_id} ->
        params =
          params
          |> Map.put("user_id", user_id)
          |> Map.put("technician_id", technician_id)

        case Helpdesk.edit_ticket(ticket.id, params) do
          {:ok, updated_ticket} ->

            # Pub update_to_technician
            Phoenix.PubSub.broadcast(HelpdeskPtik.PubSub, "ticket:#{ticket.id}", {:update_ticket, updated_ticket})
            notif_data = %{
              type: "Update Tiket",
              ticket_id: updated_ticket.id,
              message: "Informasi tiket #{updated_ticket.ticket_number} berhasil diperbarui oleh user."
            }

            case Helpdesk.insert_notifications(notif_data, user_id) do
              {:ok, notif_ticket} ->
                Phoenix.PubSub.broadcast(
                  HelpdeskPtik.PubSub,
                  HelperTask.notifications_technician(user_id),
                  {:notifications, notif_ticket}
                )

              {:error, changeset} ->
                IO.inspect(changeset, label: "NOTIFICATION ERROR")
            end

            data_log_ticket = %{
              action: "User",
              title: "Memperbarui Informasi",
              user_id: socket.assigns.current_user.id,
              label: "ticket",
              description:
                if(old_category_id != new_category_id) do
                  "Memperbarui informasi ticket dan mengubah penugasan teknisi."
                else
                  "Memperbarui informasi terkait dengan detail ticket."
                end
            }

            Helpdesk.add_history_ticket(updated_ticket.id, data_log_ticket)

            updated_ticket =
              Helpdesk.get_ticket_for_user(
                updated_ticket.id,
                socket.assigns.current_user.id
              )
            updated_log_ticket = Helpdesk.history_ticket_new(updated_ticket.id)

            {:noreply,
            socket
            |> refresh_user_tickets()
            |> assign(:history_ticket, updated_log_ticket)
            |> assign(:show_modal_edit, false)
            |> assign(:edit_ticket_data, nil)
            |> put_flash(:info, "Ticket berhasil diperbarui!")}

          {:error, changeset} ->
        IO.inspect(changeset, label: "EDIT TICKET ERROR")

        errors =
          Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
            Enum.reduce(opts, msg, fn {key, value}, acc ->
              String.replace(acc, "%{#{key}}", to_string(value))
            end)
          end)

        IO.inspect(errors, label: "DETAIL VALIDATION ERROR")

        {:noreply,
        socket
        |> put_flash(:error, "Gagal memperbarui ticket! Periksa data yang dimasukkan.")}
      end
    end
  end

  @impl true
  def handle_event("pin-ticket-submit", %{"ticket_id" => ticket_id}, socket) do
    case Helpdesk.pin_ticket_func_user(ticket_id, "pin") do
      {:ok, ticket} ->
        {:noreply,
         socket
         |> refresh_user_tickets()
         |> assign(:open_ticket_menu, nil)
         |> put_flash(:info, "Ticket - ##{ticket.ticket_number} berhasil disematkan.")
        }

      {:error, _} ->
        {:noreply,
         socket
         |> put_flash(:error, "Ticket tidak ditemukan.")}
    end
  end

  @impl true
  def handle_event("unpin-ticket-submit", %{"ticket_id" => ticket_id}, socket) do
    case Helpdesk.pin_ticket_func_user(ticket_id, "unpin") do
      {:ok, ticket} ->
        {:noreply,
         socket
         |> refresh_user_tickets()
         |> assign(:open_ticket_menu, nil)
         |> put_flash(:info, "Ticket - ##{ticket.ticket_number} batal disematkan.")
        }

      {:error, _} ->
        {:noreply,
         socket
         |> put_flash(:error, "Ticket tidak ditemukan.")}
    end
  end

  @impl true
  def handle_event("open-profile", _, socket) do
    {:noreply, update(socket, :show_profile, &(!&1))}
  end

  @impl true
  def handle_event("show-modal-cancel", %{"id" => id}, socket) do
    ticket = Helpdesk.get_ticket_for_user(
      id,
      socket.assigns.current_user.id
    )

    {:noreply,
    socket
    |> assign(:cancel_ticket_data, ticket)
    |> assign(:modal_cancel_ticket, true)}
  end

  @impl true
  def handle_event("close-modal-cancel-ticket", _, socket) do
    {:noreply,
      socket
        |> assign(:cancel_ticket_data, nil)
        |> assign(:modal_cancel_ticket, false)
    }
  end

  @impl true
  def handle_event("cancel-ticket-submit", %{"id" => id}, socket) do
    ticket =
       Helpdesk.get_ticket_for_user_record(
          String.to_integer(id),
          socket.assigns.current_user.id
        )

    if ticket do
      case Helpdesk.update_ticket(ticket, %{
            user_cancelled_at: DateTime.utc_now()
          }) do
        {:ok, _updated_ticket} ->
          {:noreply,
          socket
          |> assign(:modal_cancel_ticket, false)
          |> assign(:cancel_ticket_data, nil)
          |> refresh_user_tickets()
          |> put_flash(:info, "Tiket berhasil dibatalkan.")}

        {:error, _changeset} ->
          {:noreply,
          socket
          |> put_flash(:error, "Gagal membatalkan tiket. Silakan coba lagi.")}
      end
    else
      {:noreply,
      socket
      |> assign(:modal_cancel_ticket, false)
      |> assign(:cancel_ticket_data, nil)
      |> put_flash(:error, "Tiket tidak ditemukan.")}
    end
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
  def handle_info({:list_ticket_updated, updated_ticket}, socket) do
    {:noreply,
    socket
      |> update(:tickets, fn tickets ->
        Enum.map(tickets, fn ticket ->
          if ticket.id == updated_ticket.id do
            updated_ticket
          else
            ticket
          end
        end)
    end)}
  end

  @impl true
  def handle_params(_params, uri, socket) do
    IO.inspect(URI.parse(uri).path, label: "nama pathnya======")
    {:noreply,
      socket
        |> assign(:current_path, URI.parse(uri).path)}
  end



  def apply_ticket_filter(socket) do
    tickets = socket.assigns.tickets

    active_tab = socket.assigns.active_tab
    category = String.downcase(socket.assigns.selected_category || "")
    priority = String.downcase(socket.assigns.selected_priority || "")
    date_range = String.downcase(socket.assigns.selected_date_range || "")
    search = String.trim(socket.assigns.search || "")

    # Filter tab
    filtered_tickets =
      HelperTask.filter_tickets_by_tab(tickets, active_tab)

    # Filter kategori, prioritas, dan tanggal
    filtered_tickets =
      Helpdesk.filter_ticket_dropdown(filtered_tickets, category, priority, date_range)

    # Filter pencarian
    filtered_tickets =
      if search == "" do
        filtered_tickets
      else
        Helpdesk.filter_ticket_search_user(filtered_tickets, search
        )
      end

    # pagination tikets
    total_tickets = filtered_tickets

    page = 1

    {paginated_tickets, count_ticket, count_pages} =
      HelperTask.pagination(total_tickets, page, socket.assigns.per_page)

    socket
    |> assign(:filtered_all_tickets, total_tickets)
    |> assign(:filtered_tickets, paginated_tickets)
    |> assign(:count_ticket, count_ticket)
    |> assign(:count_pages, count_pages)
    |> assign(:page, page)
  end



  defp insert_filter(list_filter, key, value) do
    list_filter
      |> Enum.reject(fn {existing_key, _existing_val} -> existing_key == key end)
      |> Kernel.++([{key, value}])
  end

  defp refresh_user_tickets(socket) do
    tickets = Helpdesk.list_tickets_user(socket.assigns.current_user.id)

    socket
    |> assign(:tickets, tickets)
    |> assign(:all_ticket, tickets)
    |> apply_ticket_filter()
end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="flex min-h-screen bg-gray-50 text-gray-900 dark:bg-gray-900 dark:text-white font-poppins">

      <Layouts.sidebar current_user={@current_user} current_path={@current_path} sidebar_collapsed={@sidebar_collapsed} mobile_sidebar_open={@mobile_sidebar_open}/>

     <div class={[
          "flex min-h-screen min-w-0 flex-1 flex-col",
          "transition-[margin] duration-300 ease-in-out",
          @sidebar_collapsed && "lg:ml-16",
          !@sidebar_collapsed && "lg:ml-60"
        ]}>

        <Layouts.navbar title="Daftar Tiket" all_notifications_user={@all_notifications_user}
        description="Pantau laporan dan layanan bantuan anda di sini."
        current_user={@current_user} notifications={@notifications}
        show_notifications={@show_notifications} show_all_notifications={@show_all_notifications}
        sidebar_collapsed={@sidebar_collapsed} mobile_sidebar_open={@mobile_sidebar_open}
        show_profile={@show_profile}/>

        <main class="flex-1 min-w-0 w-full overflow-x-hidden p-4">

            <!-- Page Header -->
            <div class="mb-6 flex flex-col gap-3 items-start lg:flex-row lg:items-center lg:justify-between">
              <div class="flex item-center gap-2">
                <div class="text-blue-600">
                  <.icon name="hero-ticket-solid" class="size-8 lg:size-9" />
                </div>
                <div>
                  <h3 class="text-lg font-bold text-gray-900 dark:text-white lg:text-xl">
                  Ticket Saya
                  </h3>

                  <p class="mt-1 text-xs text-gray-500 dark:text-gray-400 lg-text-sm">
                    Pantau dan kelola semua tiket yang telah kamu ajukan.
                  </p>
                </div>
              </div>

              <div class="w-full flex justify-end items-center lg:w-auto">
                <.link
                  href={~p"/tickets/new"}
                  class="inline-flex items-center gap-2 rounded-xl
                        bg-blue-600 px-4 py-2
                        text-sm font-medium text-white
                        hover:bg-blue-500 transition"
                >
                  <.icon name="hero-plus" class="size-4" />
                  New Ticket
                </.link>
              </div>
          </div>

          <div class="w-full min-w-0 grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-3 gap-3">

            <div class="relative overflow-hidden rounded-xl border border-blue-100
              bg-linear-to-br from-blue-50 via-white to-blue-100
              p-4 shadow-sm dark:from-gray-800 dark:via-gray-800 dark:to-blue-950 dark:border-gray-700">

              <div class="flex items-start gap-3">
                <div class="flex size-12 shrink-0 items-center justify-center
                  rounded-full bg-blue-100 text-blue-600 dark:bg-blue-900/50 dark:text-blue-400">
                  <.icon name="hero-ticket-solid" class="size-6" />
                </div>

                <div class="min-w-0 flex-1">
                  <p class="text-sm font-medium text-gray-600 dark:text-gray-300">
                    Total Tiket
                  </p>

                  <p class="text-2xl font-bold tracking-tight text-gray-900 dark:text-white">
                    <%= length(@all_ticket) %>
                  </p>

                  <div class={[
                    "mt-1 flex items-center gap-1 text-xs font-medium",
                    @count_ticket_comparison.trend == :up && "text-green-600",
                    @count_ticket_comparison.trend == :down && "text-red-500",
                    @count_ticket_comparison.trend == :neutral && "text-gray-400"
                  ]}>
                    <.icon
                      name={
                        case @count_ticket_comparison.trend do
                          :up -> "hero-arrow-trending-up"
                          :down -> "hero-arrow-trending-down"
                          :neutral -> "hero-minus"
                        end
                      }
                      class="size-4"
                    />
                    <span>
                      {if @count_ticket_comparison.difference > 0, do: "+", else: ""}
                      {@count_ticket_comparison.difference} dari bulan lalu
                    </span>
                  </div>
                </div>
              </div>
            </div>

            <div class="relative overflow-hidden rounded-xl border border-orange-100
              bg-linear-to-br from-orange-50 via-white to-amber-100
              p-4 shadow-sm dark:from-gray-800 dark:via-gray-800 dark:to-orange-950 dark:border-gray-700">

              <div class="flex items-satrt gap-3">
                <div class="flex size-12 shrink-0 items-center justify-center
                  rounded-full bg-orange-100 text-orange-600 dark:bg-orange-900/50 dark:text-orange-400">
                  <.icon name="hero-clock" class="size-6" />
                </div>

                <div class="min-w-0 flex-1">
                  <p class="text-sm font-medium text-gray-600 dark:text-gray-300">
                    Dalam Proses
                  </p>

                  <p class="text-2xl font-bold tracking-tight text-gray-900 dark:text-white">
                    <%= Enum.count(@all_ticket, fn ticket -> ticket.status == "on_progress" end) %>
                  </p>

                  <div class={[
                    "mt-1 flex items-center gap-1 text-xs font-medium",
                    @count_ticket_comparison_on_progress.trend == :up && "text-green-600",
                    @count_ticket_comparison_on_progress.trend == :down && "text-red-500",
                    @count_ticket_comparison_on_progress.trend == :neutral && "text-gray-400"
                  ]}>
                    <.icon
                      name={
                        case @count_ticket_comparison_on_progress.trend do
                          :up -> "hero-arrow-trending-up"
                          :down -> "hero-arrow-trending-down"
                          :neutral -> "hero-minus"
                        end
                      }
                      class="size-4"
                    />
                    <span>
                      {if @count_ticket_comparison_on_progress.difference > 0, do: "+", else: ""}
                      {@count_ticket_comparison_on_progress.difference} dari bulan lalu
                    </span>
                  </div>
                </div>
              </div>
            </div>

            <div class="relative overflow-hidden rounded-xl border border-green-100
              bg-linear-to-br from-green-50 via-white to-emerald-100
              p-4 shadow-sm dark:from-gray-800 dark:via-gray-800 dark:to-green-950 dark:border-gray-700">

              <div class="flex items-start gap-3">
                <div class="flex size-12 shrink-0 items-center justify-center
                  rounded-full bg-green-100 text-green-600 dark:bg-green-900/50 dark:text-green-400">
                  <.icon name="hero-check-circle-solid" class="size-6" />
                </div>

                <div class="min-w-0 flex-1">
                  <p class="text-sm font-medium text-gray-600 dark:text-gray-300">
                    Selesai
                  </p>

                  <p class="text-2xl font-bold tracking-tight text-gray-900 dark:text-white">
                    <%= Enum.count(@all_ticket, fn ticket -> ticket.status == "done" end) %>
                  </p>

                  <div class={[
                    "mt-1 flex items-center gap-1 text-xs font-medium",
                    @count_ticket_comparison_done.trend == :up && "text-green-600",
                    @count_ticket_comparison_done.trend == :down && "text-red-500",
                    @count_ticket_comparison_done.trend == :neutral && "text-gray-400"
                  ]}>
                    <.icon
                      name={
                        case @count_ticket_comparison_done.trend do
                          :up -> "hero-arrow-trending-up"
                          :down -> "hero-arrow-trending-down"
                          :neutral -> "hero-minus"
                        end
                      }
                      class="size-4"
                    />
                    <span>
                      {if @count_ticket_comparison_done.difference > 0, do: "+", else: ""}
                      {@count_ticket_comparison_done.difference} dari bulan lalu
                    </span>
                  </div>
                </div>
              </div>
            </div>

          </div>


        <div class="flex flex-col sm:flex-row items-stretch sm:items-center
          justify-between min-w-0 w-full gap-3 mt-4">

          <!-- Search -->
          <div class="relative flex-1 min-w-0">
            <form phx-change="search">
              <.icon
                name="hero-magnifying-glass"
                class="pointer-events-none absolute left-4 top-1/2
                  size-5 -translate-y-1/2 text-gray-400"
              />

              <input
                type="text"
                name="search"
                value={@search}
                placeholder="Cari nomor tiket atau judul permasalahan..."
                autocomplete="off"
                class="h-11 w-full rounded-xl
                  border border-gray-200 bg-white
                  pl-11 pr-10 text-sm text-gray-700
                  shadow-sm outline-none transition-all
                  placeholder:text-gray-400
                  hover:border-gray-300
                  focus:border-blue-500 focus:ring-4 focus:ring-blue-500/10
                  dark:border-gray-700 dark:bg-gray-800 dark:text-gray-200
                  dark:placeholder:text-gray-500"
              />

              <%= if @search != "" do %>
                <button
                  type="button"
                  phx-click="clear-search"
                  title="Hapus pencarian"
                  class="absolute right-4 top-1/2 -translate-y-1/2
                    text-gray-400 hover:text-gray-700
                    dark:hover:text-white transition"
                >
                  <.icon name="hero-x-mark" class="size-4"/>
                </button>
              <% end %>
            </form>
          </div>

          <!-- Filter -->
          <div class="relative flex items-center justify-end shrink-0">
            <button
              type="button"
              phx-click="toggle-filter"
              class="inline-flex h-11 w-full sm:w-auto items-center
                justify-center gap-2 rounded-xl
                border border-gray-200 bg-white px-5
                text-sm font-medium text-gray-700
                shadow-sm transition-all
                hover:border-blue-300 hover:bg-blue-50 hover:text-blue-600
                focus:outline-none focus:ring-2 focus:ring-blue-500/20
                dark:border-gray-700 dark:bg-gray-800
                dark:text-gray-300 dark:hover:bg-gray-700"
            >
              <.icon name="hero-adjustments-horizontal" class="size-5"/>
              Filter
            </button>

            <div class={[
              "absolute right-3 top-10 z-50 w-52 rounded-xl border border-gray-200",
              "bg-white p-2 shadow-lg shadow-gray-200/60",
              @show_filter && "block",
              !@show_filter && "hidden"
            ]}>
              <div class="px-2 py-1.5 mb-1">
                <span class="text-[10px] font-bold uppercase tracking-wider text-gray-400">
                  Filter Tiket
                </span>
              </div>

              <button
                type="button"
                phx-click="toggle-filter-section"
                phx-value-filter="category"
                class="w-full flex items-center gap-3 rounded-lg px-3 py-2.5
                      text-xs text-gray-600 hover:bg-blue-50 hover:text-blue-600 transition"
              >
                <.icon name="hero-tag" class="size-4"/>
                <span class="flex-1 text-left">Kategori</span>
                <.icon
                  name="hero-chevron-down"
                  class={["size-3 transition-transform",
                    @active_filter == "category" && "rotate-180"]}
                />
              </button>

              <%= if @active_filter == "category" do %>
                <div class="ml-5 pl-3 border-l-2 border-blue-100 flex flex-col gap-1 py-1">
                  <%= for category <- @list_category do %>
                    <button
                      type="button"
                      phx-click="apply-filter-category"
                      phx-value-category={String.downcase(category.name || "")}
                      class="text-left text-xs px-3 py-2 rounded-lg text-gray-600
                            hover:bg-blue-50 hover:text-blue-600 transition"
                    >
                      <%= category.name || "" %>
                    </button>
                  <% end %>
                </div>
              <% end %>

              <button
                type="button"
                phx-click="toggle-filter-section"
                phx-value-filter="priority"
                class="w-full flex items-center gap-3 rounded-lg px-3 py-2.5
                      text-xs text-gray-600 hover:bg-blue-50 hover:text-blue-600 transition"
              >
                <.icon name="hero-flag" class="size-4"/>
                <span class="flex-1 text-left">Prioritas</span>
                <.icon
                  name="hero-chevron-down"
                  class={["size-3 transition-transform",
                    @active_filter == "priority" && "rotate-180"]}
                />
              </button>

              <%= if @active_filter == "priority" do %>
                <div class="ml-5 pl-3 border-l-2 border-blue-100 flex flex-col gap-1 py-1">
                  <%= for {label, value} <- [
                    {"Rendah", "low"},
                    {"Sedang", "medium"},
                    {"Tinggi", "high"},
                    {"Penting", "urgent"}
                  ] do %>
                    <button
                      type="button"
                      phx-click="apply-filter-priority"
                      phx-value-priority={value}
                      class="text-left text-xs px-3 py-2 rounded-lg text-gray-600
                            hover:bg-blue-50 hover:text-blue-600 transition"
                    >
                      {label}
                    </button>
                  <% end %>
                </div>
              <% end %>


              <button
                type="button"
                phx-click="toggle-filter-section"
                phx-value-filter="date"
                class="w-full flex items-center gap-3 rounded-lg px-3 py-2.5
                      text-xs text-gray-600 hover:bg-blue-50 hover:text-blue-600 transition"
              >
                <.icon name="hero-calendar-days" class="size-4"/>
                <span class="flex-1 text-left">Rentang Tanggal</span>
                <.icon
                  name="hero-chevron-down"
                  class={["size-3 transition-transform",
                    @active_filter == "date" && "rotate-180"]}
                />
              </button>

              <%= if @active_filter == "date" do %>
                <div class="ml-5 pl-3 border-l-2 border-blue-100 flex flex-col gap-1 py-1">
                  <%= for {label, value} <- [
                    {"Hari ini", "1"},
                    {"7 Hari Terakhir", "7"},
                    {"30 Hari Terakhir", "30"},
                  ] do %>
                    <button
                      type="button"
                      phx-click="apply-filter-date_range"
                      phx-value-date_range={value}
                      class="text-left text-xs px-3 py-2 rounded-lg text-gray-600
                            hover:bg-blue-50 hover:text-blue-600 transition"
                    >
                      {label}
                    </button>
                  <% end %>
                </div>
              <% end %>

              <div class="my-1.5 border-t border-gray-100"></div>

              <button
                type="button"
                phx-click="reset-filter"
                class="w-full flex items-center gap-3 rounded-lg px-3 py-2.5
                      text-xs text-red-500 hover:bg-red-50 transition"
              >
                <.icon name="hero-arrow-path" class="size-4"/>
                <span class="flex-1 text-left font-medium">Reset Filter</span>
              </button>
            </div>

          </div>

        </div>

        <%= if (@list_filter != []) do %>
          <div class="w-full minw-0 flex items-start justify-center flex-col mt-2 px-2 gap-0.5">
            <div>
              <span class="text-sm font-semibold">Filter Aktif</span>
            </div>
            <div class="flex items-center flex-wrap justify-start gap-2">
              <%= for {label, value} <- @list_filter do %>
                  <%= case label do %>
                  <% "category" -> %>
                    <div class={["inline-flex items-center gap-1.5 rounded-full px-3 border", Style.color_category_ticket(String.downcase(value))]}>
                      <span class="text-xs font-medium">{String.capitalize(value)}</span>
                      <button
                        type="button"
                        phx-click="delete-filter"
                        phx-value-filter={label}
                        class="hover:text-blue-900"
                      >
                        <.icon name="hero-x-mark" class="size-3.5" />
                      </button>
                    </div>
                  <% "priority" -> %>
                    <div class={["inline-flex items-center gap-1.5 rounded-full px-3 border", Style.color_priority(String.downcase(value))]}>
                      <span class="text-xs font-medium">
                        <%= case value do %>
                          <% "high" -> %> Tinggi
                          <% "medium" -> %> Sedang
                          <% "low" -> %> Rendah
                          <% "urgent" -> %> Penting
                          <% _ -> %> -
                        <% end %>
                      </span>
                      <button
                        type="button"
                        phx-click="delete-filter"
                        phx-value-filter={label}
                        class="hover:text-blue-900"
                      >
                        <.icon name="hero-x-mark" class="size-3.5" />
                      </button>
                    </div>
                  <% "date_range" -> %>
                    <div class="inline-flex items-center gap-1.5 rounded-full bg-blue-50 border border-blue-200 text-blue-700 px-3">
                      <span class="text-xs font-medium">
                        <%= case value do %>
                          <% "1" -> %> Hari ini
                          <% "7" -> %> 7 Hari Terakhir
                          <% "30" -> %> 30 Hari Terakhir
                          <% _ -> %> -
                        <% end %>
                      </span>
                      <button
                        type="button"
                        phx-click="delete-filter"
                        phx-value-filter={label}
                        class="hover:text-blue-900"
                      >
                        <.icon name="hero-x-mark" class="size-3.5" />
                      </button>
                    </div>
                  <% end %>
              <% end %>
            </div>
          </div>
        <% end %>

        <div class="flex items-center flex-wrap gap-3 w-full mt-5">
          <button type="button"
            phx-click="change-tab"
            phx-value-status="all"
            class={[
              "rounded-full flex items-center gap-1 px-3 py-2 shrink-0 border border-gray-300 shadow
                dark:border-gray-700 dark:text-white",
              @active_tab == "all" && "bg-blue-600 text-white",
              @active_tab != "all" && "bg-white hover:bg-gray-100 dark:bg-gray-800 dark:hover:bg-gray-700"
            ]}
          >
            <iconify-icon
              icon="solar:widget-2-bold"
              width="15"
              height="15"
              class={[@active_tab == "all" && "text-white",
            @active_tab != "all" && "text-blue-600"]}>
            </iconify-icon>
            <span class="text-xs font-semibold">Semua</span>
            <%= if(length(@filtered_all_tickets) > 0) do %>
              <span class="text-xs font-semibold">(<%= length(@filtered_all_tickets) %>)</span>
            <% end %>
          </button>

          <button type="button"
            phx-click="change-tab"
            phx-value-status="open"
             class={[
              "rounded-full flex items-center gap-1 px-3 py-2 shrink-0 border border-gray-300 shadow
                dark:border-gray-700  dark:text-white",
              @active_tab == "open" && "bg-blue-600 text-white",
              @active_tab != "open" && "bg-white hover:bg-gray-100 dark:bg-gray-800 dark:hover:bg-gray-700"
            ]}>
            <.icon name="hero-folder-solid"
              class={["size-4", @active_tab == "open" && "text-white",
              @active_tab != "open" && "text-blue-600"]}
            />
            <span class="text-xs font-semibold">Open</span>
            <%= if(Enum.count(@filtered_all_tickets, fn ticket -> ticket.status == "open" end) > 0) do %>
              <span class="text-xs font-semibold">(<%= Enum.count(@filtered_all_tickets, fn ticket -> ticket.status == "open" end) %>)</span>
            <% end %>
          </button>

          <button type="button"
            phx-click="change-tab"
            phx-value-status="on_progress"
            class={[
              "rounded-full flex items-center gap-1 px-3 py-2 shrink-0 border border-gray-300 shadow
                dark:border-gray-700 dark:text-white",
              @active_tab == "on_progress" && "bg-blue-600 text-white",
              @active_tab != "on_progress" && "bg-white hover:bg-gray-100 dark:bg-gray-800 dark:hover:bg-gray-700"
            ]}>
            <.icon name="hero-arrow-path-rounded-square"
              class={["size-4", @active_tab == "on_progress" && "text-white",
              @active_tab != "on_progress" && "text-orange-600"]}
            />
            <span class="text-xs font-semibold">Proses</span>
             <%= if(Enum.count(@filtered_all_tickets, fn ticket -> ticket.status == "on_progress" end) > 0) do %>
              <span class="text-xs font-semibold">(<%= Enum.count(@filtered_all_tickets, fn ticket -> ticket.status == "on_progress" end) %>)</span>
            <% end %>
          </button>

          <button type="button"
            phx-click="change-tab"
            phx-value-status="done"
            class={[
              "rounded-full flex items-center gap-1 px-3 py-2 shrink-0 border border-gray-300 shadow
                dark:border-gray-700 dark:text-white",
              @active_tab == "done" && "bg-blue-600 text-white",
              @active_tab != "done" && "bg-white hover:bg-gray-100 dark:bg-gray-800 dark:hover:bg-gray-700"
            ]}>
           <.icon name="hero-check-circle-solid"
            class={["size-4", @active_tab == "done" && "text-white",
              @active_tab != "done" && "text-green-600"]}
            />
            <span class="text-xs font-semibold">Selesai</span>
             <%= if(Enum.count(@filtered_all_tickets, fn ticket -> ticket.status == "done" end) > 0) do %>
              <span class="text-xs font-semibold">(<%= Enum.count(@filtered_all_tickets, fn ticket -> ticket.status == "done" end) %>)</span>
            <% end %>
          </button>
        </div>

        <div class="w-full mt-5 flex flex-col gap-3">
          <%= if length(@filtered_tickets) > 0 do %>
            <%= for ticket <- @filtered_tickets do %>
              <div class={[
                "relative w-full grid grid-cols-1 lg:grid-cols-2",
                "rounded-xl shadow-sm px-4 py-3 gap-3",
                "bg-white dark:bg-gray-800",
                if(ticket.user_pin_condition == true,
                  do: "border border-blue-300 ring-1 ring-blue-100 dark:border-blue-800 dark:ring-blue-950",
                  else: "border border-gray-200 dark:border-gray-700"
                )
              ]}>

                <!-- Informasi Tiket -->
                <div class="w-full min-w-0 flex items-start gap-2 px-2 py-3 lg:py-0
                  lg:border-r lg:border-gray-300 lg:pr-5 dark:lg:border-gray-700">

                  <div class={[
                    "rounded-xl w-fit h-fit p-2 border",
                    Style.color_category_ticket(ticket.category_name)
                  ]}>
                    <%= case String.downcase(ticket.category_name) do %>
                      <% "layanan" -> %>
                        <iconify-icon icon="carbon:customer-service" class="text-xl"></iconify-icon>
                      <% "software development (sd)" -> %>
                        <.icon name="hero-code-bracket-square" class="size-5"/>
                      <% "network" -> %>
                        <iconify-icon icon="tabler:wifi" class="text-xl"></iconify-icon>
                      <% "site reliability" -> %>
                        <iconify-icon icon="dashicons:admin-site-alt3" class="text-xl"></iconify-icon>
                      <% _ -> %>
                        <.icon name="hero-user-circle" class="size-5"/>
                    <% end %>
                  </div>

                  <div class="flex flex-col flex-1 min-w-0">

                    <!-- Badge Pin -->
                    <%= if ticket.user_pin_condition == true do %>
                      <div class="flex items-center gap-1.5 mb-1.5">
                        <span class="inline-flex items-center gap-1 rounded-md
                          bg-blue-50 border border-blue-100 px-2 py-1
                          text-[10px] font-semibold text-blue-600
                          dark:bg-blue-950 dark:border-blue-900 dark:text-blue-300">
                          <iconify-icon
                            icon="andrsrxn:pin"
                            width="13"
                            height="13"
                          ></iconify-icon>
                          Disematkan
                        </span>
                      </div>
                    <% end %>

                    <span class="text-sm font-semibold">
                      <%= ticket.ticket_number %>
                    </span>

                    <span class="text-xs font-bold">
                      <%= String.capitalize(ticket.title) %>
                    </span>

                    <span class="text-xs inline-flex">
                      <%= String.capitalize(ticket.description) %>
                    </span>

                    <div class="flex flex-wrap gap-2 mt-2">
                      <span class="text-[11px] flex items-center gap-1">
                        <%= case String.downcase(ticket.category_name) do %>
                          <% "layanan" -> %>
                            <iconify-icon icon="carbon:customer-service" class="text-lg"></iconify-icon>
                          <% "software development (sd)" -> %>
                            <.icon name="hero-code-bracket-square" class="size-4"/>
                          <% "network" -> %>
                            <iconify-icon icon="tabler:wifi" class="text-lg"></iconify-icon>
                          <% "site reliability" -> %>
                           <iconify-icon icon="dashicons:admin-site-alt3" class="text-lg"></iconify-icon>
                          <% _ -> %>
                            <.icon name="hero-user-circle" class="size-4"/>
                        <% end %>
                        <%= ticket.category_name %>
                      </span>

                      <span class="text-[11px] flex items-center gap-1">
                        <.icon
                          name="hero-information-circle-solid"
                          class={["size-4", Style.color_priority_for_dashboard(ticket.priority)]}
                        />
                        <%= case ticket.priority do %>
                          <% "high" -> %> Tinggi
                          <% "medium" -> %> Sedang
                          <% "low" -> %> Rendah
                          <% "urgent" -> %> Penting
                          <% _ -> %> -
                        <% end %>
                      </span>

                      <% {tanggal, _jam} = HelperTask.convert_utc_datetime(ticket.inserted_at) %>
                      <span class="text-[11px] flex items-center gap-1">
                        <.icon name="hero-calendar-days-solid" class="size-4"/>
                        <%= tanggal %>
                      </span>
                    </div>
                  </div>
                </div>

                <!-- Informasi Teknisi dan Status -->
                <div class="flex flex-col items-start justify-center
                  lg:flex-row lg:items-center lg:justify-between
                  px-5 gap-3">

                  <div class="flex items-center justify-between w-full lg:w-auto gap-10">
                    <div class="flex items-center gap-2">
                      <div class="rounded-full bg-blue-50 size-10 shrink-0
                        flex items-center justify-center text-blue-600">
                        <iconify-icon icon="basil:user-solid" class="text-2xl"></iconify-icon>
                      </div>

                      <div class="flex flex-col">
                        <span class="text-xs font-semibold">Teknisi</span>
                        <span class="text-[10px]"><%= ticket.name_technician %></span>
                      </div>
                    </div>

                    <div class={[
                      "flex items-center gap-1 rounded-full px-2 py-1",
                      "font-semibold shrink-0 w-fit h-fit",
                      Style.color_status(ticket.status)
                    ]}>
                      <.icon name={Style.icon_status(ticket.status)} class="size-4"/>
                      <span class="text-xs">
                        <%= case ticket.status do %>
                          <% "open" -> %> Open
                          <% "on_progress" -> %> Diproses
                          <% "done" -> %> Selesai
                          <% _ -> %> -
                        <% end %>
                      </span>
                    </div>
                  </div>

                  <div class="flex items-center justify-end w-full lg:w-auto">
                    <.link
                      navigate={~p"/tickets/#{ticket.id}"}
                      class="text-xs rounded-lg bg-gray-100 px-2 py-1 flex items-center
                        border border-gray-200 hover:bg-gray-200 hover:shadow
                        dark:bg-gray-900 dark:border-gray-700 dark:hover:bg-gray-800">
                      Lihat Detail
                      <.icon name="hero-chevron-right" class="size-3"/>
                    </.link>
                  </div>
                </div>

                <!-- Tombol Menu -->
                <button
                  type="button"
                  phx-click="open_ticket_menu"
                  phx-value-ticket_id={ticket.id}
                  class="absolute top-1 right-1 z-20 flex size-8 shrink-0
                    items-center justify-center rounded-md text-gray-500
                    hover:bg-gray-100 hover:text-gray-700
                    dark:text-white dark:hover:bg-gray-700">
                  <.icon name="hero-ellipsis-vertical" class="size-5"/>
                </button>

                <%= if @open_ticket_menu == ticket.id do %>
                  <div class="absolute right-1 top-9 z-50
                    w-44 rounded-lg border border-gray-200
                    bg-white p-1 shadow-lg flex flex-col
                    dark:bg-gray-800 dark:border-gray-700">

                    <%= if ticket.user_pin_condition == true do %>
                      <button
                        type="button"
                        class="flex w-full items-center gap-2 rounded-md px-3 py-1.5 text-xs
                          hover:bg-gray-50 dark:hover:bg-gray-900 hover:cursor-pointer"
                        phx-click="unpin-ticket-submit"
                        phx-value-ticket_id={ticket.id}>
                        <iconify-icon icon="andrsrxn:pin-off" width="19" height="19"></iconify-icon>
                        Lepas Sematan
                      </button>
                    <% else %>
                      <button
                        type="button"
                        class="flex w-full items-center gap-2 rounded-md px-3 py-1.5 text-xs
                          hover:bg-gray-50 dark:hover:bg-gray-900 hover:cursor-pointer"
                        phx-click="pin-ticket-submit"
                        phx-value-ticket_id={ticket.id}>
                        <iconify-icon icon="andrsrxn:pin" width="19" height="19"></iconify-icon>
                        Sematkan Tiket
                      </button>
                    <% end %>

                    <div class="my-1 border-t border-gray-100 dark:border-gray-700"></div>

                    <button
                      type="button"
                      phx-click="show_modal_edit"
                      phx-value-id={ticket.id}
                      disabled={ticket.status == "done"}
                      class={[
                        "flex w-full items-center gap-2 rounded-md px-3 py-1.5 text-xs",
                        if(ticket.status == "done",
                          do: "opacity-40 cursor-not-allowed",
                          else: "hover:bg-gray-50 dark:hover:bg-gray-900 hover:cursor-pointer"
                        )
                      ]}>
                      <.icon name="hero-pencil" class="size-4"/>
                      Edit Ticket
                    </button>

                    <%
                      can_archive = to_string(ticket.status) == "done"
                    %>

                    <button
                      type="button"
                      phx-click="show_modal_archive"
                      phx-value-id={ticket.id}
                      disabled={!can_archive}
                      class={[
                        "flex w-full items-center gap-2 rounded-md px-3 py-1.5 text-xs",
                        if(can_archive,
                          do: "cursor-pointer hover:bg-gray-50 dark:hover:bg-gray-900",
                          else: "cursor-not-allowed opacity-40"
                        )
                      ]}
                    >
                      <.icon name="hero-archive-box" class="size-4" />
                      Arsip
                    </button>

                    <button
                      type="button"
                      phx-click="show-modal-cancel"
                      phx-value-id={ticket.id}
                      disabled={to_string(ticket.status) in ["on_progress", "done"]}
                      class={[
                        "flex w-full items-center gap-2 rounded-md px-3 py-1.5 text-xs",
                        if(ticket.status == "done",
                          do: "opacity-40 cursor-not-allowed",
                          else: "hover:bg-gray-50 dark:hover:bg-gray-900 hover:cursor-pointer"
                        )
                      ]}>
                      <iconify-icon icon="basil:cancel-outline" width="19" height="19"></iconify-icon>
                       Batalkan
                    </button>
                  </div>
                <% end %>
              </div>
            <% end %>

          <% else %>
            <div class="w-full flex flex-col items-center justify-center
              bg-white border border-gray-200 rounded-xl shadow-sm
              px-5 py-12 text-center">

              <div class="size-16 rounded-2xl bg-blue-50
                flex items-center justify-center mb-4">
                <.icon name="hero-ticket" class="size-8 text-blue-500"/>
              </div>

              <h3 class="text-sm font-bold text-gray-800">
                Belum Ada Tiket
              </h3>

              <p class="text-xs text-gray-500 max-w-sm mt-2 leading-relaxed">
                <%= if @search != "" do %>
                  Tiket dengan kata kunci "<%= @search %>" tidak ditemukan.
                  Coba gunakan kata kunci lain.
                <% else %>
                  Kamu belum memiliki tiket bantuan saat ini.
                  Buat tiket baru jika membutuhkan bantuan dari tim teknisi UPT TIK.
                <% end %>
              </p>

              <%= if @search == "" do %>
                <.link
                  navigate={~p"/tickets/new"}
                  class="mt-5 inline-flex items-center gap-2 rounded-lg
                    bg-blue-600 px-4 py-2.5 text-xs font-semibold
                    text-white hover:bg-blue-700 transition">
                  <.icon name="hero-plus" class="size-4"/>
                  Buat Tiket Baru
                </.link>
              <% end %>
            </div>
          <% end %>
        </div>



        <div class="w-full min-w-0 flex items-center  justify-center mt-5">
          <div class="flex items-center justify-center gap-1.5 w-full">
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

        </main>
      </div>
    </div>
    <Layouts.flash_group flash={@flash} />
    <Layouts.modal_delete show_modal_delete={@show_modal_delete} />
    <Layouts.modal_edit_ticket show_modal_edit={@show_modal_edit} edit_ticket_data={@edit_ticket_data}
      current_user={@current_user}/>
    <Layouts.modal_archive_ticket show_modal_archive={@show_modal_archive} archive_ticket_data={@archive_ticket_data} />
    <Layouts.modal_cancel_ticket modal_cancel_ticket={@modal_cancel_ticket} cancel_ticket_data={@cancel_ticket_data} />
    """
  end
end

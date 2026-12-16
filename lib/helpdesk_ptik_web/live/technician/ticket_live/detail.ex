defmodule HelpdeskPtikWeb.Live.Technician.TicketLive.Detail do
  use HelpdeskPtikWeb, :live_view
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtik.Repo
  alias HelpdeskPtik.Helpdesk.Ticket
  alias HelpdeskPtik.Gallery.Minio
  alias HelpdeskPtikWeb.Helper.HelperTask
  alias HelpdeskPtikWeb.Helper.Style
  alias HelpdeskPtik.Mailer
  alias HelpdeskPtik.Helpdesk.Email
  alias HelpdeskPtik.Mentoring
  alias HelpdeskPtikWeb.Presence

  @impl true
  def mount(%{"id" => id}, session, socket) do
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
        case Helpdesk.get_ticket_for_technician(id, current_user.id) do
          nil ->
            {:ok, socket
              |> put_flash(:error, "Kamu tidak diizinkan untuk mwngakses ticket ini.")
              |> redirect(to: ~p"/technician/tickets")
          }
          _ticket_query ->
            ticket_id = String.to_integer(id)
            ticket_query = Helpdesk.get_ticket_for_technician(id, current_user.id)
            history_ticket = Helpdesk.history_ticket_new(id)
            messages = Helpdesk.list_ticket_messages(id)
            all_notifications_user = Helpdesk.get_all_notification_by_user(current_user.id)
            notification_user = Helpdesk.get_notifications_by_user(current_user.id)

            IO.inspect(current_user, label: "CURRENT USER DATA")
            IO.inspect(ticket_query, label: "DATA QUERY TICKET")

            # update status read ticket
            Helpdesk.read_ticket_status(ticket_id)

            # subscribe event track page
            if connected?(socket) do
              topic = "technician:#{current_user.id}:active_chat"

              case Presence.track(
                  self(),
                  topic,
                  to_string(ticket_query.id),
                  %{
                    user_id: current_user.id,
                    ticket_id: ticket_query.id,
                    online_at: System.system_time(:second)
                  }
                ) do
              {:ok, _} ->
                IO.puts("Presence tracking berhasil")

              {:error, _reason} ->
               {:noreply, socket}
              end
            end

            #subscribe pubsub message new ticket
            if connected?(socket) do
              Phoenix.PubSub.subscribe(HelpdeskPtik.PubSub, "ticket:#{ticket_id}")
            end

            # subscribe pubsub notifications
            if connected?(socket) do
              Phoenix.PubSub.subscribe(HelpdeskPtik.PubSub, "notifications:technician:#{current_user.id}")
            end

            if connected?(socket) do
              Phoenix.PubSub.subscribe(HelpdeskPtik.PubSub, "technician:#{current_user.id}")
            end

            {:ok, socket
              |> assign(current_user: current_user)
              |> assign(ticket: ticket_query)
              |> assign(history_ticket: history_ticket)
              |> assign(messages: messages)
              |> assign(ticket_id: ticket_id)
              |> assign(message: [])
              |> assign(:show_photo, false)
              |> assign(:photo_url, nil)
              |> assign(:notifications, notification_user)
              |> assign(:all_notifications_user, all_notifications_user)
              |> assign(:show_notifications, false)
              |> assign(:show_all_notifications, false)
              |> assign(:show_modal_delete, false)
              |> assign(:delete_notification_id, nil)
              |> assign(:show_modal_edit, false)
              |> assign(:edit_ticket_data, nil)
              |> assign(:show_modal_communication, false)
              |> assign(:show_modal_ticket_note, false)
              |> assign(:sidebar_collapsed, false)
              |> assign(:mobile_sidebar_open, false)
              |> assign(:ticket_attachments, Helpdesk.get_attachment_by_id(id))
              |> assign(:ticket_sessions, Helpdesk.get_ticket_sessions_by_id(id))
              |> assign(:current_ticket_session, Helpdesk.get_session_ticket_new(id))
              |> assign(:technician, Helpdesk.get_technician_by_ticket_id(id))
              |> assign(:show_modal_delete_attachment, false)
              |> assign(:attachment_data, nil)
              |> assign(:communication_tab_focus, true)
              |> assign(:mentoring_tab_focus, false)
              |> assign(:show_modal_detail_session, false)
              |> assign(:session_form_mode, :create)
              |> assign(:editing_session_id, nil)
              |> assign(:session_form, nil)
              |> assign(:show_technician_actions_ticket, false)
              |> assign(:message_draft, "")
              |> assign(:show_modal_log_ticket, false)
              |> assign(:page, 1)
              |> assign(:per_page, 5)
              |> assign(:count_activity, 0)
              |> assign(:count_pages, 0)
              |> assign(:history_ticket_modal, [])
              |> assign(:all_history_ticket, [])
              |> assign(:show_modal_reject_mentoring, false)
              |> assign(:show_modal_add_link_meeting, false)
              |> assign(:meeting_form, %{"meeting_url" => ""})
              |> assign(:ticket_feedback, Helpdesk.get_feedback(id))
              |> assign(:show_profile, false)
              |> assign(:user_profile, Helpdesk.get_user_with_profiles(ticket_query.user_id))
              |> allow_upload(:attachments,
                accept: ~w(.jpg .jpeg .png .pdf .doc .docx .xls .xlsx),
                max_entries: 1,
                max_file_size: 10_000_000
              )
            }
        end
    end
  end

  @impl true
  def handle_event("send_message", %{"message" => message}, socket) do
    ticket = socket.assigns.ticket
    current_user = socket.assigns.current_user

    ticket_id = ticket.id
    user_id = current_user.id

    message = String.trim(message)

    if message == "" do
      {:noreply, socket}
    else
      attrs = %{
        "message" => message,
        "ticket_id" => ticket_id,
        "user_id" => user_id
      }

      case Helpdesk.create_ticket_message(attrs) do
        {:ok, ticket_message} ->
          ticket_message = Repo.preload(ticket_message, :user)

          # Broadcast pesan
          Phoenix.PubSub.broadcast(
            HelpdeskPtik.PubSub,
            "ticket:#{ticket_id}",
            {:new_message, ticket_message}
          )

          # Cek apakah user in page
          unless Helpdesk.user_active_in_ticket?(
                  ticket.user_id,
                  ticket_id
                ) do

            IO.inspect(label: "MASUK DI NOTIF DATAAAA===============")
            notif_data = %{
              type: "Pesan Baru",
              ticket_id: ticket_id,
              message: "Pesan baru dari teknisi #{current_user.name}"
            }

            # notifikasi
            case Helpdesk.insert_notifications(
                  notif_data,
                  ticket.user_id
                ) do
              {:ok, notif_ticket} ->
                Phoenix.PubSub.broadcast(
                  HelpdeskPtik.PubSub,
                  HelperTask.notifications_user(ticket.user_id),
                  {:notifications, notif_ticket}
                )

              {:error, changeset} ->
                IO.inspect(changeset, label: "NOTIFICATION ERROR")
            end
          end

          {:noreply,
          socket
          |> assign(:message_draft, "")}

        {:error, changeset} ->
          IO.inspect(changeset, label: "MESSAGE ERROR")
          {:noreply, socket}
      end
    end
  end

  @impl true
  def handle_event("update-status", %{"status" => status}, socket) do
    ticket_id = socket.assigns.ticket_id
    old_status = socket.assigns.ticket.status
    user_id = socket.assigns.ticket.user_id

    notif_data =
      case old_status do
        "open" ->
          %{
            type: "Update Tiket",
            ticket_id: ticket_id,
            message: "Status tiket #{socket.assigns.ticket.ticket_number} berhasil diubah #{old_status} ke #{status}."
          }

        "on_progress" ->
          %{
            type: "Update Tiket",
            ticket_id: ticket_id,
            message: "Status tiket #{socket.assigns.ticket.ticket_number} berhasil diubah #{old_status} ke #{status}."
          }

        _ ->
          %{
            type: "Update Tiket",
            ticket_id: ticket_id,
            message: "Status tiket #{socket.assigns.ticket.ticket_number} berhasil diubah #{old_status} ke #{status}."
          }
      end

    case Helpdesk.update_status_ticket(ticket_id, status, socket.assigns.current_user.id) do
      {:ok, _updated_ticket} ->

        updated_ticket = Helpdesk.get_ticket_for_technician(ticket_id, socket.assigns.ticket.technician_id)

        Phoenix.PubSub.broadcast(HelpdeskPtik.PubSub, "user:#{user_id}", {:list_ticket_updated, updated_ticket})
        Phoenix.PubSub.broadcast(HelpdeskPtik.PubSub, "ticket:#{ticket_id}", {:update_ticket, updated_ticket})

        # send email updated ticket
        Mailer.deliver(Email.update_status(updated_ticket))

        # save notification
        case Helpdesk.insert_notifications(notif_data, user_id) do
          {:ok, notification} ->
            IO.inspect(notification, label: "NOTIFICATION")
            Phoenix.PubSub.broadcast(HelpdeskPtik.PubSub, HelperTask.notifications_user(socket.assigns.ticket.user_id),
              {:notifications, notification})

          {:error, changeset} ->
            IO.inspect(changeset, label: "NOTIFICATION ERROR")
        end

        # read new data ticket
        updated_ticket = Helpdesk.get_ticket_for_technician(ticket_id, socket.assigns.current_user.id)
        activities = Helpdesk.history_ticket(ticket_id)

        {:noreply,
        socket
        |> assign(:ticket, updated_ticket)
        |> assign(:history_ticket, activities)
        |> assign(:show_technician_actions_ticket, false)
        |> put_flash(:info, "Status ticket berhasil diubah!")}

      {:error, changeset} ->
        IO.inspect(changeset, label: "UPDATE STATUS ERROR")

        {:noreply,
        socket
        |> assign(:show_technician_actions_ticket, false)
        |> put_flash(:error, "Gagal memperbarui status ticket!")}
    end
  end

  def handle_event("validate", params, socket) do
    {:noreply, assign(socket, :form_params, params)}
  end

  @impl true
  def handle_event("upload-attachment", _params, socket) do
    ticket_id = socket.assigns.ticket.id
    entries = socket.assigns.uploads.attachments.entries

    if Enum.any?(entries, & &1.done?) do
      consume_upload =
      consume_uploaded_entries(socket, :attachments, fn %{path: path}, entry ->
        extension = Path.extname(entry.client_name)
        filename = "#{Ecto.UUID.generate()}#{extension}"
        object_key = "tickets/#{ticket_id}/attachment/#{filename}"

        case Minio.upload(path, object_key) do
          {:ok, _response} ->
            case Helpdesk.insert_attachment(ticket_id, %{filename: entry.client_name, object_key: object_key,
              mine_type: entry.client_type, size: entry.client_size}) do
              {:ok, attachment} ->
                # pub update ticket
                updated_ticket = Helpdesk.get_ticket_for_technician(ticket_id, socket.assigns.technician_id)
                Phoenix.PubSub.broadcast(HelpdeskPtik.PubSub, "ticket:#{ticket_id}", {:update_ticket, updated_ticket})

                data_log_ticket = %{
                  action: "technician",
                  title: "Mengupload Lampiran",
                  label: "attachment",
                  user_id: socket.assigns.ticket.technician_id,
                  description: "Mengupload lampiran tiket."
                }

                case Helpdesk.add_history_ticket(ticket_id, data_log_ticket) do
                  {:ok, _log} ->
                    {:ok, attachment}

                  {:error, changeset} ->
                    IO.inspect(changeset.errors, label: "Insert history error.")
                    {:ok, attachment}
                end
              {:error, changeset} ->
                {:postpone, changeset}
              end
          {:error, reason} -> {:noreply, socket
              |> put_flash(:error, reason)}
        end
      end)

      case consume_upload do
        [_ | _] ->
          {:noreply, socket
            |> assign(:history_ticket, Helpdesk.history_ticket(ticket_id))
            |> assign(:ticket_attachments, Helpdesk.get_attachment_by_id(ticket_id))
            |> put_flash(:info, "Berhasil upload lampiran ticket.")
          }
        [] ->
          {:noreply, socket}
      end
    end
  end


  @impl true
  def handle_event("edit_ticket", params, socket) do
    ticket = socket.assigns.ticket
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
            # pub update ticket to user
            Phoenix.PubSub.broadcast(HelpdeskPtik.PubSub, "ticket:#{ticket.id}", {:update_ticket, updated_ticket})
            notif_data = %{
              type: "Update Tiket",
              ticket_id: updated_ticket.id,
              message: "Informasi tiket #{updated_ticket.ticket_number} berhasil diperbarui."
            }

            case Helpdesk.insert_notifications(notif_data, user_id) do
              {:ok, notif_ticket} ->
                Phoenix.PubSub.broadcast(
                  HelpdeskPtik.PubSub,
                  HelperTask.notifications_user(user_id),
                  {:notifications, notif_ticket}
                )

              {:error, changeset} ->
                IO.inspect(changeset, label: "NOTIFICATION ERROR")
            end

            data_log_ticket = %{
              action: "technician",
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
              Helpdesk.get_ticket_for_technician(
                updated_ticket.id,
                socket.assigns.current_user.id
              )
            updated_log_ticket = Helpdesk.history_ticket_new(updated_ticket.id)

            {:noreply,
            socket
            |> assign(:ticket, updated_ticket)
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
  def handle_event("reset-photo", %{"ref" => ref}, socket) do
    {:noreply,
      socket
        |> cancel_upload(:attachments, ref)
    }
  end

  @impl true
  def handle_event("detail-photo", %{"url" => url}, socket) do
    {:noreply,
   socket
   |> assign(:show_photo, true)
   |> assign(:photo_url, url)}
  end

  @impl true
  def handle_event("close-photo", _, socket) do
  {:noreply,
    socket
      |> assign(:show_photo, false)
      |> assign(:photo_url, nil)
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
  def handle_event("show_modal_edit", %{"id" => id}, socket) do
    ticket = Helpdesk.get_ticket_for_technician(id, socket.assigns.current_user.id)
    IO.inspect(ticket, label: "=====INI DATA TICKET YANG MAU DIEDIT=====")
    {:noreply,
      socket
        |> assign(:show_modal_edit, true)
        |> assign(:edit_ticket_data, ticket)
      }
  end

  @impl true
  def handle_event("close_modal_edit", _, socket) do
    {:noreply,
      socket
        |> assign(:show_modal_edit, false)}
  end

  def handle_event("open-modal-ticket-note", %{"id" => id}, socket) do
    {:noreply,
      socket
        |> assign(:show_modal_ticket_note, true)
        |> assign(:show_technician_actions_ticket, false)
        |> assign(:ticket_id, id)
    }
  end

  def handle_event("close-modal-ticket-note", _, socket) do
    {:noreply,
      socket
        |> assign(:show_modal_ticket_note, false)
    }
  end

  def handle_event("save-resolution-summary", params, socket) do
    ticket = Repo.get!(Ticket, socket.assigns.ticket_id)
    attrs = %{
      resolution_summary: params["resolution"],
    }

    case Helpdesk.update_ticket(ticket, attrs) do
      {:ok, ticket} ->
         history_attrs = %{
            action: "technician",
            title: "Mencatat Tindakan Penanganan",
            label: "ticket",
            user_id: socket.assigns.current_user.id,
            description: "Deskripsi singkat tindakan penanganan ticket telah dicatat oleh teknisi."
          }

        case Helpdesk.add_history_ticket(socket.assigns.ticket.id, history_attrs) do
          {:ok, history_ticket} ->
            {:ok, history_ticket}
          {:error, changeset} ->
            {:error, changeset}
        end

        updated_ticket = Helpdesk.get_ticket_for_technician(ticket.id, socket.assigns.current_user.id)
        activities = Helpdesk.history_ticket_new(ticket.id)

        {:noreply,
        socket
        |> assign(:ticket, updated_ticket)
        |> assign(:activities, activities)
        |> assign(:show_modal_ticket_note, false)
        |> put_flash(:info, "Deskripsi tindakan penanganan telah dicatat.")}

      {:error, _changeset} ->
        {:noreply,
          socket
          |> put_flash(:error,  "Error insert or update ticket action")}
    end
  end

  @impl true
  def handle_event("toggle-sidebar", _params, socket) do
    {:noreply,
      update(socket, :sidebar_collapsed, fn collapsed ->
        not collapsed
      end)
    }
  end

   def handle_event("toggle-mobile-sidebar", _params, socket) do
  {:noreply,
   update(socket, :mobile_sidebar_open, &(!&1))}
  end

  def handle_event("close-mobile-sidebar", _params, socket) do
    {:noreply, assign(socket, :mobile_sidebar_open, false)}
  end

  @impl true
  def handle_event("delete-attachment",
      %{"url" => _url, "filename" => _filename} = attrs, socket) do
    {:noreply,
        socket
          |> assign(:attachment_data, attrs)
          |> assign(:show_modal_delete_attachment, true)
    }
  end

  @impl true
  def handle_event("confirm-delete-attachment", _payload, socket) do
    object_key = socket.assigns.attachment_data["url"]
    case Minio.delete_file(object_key) do
      {:ok, _file} ->
        case Helpdesk.delete_attachment(object_key, socket.assigns.current_user, socket.assigns.ticket.id) do
          {:ok, %{deleted_count: _deleted_count, history: _history}} ->
            {:noreply,
              socket
                |> assign(:ticket_attachments, Helpdesk.get_attachment_by_id(socket.assigns.ticket.id))
                |> assign(:show_modal_delete_attachment, false)
                |> put_flash(:info, "Berhasil menghapus lampiran.")
            }
          {:error, changeset} -> {:error, changeset}
        end
      {:error, reason} ->
        {:noreply,
          socket
            |> put_flash(:error, reason)
        }
    end
  end

  @impl true
  def handle_event("cancel-delete-attachment", _, socket) do
    {:noreply,
      socket
        |> assign(:attachment_data, nil)
        |> assign(:show_modal_delete_attachment, false)
    }
  end

  @impl true
  def handle_event("communication-card-button", _, socket) do
    {:noreply,
      socket
      |> assign(:communication_tab_focus, true)
      |> assign(:mentoring_tab_focus, false)
    }
  end

  @impl true
  def handle_event("mentoring-card-button", _, socket) do
    {:noreply,
      socket
      |> assign(:communication_tab_focus, false)
      |> assign(:mentoring_tab_focus, true)
    }
  end

  @impl true
  def handle_event("mentoring-form", params, socket) do
    case Mentoring.verification_form(params) do
      :ok ->
         started_at = HelperTask.convert_format_time_wib(params["time-start-mentoring"])
          ended_at = HelperTask.convert_format_time_wib(params["time-end-mentoring"])

          attrs = %{
            ticket_id: socket.assigns.ticket.id,
            technician_id: HelperTask.parse_int(params["technician-mentor"]),
            created_by_id: socket.assigns.current_user.id,
            scheduled_at: params["date-mentoring"],
            started_at: started_at,
            ended_at: ended_at,
            location: params["location-mentoring"],
            meeting_url: params["location-mentoring"],
            notes: params["notes-mentoring"],
            goals: params["goals-mentoring"],
            method: params["mentoring-type"]
          }

          if (socket.assigns.ticket.status != "done") do
            case socket.assigns.session_form_mode do
              :create ->
                case Mentoring.submission_mentoring(socket.assigns.ticket.id) do
                  :ok ->
                    case Helpdesk.add_ticket_session(attrs) do
                      {:ok, _session} ->

                      notif_data = %{type: "Pengajuan Pendampingan",
                      ticket_id: socket.assigns.ticket.id,
                      message: "Pengajuan pendampingan oleh teknisi pada tiket - #{socket.assigns.ticket.ticket_number}"}

                      case Helpdesk.insert_notifications(notif_data, socket.assigns.ticket.user_id) do
                        {:ok, notif_ticket} ->
                          # pubsub realtime message notifications
                          Phoenix.PubSub.broadcast(HelpdeskPtik.PubSub, HelperTask.notifications_user(socket.assigns.ticket.user_id),
                          {:notifications, notif_ticket})

                        {:error, _changeset} -> {:noreply, socket}
                      end
                        # pubsub realtime ticket session
                        Phoenix.PubSub.broadcast(
                            HelpdeskPtik.PubSub,
                            "ticket:#{attrs.ticket_id}",
                            {:session_mentoring,  attrs.ticket_id}
                          )

                        #send email to user
                        Mailer.deliver(Email.session_mentoring_created(socket.assigns.ticket,
                        Helpdesk.get_session_ticket_new(socket.assigns.ticket.id)))

                        {:noreply, socket
                          |> assign(:ticket_sessions, Helpdesk.get_ticket_sessions_by_id(socket.assigns.ticket.id))
                          |> assign(:current_ticket_session, Helpdesk.get_session_ticket_new(socket.assigns.ticket.id))
                          |> assign(:history_ticket, Helpdesk.history_ticket_new(socket.assigns.ticket.id))
                          |> assign(:mentoring_tab_focus, true)
                          |> put_flash(:info, "Sesi pendampingan berhasil dibuat.")
                        }

                      {:error, changeset} ->
                        {:noreply, assign(socket, :changeset, changeset)}
                    end
                  {:error, reason} ->
                    {:noreply, socket
                      |> put_flash(:error, reason)
                    }
                end
              :edit ->
                case Helpdesk.edit_ticket_session(socket.assigns.session_form["id"], attrs) do
                  {:ok, _session} ->
                    history_attrs = %{
                      action: "technician",
                      title: "Mengubah Informasi Sesi",
                      label: "mentoring",
                      user_id: socket.assigns.current_user.id,
                      description: "Mengubah Informasi Sesi Pendampingan."
                    }
                    Helpdesk.add_history_ticket(socket.assign.ticket.id, history_attrs)

                    {:noreply, socket
                      |> assign(:ticket_sessions, Helpdesk.get_ticket_sessions_by_id(socket.assigns.ticket.id))
                      |> assign(:current_ticket_session, Helpdesk.get_session_ticket_new(socket.assigns.ticket.id))
                      |> assign(:history_ticket, Helpdesk.history_ticket_new(socket.assigns.ticket.id))
                      |> assign(:session_form_mode, :create)
                      |> assign(:session_form, nil)
                      |> assign(:mentoring_tab_focus, true)
                      |> put_flash(:info, "Sesi pendampingan berhasil diubah.")
                    }

                  {:error, changeset} ->
                    {:noreply, assign(socket, :changeset, changeset)}
                end
            end
          else
            {:noreply, socket
              |> put_flash(:error, "Ticket telah dieselsaikan atau ditangani oleh teknisi.")
            }
          end
      {:error, reason} ->
        {:noreply, socket
          |> put_flash(:error, reason)
        }
    end

  end

  @impl true
  def handle_event("open-modal-detail-session", %{"id" => id}, socket) do
    current_ticket_session = Helpdesk.get_session_ticket(id, socket.assigns.ticket.id)
    {:noreply, socket
      |> assign(:current_ticket_session, current_ticket_session)
      |> assign(:show_modal_detail_session, true)
    }
  end

  @impl true
  def handle_event("close-modal-detail-session", _, socket) do
    {:noreply, socket
      |> assign(:show_modal_detail_session, false)
    }
  end

  @impl true
  def handle_event("edit-session", %{"id" => id}, socket) do
    session = Helpdesk.get_session_mentoring(id)

    socket =
      socket
        |> assign(:session_form_mode, :edit)
        |> assign(:editing_session_id, session.id)
        |> assign(:session_form, %{
          "id" => session.id,
          "method" => session.method,
          "scheduled_at" => session.scheduled_at,
          "started_at" => HelperTask.convert_format_time_wib(session.started_at),
          "ended_at" => HelperTask.convert_format_time_wib(session.ended_at),
          "location" => session.location,
          "meeting_url" => session.meeting_url,
          "goals" => session.goals,
          "notes" => session.notes,
          "technician_id" => session.technician_id
        })

    {:noreply, socket}
  end

  @impl true
  def handle_event("cancel-edit-session", _, socket) do
    {:noreply, socket
      |> assign(:session_form_mode, :create)
      |> assign(:editing_session_id, nil)
      |> assign(:session_form, %{})
    }
  end

  @impl true
  def handle_event("decline-submit-mentoring", %{"id" => id}, socket) do
    case Helpdesk.get_session_ticket(id, socket.assigns.ticket.id) do
      nil -> {:noreply, socket
            |> put_flash(:error, "Terdapat kesalahan pada data sesi.")
          }

      session ->
        {:noreply, socket
          |> assign(:show_modal_reject_mentoring, true)
          |> assign(:current_ticket_session, session)
        }
    end
  end

  @impl true
  def handle_event("reject-mentoring", %{"id" => id}, socket) do
    case Helpdesk.delete_ticket_session(id) do
      {:ok, _session} ->
        notif_data = %{type: "Pengajuan Pendampingan",
        ticket_id: socket.assigns.ticket.id,
        message: "Pengajuan pendampingan oleh teknisi pada tiket - #{socket.assigns.ticket.ticket_number} ditolak / dibatalkan."}

        case Helpdesk.insert_notifications(notif_data, socket.assigns.ticket.user_id) do
          {:ok, notif_ticket} ->
            # pubsub realtime message notifications
            Phoenix.PubSub.broadcast(HelpdeskPtik.PubSub, HelperTask.notifications_user(socket.assigns.ticket.user_id),
            {:notifications, notif_ticket})

          {:error, _changeset} -> {:noreply, socket}
        end
        {:noreply, socket
          |> assign(:ticket_sessions, Helpdesk.get_ticket_sessions_by_id(socket.assigns.ticket.id))
          |> assign(:current_ticket_session, Helpdesk.get_session_ticket_new(socket.assigns.ticket.id))
          |> assign(:history_ticket, Helpdesk.history_ticket_new(socket.assigns.ticket.id))
          |> assign(:show_modal_reject_mentoring, true)
          |> assign(:show_modal_reject_mentoring, false)
          |> put_flash(:info, "Sesi pendampingan berhasil ditolak / dibatalkan.")
        }
      {:error, changeset} -> {:noreply, changeset}
    end
  end

  @impl true
  def handle_event("close-modal-reject-mentoring", _, socket) do
    {:noreply, socket
      |> assign(:show_modal_reject_mentoring, false)
      |> assign(:current_ticket_session, Helpdesk.get_session_ticket_new(socket.assigns.ticket.id))
    }
  end

  @impl true
  def handle_event("toggle_action_ticket", _, socket) do
    {:noreply, socket
      |> update(:show_technician_actions_ticket, &(!&1))
    }
  end

  @impl true
  def handle_event("close-technician-actions-ticket", _, socket) do
    {:noreply, assign(socket, :show_technician_actions_ticket, false)}
  end

  @impl true
  def handle_event("select_message_suggestion", %{"message" => message}, socket) do
    {:noreply, socket
      |> assign(:message_draft, message)
    }
  end

  @impl true
  def handle_event("update_message_draft", params, socket) do
    {:noreply, assign(socket, :message_draft, params["message"])}
  end

  @impl true
  def handle_event("approve-submit-mentoring", %{"id" => id}, socket) do
    case Helpdesk.edit_ticket_session(id, %{status: "scheduled"}) do
      {:ok, session} ->
        notif_data = %{type: "Pendampingan Disetujui",
            ticket_id: socket.assigns.ticket.id,
            message: "Pengajuan pendampingan oleh teknisi pada tiket - #{socket.assigns.ticket.ticket_number} telah disetujui!"}

          case Helpdesk.insert_notifications(notif_data, socket.assigns.ticket.user_id) do
            {:ok, notif_ticket} ->
              # pubsub realtime message notifications
              Phoenix.PubSub.broadcast(HelpdeskPtik.PubSub, HelperTask.notifications_user(socket.assigns.ticket.user_id),
              {:notifications, notif_ticket})

            {:error, _changeset} -> {:noreply, socket}
          end
        Phoenix.PubSub.broadcast(
          HelpdeskPtik.PubSub,
          "ticket:#{socket.assigns.ticket.id}",
          {:session_mentoring,  socket.assigns.ticket.id}
        )

         history_attrs = %{
            action: "technician",
            title: "Membuat Jadwal Pendampingan",
            label: "mentoring",
            user_id: socket.assigns.current_user.id,
            description: "Sesi pendampingan dijadwalkan pada #{session.scheduled_at}."
          }
          Helpdesk.add_history_ticket(socket.assigns.ticket.id, history_attrs)

        Mailer.deliver(Email.session_mentoring_approved(socket.assigns.ticket,
          Helpdesk.get_session_ticket_new(socket.assigns.ticket.id)))
        {:noreply, socket
          |> assign(:ticket_sessions, Helpdesk.get_ticket_sessions_by_id(socket.assigns.ticket.id))
          |> assign(:current_ticket_session, Helpdesk.get_session_ticket_new(socket.assigns.ticket.id))
          |> assign(:history_ticket, Helpdesk.history_ticket_new(socket.assigns.ticket.id))
          |> assign(:mentoring_tab_focus, true)
          |> put_flash(:info, "Sesi pendampingan berhasil disetujui.")
        }
      {:error, changeset} -> {:noreply, changeset}
    end
  end

  @impl true
  def handle_event("finished-ticket-session", %{"id" => id}, socket) do
    case Helpdesk.edit_ticket_session(id, %{status: "resolved"}) do
      {:ok, _session} ->
         Phoenix.PubSub.broadcast(
          HelpdeskPtik.PubSub,
          "ticket:#{socket.assigns.ticket.id}",
          {:session_mentoring,  socket.assigns.ticket.id}
        )

         notif_data = %{type: "Pendampingan Telah Selesai",
            ticket_id: socket.assigns.ticket.id,
            message: "Pendampingan oleh teknisi pada tiket - #{socket.assigns.ticket.ticket_number} telah selesai!"}

          case Helpdesk.insert_notifications(notif_data, socket.assigns.ticket.user_id) do
            {:ok, notif_ticket} ->
              # pubsub realtime message notifications
              Phoenix.PubSub.broadcast(HelpdeskPtik.PubSub, HelperTask.notifications_user(socket.assigns.ticket.user_id),
              {:notifications, notif_ticket})

            {:error, _changeset} -> {:noreply, socket}
          end
        {:noreply, socket
          |> assign(:ticket_sessions, Helpdesk.get_ticket_sessions_by_id(socket.assigns.ticket.id))
          |> assign(:current_ticket_session, Helpdesk.get_session_ticket_new(socket.assigns.ticket.id))
          |> assign(:history_ticket, Helpdesk.history_ticket_new(socket.assigns.ticket.id))
          |> assign(:mentoring_tab_focus, true)
          |> put_flash(:info, "Sesi pendampingan telah diselesaikan.")
        }
      {:error, changeset} -> {:noreply, changeset}
    end
  end

  @impl true
  def handle_event("view-all-log-ticket", _params, socket) do
    activities = Helpdesk.history_ticket(socket.assigns.ticket.id)

    page = 1
    per_page = socket.assigns.per_page

    {paginated_activities, count_activity, count_pages} =
      HelperTask.pagination(activities, page, per_page)

    {:noreply,
      socket
      |> assign(:all_history_ticket, activities)
      |> assign(:history_ticket_modal, paginated_activities)
      |> assign(:page, page)
      |> assign(:count_activity, count_activity)
      |> assign(:count_pages, count_pages)
      |> assign(:show_modal_log_ticket, true)
    }
  end

  @impl true
  def handle_event("close-modal-log-ticket", _params, socket) do
    {:noreply,
      socket
      |> assign(:history_ticket, Helpdesk.history_ticket_new(socket.assigns.ticket.id))
      |> assign(:history_ticket_modal, [])
      |> assign(:all_history_ticket, [])
      |> assign(:page, 1)
      |> assign(:count_activity, 0)
      |> assign(:count_pages, 0)
      |> assign(:show_modal_log_ticket, false)
    }
  end

  @impl true
  def handle_event("change-page", %{"page" => page}, socket) do
    page = String.to_integer(page)

    count_pages = socket.assigns.count_pages

    page =
      page
      |> max(1)
      |> min(max(count_pages, 1))

    {activities, count_activity, count_pages} =
      HelperTask.pagination(
        socket.assigns.all_history_ticket,
        page,
        socket.assigns.per_page
      )

    {:noreply,
      socket
      |> assign(:page, page)
      |> assign(:history_ticket_modal, activities)
      |> assign(:count_activity, count_activity)
      |> assign(:count_pages, count_pages)
    }
  end

  @impl true
  def handle_event("open-modal-edit-ticket", %{"id" => id}, socket) do
    ticket = Helpdesk.get_ticket_for_technician(id, socket.assigns.current_user.id)
    {:noreply,
      socket
        |> assign(:show_modal_edit, true)
        |> assign(:edit_ticket_data, ticket)
        |> assign(:show_technician_actions_ticket, false)
    }
  end

  @impl true
  def handle_event("close-modal-edit-ticket", _, socket) do
    {:noreply,
      socket
        |> assign(:show_modal_edit, false)
        |> assign(:edit_ticket_data, nil)
    }
  end

  @impl true
  def handle_event("add-link-remote-mentoring", _, socket) do
    case socket.assigns.current_ticket_session do
      nil ->
        {:noreply,
        put_flash(socket, :error, "Belum ada sesi pendampingan.")}

      session ->
        {:noreply,
        socket
        |> assign(:current_ticket_session, session)
        |> assign(:meeting_form, %{
          "meeting_url" => session.meeting_url || "",})
        |> assign(:show_modal_add_link_meeting, true)}
    end
  end

  @impl true
  def handle_event("close-modal-add-link-meeting", _, socket) do
    {:noreply, assign(socket, :show_modal_add_link_meeting, false)}
  end


  @impl true
  def handle_event("save-link-meeting", params, socket) do
    meeting_url = String.trim(params["meeting_url"] || "")
    uri = URI.parse(meeting_url)

    valid_url =
      uri.scheme == "https" &&
      is_binary(uri.host) &&
      uri.host != ""

    session = socket.assigns.current_ticket_session

    cond do
      is_nil(session) ->
        {:noreply,
          socket
            |> assign(:show_modal_add_link_meeting, false)
            |>put_flash(:error, "Data sesi pendampingan tidak ditemukan.")}

      not valid_url ->
        {:noreply,
          socket
            |> assign(:show_modal_add_link_meeting, false)
            |> put_flash(:error, "Masukkan URL meeting HTTPS yang valid.")}

      true ->
        attrs = %{
          "meeting_url" => meeting_url
        }

        case Helpdesk.edit_ticket_session(session.id, attrs) do
          {:ok, _updated_session} ->
            ticket_id = socket.assigns.ticket.id

            {:noreply,
            socket
            |> assign(:current_ticket_session, Helpdesk.get_session_ticket_new(ticket_id))
            |> assign(:ticket_sessions, Helpdesk.get_ticket_sessions_by_id(ticket_id))
            |> assign(:show_modal_add_link_meeting, false)
            |> assign(:meeting_form, %{
              "meeting_url" => "",
              "meeting_note" => ""
            })
            |> put_flash(:info, "Link meeting berhasil disimpan.")}

          {:error, _changeset} ->
            {:noreply,
            socket
            |> assign(:meeting_form, params)
            |> put_flash(:error, "Gagal menyimpan link meeting.")}
        end
    end
  end

  @impl true
  def handle_event("open-profile", _, socket) do
    {:noreply, update(socket, :show_profile, &(!&1))}
  end

  @impl true
  def handle_info({:new_message, message}, socket) do
    message = Repo.preload(message, :user)
    {:noreply, update(socket, :messages, fn messages ->
      messages ++ [message]
    end)}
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
  def handle_info({:session_mentoring, ticket_id}, socket) do
    if socket.assigns.ticket.id == ticket_id do
      current_ticket_session =
        Helpdesk.get_session_ticket_new(ticket_id)

      ticket_sessions =
        Helpdesk.get_ticket_sessions_by_id(ticket_id)

      history_ticket =
        Helpdesk.history_ticket_new(ticket_id)

      {:noreply,
        socket
        |> assign(:current_ticket_session, current_ticket_session)
        |> assign(:ticket_sessions, ticket_sessions)
        |> assign(:history_ticket, history_ticket)
      }
    else
      {:noreply, socket}
    end
  end

  @impl true
  def handle_info({:feedback, feedback}, socket) do
    if socket.assigns.ticket.id == feedback.ticket_id do
      {:noreply,
      assign(socket, :ticket_feedback, Helpdesk.get_feedback(socket.assigns.ticket.id))}
    else
      {:noreply, socket}
    end
  end

  @impl true
  def handle_info({:update_ticket, updated_ticket}, socket) do
    {:noreply, socket
      |> assign(:ticket, Helpdesk.get_ticket_for_technician(updated_ticket.id, socket.assigns.current_user.id))
    }
  end

  @impl true
  def handle_params(_params, uri, socket) do
    {:noreply,
      socket
        |> assign(:current_path, URI.parse(uri).path)}
  end

  @impl true
  def render(assigns) do
    ~H"""
      <div class={["flex h-dvh overflow-hidden bg-blue-50/40 text-gray-900 dark:bg-gray-900 dark:text-white font-poppins",
        if(@show_modal_log_ticket, do: "h-screen overflow-hidden", else: "overflow-auto")]}>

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

          <div class="relative z-30 shrink-0">
            <Layouts.navbar
              title="Detail Tiket"
              description="Informasi detail ticket dan riwayat penanganan"
              current_user={@current_user}
              notifications={@notifications} all_notifications_user={@all_notifications_user}
              show_notifications={@show_notifications}
              show_all_notifications={@show_all_notifications}
              sidebar_collapsed={@sidebar_collapsed}
              mobile_sidebar_open={@mobile_sidebar_open}
              show_profile={@show_profile}
            />
          </div>

          <main class="flex-1 min-w-0 w-full overflow-x-hidden p-4">
          <!-- Breadcrumb -->
           <div class="mb-1">
            <.link
              navigate={~p"/technician/tickets"}
              class="text-sm text-gray-500 hover:text-gray-700 dark:text-gray-400"
            >
              Tiket
            </.link>

            <.icon
              name="hero-chevron-right"
              class="size-4 text-gray-400"
            />

            <span class="text-sm font-semibold text-gray-700 dark:text-gray-200">
              #<%= @ticket.ticket_number %>
            </span>
           </div>
            <div class="grid grid-cols-1 xl:grid-cols-3 items-start gap-2">
              <div class="xl:col-span-3">
                <div class="flex w-auto flex-col gap-1 bg-linear-to-br from-blue-300 via-blue-50 to-blue-200 p-3 border rounded-xl
                border-gray-200 dark:border-blue-900 dark:bg-gray-950 dark:text-white dark:from-gray-900 dark:via-gray-700
                  dark:to-gray-800 shadow">
                  <div class="flex flex-col sm:flex-row justify-between dark:text-white gap-4">
                    <div class="w-full min-w-0">
                      <div class="flex gap-2 border-b border-gray-200 pb-2 w-full">
                        <div
                          class="flex size-10 shrink-0 items-center justify-center
                                rounded-lg bg-blue-100 text-blue-600 shadow-lg
                                dark:bg-blue-500/50 dark:text-white"
                        >
                          <.icon name="hero-ticket-solid" class="size-7" />
                        </div>
                        <div class="flex h-full flex-col gap-2">
                          <div class="flex flex-col">
                            <h2 class="uppercase text-sm font-bold text-blue-600">#<%= @ticket.ticket_number %></h2>
                            <p class="text-sm font-semibold dark:text-white"><%= String.capitalize(@ticket.title) %></p>
                            <p class="text-xs"><%= String.capitalize(@ticket.description) %></p>
                            <div class="flex flex-row gap-2 items-center py-2">
                              <div class="flex flex-wrap gap-2">
                                <span class={["flex gap-1 items-center leading-2 rounded-full px-2.5 py-1
                                  text-xs", Style.color_priority(@ticket.priority)]}>
                                  <.icon name="hero-information-circle" />
                                  <%= case @ticket.priority do %>
                                    <% "high" -> %> Tinggi
                                    <% "medium" -> %> Sedang
                                    <% "low" -> %> Rendah
                                    <% "urgent" -> %> Penting
                                    <% _ -> %> -
                                  <% end %>
                                </span>
                                <span class={["flex items-center gap-1 rounded-full px-2.5 py-1
                                    text-xs border", Style.color_category_ticket(@ticket.category_name) ]}>
                                  <%= case String.downcase(@ticket.category_name) do %>
                                    <% "layanan" -> %>
                                      <iconify-icon icon="carbon:customer-service"></iconify-icon>

                                    <% "software development (sd)" -> %>
                                      <.icon name="hero-code-bracket-square"/>

                                    <% "network" -> %>
                                      <iconify-icon icon="tabler:network"></iconify-icon>

                                    <% "site reliability" -> %>
                                      <iconify-icon icon="dashicons:admin-site-alt3"></iconify-icon>

                                    <% _ -> %>
                                      <iconify-icon icon="tabler:user-screen"></iconify-icon>
                                  <% end %>

                                  <%= @ticket.category_name %>
                                </span>
                                <span class="inline-flex items-center gap-1.5
                                    rounded-full px-3 py-1.5 text-xs
                                    bg-slate-100 text-slate-600">
                                  <.icon name="hero-user" />
                                  <%= String.capitalize(@ticket.role_user) %>
                                </span>
                              </div>
                            </div>
                          </div>
                        </div>
                      </div>
                      <div class="w-full text-xs mt-2">
                        <%= if(@ticket.resolution_summary == nil) do %>
                          <div class="flex gap-1 items-center">
                            <.icon name="hero-information-circle" class="size-5" />
                            <span>Belum ada catatan penanganan untuk ticket ini.</span>
                          </div>
                        <% else %>
                          <div class="flex gap-1 items-start flex-col">
                            <span class="font-semibold">Ringkasan Penanganan:</span>
                            <span><%= @ticket.resolution_summary %></span>
                          </div>
                        <% end %>
                      </div>
                    </div>

                    <div class="flex flex-wrap sm:flex-col items-start shrink-0 gap-1">
                      <span class={["leading-2 rounded-full px-2.5 py-1
                        text-xs shrink-0 mb-2", Style.color_status(@ticket.status)]}>
                        <.icon name={Style.icon_status(@ticket.status)} />
                          <%= case @ticket.status do %>
                            <% "open" -> %> Open
                            <% "on_progress" -> %> Diproses
                            <% "done" -> %> Selesai
                            <% _ -> %> -
                          <% end %>
                      </span>

                        <span class="flex gap-2 leading-2 rounded-full px-2.5 py-1
                          text-xs shrink-0">
                          <.icon name="hero-star-solid" class="text-yellow-400 size-4" />
                          <div class="flex flex-col gap-2">
                            <span class="font-semibold">Prioritas</span>
                            <%= String.capitalize(@ticket.priority) %>
                          </div>
                        </span>
                        <span class="flex gap-2 leading-2 rounded-full px-2.5 py-1
                          text-xs shrink-0">
                          <.icon name="hero-calendar-days-solid" class="size-4" />
                          <div class="flex flex-col gap-2">
                            <span class="font-semibold">Dibuat</span>
                            <% {tanggal, jam} = HelperTask.convert_utc_datetime(@ticket.inserted_at) %>
                            <span><%= tanggal %>, <%= jam %> WIB</span>
                          </div>
                        </span>
                        <span class="flex gap-2 leading-2 rounded-full px-2.5 py-1
                          text-xs shrink-0">
                          <.icon name="hero-calendar-days-solid" class="size-4" />
                          <div class="flex flex-col gap-2">
                            <span class="font-semibold">Diubah pada</span>
                            <% {tanggal, jam} = HelperTask.convert_utc_datetime(@ticket.updated_at) %>
                            <span><%= tanggal %>, <%= jam %> WIB</span>
                          </div>
                        </span>
                        <span class="flex gap-2 leading-2 rounded-full px-2.5 py-1
                          text-xs shrink-0">
                          <.icon name="hero-wrench-screwdriver-solid" class="size-4" />
                          <div class="flex flex-col gap-2">
                            <span class="font-semibold">Teknisi</span>
                            <span><%= @ticket.name_technician %></span>
                          </div>
                        </span>
                    </div>
                  </div>
                </div>

                <div class="grid grid-cols-1 sm:grid-cols-3 gap-2 mt-2 mb-2">
                  <div class="sm:col-span-2">
                    <div class="w-full min-w-0 bg-white rounded-xl dark:bg-gray-900 flex flex-col border border-gray-200 dark:border-blue-900 overflow-hidden">
                      <div class="w-full shrink-0 text-xs flex gap-6 px-4 py-3 font-semibold bg-white border-b rounded-t-lg border-gray-200 dark:bg-gray-950 dark:border-blue-900">
                        <button
                          type="button"
                          phx-click="communication-card-button"
                          class={["pb-2 border-b-2 transition-colors", if(@communication_tab_focus, do: "border-blue-500 text-blue-600 dark:text-blue-400", else: "border-transparent text-gray-500 hover:text-gray-700")]}
                        >
                          Komunikasi
                        </button>

                        <button
                          type="button"
                          phx-click="mentoring-card-button"
                          class={["pb-2 border-b-2 transition-colors", if(@mentoring_tab_focus, do: "border-blue-500 text-blue-600 dark:text-blue-400", else: "border-transparent text-gray-500 hover:text-gray-700")]}
                        >
                          Pendampingan
                        </button>
                      </div>

                      <%= if @communication_tab_focus do %>
                        <div class="w-full min-w-0 p-2 sm:p-3">
                          <div class="mx-auto w-full max-w-4xl">

                            <div class="flex h-120 sm:h-140 w-full min-w-0 flex-col overflow-hidden rounded-xl border border-gray-200 bg-white shadow-sm dark:border-gray-800 dark:bg-gray-900">

                              <div class="flex shrink-0 items-center justify-between gap-2 border-b border-gray-200 px-3 py-3 sm:px-5 sm:py-4 dark:border-gray-800">
                                <div class="flex min-w-0 items-center gap-2.5 sm:gap-3">
                                  <div class="flex size-9 shrink-0 items-center justify-center rounded-full bg-blue-100 text-blue-600 sm:size-11 dark:bg-blue-950 dark:text-blue-400">
                                    <.icon name="hero-user-group-solid" class="size-4 sm:size-5"/>
                                  </div>

                                  <div class="min-w-0">
                                    <h3 class="truncate text-xs font-semibold text-gray-900 sm:text-sm dark:text-white">
                                      Percakapan dengan Pengguna
                                    </h3>
                                    <p class="truncate text-[10px] text-gray-500 sm:text-xs dark:text-gray-400">
                                      Komunikasi terkait ticket ini
                                    </p>
                                  </div>
                                </div>

                                <%= if (@ticket.status in ["open", "done"]) do %>
                                  <div class="flex shrink-0 items-center gap-1.5 rounded-full bg-gray-200 px-2 py-1 text-[10px] font-medium text-gray-500 sm:px-3 sm:py-1.5 sm:text-xs dark:bg-green-950 dark:text-green-400">
                                    <span class="size-1.5 rounded-full bg-gray-500 sm:size-2"></span>
                                    Ticket Nonaktif
                                  </div>
                                <% else %>
                                  <div class="flex shrink-0 items-center gap-1.5 rounded-full bg-green-50 px-2 py-1 text-[10px] font-medium text-green-600 sm:px-3 sm:py-1.5 sm:text-xs dark:bg-green-950 dark:text-green-400">
                                    <span class="size-1.5 rounded-full bg-green-500 sm:size-2"></span>
                                    Ticket Aktif
                                  </div>
                                <% end %>
                              </div>

                              <%!-- body chat --%>
                              <div class="flex min-h-0 flex-1 flex-col bg-gray-50 dark:bg-gray-950">
                                <div class="min-h-0 flex-1 overflow-y-auto overscroll-contain px-3 py-4 sm:px-5 sm:py-5">

                                  <%= if Enum.empty?(@messages) do %>
                                    <div class="flex min-h-full flex-col items-center justify-center gap-3 py-6">
                                      <div class="flex size-14 items-center justify-center rounded-2xl bg-blue-100 text-blue-500 sm:size-16 dark:bg-blue-950 dark:text-blue-400">
                                        <.icon name="hero-chat-bubble-left-right" class="size-7 sm:size-8"/>
                                      </div>

                                      <div class="text-center">
                                        <h3 class="text-sm font-semibold text-gray-800 sm:text-base dark:text-gray-100">
                                          Belum ada percakapan
                                        </h3>
                                        <p class="mt-1 max-w-sm text-[11px] leading-relaxed text-gray-500 sm:text-xs dark:text-gray-400">
                                          Mulai komunikasi dengan customer untuk membantu menyelesaikan permasalahan ticket.
                                        </p>
                                      </div>

                                      <div class="mt-2 w-full max-w-lg rounded-xl border border-blue-100 bg-blue-50/80 p-3 sm:p-4 dark:border-blue-900 dark:bg-blue-950/30">
                                        <div class="mb-3 flex items-center gap-2 text-xs font-semibold text-blue-600 dark:text-blue-400">
                                          <.icon name="hero-light-bulb" class="size-4"/>
                                          Saran pesan awal
                                        </div>

                                        <div class="space-y-2">
                                          <button
                                            type="button"
                                            phx-click="select_message_suggestion"
                                            phx-value-message="Halo, saya teknisi yang menangani ticket Anda. Apakah boleh dijelaskan lebih lanjut kendala yang dialami?"
                                            class="flex w-full items-center justify-between gap-2 rounded-lg border border-blue-100 bg-white px-3 py-3 text-left text-[11px] leading-relaxed text-gray-700 transition hover:border-blue-400 hover:bg-blue-50 sm:text-xs dark:border-gray-700 dark:bg-gray-900 dark:text-gray-200 dark:hover:bg-gray-800"
                                          >
                                            <span class="min-w-0">
                                              Halo, saya teknisi yang menangani ticket Anda. Apakah boleh dijelaskan lebih lanjut kendala yang dialami?
                                            </span>
                                            <.icon name="hero-chevron-right" class="size-4 shrink-0 text-blue-500"/>
                                          </button>

                                          <button
                                            type="button"
                                            phx-click="select_message_suggestion"
                                            phx-value-message="Apakah kendala login masih terjadi saat ini?"
                                            class="flex w-full items-center justify-between gap-2 rounded-lg border border-blue-100 bg-white px-3 py-3 text-left text-[11px] text-gray-700 transition hover:border-blue-400 hover:bg-blue-50 sm:text-xs dark:border-gray-700 dark:bg-gray-900 dark:text-gray-200 dark:hover:bg-gray-800"
                                          >
                                            <span class="min-w-0">
                                              Apakah kendala login masih terjadi saat ini?
                                            </span>
                                            <.icon name="hero-chevron-right" class="size-4 shrink-0 text-blue-500"/>
                                          </button>
                                        </div>
                                      </div>
                                    </div>

                                  <% else %>
                                    <div class="space-y-4 sm:space-y-5">
                                      <div class="flex justify-center">
                                        <span class="rounded-full bg-gray-200 px-3 py-1 text-[10px] font-medium text-gray-500 dark:bg-gray-800 dark:text-gray-400">
                                          Percakapan
                                        </span>
                                      </div>

                                      <%= for message <- @messages do %>
                                        <%= if message.user_id != @current_user.id do %>
                                          <div class="flex items-start gap-2">
                                            <div class="flex size-7 shrink-0 items-center justify-center rounded-full bg-gray-200 text-gray-600 sm:size-8 dark:bg-gray-700 dark:text-gray-200">
                                              <.icon name="hero-user-solid" class="size-3.5 sm:size-4"/>
                                            </div>

                                            <div class="min-w-0 max-w-[85%] sm:max-w-[75%]">
                                              <div class="mb-1 flex flex-wrap items-center gap-2">
                                                <span class="text-[11px] font-semibold text-gray-800 sm:text-xs dark:text-gray-200">
                                                  <%= message.user.name %>
                                                </span>

                                                <% {tanggal, jam} = HelperTask.convert_utc_datetime(message.inserted_at) %>

                                                <span class="text-[9px] text-gray-400 sm:text-[10px]">
                                                  <%= tanggal %>, <%= jam %>
                                                </span>
                                              </div>

                                              <div class="wrap-break-words rounded-2xl rounded-tl-sm bg-white px-3 py-2.5 text-[11px] leading-relaxed text-gray-700 shadow-sm sm:px-4 sm:py-3 sm:text-xs dark:bg-gray-800 dark:text-gray-200">
                                                <%= message.message %>
                                              </div>
                                            </div>
                                          </div>

                                        <% else %>
                                          <div class="flex items-start justify-end gap-2">
                                            <div class="min-w-0 max-w-[85%] sm:max-w-[75%]">
                                              <div class="mb-1 flex flex-wrap items-center justify-end gap-2">
                                                <% {tanggal, jam} = HelperTask.convert_utc_datetime(message.inserted_at) %>

                                                <span class="text-[9px] text-gray-400 sm:text-[10px]">
                                                  <%= tanggal %>, <%= jam %>
                                                </span>

                                                <span class="text-[11px] font-semibold text-gray-800 sm:text-xs dark:text-gray-200">
                                                  <%= message.user.name %> (Teknisi)
                                                </span>
                                              </div>

                                              <div class="wrap-break-word rounded-2xl rounded-tr-sm bg-blue-600 px-3 py-2.5 text-[11px] leading-relaxed text-white shadow-sm sm:px-4 sm:py-3 sm:text-xs">
                                                <%= message.message %>
                                              </div>
                                            </div>

                                            <div class="flex size-7 shrink-0 items-center justify-center rounded-full bg-blue-100 text-blue-600 sm:size-8 dark:bg-blue-950 dark:text-blue-400">
                                              <.icon name="hero-user-solid" class="size-3.5 sm:size-4"/>
                                            </div>
                                          </div>
                                        <% end %>
                                      <% end %>
                                    </div>
                                  <% end %>

                                </div>
                              </div>

                              <div class="shrink-0 border-t border-gray-200 bg-white px-3 py-3 sm:p-4 dark:border-gray-800 dark:bg-gray-900">
                                <form phx-submit="send_message" phx-change="update_message_draft">
                                  <div class="flex items-center gap-2">
                                    <button
                                      type="button"
                                      class="flex size-9 shrink-0 items-center justify-center rounded-lg bg-gray-100 text-gray-500 transition hover:bg-gray-200 sm:size-11 dark:bg-gray-800 dark:text-gray-300 dark:hover:bg-gray-700"
                                      title="Lampirkan file"
                                    >
                                      <.icon name="hero-paper-clip" class="size-4 sm:size-5"/>
                                    </button>

                                    <input
                                      type="text"
                                      name="message"
                                      value={@message_draft}
                                      placeholder="Ketik pesan..."
                                      autocomplete="off"
                                      class="min-w-0 flex-1 rounded-lg border border-gray-200 bg-gray-50 px-3 py-2.5 text-[11px] text-gray-800 outline-none transition placeholder:text-gray-400 focus:border-blue-500 focus:ring-2 focus:ring-blue-100 sm:px-4 sm:py-3 sm:text-xs dark:border-gray-700 dark:bg-gray-950 dark:text-white dark:focus:ring-blue-950"
                                    />

                                    <button
                                      type="submit"
                                      disabled={String.trim(@message_draft) == "" or @ticket.status in  ["done", "open"]}
                                      class="flex size-9 shrink-0 items-center justify-center rounded-lg bg-blue-600 text-white transition hover:bg-blue-700 disabled:cursor-not-allowed disabled:opacity-50 sm:size-11"
                                      title="Kirim pesan"
                                    >
                                      <.icon name="hero-paper-airplane" class="-rotate-45 size-4 sm:size-5"/>
                                    </button>
                                  </div>

                                  <div class="mt-2 hidden items-center gap-1.5 px-1 text-[10px] text-gray-400 sm:flex">
                                    <.icon name="hero-information-circle" class="size-3.5"/>
                                    Pastikan pesan berkaitan dengan penanganan ticket.
                                  </div>
                                </form>
                              </div>

                            </div>
                          </div>
                        </div>
                      <% end %>

                      <%= if @mentoring_tab_focus do %>
                        <div class="w-full min-w-0 h-120 sm:h-140 overflow-y-auto overscroll-contain rounded-md bg-white px-3 py-3 flex flex-col gap-3 dark:bg-gray-950">
                        <div class="w-full min-w-0 rounded-xl border border-gray-200 bg-white p-4 sm:p-5
                          dark:bg-gray-950 dark:border-gray-800">

                          <form phx-submit="mentoring-form" class="flex flex-col gap-5">

                            <div class="flex items-start gap-3">
                              <div class="flex size-10 shrink-0 items-center justify-center rounded-xl
                                bg-blue-50 text-blue-600 dark:bg-blue-950 dark:text-blue-400">
                                <.icon name="hero-calendar-days" class="size-5"/>
                              </div>
                              <div class="min-w-0 flex-1">
                                <h3 class="text-sm font-semibold text-gray-900 dark:text-gray-100">
                                  Jadwalkan Pendampingan
                                </h3>
                                <p class="mt-1 text-xs text-gray-500 dark:text-gray-400">
                                  Atur jadwal dan detail pelaksanaan sesi pendampingan pengguna.
                                </p>
                              </div>
                              <span class="shrink-0 rounded-md bg-blue-50 px-2 py-1 text-[10px]
                                  font-semibold text-blue-600 dark:bg-blue-950 dark:text-blue-400">
                                <%= if @session_form_mode == :create, do: "JADWAL BARU", else: "EDIT JADWAL" %>
                              </span>
                            </div>

                            <div class="h-px w-full bg-gray-100 dark:bg-gray-800"></div>

                            <div class="flex flex-col gap-2">
                              <div class="flex items-center justify-between">
                                <label class="text-xs font-semibold text-gray-800 dark:text-gray-200">
                                  Jenis Pendampingan <span class="text-red-500">*</span>
                                </label>
                                <span class="text-[10px] text-gray-400">Pilih metode</span>
                              </div>

                              <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">

                                <label class={"group flex cursor-pointer items-start gap-3 rounded-xl border p-3 transition-all
                                  #{if @session_form["method"] == "onsite", do: "border-blue-500 bg-blue-50/60 ring-1 ring-blue-500/20 dark:bg-blue-950/30", else: "border-gray-200 hover:border-blue-300 dark:border-gray-800 dark:hover:border-blue-800"}"}>
                                  <input
                                    type="radio"
                                    name="mentoring-type"
                                    value="onsite"
                                    required
                                    checked={@session_form["method"] == "onsite"}
                                    class="mt-1 size-4 shrink-0 accent-blue-600"
                                  />
                                  <div class="flex min-w-0 flex-1 items-start gap-3">
                                    <div class="flex size-9 shrink-0 items-center justify-center rounded-lg
                                                bg-white text-blue-600 shadow-sm dark:bg-gray-900 dark:text-blue-400">
                                      <.icon name="hero-building-office" class="size-5"/>
                                    </div>
                                    <div class="min-w-0">
                                      <p class="text-xs font-semibold text-gray-800 dark:text-gray-100">Onsite</p>
                                      <p class="mt-1 text-[11px] leading-relaxed text-gray-500 dark:text-gray-400">
                                        Pendampingan secara langsung di lokasi UPT TIK.
                                      </p>
                                    </div>
                                  </div>
                                </label>

                                <label class={"group flex cursor-pointer items-start gap-3 rounded-xl border p-3 transition-all
                                  #{if @session_form["method"] == "remote", do: "border-blue-500 bg-blue-50/60 ring-1 ring-blue-500/20 dark:bg-blue-950/30", else: "border-gray-200 hover:border-blue-300 dark:border-gray-800 dark:hover:border-blue-800"}"}>
                                  <input
                                    type="radio"
                                    name="mentoring-type"
                                    value="remote"
                                    required
                                    checked={@session_form["method"] == "remote"}
                                    class="mt-1 size-4 shrink-0 accent-blue-600"
                                  />
                                  <div class="flex min-w-0 flex-1 items-start gap-3">
                                    <div class="flex size-9 shrink-0 items-center justify-center rounded-lg
                                      bg-white text-blue-600 shadow-sm dark:bg-gray-900 dark:text-blue-400">
                                      <.icon name="hero-computer-desktop" class="size-5"/>
                                    </div>
                                    <div class="min-w-0">
                                      <p class="text-xs font-semibold text-gray-800 dark:text-gray-100">Remote</p>
                                      <p class="mt-1 text-[11px] leading-relaxed text-gray-500 dark:text-gray-400">
                                        Pendampingan jarak jauh melalui platform komunikasi.
                                      </p>
                                    </div>
                                  </div>
                                </label>

                              </div>
                            </div>

                            <!-- Waktu Pendampingan -->
                            <div class="flex flex-col gap-3">
                              <div class="flex items-center gap-2">
                                <.icon name="hero-clock" class="size-4 text-blue-500"/>
                                <h4 class="text-xs font-semibold text-gray-800 dark:text-gray-200">
                                  Waktu Pendampingan
                                </h4>
                              </div>

                              <div class="grid grid-cols-1 sm:grid-cols-3 gap-3">

                                <div class="flex flex-col gap-1.5 sm:col-span-1">
                                  <label class="text-[11px] font-medium text-gray-600 dark:text-gray-400">
                                    Tanggal <span class="text-red-500">*</span>
                                  </label>
                                  <input
                                    type="date"
                                    name="date-mentoring"
                                    required
                                    value={@session_form["scheduled_at"]}
                                    class="h-10 w-full min-w-0 rounded-lg border border-gray-200 bg-white px-3
                                          text-xs text-gray-700 outline-none transition
                                          focus:border-blue-500 focus:ring-2 focus:ring-blue-500/10
                                          dark:border-gray-800 dark:bg-gray-900 dark:text-gray-200"
                                  />
                                </div>

                                <div class="flex flex-col gap-1.5">
                                  <label class="text-[11px] font-medium text-gray-600 dark:text-gray-400">
                                    Jam Mulai <span class="text-red-500">*</span>
                                  </label>
                                  <div class="relative">
                                    <input
                                      type="text"
                                      name="time-start-mentoring"
                                      placeholder="08.00"
                                      required
                                      value={if @session_form["started_at"], do: HelperTask.convert_time_to_format_wib(@session_form["started_at"]), else: ""}
                                      class="h-10 w-full rounded-lg border border-gray-200 bg-white pl-9 pr-3
                                            text-xs text-gray-700 outline-none transition
                                            focus:border-blue-500 focus:ring-2 focus:ring-blue-500/10
                                            dark:border-gray-800 dark:bg-gray-900 dark:text-gray-200"
                                    />
                                    <.icon name="hero-clock" class="absolute left-3 top-3 size-4 text-gray-400"/>
                                  </div>
                                </div>

                                <div class="flex flex-col gap-1.5">
                                  <label class="text-[11px] font-medium text-gray-600 dark:text-gray-400">
                                    Jam Selesai <span class="text-red-500">*</span>
                                  </label>
                                  <div class="relative">
                                    <input
                                      type="text"
                                      name="time-end-mentoring"
                                      placeholder="09.00"
                                      required
                                      value={if @session_form["ended_at"], do: HelperTask.convert_time_to_format_wib(@session_form["ended_at"]), else: ""}
                                      class="h-10 w-full rounded-lg border border-gray-200 bg-white pl-9 pr-3
                                            text-xs text-gray-700 outline-none transition
                                            focus:border-blue-500 focus:ring-2 focus:ring-blue-500/10
                                            dark:border-gray-800 dark:bg-gray-900 dark:text-gray-200"
                                    />
                                    <.icon name="hero-clock" class="absolute left-3 top-3 size-4 text-gray-400"/>
                                  </div>
                                </div>

                              </div>
                              <p class="text-[10px] text-gray-400">
                                Pastikan waktu mulai dan selesai sesuai dengan kesepakatan pengguna. Zona waktu WIB (UTC+7).
                              </p>
                            </div>

                            <div class="h-px w-full bg-gray-100 dark:bg-gray-800"></div>

                            <div class="flex flex-col gap-3">
                              <div class="flex items-center gap-2">
                                <.icon name="hero-map-pin" class="size-4 text-blue-500"/>
                                <h4 class="text-xs font-semibold text-gray-800 dark:text-gray-200">
                                  Detail Pelaksanaan
                                </h4>
                              </div>

                              <div class="grid grid-cols-1 sm:grid-cols-2 gap-3">

                                <div class="flex flex-col gap-1.5">
                                  <label class="text-[11px] font-medium text-gray-600 dark:text-gray-400">
                                    Lokasi Pendampingan <span class="text-red-500">*</span>
                                  </label>
                                  <div class="relative">
                                    <.icon name="hero-map-pin" class="absolute left-3 top-3 size-4 text-gray-400"/>
                                    <input
                                      type="text"
                                      id="location-mentoring"
                                      name="location-mentoring"
                                      value={@session_form["location"]}
                                      required
                                      placeholder="Contoh: Ruang Teknisi, lantai 2"
                                      class="h-10 w-full rounded-lg border border-gray-200 bg-white pl-9 pr-3
                                            text-xs outline-none transition
                                            focus:border-blue-500 focus:ring-2 focus:ring-blue-500/10
                                            dark:border-gray-800 dark:bg-gray-900 dark:text-gray-200"
                                    />
                                  </div>
                                  <span class="text-[10px] text-gray-400">
                                    Masukkan lokasi atau informasi tempat pertemuan.
                                  </span>
                                </div>

                                <div class="flex flex-col gap-1.5">
                                  <label class="text-[11px] font-medium text-gray-600 dark:text-gray-400">
                                    Teknisi Pendamping <span class="text-red-500">*</span>
                                  </label>
                                  <div class="relative">
                                    <.icon name="hero-user" class="absolute left-3 top-3 size-4 text-gray-400"/>
                                    <select
                                      name="technician-mentor"
                                      required
                                      class="h-10 w-full appearance-none rounded-lg border border-gray-200
                                            bg-white pl-9 pr-8 text-xs outline-none transition
                                            focus:border-blue-500 focus:ring-2 focus:ring-blue-500/10
                                            dark:border-gray-800 dark:bg-gray-900 dark:text-gray-200"
                                    >
                                      <option value="" disabled selected={is_nil(@session_form["technician_id"])}>
                                        Pilih teknisi pendamping
                                      </option>
                                      <%= for technician <- @technician do %>
                                        <option
                                          value={technician.id}
                                          selected={to_string(technician.id) == to_string(@session_form["technician_id"])}
                                        >
                                          <%= technician.name %>
                                        </option>
                                      <% end %>
                                    </select>
                                    <.icon name="hero-chevron-down" class="pointer-events-none absolute right-3 top-3 size-4 text-gray-400"/>
                                  </div>
                                  <span class="text-[10px] text-gray-400">
                                    Teknisi yang bertanggung jawab atas sesi ini.
                                  </span>
                                </div>

                              </div>
                            </div>

                            <div class="flex flex-col gap-3">
                              <div class="flex items-center gap-2">
                                <.icon name="hero-document-text" class="size-4 text-blue-500"/>
                                <h4 class="text-xs font-semibold text-gray-800 dark:text-gray-200">
                                  Informasi Pendampingan
                                </h4>
                              </div>

                              <div class="flex flex-col gap-1.5">
                                <label class="text-[11px] font-medium text-gray-600 dark:text-gray-400">
                                  Tujuan Pendampingan <span class="text-red-500">*</span>
                                </label>
                                <textarea
                                  name="goals-mentoring"
                                  id="goals-mentoring"
                                  rows="3"
                                  required
                                  placeholder="Jelaskan tujuan atau permasalahan yang akan diselesaikan dalam sesi pendampingan..."
                                  class="w-full resize-none rounded-lg border border-gray-200 bg-white px-3 py-2
                                        text-xs leading-relaxed outline-none transition
                                        focus:border-blue-500 focus:ring-2 focus:ring-blue-500/10
                                        dark:border-gray-800 dark:bg-gray-900 dark:text-gray-200"
                                ><%= @session_form["goals"] %></textarea>
                                <span class="text-[10px] text-gray-400">
                                  Informasi ini membantu teknisi mempersiapkan sesi pendampingan.
                                </span>
                              </div>

                              <div class="flex flex-col gap-1.5">
                                <label class="text-[11px] font-medium text-gray-600 dark:text-gray-400">
                                  Catatan Untuk Pengguna
                                  <span class="font-normal text-gray-400">(Opsional)</span>
                                </label>
                                <textarea
                                  name="notes-mentoring"
                                  id="notes-mentoring"
                                  rows="3"
                                  placeholder="Contoh: Mohon membawa KTM dan perangkat laptop yang akan digunakan."
                                  class="w-full resize-none rounded-lg border border-gray-200 bg-white px-3 py-2
                                        text-xs leading-relaxed outline-none transition
                                        focus:border-blue-500 focus:ring-2 focus:ring-blue-500/10
                                        dark:border-gray-800 dark:bg-gray-900 dark:text-gray-200"
                                ><%= @session_form["notes"] %></textarea>
                                <span class="text-[10px] text-gray-400">
                                  Catatan ini akan menjadi informasi tambahan bagi pengguna.
                                </span>
                              </div>
                            </div>

                            <div class="flex flex-col-reverse sm:flex-row sm:items-center sm:justify-between
                                gap-3 border-t border-gray-100 pt-4 dark:border-gray-800">

                              <p class="text-[10px] text-gray-400">
                                <span class="text-red-500">*</span> Wajib diisi
                              </p>

                              <div class="flex items-center gap-2">
                                <button
                                  type="reset"
                                  phx-click="cancel-edit-session"
                                  class="flex flex-1 sm:flex-none items-center justify-center gap-2 rounded-lg
                                        border border-gray-200 bg-white px-4 py-2.5 text-xs font-medium
                                        text-gray-600 transition hover:bg-gray-50
                                        dark:border-gray-800 dark:bg-gray-900 dark:text-gray-300 dark:hover:bg-gray-800"
                                >
                                  Batal
                                </button>

                                <button
                                  type="submit"
                                  disabled={@ticket.status in ["open", "done"]}
                                  class="flex flex-1 sm:flex-none items-center justify-center gap-2 rounded-lg
                                        bg-blue-600 px-4 py-2.5 text-xs font-semibold text-white
                                        shadow-sm shadow-blue-500/20 transition hover:bg-blue-700
                                        disabled:cursor-not-allowed disabled:opacity-50"
                                >
                                  <.icon name="hero-calendar-days" class="size-4"/>
                                  <%= if @session_form_mode == :create, do: "Buat Jadwal", else: "Simpan Perubahan" %>
                                </button>
                              </div>
                            </div>

                          </form>
                        </div>


                        <%= if(@current_ticket_session && @current_ticket_session.status == "requested") do %>
                        <div class="relative w-full min-w-0 rounded-2xl border border-blue-500 bg-blue-100 p-3 dark:bg-gray-900 dark:border-gray-700">
                          <div class="flex flex-col lg:flex-row gap-3 w-full min-w-0 lg:items-center lg:justify-between my-4">

                            <div class="flex gap-2 items-start w-full min-w-0 flex-1">

                              <.icon
                                name="hero-calendar-days"
                                class="size-6 shrink-0 mt-0.5 text-blue-600"
                              />

                              <div class="flex flex-col w-full min-w-0 flex-1">
                                <div class="flex flex-col w-full min-w-0">
                                  <span class="font-semibold text-xs wrap-break-words">
                                    Pengajuan Sesi Pendampingan
                                  </span>

                                  <span class="text-xs text-gray-600 dark:text-gray-300
                                    wrap-break-words whitespace-normal">
                                    Pengguna telah mengajukan sesi pendampingan untuk tiket ini,
                                    silahkan tinjau dan konfirmasi jadwalnya.
                                  </span>
                                </div>

                                <div class="flex flex-wrap items-center gap-x-3 gap-y-2 mt-3 min-w-0">

                                  <div class="flex items-center gap-1 min-w-0">
                                    <.icon name="hero-calendar-days" class="size-3 shrink-0" />
                                    <span class="text-xs">
                                      <%= Calendar.strftime(@current_ticket_session.scheduled_at, "%d %B %Y") %>
                                    </span>
                                  </div>

                                  <div class="flex items-center gap-1 min-w-0">
                                    <.icon name="hero-map-pin" class="size-3 shrink-0" />
                                    <span class="text-xs truncate max-w-37.5">
                                      <%= @current_ticket_session.location %>
                                    </span>
                                  </div>

                                  <span class={["shrink-0 rounded-full px-2.5 py-0.5
                                    text-[10px]", Style.color_status_monitoring(@current_ticket_session.status)]}>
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
                            </div>

                            <%= if(@current_ticket_session.created_by_id != @current_user.id) do %>
                            <div class="flex flex-row lg:flex-col gap-2 shrink-0
                              items-center lg:items-stretch mx-6 sm:mx-6 lg-mx-0">

                              <button
                                phx-click="open-modal-detail-session"
                                phx-value-id={@current_ticket_session.id}
                                type="button"
                                class="text-xs text-white rounded-sm px-2 py-1
                                  bg-blue-600 hover:bg-blue-700 whitespace-nowrap"
                              >
                                <.icon name="hero-eye" />
                                Lihat Detail
                              </button>

                              <button
                                tilte="Setujui Pengajuan"
                                type="button"
                                phx-value-id={@current_ticket_session.id}
                                phx-click="approve-submit-mentoring"
                                class="text-xs rounded-sm text-white bg-green-600
                                  hover:bg-green-700 px-2 py-1 whitespace-nowrap"
                              >
                                <.icon name="hero-check-circle" />
                                Setujui
                              </button>

                            </div>
                            <% end %>
                          </div>

                          <button
                            title="Tolak Pengajuan"
                            type="button"
                            phx-click="decline-submit-mentoring"
                            phx-value-id={@current_ticket_session.id}
                            class="absolute right-1 top-1 text-gray-500"
                          >
                            <.icon name="hero-x-mark" class="size-5" />
                          </button>

                        </div>
                        <% end %>

                        <%= if @current_ticket_session && @current_ticket_session.status == "scheduled" do %>
                          <div class="w-full min-w-0 rounded-md border border-gray-200 bg-white p-3 flex flex-col gap-3 dark:bg-gray-900 dark:border-gray-700">
                            <div class="flex items-center justify-between gap-2">
                              <div class="flex items-center gap-2 min-w-0">
                                <.icon name="hero-calendar-days-solid" class="size-6 shrink-0 text-blue-600" />
                                <span class="text-sm font-semibold">
                                  Sesi Pendampingan Aktif
                                </span>
                              </div>

                              <span class={[
                                "shrink-0 rounded-full px-2.5 py-1 text-[10px] font-semibold",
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

                            <div class="w-full min-w-0 rounded-md bg-blue-50 p-3 dark:bg-blue-950">

                              <div class="grid grid-cols-1 sm:grid-cols-3 gap-3">

                                <div class="flex min-w-0 items-start gap-2">
                                  <.icon
                                    name="hero-calendar-days"
                                    class="mt-0.5 size-5 shrink-0 text-blue-600"
                                  />

                                  <div class="flex min-w-0 flex-col text-xs leading-5">
                                    <span class="font-semibold">
                                      <%= Calendar.strftime(@current_ticket_session.scheduled_at, "%d %B %Y") %>
                                    </span>

                                    <span class="whitespace-nowrap">
                                      <%= HelperTask.convert_time_to_format_wib(@current_ticket_session.started_at) %>
                                      -
                                      <%= HelperTask.convert_time_to_format_wib(@current_ticket_session.ended_at) %>
                                      WIB
                                    </span>
                                  </div>
                                </div>

                                <div class="flex min-w-0 items-start gap-2 sm:border-l sm:border-blue-200 sm:pl-3">
                                  <%= if @current_ticket_session.method == "onsite" do %>
                                    <.icon
                                      name="hero-map-pin"
                                      class="mt-0.5 size-5 shrink-0 text-blue-600"
                                    />
                                  <% else %>
                                    <.icon
                                     name="hero-video-camera"
                                      class="mt-0.5 size-5 shrink-0 text-blue-600" />

                                  <% end %>

                                  <div class="flex min-w-0 flex-col text-xs leading-5">
                                    <span class="font-semibold">
                                      <%= String.capitalize(@current_ticket_session.method || "") %>
                                    </span>

                                    <span>
                                      <%= @current_ticket_session.location %>
                                    </span>
                                  </div>
                                </div>

                                <div class="flex min-w-0 items-start gap-2 sm:border-l sm:border-blue-200 sm:pl-3">
                                  <.icon
                                    name="hero-user"
                                    class="mt-0.5 size-5 shrink-0 text-blue-600"
                                  />

                                  <div class="flex min-w-0 flex-col text-xs leading-5">
                                    <span class="font-semibold">
                                      Teknisi
                                    </span>

                                    <span>
                                      <%= @current_ticket_session.name_technician %>
                                    </span>
                                  </div>
                                </div>

                              </div>
                            </div>

                            <div class="w-full min-w-0 rounded-md border border-blue-100 bg-blue-50/70 px-3 py-2 dark:bg-blue-950 dark:border-blue-900">
                              <div class="flex items-start gap-2">
                                <iconify-icon
                                  icon="coolicons:target-arrow-fill-sharp"
                                  width="20"
                                  height="20"
                                  class="size-5 text-gray-600 dark:text-gray-300"
                                ></iconify-icon>

                                <div class="flex min-w-0 flex-col gap-1 text-xs leading-5">
                                  <span class="font-semibold">Tujuan Pendampingan</span>
                                  <span>
                                    <%= @current_ticket_session.goals %>
                                  </span>
                                </div>
                              </div>
                            </div>

                            <%= if @current_ticket_session.method == "remote" do %>
                              <div class="w-full min-w-0 rounded-xl border border-blue-100
                                bg-blue-50/60 p-3 sm:p-4 dark:bg-blue-950/30 dark:border-blue-900">

                                <%= if String.trim(@current_ticket_session.meeting_url || "") == "" do %>

                                  <div class="flex flex-col items-center justify-center
                                    text-center gap-2 py-3 sm:py-4">

                                    <div class="flex items-center justify-center size-11
                                      rounded-full bg-blue-100 dark:bg-blue-900/50">
                                      <iconify-icon
                                        icon="heroicons:link-slash-16-solid"
                                        width="23"
                                        height="23"
                                        class="text-blue-500"
                                      ></iconify-icon>
                                    </div>

                                    <div class="space-y-1">
                                      <h4 class="text-sm font-semibold text-gray-800 dark:text-gray-100">
                                        Link Belum Tersedia
                                      </h4>

                                      <p class="text-xs leading-relaxed text-gray-500
                                        dark:text-gray-400 max-w-xs">
                                        Link meeting akan diberikan oleh teknisi dalam waktu dekat.
                                      </p>
                                    </div>

                                    <div class="inline-flex items-center gap-1.5
                                      rounded-lg bg-blue-100/80 px-3 py-1.5
                                      dark:bg-blue-900/40">
                                      <iconify-icon
                                        icon="heroicons:clock-16-solid"
                                        width="14"
                                        height="14"
                                        class="text-blue-500"
                                      ></iconify-icon>

                                      <span class="text-[11px] font-medium text-blue-600 dark:text-blue-300">
                                        Mohon menunggu, ya!
                                      </span>
                                    </div>

                                  </div>

                                <% else %>

                                  <div class="flex flex-col items-center justify-center
                                    text-center gap-2 py-3 sm:py-4">

                                    <div class="flex items-center justify-center size-11
                                      rounded-full bg-emerald-100 dark:bg-emerald-900/40">
                                      <iconify-icon
                                        icon="heroicons:link-16-solid"
                                        width="23"
                                        height="23"
                                        class="text-emerald-600 dark:text-emerald-400"
                                      ></iconify-icon>
                                    </div>

                                    <div class="space-y-1">
                                      <h4 class="text-sm font-semibold text-gray-800 dark:text-gray-100">
                                        Link Meeting Tersedia
                                      </h4>

                                      <p class="text-xs leading-relaxed text-gray-500
                                        dark:text-gray-400 max-w-xs">
                                        Silakan bergabung melalui link berikut untuk melanjutkan sesi pendampingan.
                                      </p>
                                    </div>

                                    <a
                                      href={@current_ticket_session.meeting_url}
                                      target="_blank"
                                      rel="noopener noreferrer"
                                      class="inline-flex items-center justify-center gap-2
                                        w-full sm:w-auto mt-1 rounded-lg
                                        bg-blue-600 hover:bg-blue-700
                                        px-4 py-2 text-xs font-semibold text-white
                                        shadow-sm transition-colors"
                                    >
                                      <iconify-icon
                                        icon="heroicons:video-camera-16-solid"
                                        width="16"
                                        height="16"
                                      ></iconify-icon>

                                      Gabung Meeting

                                      <iconify-icon
                                        icon="heroicons:arrow-top-right-on-square-16-solid"
                                        width="13"
                                        height="13"
                                      ></iconify-icon>
                                    </a>

                                    <div class="flex items-start gap-2 w-full min-w-0
                                      rounded-lg border border-blue-100 bg-white
                                      px-3 py-2 dark:bg-gray-900 dark:border-gray-700">

                                      <iconify-icon
                                        icon="heroicons:link-16-solid"
                                        width="15"
                                        height="15"
                                        class="mt-0.5 shrink-0 text-blue-500"
                                      ></iconify-icon>

                                      <a
                                        href={@current_ticket_session.meeting_url}
                                        target="_blank"
                                        rel="noopener noreferrer"
                                        class="min-w-0 flex-1 text-left text-[11px]
                                          leading-relaxed text-blue-600 hover:underline
                                          break-all dark:text-blue-400"
                                      >
                                        {@current_ticket_session.meeting_url}
                                      </a>
                                    </div>

                                  </div>

                                <% end %>
                              </div>
                            <% end %>


                            <div class="w-full min-w-0 flex flex-wrap gap-2 justify-end items-center">
                              <button
                                type="button"
                                phx-click="finished-ticket-session"
                                phx-value-id={@current_ticket_session.id}
                                class="bg-green-200 rounded-md border border-green-500 text-xs px-3 py-1.5 text-green-600
                                shadow-xs flex items-center gap-1 hover:bg-green-300
                                dark:bg-green-900 dark:hover:bg-green-800"
                              >
                                <.icon name="hero-check-circle-solid" />
                                <span>Selesaikan sesi</span>
                              </button>

                              <%= if(@current_ticket_session.method == "remote") do %>
                                <button
                                  type="button"
                                  phx-click="add-link-remote-mentoring"
                                  class="bg-white rounded-md border border-blue-500 text-xs px-3 py-1.5 text-blue-500
                                  shadow-xs flex items-center gap-1 hover:bg-blue-100
                                  dark:bg-green-900 dark:hover:bg-green-800"
                                >
                                  <.icon name="hero-link" />
                                  <span>Tambahkan Link Meeting</span>
                                </button>
                              <% end %>

                              <button
                                type="button"
                                phx-click="open-modal-detail-session"
                                phx-value-id={@current_ticket_session.id}
                                class="bg-white rounded-md border border-blue-500 text-xs px-3 py-1.5 text-blue-600
                                shadow-xs flex items-center gap-1 hover:bg-blue-50
                                dark:bg-gray-950 dark:hover:bg-gray-800"
                              >
                                <.icon name="hero-calendar-days" />
                                <span>Lihat Detail</span>
                              </button>

                              <button
                                type="button"
                                phx-click="edit-session"
                                phx-value-id={@current_ticket_session.id}
                                class="bg-blue-600 rounded-md border border-blue-600 text-xs px-3 py-1.5 text-white
                                shadow-xs flex items-center gap-1 hover:bg-blue-700"
                              >
                                <.icon name="hero-pencil-square" />
                                <span>Ubah Jadwal</span>
                              </button>

                            </div>

                          </div>
                        <% else %>
                          <div class="w-full rounded-md border border-dashed border-gray-300 bg-gray-50 p-5 text-center dark:bg-gray-900 dark:border-gray-700">
                            <.icon name="hero-calendar-days" class="size-8 mx-auto text-gray-400" />
                            <p class="mt-2 text-xs font-semibold text-gray-600 dark:text-gray-300">
                              Belum Ada Sesi Pendampingan
                            </p>
                            <p class="mt-1 text-xs text-gray-400">
                              Belum ada jadwal pendampingan untuk tiket ini.
                            </p>
                          </div>
                        <% end %>
                        <%= if @ticket_sessions != [] do %>
                          <div class="w-full min-w-0 rounded-md border border-gray-200 bg-white p-3 flex flex-col gap-3 dark:bg-gray-900 dark:border-gray-700">
                            <div class="flex items-center justify-between gap-2">
                              <div class="flex items-start gap-2 min-w-0">
                                <.icon name="hero-clock-solid" class="size-6 shrink-0 text-blue-600" />
                                <div class="flex flex-col">
                                  <span class="text-sm font-semibold">
                                    Riwayat Sesi Pendampingan
                                  </span>
                                  <span class="text-xs">Riwayat seluruh jadwal pendampingan untuk tiket ini.</span>
                                </div>
                              </div>

                              <span class=
                                "shrink-0 rounded-full px-2.5 py-1 text-[10px] font-semibold bg-blue-100 text-blue-500">
                                <%= length(@ticket_sessions) %> Sesi
                              </span>
                            </div>

                            <div class="w-full min-w-0 flex flex-col gap-3 p-3">
                              <%= for {session, index} <- Enum.with_index(@ticket_sessions) do %>
                                <div class="relative flex gap-3">
                                  <div class="relative flex flex-col items-center w-3 shrink-0">
                                    <div class={[
                                      "size-3 rounded-full border-2 border-white ring-2 ring-blue-500 z-10",
                                      if(index == 0, do: "bg-blue-500", else: "bg-gray-400")
                                    ]}>
                                    </div>

                                    <%= if index < length(@ticket_sessions) - 1 do %>
                                      <div class="absolute top-3 -bottom-4 w-0.5 bg-gray-200 dark:bg-gray-700">
                                      </div>
                                    <% end %>

                                  </div>

                                  <div class="flex-1 min-w-0 rounded-md border border-gray-200 bg-gray-50 p-3 dark:bg-gray-900 dark:border-gray-700">

                                    <div class="flex justify-between items-start gap-2">
                                      <div class="flex flex-col gap-1 min-w-0">
                                        <span class="text-xs font-semibold">
                                          <%= Calendar.strftime(session.scheduled_at, "%d %B %Y") %>
                                        </span>

                                        <span class="text-xs text-gray-500">
                                          <%= HelperTask.convert_time_to_format_wib(session.started_at) %>
                                          -
                                          <%= HelperTask.convert_time_to_format_wib(session.ended_at) %>
                                          WIB
                                        </span>
                                      </div>

                                      <span class={[
                                        "shrink-0 rounded-full px-2 py-1 text-[10px] font-semibold",
                                        Style.color_status_monitoring(session.status)
                                      ]}>
                                         <%= case session.status do %>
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

                                    <div class="flex items-center gap-1 mt-2 text-xs text-gray-500">
                                      <.icon
                                        name={if session.method == "remote", do: "hero-video-camera", else: "hero-map-pin"}
                                        class="size-4"
                                      />
                                      <span>
                                        <%= String.capitalize(session.method || "") %>
                                        · <%= session.location %>
                                      </span>
                                    </div>

                                    <div class="flex justify-end mt-2 pt-2 border-t border-gray-200 dark:border-gray-700">
                                      <button
                                        type="button"
                                        phx-click="open-modal-detail-session"
                                        phx-value-id={session.id}
                                        class="text-xs text-blue-600 hover:text-blue-700 flex items-center gap-1"
                                      >
                                      Lihat Detail
                                      <.icon name="hero-arrow-right" class="size-4" />
                                      </button>
                                    </div>

                                  </div>
                                </div>
                              <% end %>

                            </div>
                          </div>
                        <% else %>
                          <div class="w-full rounded-md border border-dashed border-gray-300 bg-gray-50 p-5 text-center dark:bg-gray-900 dark:border-gray-700">
                            <.icon name="hero-clock" class="size-8 mx-auto text-gray-400" />
                            <p class="mt-2 text-xs font-semibold text-gray-600 dark:text-gray-300">
                              Belum Ada Sesi Pendampingan
                            </p>
                            <p class="mt-1 text-xs text-gray-400">
                              Riwayat sesi pendampingan akan muncul disini.
                            </p>
                          </div>
                        <% end %>
                        </div>
                      <% end %>

                    </div>

                    <!-- Attachment -->
                    <div class="w-full min-w-0 mt-2 rounded-xl border border-gray-200 bg-white pb-4 dark:border-blue-900 dark:bg-gray-950">
                      <form
                        phx-submit="upload-attachment"
                        phx-change="validate"
                        phx-submit="save"
                      >
                      <div class="mb-2 flex gap-3 px-4 pt-4 items-center justify-between">
                        <div class="flex min-w-0 items-center gap-2">
                          <.icon name="hero-paper-clip-solid" class="size-6 shrink-0 text-gray-800 dark:text-gray-100" />
                          <span class="text-sm font-semibold text-gray-900 dark:text-gray-100">
                            Dokumen & Lampiran
                          </span>
                        </div>
                          <div class="relative w-auto">
                            <label
                              for="photo-upload-input"
                              class="group flex w-fit cursor-pointer items-center justify-center gap-2
                                    rounded-md border border-blue-500 bg-blue-50 px-3 py-2 text-xs
                                    text-blue-700 transition-colors duration-200
                                    hover:bg-blue-100
                                    dark:border-blue-500 dark:bg-blue-950
                                    dark:text-blue-300 dark:hover:bg-blue-900"
                            >
                              <.icon name="hero-plus" class="size-4 shrink-0" />
                              <span class="hidden sm:inline">Tambah lampiran</span>
                            </label>

                            <.live_file_input
                              upload={@uploads.attachments}
                              id="photo-upload-input"
                              class="absolute inset-0 h-full w-full opacity-0"
                            />
                          </div>
                      </div>

                      <%!-- Daftar file yang belum diunggah --%>
                      <%= if @uploads.attachments.entries != [] do %>
                        <span class="mx-4 text-xs">Upload file:</span>
                        <div class="mb-4 grid grid-cols-1 gap-2 px-4 sm:grid-cols-2">
                          <%= for entry <- @uploads.attachments.entries do %>
                            <div class="flex min-w-0 items-center gap-2 rounded-lg border border-blue-200 bg-blue-50 p-2 dark:border-blue-900 dark:bg-gray-900">

                              <div class="flex size-10 shrink-0 items-center justify-center rounded-md bg-blue-100 text-blue-600 dark:bg-blue-950 dark:text-blue-400">
                                <.icon name="hero-document" class="size-5" />
                              </div>

                              <div class="min-w-0 flex-1">
                                <p class="truncate text-xs font-medium text-gray-800 dark:text-gray-100" title={entry.client_name}>
                                  <%= entry.client_name %>
                                </p>
                                <p class="mt-1 text-xs text-gray-500 dark:text-gray-400">
                                  <%= Float.round(entry.client_size / 1_000_000, 2) %> MB
                                </p>
                              </div>

                              <div class="flex shrink-0 items-center gap-1">
                                <button
                                  type="submit"
                                  class="flex size-8 items-center justify-center rounded-md text-blue-600 transition hover:bg-blue-100 dark:hover:bg-blue-900"
                                  aria-label="Upload lampiran"
                                >
                                  <.icon name="hero-arrow-up-tray" class="size-4" />
                                </button>

                                <button
                                  type="button"
                                  phx-click="reset-photo"
                                  phx-value-ref={entry.ref}
                                  class="flex size-8 items-center justify-center rounded-md text-gray-500 transition hover:bg-red-50 hover:text-red-600 dark:hover:bg-red-950"
                                  aria-label="Batalkan lampiran"
                                >
                                  <.icon name="hero-x-mark" class="size-4" />
                                </button>
                              </div>
                            </div>
                          <% end %>
                        </div>
                      <% end %>
                      </form>

                      <%= if @ticket_attachments == [] do %>
                        <div class="mx-4 flex flex-col items-center justify-center gap-2 rounded-md border border-gray-200 bg-gray-50 px-3 py-6 text-center dark:border-blue-900 dark:bg-gray-900">
                          <.icon name="hero-square-2-stack" class="size-7 text-gray-400" />
                          <p class="text-xs text-gray-500 dark:text-gray-400">
                            Belum ada lampiran
                          </p>
                          <p class="text-xs text-gray-400 dark:text-gray-500">
                            JPG, PNG, PDF, DOCX, XLSX · Maks. 10 MB
                          </p>
                        </div>
                      <% else %>
                        <div class="grid min-w-0 grid-cols-1 gap-3 px-4 sm:grid-cols-2">
                          <%= for attachment <- @ticket_attachments do %>
                            <div class={[
                              "flex min-w-0 max-w-full items-center gap-2 rounded-lg border p-2 sm:gap-3",
                              Style.style_attachment(attachment.mine_type)
                            ]}>
                              <div class={[
                                "flex size-10 shrink-0 items-center justify-center rounded-md",
                                Style.style_attachment(attachment.mine_type)
                              ]}>
                                <.icon
                                  name={Style.icon_attachment(attachment.mine_type)}
                                  class="size-5"
                                />
                              </div>

                              <div class="min-w-0 flex-1">
                                <p
                                  class="truncate text-xs font-medium text-gray-800 dark:text-gray-100"
                                  title={attachment.filename}
                                >
                                  <%= attachment.filename %>
                                </p>

                                <p class="mt-1 truncate text-xs text-gray-500 dark:text-gray-400">
                                  <%= HelperTask.extension_file(attachment.mine_type) %>
                                  <span class="mx-1">·</span>
                                  <%= Float.round(attachment.size / 1_000_000, 2) %> MB
                                </p>
                              </div>

                              <div class="flex shrink-0 items-center gap-0.5">
                                <%= if HelperTask.type_file(attachment.mine_type) == "image" do %>
                                  <button
                                    type="button"
                                    phx-click="detail-photo"
                                    phx-value-url={Minio.url(attachment.object_key)}
                                    aria-label="Lihat lampiran"
                                    class="flex size-8 items-center justify-center rounded-md text-gray-500 transition hover:bg-blue-100 hover:text-blue-600 dark:hover:bg-gray-800 dark:hover:text-blue-400"
                                  >
                                    <.icon name="hero-eye" class="size-4" />
                                  </button>
                                <% else %>
                                  <a
                                    href={Minio.url(attachment.object_key)}
                                    target="_blank"
                                    rel="noopener noreferrer"
                                    aria-label="Lihat lampiran"
                                    class="flex size-8 items-center justify-center rounded-md text-gray-500 transition hover:bg-blue-100 hover:text-blue-600 dark:hover:bg-gray-800 dark:hover:text-blue-400"
                                  >
                                    <.icon name="hero-arrow-down-on-square" class="size-4" />
                                  </a>
                                <% end %>

                                <button
                                  type="button"
                                  phx-click="delete-attachment"
                                  phx-value-url={attachment.object_key}
                                  phx-value-filename={attachment.filename}
                                  aria-label="Hapus lampiran"
                                  class="flex size-8 items-center justify-center rounded-md text-gray-500 transition hover:bg-red-50 hover:text-red-600 dark:hover:bg-red-950 dark:hover:text-red-400"
                                >
                                  <.icon name="hero-x-mark" class="size-4" />
                                </button>
                              </div>
                            </div>
                          <% end %>
                        </div>
                      <% end %>
                    </div>
                  </div>

                  <div class="w-full flex flex-col gap-2">
                    <div class="shadow-xs bg-white rounded-xl dark:bg-gray-950 border border-gray-200 dark:border-blue-900">
                      <div class="inset-x-0 flex items-center justify-start gap-2 px-4 py-2 font-semibold
                        border-b border-gray-200 dark:border-blue-900">
                        <.icon name="hero-user-solid" class="size-4" />
                        <h2 class="text-sm">Informasi Pengguna</h2>
                      </div>
                      <div class="w-full min-w-0 p-3 bg-white rounded-b-lg
                        dark:bg-gray-950 flex flex-col">
                        <%= if @user_profile.student_profile != nil do %>
                          <div class="flex items-start gap-3 w-full min-w-0 p-2
                              text-xs">

                            <div class="flex items-center gap-2 shrink-0">
                              <.icon name="hero-user" class="size-4" />
                              <span class="text-gray-500">Nama</span>
                            </div>

                            <p class="flex-1 min-w-0 text-right">
                              {@user_profile.name || "-"}
                            </p>
                          </div>

                          <div class="flex items-start gap-3 w-full min-w-0 p-2
                              text-xs">

                            <div class="flex items-center gap-2 shrink-0">
                              <.icon name="hero-identification" class="size-4" />
                              <span class="text-gray-500">NIM</span>
                            </div>

                            <p class="flex-1 min-w-0 text-right">
                              {@user_profile.student_profile.nim || "-"}
                            </p>
                          </div>

                          <div class="flex items-start gap-3 w-full min-w-0 p-2
                              text-xs">

                            <div class="flex items-center gap-2 shrink-0">
                              <.icon name="hero-building-office" class="size-4" />
                              <span class="text-gray-500">Program Studi</span>
                            </div>

                            <p class="flex-1 min-w-0 text-right">
                              {if @user_profile.student_profile, do: @user_profile.student_profile.study_program || "-", else: "-"}
                            </p>
                          </div>

                          <div class="flex items-start gap-3 w-full min-w-0 p-2
                              text-xs">

                            <div class="flex items-center gap-2 shrink-0">
                              <.icon name="hero-building-office" class="size-4" />
                              <span class="text-gray-500">Nomor Handphone</span>
                            </div>

                            <p class="flex-1 min-w-0 text-right">
                              {if @user_profile.student_profile, do: @user_profile.student_profile.phone || "-", else: "-"}
                            </p>
                          </div>

                          <!-- Email -->
                          <div class="flex items-start gap-3 w-full min-w-0 p-2
                              text-xs">

                            <div class="flex items-center gap-2 shrink-0">
                              <.icon name="hero-envelope" class="size-4" />
                              <span class="text-gray-500">Email</span>
                            </div>

                            <p class="flex-1 min-w-0 text-right break-all">
                              <%= @user_profile.email %>
                            </p>
                          </div>
                        <% else %>
                          <div class="flex items-start gap-3 w-full min-w-0 p-2
                              text-xs">

                            <div class="flex items-center gap-2 shrink-0">
                              <.icon name="hero-user" class="size-4" />
                              <span class="text-gray-500">Nama</span>
                            </div>

                            <p class="flex-1 min-w-0 text-right">
                            {@user_profile.name || "-"}
                            </p>
                          </div>

                          <div class="flex items-start gap-3 w-full min-w-0 p-2
                              text-xs">

                            <div class="flex items-center gap-2 shrink-0">
                              <.icon name="hero-briefcase" class="size-4" />
                              <span class="text-gray-500">Posisi</span>
                            </div>

                            <p class="flex-1 min-w-0 text-right">
                              {if @user_profile.staff_profile, do: @user_profile.staff_profile.position || "-", else: "-"}
                            </p>
                          </div>

                          <div class="flex items-start gap-3 w-full min-w-0 p-2
                            text-xs">

                            <div class="flex items-center gap-2 shrink-0">
                              <.icon name="hero-building-office" class="size-4" />
                              <span class="text-gray-500">Departemen</span>
                            </div>

                            <p class="flex-1 min-w-0 text-right">
                              {if @user_profile.staff_profile, do: @user_profile.staff_profile.department || "-", else: "-"}
                            </p>
                          </div>

                          <div class="flex items-start gap-3 w-full min-w-0 p-2
                            text-xs">

                            <div class="flex items-center gap-2 shrink-0">
                              <.icon name="hero-phone" class="size-4" />
                              <span class="text-gray-500">Nomor Handphone</span>
                            </div>

                            <p class="flex-1 min-w-0 text-right">
                              {if @user_profile.staff_profile, do: @user_profile.staff_profile.phone || "-", else: "-"}
                            </p>
                          </div>

                          <!-- Email -->
                          <div class="flex items-start gap-3 w-full min-w-0 p-2
                              text-xs">

                            <div class="flex items-center gap-2 shrink-0">
                              <.icon name="hero-envelope" class="size-4" />
                              <span class="text-gray-500">Email</span>
                            </div>

                            <p class="flex-1 min-w-0 text-right break-all">
                              {@user_profile.email || "-"}
                            </p>
                          </div>

                        <% end %>
                      </div>
                    </div>

                    <div class="shadow-xs bg-white rounded-xl dark:bg-gray-950 border border-gray-200 dark:border-blue-900">
                      <div class="flex items-center justify-between gap-2 border-b border-gray-200 dark:border-blue-900">
                        <div class="flex min-w-0 items-center gap-2 px-4 py-2 font-semibold">
                          <.icon name="hero-user-group-solid" class="size-5 shrink-0" />
                          <h2 class="text-sm truncate">Sesi Pendampingan</h2>
                        </div>
                        <% session_status =
                          if is_map(@current_ticket_session),
                            do: @current_ticket_session,
                            else: %{}
                        %>

                        <% status = Map.get(session_status, :status) %>

                        <div class="shrink-0 mr-3">
                          <div class={[
                            "rounded-full px-2.5 py-1 text-[10px] font-semibold",
                            Style.color_status_monitoring(status)
                          ]}>
                            <%= if is_nil(status) do %>
                              Belum terdaftar
                            <% else %>
                               <%= case status do %>
                                  <% "requested" -> %>
                                    Menunggu Konfirmasi
                                  <% "scheduled" -> %>
                                    Terjadwal
                                  <% "resolved" -> %>
                                      Selesai
                                  <% _ -> %>
                                    Belum Terjadwal
                                <% end %>
                            <% end %>
                          </div>
                        </div>
                      </div>

                      <%= if(session_status == %{} or session_status.status == "requested") do %>
                      <div class="w-full min-w-0 p-3 bg-white rounded-b-lg
                        dark:bg-gray-950 flex flex-col">
                        <div class="flex flex-col items-center justify-center text-xs gap-3 py-5 text-gray-300">
                            <.icon name="hero-calendar-days" class="size-8" />
                            <span>Belum ada jadwal pendampingan</span>
                        </div>
                        <button class="flex items-center justify-center text-xs bg-blue-50 border border-blue-500 rounded-md mt-2 py-2
                          gap-2 hover:bg-blue-100 hover:cursor-pointer dark:bg-blue-950 dark:border-blue-500 dark:text-blue-300
                          hover:dark:bg-blue-900">
                          <.icon name="hero-plus" />
                          <span>Buat jadwal</span>
                        </button>
                      </div>
                      <% else %>
                      <div class="w-full min-w-0 p-3 bg-white rounded-b-lg
                        dark:bg-gray-950 flex flex-col">
                        <div class="flex items-start gap-3 w-full min-w-0 p-1
                            text-xs">
                          <div class="flex items-center gap-2 shrink-0">
                            <span class="text-gray-500">Metode</span>
                          </div>

                          <p class="flex-1 min-w-0 text-right">
                            <%= String.capitalize(session_status.method) %>
                          </p>
                        </div>

                        <div class="flex items-start gap-3 w-full min-w-0 p-1
                            text-xs">
                          <div class="flex items-center gap-2 shrink-0">
                            <span class="text-gray-500">Tanggal & Waktu</span>
                          </div>
                          <p class="flex-1 min-w-0 text-right">
                            <%= session_status.scheduled_at %>, <%= HelperTask.convert_time_to_format_wib(session_status.started_at) %>
                          </p>
                        </div>

                        <div class="flex items-start gap-3 w-full min-w-0 p-1
                            text-xs">
                          <div class="flex items-center gap-2 shrink-0">
                            <span class="text-gray-500">Lokasi</span>
                          </div>

                          <p class="flex-1 min-w-0 text-right">
                            <%= String.capitalize(session_status.location) %>
                          </p>
                        </div>

                        <div class="flex items-start gap-3 w-full min-w-0 p-1
                            text-xs">
                          <div class="flex items-center gap-2 shrink-0">
                            <span class="text-gray-500">Dibuat oleh</span>
                          </div>

                          <p class="flex-1 min-w-0 text-right break-all truncate">
                            <%= session_status.name_created %>
                          </p>
                        </div>
                        <button
                          type="button"
                          phx-click="open-modal-detail-session"
                          phx-value-id={@current_ticket_session.id}
                          class="flex items-center justify-center text-xs bg-blue-50 border border-blue-500 rounded-md mt-2 py-2
                          gap-2 hover:bg-blue-100 dark:bg-blue-950 dark:border-blue-500 dark:text-blue-300
                          hover:dark:bg-blue-900">
                          <.icon name="hero-calendar-days" />
                          <span>Lihat Detail Sesi</span>
                        </button>
                      </div>
                      <% end %>
                    </div>
                  <div class="w-auto border border-gray-200 bg-white rounded-xl dark:bg-gray-950 dark:border-blue-900
                    flex flex-col overflow-hidden h-auto mb-2">
                    <div class="w-full min-w-0 px-3 py-2 flex gap-2 font-semibold items-center justify-between border-b border-gray-200 dark:border-blue-900">
                      <div class="flex gap-1">
                        <.icon name="hero-clipboard-document-list-solid" class="6" />
                        <span class="text-gray-800 dark:text-gray-200 text-sm">Log Aktivitas Tiket</span>
                      </div>
                      <button type="button" phx-click="view-all-log-ticket" class="text-blue-600 hover:text-blue-500 dark:text-blue-400 dark:hover:text-blue-300 text-right cursor-pointer
                        text-xs hover:underline">
                        Lihat Semua
                      </button>
                    </div>

                    <div class="px-4 py-3 text-xs text-gray-600 dark:text-gray-400">
                      <%= for({history, index} <- Enum.with_index(@history_ticket)) do %>
                        <div class="w-full min-w-0 flex items-start gap-2 pb-6 last:pb-0">
                          <div class="relative flex gap-3 flex-1 min-w-0">
                            <div class="relative flex flex-col items-center shrink-0">
                              <div class={["relative z-10 flex items-center justify-center size-9 rounded-full p-2 shadow-sm", Style.color_log_ticket(history.label)]}>
                                <.icon name={Style.icon_log_ticket(history.label)} class="size-5" />
                              </div>

                              <%= if index < length(@history_ticket) - 1 do %>
                                <div class="absolute top-9 -bottom-6 w-0.5 bg-gray-200 dark:bg-gray-700"></div>
                              <% end %>
                            </div>

                            <div class="flex flex-col min-w-0 flex-1">
                              <p class="text-xs font-semibold text-gray-800 dark:text-gray-200 leading-relaxed">
                                <%= if(history.title == nil, do: "Tidak Ada Judul", else: history.title)%>
                              </p>
                              <span class="text-[11px] text-gray-400"><%= history.description %></span>
                              <% {tanggal, jam} = HelperTask.convert_utc_datetime(history.inserted_at) %>
                              <div class="flex gap-1 items-center">
                                <.icon name="hero-calendar-days" class="size-3" />
                                <span class="text-[11px] text-gray-400 mt-0.5"><%= tanggal %>, <%= jam %> WIB</span>
                              </div>
                            </div>
                          </div>

                          <div class="flex items-start justify-end shrink-0 pt-0.5">
                            <span class={[
                              "rounded-full w-fit h-fit px-2.5 py-1",
                              "text-[10px] sm:text-[11px] font-medium",
                              "whitespace-nowrap shrink-0",
                              Style.color_log_ticket(history.label)
                            ]}>
                              <%= if(history.label == nil,
                                do: "Tidak memiliki label",
                                else: String.capitalize(history.label)
                              ) %>
                            </span>
                          </div>
                        </div>
                      <% end %>
                      </div>
                    </div>

                    <%= if is_nil(@ticket_feedback) do %>
                      <div class="w-full min-w-0 border border-gray-200 bg-white rounded-xl
                        dark:bg-gray-950 dark:border-gray-800 flex flex-col overflow-hidden mb-2">

                        <div class="px-3 py-3 flex items-center justify-between gap-3
                          border-b border-gray-100 dark:border-gray-800">

                          <div class="flex items-center gap-2 min-w-0">
                            <div class="bg-amber-50 dark:bg-amber-950/40 rounded-lg p-2">
                              <.icon name="hero-star-solid"
                                class="w-5 h-5 text-amber-500"/>
                            </div>

                            <div class="min-w-0">
                              <p class="text-sm font-semibold text-gray-800 dark:text-gray-100">
                                Penilaian Pengguna
                              </p>
                              <p class="text-[11px] text-gray-500 dark:text-gray-400">
                                Evaluasi pelayanan teknisi
                              </p>
                            </div>
                          </div>

                          <span class="shrink-0 rounded-full px-2.5 py-1 text-[10px]
                            font-medium bg-gray-100 text-gray-600 dark:bg-gray-800 dark:text-gray-400">
                            Belum dinilai
                          </span>
                        </div>

                        <div class="px-4 py-7 flex flex-col items-center justify-center gap-2">

                          <div class="flex items-center gap-1">
                            <%= for _star <- 1..5 do %>
                              <iconify-icon
                                icon="solar:star-bold"
                                width="28"
                                height="28"
                                class="text-gray-200 dark:text-gray-700"
                              />
                            <% end %>
                          </div>

                          <p class="text-sm font-semibold text-gray-400 dark:text-gray-500">
                            Belum Ada Penilaian
                          </p>

                          <p class="max-w-xs text-center text-xs leading-relaxed
                            text-gray-500 dark:text-gray-400">
                            Pengguna belum memberikan penilaian terhadap penyelesaian tiket ini.
                            Penilaian akan muncul setelah pengguna mengirimkan feedback.
                          </p>
                        </div>
                      </div>

                    <% else %>

                      <div class="w-full min-w-0 border border-gray-200 bg-white rounded-xl
                        dark:bg-gray-950 dark:border-gray-800 flex flex-col overflow-hidden mb-2">

                        <div class="px-3 py-3 flex items-center justify-between gap-3
                          border-b border-gray-100 dark:border-gray-800">

                          <div class="flex items-center gap-2 min-w-0">
                            <div class="bg-amber-50 dark:bg-amber-950/40 rounded-lg p-2">
                              <.icon name="hero-star-solid"
                                class="w-5 h-5 text-amber-500"/>
                            </div>

                            <div class="min-w-0">
                              <p class="text-sm font-semibold text-gray-800 dark:text-gray-100">
                                Penilaian & Ulasan
                              </p>
                              <p class="text-[11px] text-gray-500 dark:text-gray-400">
                                Feedback dari pengguna tiket
                              </p>
                            </div>
                          </div>

                          <span class="shrink-0 rounded-full px-2.5 py-1 text-[10px]
                            font-medium bg-green-50 text-green-700
                            dark:bg-green-950/40 dark:text-green-400">
                            <.icon name="hero-check-circle-solid"
                              class="w-3 h-3 inline-block mr-0.5"/>
                            Sudah dinilai
                          </span>
                        </div>

                        <div class="p-4 flex flex-col gap-4">

                          <div class="rounded-xl bg-gray-50 dark:bg-gray-900
                            border border-gray-100 dark:border-gray-800 p-4">

                            <div class="flex flex-col items-center gap-2">

                              <p class="text-xs font-medium text-gray-500 dark:text-gray-400">
                                Rating yang diberikan
                              </p>

                              <div class="flex items-baseline gap-1">
                                <span class="text-4xl font-bold tracking-tight text-gray-900 dark:text-white">
                                  <%= :erlang.float_to_binary(@ticket_feedback.rating * 1.0, decimals: 1) %>
                                </span>
                                <span class="text-sm text-gray-400">/ 5.0</span>
                              </div>

                              <div class="flex items-center gap-1">
                                <%= for star <- 1..5 do %>
                                  <iconify-icon
                                    icon="solar:star-bold"
                                    width="25"
                                    height="25"
                                    class={if star <= @ticket_feedback.rating,
                                      do: "text-amber-400",
                                      else: "text-gray-200 dark:text-gray-700"}
                                  />
                                <% end %>
                              </div>

                              <span class="text-xs font-semibold text-amber-600 dark:text-amber-400">
                                <%= case @ticket_feedback.rating do %>
                                  <% 1 -> %> Sangat Tidak Puas
                                  <% 2 -> %> Kurang Puas
                                  <% 3 -> %> Cukup Puas
                                  <% 4 -> %> Puas
                                  <% 5 -> %> Sangat Puas
                                  <% _ -> %> Tidak diketahui
                                <% end %>
                              </span>

                            </div>
                          </div>

                          <div class="flex flex-col gap-2">

                            <div class="flex items-center justify-between">
                              <p class="text-sm font-semibold text-gray-800 dark:text-gray-100">
                                Komentar Pengguna
                              </p>

                              <.icon name="hero-chat-bubble-left-right"
                                class="w-4 h-4 text-gray-400"/>
                            </div>

                            <div class="rounded-lg border border-gray-200
                              bg-white dark:bg-gray-900 dark:border-gray-800 p-3">

                              <%= if is_binary(@ticket_feedback.comment) and
                                  String.trim(@ticket_feedback.comment) != "" do %>

                                <p class="text-xs leading-relaxed text-gray-700
                                  dark:text-gray-300 wrap-break-word whitespace-pre-line">
                                  <%= String.trim(@ticket_feedback.comment) %>
                                </p>

                              <% else %>

                                <p class="text-xs italic text-gray-400">
                                  Pengguna tidak memberikan komentar tambahan.
                                </p>

                              <% end %>
                            </div>
                          </div>

                        </div>
                      </div>
                    <% end %>

                  </div>
                </div>
              </div>
            </div>

            <div class="fixed bottom-6 right-6 z-40">
              <button
                type="button"
                phx-click="toggle_action_ticket"
                class="flex px-2 py-1 gap-1 text-sm
                    items-center justify-center rounded-lg
                    bg-linear-to-br from-blue-500 via-blue-400 to-blue-500 text-white shadow-lg
                    dark:bg-gray-950 dark:text-white dark:from-gray-900 dark:via-gray-700 dark:to-gray-900
                    dark:hover:from-gray-700 dark:hover:via-gray-600 dark:hover:to-gray-700
                    hover:from-blue-400 hover:via-blue-500 hover:to-blue-400 transition-colors"
              >
                <.icon name="hero-cog-6-tooth-solid" class="h-6 w-6" />
                <span class="hidden sm:block">Tindakan Teknisi</span>
              </button>
            </div>

          </main>
        </div>
      </div>

      <Layouts.modal_edit_ticket show_modal_edit={@show_modal_edit} edit_ticket_data={@edit_ticket_data} current_user={@current_user} />
      <Layouts.modal_ticket_note show_modal_ticket_note={@show_modal_ticket_note} ticket_id={@ticket_id} ticket={@ticket} />
      <Layouts.flash_group flash={@flash} />
      <Layouts.modal_delete_attachment show_modal_delete_attachment={@show_modal_delete_attachment} attachment_data={@attachment_data} />
      <Layouts.modal_detail_ticket_session show_modal_detail_session={@show_modal_detail_session} current_ticket_session={@current_ticket_session} />
      <Layouts.show_photo_attachment show_photo={@show_photo} photo_url={@photo_url} />
      <Layouts.settings_sidebar_action_technician show_technician_actions_ticket={@show_technician_actions_ticket} ticket={@ticket} />
      <Layouts.modal_log_ticket show_modal_log_ticket={@show_modal_log_ticket} history_ticket_modal={@history_ticket_modal} page={@page} per_page={@per_page} count_activity={@count_activity} count_pages={@count_pages} />
      <Layouts.modal_reject_mentoring show_modal_reject_mentoring={@show_modal_reject_mentoring} current_ticket_session={@current_ticket_session} />
      <Layouts.modal_add_link_meeting show_modal_add_link_meeting={@show_modal_add_link_meeting} current_ticket_session={@current_ticket_session}
        meeting_form={@meeting_form}/>
    """
  end
end

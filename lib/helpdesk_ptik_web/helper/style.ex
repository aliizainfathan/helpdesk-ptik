defmodule HelpdeskPtikWeb.Helper.Style do
alias HelpdeskPtikWeb.Helper.HelperTask

  def notification_bg_color(type_notification) do
    case type_notification do
      "Pesan Baru" -> "bg-green-100 text-green-600 border-green-200"
      "Tiket Dibuat" -> "bg-blue-100 text-blue-600 border-blue-200"
      "Update Tiket" -> "bg-amber-400 text-amber-700 border-amber-200"
      "Pengajuan Pendampingan" -> "bg-violet-100 text-violet-600 border-violet-200"
      "Ulasan" -> "bg-yellow-100 text-yellow-600 border-yellow-200"
      "Permintaan Register Akun" -> "bg-orange-100 text-orange-600 border-orange-200"
      "Pendampingan Disetujui" -> "bg-violet-100 text-violet-600 border-violet-200"
      "Pendampingan Telah Selesai" -> "bg-violet-100 text-violet-600 border-violet-200"
      _ -> "bg-gray-100 text-gray-600 border-gray-200"
    end
  end

  def icon_notification(type_notification) do
    case type_notification do
      "Pesan Baru" -> "hero-envelope-solid"
      "Tiket Dibuat" -> "hero-ticket-solid"
      "Update Tiket" -> "hero-arrow-path-solid"
      "Pengajuan Pendampingan" -> "hero-user-group-solid"
      "Ulasan" -> "hero-star-solid"
      "Pendampingan Disetujui" -> "hero-user-group-solid"
      "Pendampingan Telah Selesai" -> "hero-user-group-solid"
      "Permintaan Register Akun" -> "hero-user-solid"
      _ -> "hero-bell-solid"
    end
  end

  def icon_status(type_status) do
    case type_status do
      "open" -> "hero-folder-open-solid"
      "on_progress" -> "hero-arrow-path-solid"
      "done" -> "hero-check-circle-solid"
      "ticket_status_completed" -> "hero-check-circle-solid"
      _ -> "nil"
    end
  end

  def active_path(current_path, path) do
      if String.starts_with?(current_path, path) do
        "bg-blue-50 text-blue-600 dark:bg-blue-950/40 dark:text-blue-400 transform scale-100"
      else
        "text-gray-600 hover:bg-blue-50 hover:text-blue-600 dark:text-gray-400 dark:hover:bg-blue-950/40 dark:hover:text-blue-400"
      end
  end

  def active_path_admin(current_path, path) do
      if String.starts_with?(current_path, path) do
        "bg-blue-50 text-blue-600 dark:bg-blue-950/40 dark:text-blue-400 transform scale-100"
      else
        "text-white hover:bg-blue-50 hover:text-blue-600 dark:text-gray-400 dark:hover:bg-blue-950/40 dark:hover:text-blue-400"
      end
  end

  def color_priority(priority) do
    case priority do
      "low" -> "bg-green-200 text-green-600 border-green-300"
      "medium" -> "bg-yellow-200 text-yellow-600 border-yellow-300"
      "high" -> "bg-orange-200 text-orange-600 border-orange-300"
      _ -> "bg-red-200 text-red-600 border-red-300"
    end
  end

  def color_priority_for_dashboard(priority) do
    case priority do
      "low" -> "text-green-600"
      "medium" -> "text-yellow-600"
      "high" -> "text-orange-600"
      _ -> "text-red-600"
    end
  end

  def color_status(status) do
    case status do
      "open" -> "bg-blue-200 text-blue-700"
      "on_progress" -> "bg-yellow-200 text-yellow-700"
      _ -> "bg-green-200 text-green-700"
    end
  end

    def color_status_registration(status) do
      case status do
        "pending" -> "bg-orange-200 text-orange-700"
        "rejected" -> "bg-red-200 text-red-700"
        _ -> "bg-green-200 text-green-700"
      end
    end

    def color_status_monitoring(status) do
      case status do
        "requested" -> "bg-blue-200 text-blue-600"
        "scheduled" -> "bg-yellow-200 text-yellow-600"
        "resolved" -> "bg-green-200 text-green-600"
        _ -> "bg-gray-300 text-gray-900"
      end
    end

  def icon_attachment(attachment) do
    type_file = HelperTask.type_file(attachment)

    case type_file do
      "application" -> "hero-document"
      "image" -> "hero-photo"
      _ -> "hero-x-circle"
    end
  end

  def icon_log_ticket(label) do
    case label do
      "ticket" -> "hero-ticket"
      "message" -> "hero-chat-bubble-oval-left-ellipsis"
      "status" -> "hero-arrow-path"
      "mentoring" -> "hero-user-group"
      "feedback" -> "hero-paper-clip"
      _ -> "hero-bell"
    end
  end

 def color_log_ticket(label) do
    case label do
      "ticket" -> "text-emerald-600 bg-emerald-100"
      "message" -> "text-blue-600 bg-blue-100"
      "status" -> "text-violet-600 bg-violet-100"
      "mentoring" -> "text-indigo-600 bg-indigo-100"
      "feedback" -> "text-amber-600 bg-amber-100"
      _ -> "text-gray-600 bg-gray-100"
    end
  end

  def style_attachment(attachment) do
    type_file = HelperTask.type_file(attachment)

    case type_file do
      "application" -> "bg-yellow-100 text-yellow-600 dark:bg-orange-950 dark:text-orange-400"
      "image" -> "bg-blue-100 text-blue-600 dark:bg-blue-950 dark:text-blue-400"
      _ -> "bg-gray-100 text-gray-600 dark:bg-gray-950 dark:text-gray-400"
    end
  end

  def time_ago(datetime) do
    inserted_at = DateTime.from_naive!(datetime, "Etc/UTC")
    diff = DateTime.diff(DateTime.utc_now(), inserted_at, :second)

    cond do
      diff < 60 ->
        "#{diff} detik yang lalu"
      diff < 3600 ->
        "#{div(diff, 60)} menit yang lalu"
      diff < 86_400 ->
        "#{div(diff, 3600)} jam yang lalu"
      diff < 2_592_000 ->
      "#{div(diff, 86_400)} hari yang lalu"

      diff < 31_536_000 ->
        "#{div(diff, 2_592_000)} bulan yang lalu"

      true ->
        "#{div(diff, 31_536_000)} tahun yang lalu"
    end
  end

  def color_category_ticket(name) do
    name_category = String.downcase(name)

    case name_category do
      "software development (sd)" -> "text-blue-600 bg-blue-200/60 border-blue-300"
      "layanan" -> "bg-purple-200/60 text-purple-600 border-purple-300"
      "network" -> "bg-green-200/60 text-green-600 border-green-300"
      "site reliability" -> "bg-orange-200/60 text-orange-600 border-orange-300"
      _ -> "bg-gray-200/60 text-gray-600 border-gray-300"
    end
  end


  def user_role_color("user") do
    "bg-blue-50 text-blue-700 dark:bg-blue-950 dark:text-blue-300"
  end

  def user_role_color("technician") do
    "bg-purple-50 text-purple-700 dark:bg-purple-950 dark:text-purple-300"
  end

  def user_role_color("admin") do
    "bg-orange-50 text-orange-700 dark:bg-orange-950 dark:text-orange-300"
  end

  def user_role_color(_) do
    "bg-gray-100 text-gray-600 dark:bg-gray-800 dark:text-gray-400"
  end

  def user_status_color(true) do
    "bg-green-50 text-green-700 dark:bg-green-950 dark:text-green-300"
  end

  def user_status_color(false) do
    "bg-yellow-50 text-yellow-700 dark:bg-yellow-950 dark:text-yellow-300"
  end
end

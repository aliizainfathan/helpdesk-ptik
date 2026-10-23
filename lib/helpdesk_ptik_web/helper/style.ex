defmodule HelpdeskPtikWeb.Helper.Style do
alias HelpdeskPtikWeb.Helper.HelperTask

  def notification_bg_color(type_notification) do
    case type_notification do
      "new_messages" -> "bg-green-100 text-green-600 border-green-200"
      "ticket_created" -> "bg-blue-100 text-blue-600 border-blue-200"
      "ticket_status_updated" -> "bg-amber-400 text-amber-700 border-amber-200"
      "ticket_status_completed" -> "bg-green-100 text-green-600 border-green-200"
      _ -> "bg-gray-100 text-gray-600 border-gray-200"
    end
  end

  def icon_notification(type_notification) do
    case type_notification do
      "new_messages" -> "hero-envelope"
      "ticket_created" -> "hero-ticket"
      "ticket_status_updated" -> "hero-arrow-path"
      "ticket_status_completed" -> "hero-check-circle"
      _ -> "hero-bell"
    end
  end

  def icon_status(type_status) do
    case type_status do
      "open" -> "hero-folder-open"
      "on_progress" -> "hero-arrow-path-rounded-square"
      "done" -> "hero-check-circle"
      "ticket_status_completed" -> "hero-check-circle"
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

  def color_priority(priority) do
    case priority do
      "low" -> "bg-green-500 text-white"
      "medium" -> "bg-yellow-500 text-white"
      "high" -> "bg-orange-500 text-white"
      _ -> "bg-red-500 text-white"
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
        "requested" -> "bg-blue-600 text-blue-400"
        "accepted" -> "bg-yellow-600 text-yellow-400"
        "done" -> "bg-green-600 text-green-400"
        _ -> "bg-gray-600 text-gray-200"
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
end

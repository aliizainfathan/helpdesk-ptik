defmodule HelpdeskPtikWeb.Helper.Style do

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

  def active_path(current_path, path) do
      if current_path == path do
        "bg-blue-50 text-blue-600 dark:bg-blue-950/40 dark:text-blue-400"
      else
        "text-gray-600 hover:bg-blue-50 hover:text-blue-600 dark:text-gray-400 dark:hover:bg-blue-950/40 dark:hover:text-blue-400"
      end
  end

  def color_priority(priority) do
    case priority do
      "low" -> "bg-green-100 text-green-600"
      "medium" -> "bg-yellow-100 text-yellow-600"
      "high" -> "bg-red-100 text-red-600"
      _ -> "bg-purple-100 text-purple-600"
    end
  end

  def color_status(status) do
    case status do
      "open" -> "bg-blue-200 text-blue-700"
      "on_progress" -> "bg-yellow-200 text-yellow-700"
      _ -> "bg-green-200 text-green-700"
    end
  end

end

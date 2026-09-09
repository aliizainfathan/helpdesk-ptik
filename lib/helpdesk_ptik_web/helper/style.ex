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
end

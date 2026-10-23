defmodule HelpdeskPtikWeb.Helper.HelperTask do


  def notifications_user(user_id) do
    "notifications:user:#{user_id}"
  end

  def notifications_technician(technician_id) do
    "notifications:technician:#{technician_id}"
  end

  def slice_fullname(name) do
    name =
      name
        |> String.split()
    if length(name) > 1 do
      String.capitalize(Enum.at(name, 1))
    else
       String.capitalize(Enum.at(name, 0))
    end
  end

  def convert_utc_datetime(%NaiveDateTime{} = utc_datetime) do
    utc_datetime
    |> DateTime.from_naive!("Etc/UTC")
    |> DateTime.add(7, :hour)
    |> format_datetime()
  end

  def convert_utc_datetime(%DateTime{} = utc_datetime) do
    utc_datetime
    |> DateTime.add(7, :hour)
    |> format_datetime()
  end

  defp format_datetime(wib_datetime) do
    tanggal = Calendar.strftime(wib_datetime, "%d %b %Y")
    jam = Calendar.strftime(wib_datetime, "%H:%M")

    {tanggal, jam}
  end

  def pagination_pages(current_page, last_page) do
    cond do
      last_page <= 3 -> 1..last_page
      current_page == 1 -> 1..last_page
      current_page >= last_page -> (current_page - 2)..last_page
      true -> (current_page - 1)..(current_page + 1)
    end
  end

  def pagination(data, page, per_page) do
    count_data = length(data)

    count_pages =
      if count_data == 0 do
        0 + 1
      else
        count_data
          |> Kernel./(per_page)
          |> Float.ceil()
          |> trunc()
      end

    offset = (page - 1) * per_page
    filtered_data =
      Enum.slice(data, offset, per_page)

    {filtered_data, count_data, count_pages}
  end


 def get_full_name_user(fname) do
    fname
    |> String.replace(~r/\d+/, "")
    |> String.trim()
  end

 def sla_targets(priority) do
  case priority do
    "urgent" -> {15 * 60, 4 * 60 * 60}
    "high" -> {30 * 60, 8 * 60 * 60}
    "medium" -> {2 * 60 * 60, 48 * 60 * 60}
    "low" -> {4 * 60 * 60, 72 * 60 * 60}
    _ -> {2 * 60 * 60, 48 * 60 * 60}
  end
end

  def extension_file(exc) do
    slice = String.split(exc, "/")
    String.upcase(Enum.at(slice, 1))
  end

  def type_file(file) do
    file
      |> String.split("/")
      |> Enum.at(0)

  end
end

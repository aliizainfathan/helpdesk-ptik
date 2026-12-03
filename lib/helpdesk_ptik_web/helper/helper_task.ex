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

  # helper convert time

  def convert_utc_datetime(nil), do: {"-", "-"}

  def convert_utc_datetime(%Date{} = date) do
    date
    |> NaiveDateTime.new!(~T[00:00:00])
    |> convert_utc_datetime()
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

  def parse_datetime("", _time), do: nil
  def parse_datetime(_date, ""), do: nil

  def parse_datetime(date, time) do
    time = String.replace(time, ".", ":")

    time =
      if String.length(time) == 5 do
        time <> ":00"
      else
        time
      end

    with {:ok, parsed_date} <- Date.from_iso8601(date),
        {:ok, parsed_time} <- Time.from_iso8601(time),
        {:ok, local_datetime} <-
          NaiveDateTime.new(parsed_date, parsed_time) do
      local_datetime
      |> DateTime.from_naive!("Etc/UTC")
      |> DateTime.add(-7 * 60 * 60, :second)
    else
      _ -> nil
    end
  end

  def convert_date_slice(%Date{} = date) do
    tanggal = date.day
    bulan = Calendar.strftime(date, "%B")
    tahun = date.year

    {tanggal, bulan, tahun}
  end

  def convert_date_slice(nil), do: {nil, nil, nil}

  def convert_utc_to_wib(%Time{} = time) do
    Time.add(time, 7 * 3600, :second)
  end

  def convert_format_time_wib(%Time{} = time), do: time

  def convert_format_time_wib(%NaiveDateTime{} = datetime) do
    NaiveDateTime.to_time(datetime)
  end

  def convert_format_time_wib(time) when is_binary(time) do
    time
    |> String.trim()
    |> String.replace(".", ":")
    |> then(fn time ->
      case String.split(time, ":") do
        [hour, minute] ->
          Time.from_iso8601("#{hour}:#{minute}:00")

        _ ->
          Time.from_iso8601(time)
      end
    end)
    |> case do
      {:ok, parsed_time} -> parsed_time
      {:error, _reason} -> nil
    end
  end

  def convert_format_time_wib(nil), do: nil

  def convert_time_to_format_wib(%Time{} = time) do
    Calendar.strftime(time, "%H.%M")
  end

  def convert_time_to_format_wib(%NaiveDateTime{} = datetime) do
    Calendar.strftime(datetime, "%H.%M")
  end

  def convert_time_to_format_wib(time) when is_binary(time) do
    case Time.from_iso8601(time) do
      {:ok, parsed_time} ->
        convert_time_to_format_wib(parsed_time)

      {:error, _reason} ->
        ""
    end
  end

  def convert_time_to_format_wib(nil), do: ""

  # helper pagination

  def pagination_pages(current_page, last_page) do
    cond do
      last_page <= 3 -> 1..last_page
      current_page == 1  and last_page <= 3 -> 1..last_page
      current_page == 1 and last_page > 3 -> 1..3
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

  def parse_int(""), do: nil
  def parse_int(val) when is_binary(val), do: String.to_integer(val)
  def parse_int(val), do: val

  def parse_datetime("", _time), do: nil
  def parse_datetime(_date, ""), do: nil

  def parse_datetime(date, time) do
    time = String.replace(time, ".", ":")

    time =
      if String.length(time) == 5 do
        time <> ":00"
      else
        time
      end

    with {:ok, parsed_date} <- Date.from_iso8601(date),
        {:ok, parsed_time} <- Time.from_iso8601(time),
        {:ok, local_datetime} <-
          NaiveDateTime.new(parsed_date, parsed_time) do
      local_datetime
      |> DateTime.from_naive!("Etc/UTC")
      |> DateTime.add(-7 * 60 * 60, :second)
    else
      _ -> nil
    end
  end

  def calculate_rating_offset(rating) do
    arc_length = 414.69

    rating =
      rating
      |> max(0)
      |> min(5)

    arc_length * (1 - rating / 5)
  end

  def average_rating(sum_data, count) do
    if is_nil(sum_data) || count == 0 do
      0.0
    else
      sum_data / count
    end
  end

  def error_to_string(:too_large) do
    "Ukuran file melebihi batas maksimal 10 MB."
  end

  def error_to_string(:too_many_files) do
    "Maksimal hanya 1 file yang diperbolehkan."
  end

  def error_to_string(:not_accepted) do
    "Format file tidak didukung. Gunakan JPG, PNG, atau WEBP."
  end

  def error_to_string(:external_client_failure) do
    "Upload file gagal. Silakan coba kembali."
  end

  def error_to_string(_error) do
    "Terjadi kesalahan saat mengunggah file."
  end

  def filter_tickets_by_tab(tickets, "all"), do: tickets

  def filter_tickets_by_tab(tickets, "open") do
    Enum.filter(tickets, &(&1.status == "open"))
  end

  def filter_tickets_by_tab(tickets, "on_progress") do
    Enum.filter(tickets, &(&1.status == "on_progress"))
  end

  def filter_tickets_by_tab(tickets, "done") do
    Enum.filter(tickets, &(&1.status == "done"))
  end

  def filter_tickets_by_tab(tickets, _), do: tickets
end

defmodule HelpdeskPtik.Mentoring do
  alias HelpdeskPtik.Helpdesk

  def verification_form(attrs) do
    IO.inspect(attrs, label: "DATA FORMMM=")

    today =
      DateTime.utc_now()
      |> DateTime.add(7 * 60 * 60, :second)
      |> DateTime.to_date()

    with {:ok, mentoring_date} <-
           Date.from_iso8601(attrs["date-mentoring"] || ""),
         {:ok, start_time} <-
           parse_time(attrs["time-start-mentoring"]),
         {:ok, end_time} <-
           parse_time(attrs["time-end-mentoring"]) do

      cond do
        Time.compare(start_time, end_time) != :lt ->
          {:error, "Jam mulai harus diatur sebelum jam selesai!"}

        Date.compare(today, mentoring_date) == :gt ->
          {:error, "Tanggal tidak boleh di masa lalu!"}

        true ->
          :ok
      end
    else
      _ ->
        {:error, "Format tanggal atau waktu tidak valid!"}
    end
  end

  defp parse_time(time) when is_binary(time) do
    time =
      time
      |> String.trim()
      |> String.replace(".", ":")

    case String.split(time, ":") do
      [hour, minute] ->
        Time.from_iso8601("#{hour}:#{minute}:00")

      _ ->
        Time.from_iso8601(time)
    end
  end

  defp parse_time(%Time{} = time), do: {:ok, time}
  defp parse_time(_), do: {:error, :invalid_time}

  def submission_mentoring(ticket_id) do
    session = Helpdesk.get_session_active(ticket_id)
    IO.inspect(session, label: "data sesi yang dipilih.")

    case session do
      [] ->
        :ok

      nil ->
        :ok

      _sessions ->
        {:error, "Tidak bisa mengajukan sesi, disebabkan masih ada sesi aktif / diajukkan!"}
      end
  end
end

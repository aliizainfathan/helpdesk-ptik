defmodule HelpdeskPtik.Siakad do
  @moduledoc """
    Module untuk mengambil dan memvalidasi data mahasiswa.

  """

  @dataset_path "priv/data/siakad_data.json"

  @doc """
    mencari data mahasiswa berdasarkan NIM
  """
  def find_student_by_nim(nim) when is_binary(nim) do
    with {:ok, students} <- load_students(),
      student <- Enum.find(students, fn student -> student["nim"] == nim end) do
        case student do
          nil -> {:error, :not_found}
          student -> {:ok, student}
        end
      end
  end

  def find_student_by_nim(_nim) do
    {:error, :invalid_datatype_nim}
  end


  def load_students do
    @dataset_path
      |> Path.expand()
      |> File.read()
      |> case do
        {:ok, content} ->
          case Jason.decode(content) do
            {:ok, students} when is_list(students) ->
              {:ok, students}

            {:ok, _data} ->
              {:error, :invalid_dataset}

            {:error, _reason} ->
            {:error, :invalid_json}
          end
        {:error, _reason} ->
          {:error, :data_not_found}
      end
  end

@doc """
  memverifikasi data input user dengan data jason
"""
def verify_student(params) when is_map(params) do
  verif_data = find_student_by_nim(params["nim"])
  IO.inspect(verif_data, label: "data siswa ini")
  with {:ok, student} <- find_student_by_nim(params["nim"]),
    :ok <- verify_name(student, params["name"]),
    :ok <- verify_birth_date(student, params["birth_date"]),
    :ok <- verify_parent_name(student, params["parent_name"]),
    :ok <- verify_status(student) do
      {:ok, student}
    end
end

defp verify_name(student, name) do
  if (normalize(student["name"]) == normalize(name)) do
    :ok
  else
    {:error, :data_miss_match}
  end
end

defp verify_birth_date(student, date_birth) do
  if (student["birth_date"] == date_birth) do
    :ok
  else
    {:error, :data_miss_match}
  end
end

defp verify_parent_name(student, parent_name) do
  if (normalize(student["parent_name"]) == normalize(parent_name)) do
    :ok
  else
    {:error, :data_miss_match}
  end
end

defp verify_status(student) do
  if (normalize(student["status"]) == "active") do
    :ok
  else
    {:error, :inactive_student}
  end
end

defp normalize(attrs) do
  attrs
    |> String.downcase()
    |> String.trim()
end

end

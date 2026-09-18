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
end

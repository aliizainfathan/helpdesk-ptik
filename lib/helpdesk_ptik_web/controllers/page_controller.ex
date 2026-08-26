defmodule HelpdeskPtikWeb.PageController do
  use HelpdeskPtikWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end

defmodule HelpdeskPtikWeb.AuthController do
    use HelpdeskPtikWeb, :controller
    alias HelpdeskPtikWeb.UserAuth
    alias HelpdeskPtik.Accounts.User
    alias HelpdeskPtik.Accounts
    plug Ueberauth

    def request(conn, _params) do
      conn
    end

    def callback(%{assigns: %{ueberauth_failure: failure}} = conn , _params) do
      IO.inspect(failure, label: "=== GOOGLE AUTH FAILURE ===")

      conn
      |> put_flash(:error, "Login dengan Google gagal.")
      |> redirect(to: ~p"/users/log-in")
  end

  def callback(%{assigns: %{ueberauth_auth: auth}} = conn, _params) do
    IO.inspect(auth, label: "=== GOOGLE AUTH SUCCESS ===")
    # get data from auth profile
    name = auth.info.name
    email = auth.info.email

    # data auth conn google user
    raw_info = auth.extra.raw_info.user

    hd = Map.get(raw_info, "hd")
    google_sub = Map.get(raw_info, "sub")
    email_verified = Map.get(raw_info, "email_verified")

    cond do
      email_verified != true ->
        conn
          |> put_flash(:error, "Email Google kamu belum terverifikasi.")
          |> redirect(to: ~p"/users/log-in")
        hd != "student.trunojoyo.ac.id" ->
          conn
            |> put_flash(:error, "Email Google kamu tidak sesuai dengan akun Workspace.")
            |> redirect(to: ~p"/users/log-in")
        true ->
          case Accounts.get_user_by_google_sub(google_sub) do
            %User{} = user ->
              conn
                |> put_flash(:info, "Berhasil masuk ke akun!")
                |> UserAuth.log_in_user(user)
                |> IO.inspect(label: "INI MERUPAKAN DATA CONN")
            nil ->
              case Accounts.register_user_google(
                %{name: name,
                email: email,
                role: "user",
                google_sub: google_sub}
              ) do
                {:ok, user} ->
                  conn
                    |> put_flash(:info, "Berhasil masuk ke akun!")
                    |> UserAuth.log_in_user(user)
                    |> IO.inspect(label: "INI MERUPAKAN DATA CONN")
              end
          end
    end

  end

end

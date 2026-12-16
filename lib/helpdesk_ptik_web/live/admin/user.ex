
defmodule HelpdeskPtikWeb.Live.Admin.User do
  use HelpdeskPtikWeb, :live_view

  alias HelpdeskPtik.Accounts
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtikWeb.Layouts
  alias HelpdeskPtikWeb.Helper.Style
  alias HelpdeskPtikWeb.Helper.HelperTask
  alias HelpdeskPtik.Repo

  @impl true
  def mount(_params, session, socket) do
    current_user =
      if user_token = session["user_token"] do
        case Accounts.get_user_by_session_token(user_token) do
          {user, _timestamp} -> user
          nil -> nil
        end
      end

    cond do
      is_nil(current_user) ->
        {:ok,
         socket
         |> put_flash(:error, "Silakan login terlebih dahulu.")
         |> redirect(to: ~p"/users/log-in")}

      current_user.role != "admin" ->
        {:ok,
         socket
         |> put_flash(:error, "Anda tidak memiliki akses.")
         |> redirect(to: ~p"/")}

      true ->
        if connected?(socket) do
          Phoenix.PubSub.subscribe(
            HelpdeskPtik.PubSub,
            "notifications:admin:#{current_user.id}"
          )
        end

        users = Helpdesk.list_users_with_profiles()
        IO.inspect(users, label: "INI DATA USERS")

        page = 1
        per_page = 5

        filtered_all_users = users

        {filtered_users, count_users, count_pages} =
          HelperTask.pagination(filtered_all_users, page, per_page)

        all_notifications_user = Helpdesk.get_all_notification_by_user(current_user.id)
        notification_user = Helpdesk.get_notifications_by_user(current_user.id)

        {:ok,
         socket
         |> assign(:current_user, current_user)
         |> assign(:users, users)
         |> assign(:filtered_users, filtered_users)
         |> assign(:filtered_all_users, filtered_all_users)
         |> assign(:notifications, notification_user)
         |> assign(:all_notifications_user, all_notifications_user)
         |> assign(:show_notifications, false)
         |> assign(:show_all_notifications, false)
         |> assign(:search, "")
         |> assign(:role, "")
         |> assign(:date_range, "")
         |> assign(:page, page)
         |> assign(:per_page, per_page)
         |> assign(:count_users, count_users)
         |> assign(:count_pages, count_pages)
         |> assign(:sidebar_collapsed, false)
         |> assign(:mobile_sidebar_open, false)
         |> assign(:show_profile, false)
         |> assign(show_create_user: nil)
         |> assign(:show_detail_user, nil)
         |> assign(:show_edit_user, nil)
         |> assign(:show_delete_user, nil)
         |> assign(:selected_user, nil)
         |> assign(:edit_role, nil)
         |> assign(:show_create_user, false)
         |> assign(:selected_role, "")
         |> assign(:selected_profile_type, "")
         |> assign(:create_user_form, %{})
         |> assign(:categories, Helpdesk.list_categories())
         |> assign(:show_modal_delete, false)
        }
    end
  end

  @impl true
  def handle_event("search", %{"search" => search}, socket) do
    {:noreply,
     socket
     |> assign(:search, String.trim(search))
     |> apply_user_filter()}
  end

  @impl true
  def handle_event("clear-search", _, socket) do
    {:noreply,
     socket
     |> assign(:search, "")
     |> apply_user_filter()}
  end

  @impl true
  def handle_event("filter-dropdown", params, socket) do
    role = Map.get(params, "role", socket.assigns[:role] || "")
    date_range = Map.get(params, "date_range", socket.assigns[:date_range] || "")

    {:noreply,
    socket
    |> assign(:role, role)
    |> assign(:date_range, date_range)
    |> apply_user_filter()}
  end

  @impl true
  def handle_event("reset-filter-dropdown", _, socket) do
    {:noreply,
     socket
     |> assign(:search, "")
     |> assign(:role, "")
     |> assign(:date_range, "")
     |> apply_user_filter()}
  end

  @impl true
  def handle_event("change-page", %{"page" => page}, socket) do
    page = String.to_integer(page)

    {filtered_users, count_users, count_pages} =
      HelperTask.pagination(
        socket.assigns.filtered_all_users,
        page,
        socket.assigns.per_page
      )

    {:noreply,
     socket
     |> assign(:page, page)
     |> assign(:filtered_users, filtered_users)
     |> assign(:count_users, count_users)
     |> assign(:count_pages, count_pages)}
  end


  @impl true
  def handle_event("toggle-sidebar", _, socket) do
    {:noreply,
     update(socket, :sidebar_collapsed, &(!&1))}
  end

  @impl true
  def handle_event("toggle-mobile-sidebar", _, socket) do
    {:noreply,
     update(socket, :mobile_sidebar_open, &(!&1))}
  end

  @impl true
  def handle_event("close-mobile-sidebar", _, socket) do
    {:noreply,
     assign(socket, :mobile_sidebar_open, false)}
  end

  @impl true
  def handle_event("open-profile", _, socket) do
    {:noreply,
     update(socket, :show_profile, &(!&1))}
  end

  @impl true
  def handle_event("notification-button", _, socket) do
    {:noreply, assign(socket, :show_notifications, true)}
  end

  @impl true
  def handle_event("close-notifications", _, socket) do
    {:noreply, assign(socket, :show_notifications, false)}
  end

  @impl true
  def handle_event("read-notification", %{"id" => id}, socket) do
    notification_id = String.to_integer(id)

    case Helpdesk.read_notification(notification_id) do
      {:ok, _notification} ->
        notifications =
          Helpdesk.get_all_notification_by_user(socket.assigns.current_user.id)

        {:noreply,
        socket
        |> assign(:notifications, notifications)
        |> push_navigate(to: ~p"/admin/registration")}

      {:error, _changeset} ->
        {:noreply,
        put_flash(socket, :error, "Gagal membaca notifikasi.")}
    end
  end

  @impl true
  def handle_event("all-notifications", _, socket) do
    user_id = socket.assigns.current_user.id

    if socket.assigns.show_all_notifications do
      notifications = Helpdesk.get_notifications_by_user(user_id)

      {:noreply,
       socket
       |> assign(:notifications, notifications)
       |> assign(:show_all_notifications, false)}
    else
      notifications = Helpdesk.get_all_notification_by_user(user_id)

      {:noreply,
       socket
       |> assign(:notifications, notifications)
       |> assign(:show_all_notifications, true)}
    end
  end

  @impl true
  def handle_event("modal_delete_notification", %{"id" => id}, socket) do
    {:noreply,
     socket
     |> assign(:show_modal_delete, true)
     |> assign(:delete_notification_id, id)}
  end

  @impl true
  def handle_event("cancel", _, socket) do
    {:noreply,
     socket
     |> assign(:show_modal_delete, false)
     |> assign(:delete_notification_id, nil)}
  end

  @impl true
  def handle_event("delete_notification", _, socket) do
    notification_id = String.to_integer(socket.assigns.delete_notification_id)

    case Helpdesk.delete_notification(notification_id) do
      {:ok, _notification} ->
        {:noreply,
         socket
         |> update(:notifications, fn notifications ->
           Enum.reject(notifications, &(&1.id == notification_id))
         end)
         |> assign(:show_modal_delete, false)
         |> assign(:delete_notification_id, nil)
         |> put_flash(:info, "Notifikasi berhasil dihapus.")}

      {:error, _changeset} ->
        {:noreply, put_flash(socket, :error, "Gagal menghapus notifikasi.")}
    end
  end

  @impl true
  def handle_event("detail-user", %{"id" => id}, socket) do

    {:noreply,
    socket
    |> redirect(to: ~p"/admin/users/#{id}")
  }
  end

  @impl true
  def handle_event("edit-user", %{"id" => id}, socket) do
    user =
      Helpdesk.get_user_with_profiles(id)

    {:noreply,
    socket
    |> assign(:selected_user, user)
    |> assign(:edit_role, user.role)
    |> assign(:show_edit_user, true)}
  end

  @impl true
  def handle_event("update-user", params, socket) do
    IO.inspect(params, label: "DATA FORM")

    user = socket.assigns.selected_user

    attrs_user = %{
      "name" => params["user"]["name"],
      "email" => params["user"]["email"],
      "role" => params["user"]["role"],
      "confirmed_at" =>
        if(params["verification"] == "true",
          do: DateTime.utc_now() |> DateTime.truncate(:second),
          else: nil
        )
    }

    IO.inspect(attrs_user, label: "DATA USER YANG DIUPDATE")

    student_params = Map.get(params, "student_profile")
    staff_params = Map.get(params, "staff_profile")

    case Helpdesk.update_user(user, attrs_user) do
      {:ok, updated_user} ->

        result =
          cond do
            not is_nil(user.student_profile) and is_map(student_params) ->
              attrs_profile = %{
                "nim" => student_params["nim"],
                "academic_year" => student_params["academic_year"],
                "faculty" => student_params["faculty"],
                "study_program" => student_params["study_program"],
                "phone" => student_params["phone"]
              }

              Helpdesk.update_student_profile_admin(user.student_profile, attrs_profile)

            not is_nil(user.staff_profile) and is_map(staff_params) ->
              attrs_profile = %{
                "nip" => staff_params["nip"],
                "nidn" => staff_params["nidn"],
                "position" => staff_params["position"],
                "department" => staff_params["department"],
                "phone" => staff_params["phone"]
              }

              Helpdesk.update_staff_profile_admin(user.staff_profile, attrs_profile)

            true ->
              {:ok, :no_profile}
          end

        case result do
          {:ok, _profile} ->
            updated_user =
              Helpdesk.get_user_with_profiles(updated_user.id)

            {:noreply,
            socket
            |> assign(:selected_user, updated_user)
            |> assign(:users, Helpdesk.list_users_with_profiles())
            |> assign(:show_edit_user, false)
            |> put_flash(:info, "Data pengguna berhasil diperbarui.")
            |> apply_user_filter()
          }

          {:error, changeset} ->
            IO.inspect(changeset, label: "Error update profile")

          {:noreply,
            socket
            |> put_flash(:error, "Gagal memperbarui profil pengguna.")
            |> assign(:show_edit_user, false)}
        end

      {:error, changeset} ->
        IO.inspect(changeset, label: "Error update user")

        {:noreply,
        socket
        |> assign(:show_edit_user, false)
        |> put_flash(:error, "Gagal memperbarui data pengguna.")}
    end
  end

  @impl true
  def handle_event("confirm-delete-user", %{"id" => id}, socket) do
    user =
      Helpdesk.get_user_with_profiles(id)

    {:noreply,
    socket
    |> assign(:selected_user, user)
    |> assign(:show_delete_user, true)}
  end

  @impl true
  def handle_event("delete-user", %{"id" => id}, socket) do
    case Helpdesk.delete_user(id) do
      {:ok, _user} ->
        {:noreply,
          socket
          |> assign(:users, Helpdesk.list_users_with_profiles())
          |> assign(:show_delete_user, false)
          |> put_flash(:info, "Pengguna berhasil dihapus.")
          |> apply_user_filter()
        }
      {:error, _changeset} ->
        {:noreply,
          socket
          |> put_flash(:error, "Gagal menghapus pengguna.")}
      end
  end

  @impl true
  def handle_event("close-user-modal", _params, socket) do
    {:noreply,
    socket
    |> assign(:show_detail_user, false)
    |> assign(:show_edit_user, false)
    |> assign(:show_delete_user, false)
    |> assign(:show_create_user, false)
    |> assign(:selected_user, nil)}
  end

  @impl true
  def handle_event("change-edit-role", %{"user" => %{"role" => role}}, socket) do
    {:noreply, assign(socket, :edit_role, role)}
  end

  @impl true
  def handle_event("open-create-user", _, socket) do
    {:noreply,
    socket
    |> assign(:show_create_user, true)
    |> assign(:selected_role, "")
    |> assign(:selected_profile_type, "")
    |> assign(:create_user_form, %{})}
  end


  @impl true
  def handle_event("change-create-user", params, socket) do
    current_form = socket.assigns.create_user_form || %{}

    current_role = socket.assigns.selected_role
    current_profile_type = socket.assigns.selected_profile_type

    target = params["_target"] || []

    role =
      if target == ["user", "role"] do
        get_in(params, ["user", "role"]) || current_role
      else
        current_role
      end

    role_changed = role != current_role

    profile_type =
      cond do
        role in ["admin", "technician"] ->
          "staff"

        role == "user" and role_changed ->
          ""

        role == "user" and target == ["profile_type"] ->
          Map.get(params, "profile_type", "")

        role == "user" ->
          current_profile_type

        true ->
          ""
      end

    form_data =
      Map.merge(current_form, params)
      |> Map.update("user", %{}, fn user_params ->
        Map.merge(
          Map.get(current_form, "user", %{}),
          user_params
        )
        |> Map.put("role", role)
      end)

    {:noreply,
    socket
    |> assign(:selected_role, role)
    |> assign(:selected_profile_type, profile_type)
    |> assign(:create_user_form, form_data)}
  end

  @impl true
  def handle_event("save-user", params, socket) do
    user_params = Map.get(params, "user", %{})
    student_params = Map.get(params, "student_profile", %{})
    staff_params = Map.get(params, "staff_profile", %{})

    technician_skill_ids =
      Map.get(params, "technician_skills", [])

    is_student = map_size(student_params) > 0
    is_technician = user_params["role"] == "technician"

    attrs_user = %{
      "name" => user_params["name"],
      "email" => user_params["email"],
      "role" => user_params["role"],
      "password" => user_params["password"]
    }

    attrs_profile =
      if is_student do
        %{
          "nim" => student_params["nim"],
          "academic_year" => student_params["academic_year"],
          "faculty" => student_params["faculty"],
          "study_program" => student_params["study_program"],
          "phone" => student_params["phone"]
        }
      else
        %{
          "nip" => staff_params["nip"],
          "nidn" => staff_params["nidn"],
          "position" => staff_params["position"],
          "department" => staff_params["department"],
          "phone" => staff_params["phone"]
        }
      end

    profile_type = if is_student, do: "student", else: "staff"

    result =
      Repo.transaction(fn ->

        account =
          case Accounts.register_user(attrs_user) do
            {:ok, account} ->
              account

            {:error, changeset} ->
              Repo.rollback({:user, changeset})
          end

        profile =
          case Helpdesk.insert_profile_user(
                account.id,
                attrs_profile,
                profile_type
              ) do
            {:ok, profile} ->
              profile

            {:error, changeset} ->
              Repo.rollback({:profile, changeset})
          end

        if is_technician do
          skill_ids =
            Enum.map(technician_skill_ids, &String.to_integer/1)

          case Helpdesk.insert_technician_skills(
                account.id,
                skill_ids
              ) do
            {:ok, _skills} ->
              :ok

            {:error, reason} ->
              Repo.rollback({:technician_skills, reason})
          end
        end

        {account, profile}
      end)

    case result do
      {:ok, {_account, _profile}} ->
        {:noreply,
        socket
        |> assign(:users, Helpdesk.list_users_with_profiles())
        |> assign(:show_create_user, false)
        |> put_flash(:info, "Pengguna berhasil dibuat.")
        |> apply_user_filter()}

      {:error, {type, error}} ->
        IO.inspect(error, label: "ERROR CREATE #{type}")

        error_message =
          case error do
            %{errors: errors} when is_list(errors) ->
              case errors do
                [{field, {message, _opts}} | _] ->
                  "#{field}: #{message}"

                [] ->
                  "Terjadi kesalahan saat menyimpan data."
              end

            _ ->
              "Terjadi kesalahan saat menyimpan data."
          end

        flash_message =
          case type do
            :user ->
              "Gagal membuat akun. #{error_message}"

            :profile ->
              "Gagal membuat profil. #{error_message}"

            :technician_skills ->
              "Gagal menyimpan kategori keahlian teknisi. #{error_message}"
          end

        {:noreply,
        socket
        |> assign(:show_create_user, false)
        |> put_flash(:error, flash_message)}
    end
  end


  @impl true
  def handle_event("select-profile-type", %{"profile_type" => profile_type}, socket) do
    {role, selected_profile_type} =
      case profile_type do
        "student" ->
          {"user", "student"}

        "staff" ->
          {"user", "staff"}

        "admin" ->
          {"admin", "admin"}

        _ ->
          {"technician", profile_type}
      end

    {:noreply,
    socket
    |> assign(:selected_profile_type, selected_profile_type)
    |> assign(:selected_role, role)}
  end

  @impl true
  def handle_info({:notifications, notification}, socket) do
    {:noreply,
     update(socket, :notifications, fn notifications ->
       [notification | notifications]
     end)}
  end

  @impl true
  def handle_info({:user_updated, _user}, socket) do
    refresh_users(socket)
  end

  @impl true
  def handle_info({:user_created, _user}, socket) do
    refresh_users(socket)
  end

  @impl true
  def handle_params(_params, uri, socket) do
    {:noreply,
     assign(socket, :current_path, URI.parse(uri).path)}
  end

  defp refresh_users(socket) do
    users = Helpdesk.list_users_with_profiles()

    socket =
      socket
      |> assign(:users, users)
      |> apply_user_filter()

    {:noreply, socket}
  end

  defp apply_user_filter(socket) do
    users = socket.assigns.users
    search = socket.assigns.search
    role = socket.assigns.role
    date_range = socket.assigns.date_range

    filtered_users =
      users
      |> HelperTask.filter_user_search(search)
      |> HelperTask.filter_user_role(role)
      |> HelperTask.filter_user_date(date_range)

    page = 1

    {paginated_users, count_users, count_pages} =
      HelperTask.pagination(
        filtered_users,
        page,
        socket.assigns.per_page
      )

    socket
    |> assign(:filtered_all_users, filtered_users)
    |> assign(:filtered_users, paginated_users)
    |> assign(:count_users, count_users)
    |> assign(:count_pages, count_pages)
    |> assign(:page, page)
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="flex min-h-screen bg-gray-50 text-gray-900 dark:bg-gray-900 dark:text-white font-poppins">

      <Layouts.sidebar_admin
        current_user={@current_user}
        current_path={@current_path}
        sidebar_collapsed={@sidebar_collapsed}
        mobile_sidebar_open={@mobile_sidebar_open}
      />

      <div class={[
        "flex min-h-screen min-w-0 flex-1 flex-col",
        "transition-[margin] duration-300 ease-in-out",
        @sidebar_collapsed && "lg:ml-16",
        !@sidebar_collapsed && "lg:ml-60"
      ]}>

        <Layouts.navbar
          title="Manajemen Pengguna"
          description="Lihat dan kelola seluruh pengguna sistem Helpdesk."
          current_user={@current_user}
          notifications={@notifications}
          show_notifications={@show_notifications}
          show_all_notifications={@show_all_notifications}
          all_notifications_user={@all_notifications_user}
          show_profile={@show_profile}
          sidebar_collapsed={@sidebar_collapsed}
          mobile_sidebar_open={@mobile_sidebar_open}
        />

        <main class="flex-1 min-w-0 w-full overflow-x-hidden px-4 py-3">

          <!-- FILTER -->
          <div class="mb-4 grid grid-cols-1 gap-3 rounded-md bg-white p-3 shadow-xs dark:bg-gray-950 sm:grid-cols-2 lg:grid-cols-4">

            <div class="relative min-w-0">
              <form phx-change="search">
                <.icon
                  name="hero-magnifying-glass"
                  class="pointer-events-none absolute left-3 top-1/2 size-4 -translate-y-1/2 text-gray-400"
                />

                <input
                  type="text"
                  name="search"
                  value={@search}
                  placeholder="Cari nama, email, NIM, atau NIP..."
                  autocomplete="off"
                  class="h-10 w-full rounded-md border border-gray-200 bg-white px-9 pr-9 text-sm text-gray-700 outline-none placeholder:text-gray-400 transition focus:border-blue-500 focus:ring-2 focus:ring-blue-500/20 dark:border-gray-700 dark:bg-gray-950 dark:text-white"
                />

                <%= if @search != "" do %>
                  <button
                    type="button"
                    phx-click="clear-search"
                    class="absolute right-3 top-1/2 -translate-y-1/2 text-gray-400 transition hover:text-gray-700 dark:hover:text-white"
                  >
                    <.icon name="hero-x-mark" class="size-4"/>
                  </button>
                <% end %>
              </form>
            </div>

            <div class="relative min-w-0">
              <form phx-change="filter-dropdown">
                <select
                  name="role"
                  value={@role}
                  class="h-10 w-full appearance-none rounded-md border border-gray-200 bg-white px-3 pr-9 text-xs text-gray-700 outline-none transition focus:border-blue-500 focus:ring-2 focus:ring-blue-500/20 dark:border-gray-700 dark:bg-gray-950 dark:text-white"
                >
                  <option value="">Semua Pengguna</option>
                  <option value="user">User</option>
                  <option value="technician">Teknisi</option>
                  <option value="admin">Admin</option>
                </select>

                <div class="pointer-events-none absolute inset-y-0 right-0 flex items-center px-3">
                  <.icon name="hero-chevron-down" class="size-4 text-gray-400"/>
                </div>
              </form>
            </div>

            <div class="relative min-w-0">
              <form phx-change="filter-dropdown">
                <select
                  name="date_range"
                  value={@date_range}
                  class="h-10 w-full appearance-none rounded-md border border-gray-200 bg-white px-3 pr-9 text-xs text-gray-700 outline-none transition focus:border-blue-500 focus:ring-2 focus:ring-blue-500/20 dark:border-gray-700 dark:bg-gray-950 dark:text-white"
                >
                  <option value="">Semua Waktu</option>
                  <option value="1">Hari ini</option>
                  <option value="7">7 Hari Terakhir</option>
                  <option value="30">30 Hari Terakhir</option>
                </select>

                <div class="pointer-events-none absolute inset-y-0 right-0 flex items-center px-3">
                  <.icon name="hero-chevron-down" class="size-4 text-gray-400"/>
                </div>
              </form>
            </div>

            <div class="flex min-w-0 items-center gap-2">
              <button
                type="button"
                phx-click="reset-filter-dropdown"
                title="Reset filter"
                class="flex h-10 flex-1 items-center justify-center gap-2 rounded-md border border-gray-300 px-3 text-xs font-medium text-gray-600 transition hover:bg-gray-100 dark:border-gray-700 dark:text-gray-300 dark:hover:bg-gray-800"
              >
                <.icon name="hero-arrow-path" class="size-4"/>
                Reset
              </button>

              <button
                type="button"
                phx-click="open-create-user"
                class="flex h-10 flex-1 items-center justify-center gap-2 rounded-md bg-blue-600 px-3 text-xs font-medium text-white shadow-sm transition hover:bg-blue-700"
              >
                <.icon name="hero-plus" class="size-4"/>
                <span class="whitespace-nowrap">Tambah Pengguna</span>
              </button>
            </div>

          </div>

          <div class="flex h-140 w-full min-w-0 flex-col overflow-hidden rounded-xl border border-gray-200 bg-white shadow-sm dark:border-gray-800 dark:bg-gray-950">

            <div class="min-h-0 min-w-0 flex-1 overflow-x-auto overflow-y-auto overscroll-x-contain">

              <table class="w-full min-w-275 table-fixed text-left">

                <colgroup>
                  <col class="w-[5%]"/>
                  <col class="w-[23%]"/>
                  <col class="w-[14%]"/>
                  <col class="w-[19%]"/>
                  <col class="w-[12%]"/>
                  <col class="w-[13%]"/>
                  <col class="w-[14%]"/>
                </colgroup>

                <thead class="sticky top-0 z-10 border-b border-gray-200 bg-gray-50 text-xs uppercase text-gray-500 dark:border-gray-800 dark:bg-gray-900 dark:text-gray-400">
                  <tr>
                    <th class="px-4 py-4 font-semibold">No</th>
                    <th class="px-4 py-4 font-semibold">Pengguna</th>
                    <th class="px-4 py-4 font-semibold">NIM / NIP</th>
                    <th class="px-4 py-4 font-semibold">Program / Jabatan</th>
                    <th class="px-4 py-4 font-semibold">Role</th>
                    <th class="px-4 py-4 font-semibold">Status Akun</th>
                    <th class="px-4 py-4 text-center font-semibold">Aksi</th>
                  </tr>
                </thead>

                <tbody class="divide-y divide-gray-200 dark:divide-gray-800">

                  <%= if Enum.empty?(@filtered_users) do %>

                    <tr>
                      <td colspan="7" class="h-96 px-5 py-12 text-center">
                        <div class="flex h-full flex-col items-center justify-center">

                          <div class="mb-4 flex size-16 items-center justify-center rounded-2xl bg-gray-100 dark:bg-gray-900">
                            <.icon
                              name="hero-users"
                              class="size-8 text-gray-400 dark:text-gray-600"
                            />
                          </div>

                          <h3 class="text-sm font-semibold text-gray-800 dark:text-white">
                            <%= if @search != "" or @role != "" or @date_range != "" do %>
                              Pengguna Tidak Ditemukan
                            <% else %>
                              Belum Ada Pengguna
                            <% end %>
                          </h3>

                          <p class="mt-1 max-w-sm text-xs leading-relaxed text-gray-500 dark:text-gray-400">
                            <%= if @search != "" or @role != "" or @date_range != "" do %>
                              Tidak ditemukan pengguna yang sesuai dengan pencarian atau filter yang dipilih.
                            <% else %>
                              Saat ini belum ada pengguna yang terdaftar di dalam sistem Helpdesk.
                            <% end %>
                          </p>

                          <%= if @search != "" or @role != "" or @date_range != "" do %>
                            <button
                              type="button"
                              phx-click="reset-filter-dropdown"
                              class="mt-5 inline-flex h-9 items-center gap-2 rounded-md bg-blue-600 px-4 text-xs font-medium text-white transition hover:bg-blue-700"
                            >
                              <.icon name="hero-arrow-path" class="size-4"/>
                              Reset Pencarian & Filter
                            </button>
                          <% else %>
                            <button
                              type="button"
                              phx-click="open-create-user"
                              class="mt-5 inline-flex h-9 items-center gap-2 rounded-md bg-blue-600 px-4 text-xs font-medium text-white transition hover:bg-blue-700"
                            >
                              <.icon name="hero-plus" class="size-4"/>
                              Tambah Pengguna
                            </button>
                          <% end %>

                        </div>
                      </td>
                    </tr>

                  <% else %>

                    <%= for {user, index} <- Enum.with_index(@filtered_users, (@page - 1) * @per_page) do %>

                      <tr class="text-xs transition hover:bg-gray-50 dark:hover:bg-gray-900/50">

                        <td class="px-4 py-4 font-mono text-gray-500">
                          {index + 1}
                        </td>

                        <td class="px-4 py-4">
                          <div class="flex min-w-0 items-center gap-3">
                            <div class="flex size-9 shrink-0 items-center justify-center rounded-full border border-gray-200 bg-gray-100 font-semibold text-gray-600 dark:border-gray-700 dark:bg-gray-800 dark:text-gray-300">
                              {HelperTask.initials_name(user.name || "User")}
                            </div>
                            <div class="min-w-0">
                              <p class="truncate font-semibold text-gray-900 dark:text-white">
                                {user.name}
                              </p>
                              <p class="truncate text-gray-500 dark:text-gray-400">
                                {user.email}
                              </p>
                            </div>
                          </div>
                        </td>

                        <td class="px-4 py-4 font-medium text-gray-600 dark:text-gray-300">
                          {HelperTask.user_identifier(user)}
                        </td>

                        <td class="px-4 py-4">
                          <p class="truncate font-medium text-gray-700 dark:text-gray-300">
                            {HelperTask.user_profile_description(user)}
                          </p>

                          <%= if user.student_profile do %>
                            <p class="truncate text-gray-400">
                              {user.student_profile.faculty || "-"}
                            </p>
                          <% else %>
                            <%= if user.staff_profile do %>
                              <p class="truncate text-gray-400">
                                {user.staff_profile.department || "-"}
                              </p>
                            <% else %>
                              <p class="text-gray-400">-</p>
                            <% end %>
                          <% end %>
                        </td>

                        <td class="px-4 py-4">
                          <span class={[
                            "inline-flex whitespace-nowrap rounded-full px-2.5 py-1 font-medium",
                            Style.user_role_color(user.role)
                          ]}>
                            {HelperTask.user_role_label(user.role, user.student_profile, user.staff_profile)}
                          </span>
                        </td>

                        <td class="px-4 py-4">
                          <span class={[
                            "inline-flex items-center gap-1.5 whitespace-nowrap rounded-full px-2.5 py-1 font-medium",
                            Style.user_status_color(HelperTask.user_verified?(user))
                          ]}>
                            <span class={[
                              "size-1.5 rounded-full",
                              if(HelperTask.user_verified?(user), do: "bg-green-500", else: "bg-yellow-500")
                            ]}></span>

                            {if HelperTask.user_verified?(user), do: "Terverifikasi", else: "Belum Verifikasi"}
                          </span>
                        </td>

                        <td class="px-4 py-3">
                          <div class="flex items-center justify-center gap-1.5">

                            <button
                              type="button"
                              phx-click="detail-user"
                              phx-value-id={user.id}
                              title="Detail pengguna"
                              class="flex size-8 shrink-0 items-center justify-center rounded-md border border-blue-200 bg-blue-50 text-blue-600 transition hover:bg-blue-100 dark:border-blue-900 dark:bg-blue-950 dark:text-blue-400 dark:hover:bg-blue-900"
                            >
                              <.icon name="hero-eye" class="size-4"/>
                            </button>

                            <button
                              type="button"
                              phx-click="edit-user"
                              phx-value-id={user.id}
                              title="Edit pengguna"
                              class="flex size-8 shrink-0 items-center justify-center rounded-md border border-amber-200 bg-amber-50 text-amber-600 transition hover:bg-amber-100 dark:border-amber-900 dark:bg-amber-950 dark:text-amber-400 dark:hover:bg-amber-900"
                            >
                              <.icon name="hero-pencil-square" class="size-4"/>
                            </button>

                            <button
                              type="button"
                              phx-click="confirm-delete-user"
                              phx-value-id={user.id}
                              title="Hapus pengguna"
                              class="flex size-8 shrink-0 items-center justify-center rounded-md border border-red-200 bg-red-50 text-red-600 transition hover:bg-red-100 dark:border-red-900 dark:bg-red-950 dark:text-red-400 dark:hover:bg-red-900"
                            >
                              <.icon name="hero-trash" class="size-4"/>
                            </button>

                          </div>
                        </td>

                      </tr>

                    <% end %>

                  <% end %>

                </tbody>
              </table>
            </div>

            <div class="flex w-full shrink-0 flex-col gap-3 border-t border-gray-200 bg-white p-3 dark:border-gray-800 dark:bg-gray-900 sm:flex-row sm:items-center sm:justify-between">

              <p class="text-xs text-gray-500 dark:text-gray-400">
                Menampilkan
                <span class="font-semibold text-gray-800 dark:text-white">
                  <%= if @count_users == 0 do %>
                    0
                  <% else %>
                    {(@page - 1) * @per_page + 1}
                  <% end %>
                  - {min(@per_page * @page, @count_users)}
                </span>
                dari
                <span class="font-semibold text-gray-800 dark:text-white">
                  {@count_users}
                </span>
                pengguna
              </p>

              <div class="flex items-center gap-1.5">

                <button
                  type="button"
                  phx-click="change-page"
                  phx-value-page={@page - 1}
                  disabled={@page <= 1}
                  class="flex size-8 items-center justify-center rounded-md border border-gray-200 text-gray-500 hover:bg-gray-100 disabled:cursor-not-allowed disabled:opacity-30 dark:border-gray-700 dark:text-gray-300 dark:hover:bg-gray-800"
                >
                  <.icon name="hero-chevron-left" class="size-4"/>
                </button>

                <%= for page <- HelperTask.pagination_pages(@page, @count_pages) do %>
                  <button
                    type="button"
                    phx-click="change-page"
                    phx-value-page={page}
                    class={[
                      "flex size-8 items-center justify-center rounded-md border text-xs font-medium",
                      if(page == @page,
                        do: "border-blue-600 bg-blue-600 text-white",
                        else: "border-gray-200 bg-white text-gray-600 hover:bg-gray-100 dark:border-gray-700 dark:bg-gray-900 dark:text-gray-300 dark:hover:bg-gray-800"
                      )
                    ]}
                  >
                    {page}
                  </button>
                <% end %>

                <button
                  type="button"
                  phx-click="change-page"
                  phx-value-page={@page + 1}
                  disabled={@page >= @count_pages || @count_pages == 0}
                  class="flex size-8 items-center justify-center rounded-md border border-gray-200 text-gray-500 hover:bg-gray-100 disabled:cursor-not-allowed disabled:opacity-30 dark:border-gray-700 dark:text-gray-300 dark:hover:bg-gray-800"
                >
                  <.icon name="hero-chevron-right" class="size-4"/>
                </button>

              </div>
            </div>

          </div>
        </main>
      </div>
    </div>

    <Layouts.flash_group flash={@flash}/>
    <Layouts.modal_edit_user show_edit_user={@show_edit_user} selected_user={@selected_user} edit_role={@edit_role}/>
    <Layouts.modal_delete_user show_delete_user={@show_delete_user} selected_user={@selected_user} />
    <Layouts.modal_create_user show_create_user={@show_create_user} selected_role={@selected_role} selected_profile_type={@selected_profile_type} create_user_form={@create_user_form}
    categories={@categories}/>
     <Layouts.modal_delete show_modal_delete={@show_modal_delete} />
    """
  end
end

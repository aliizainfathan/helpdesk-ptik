defmodule HelpdeskPtikWeb.Live.Admin.Category do
   use HelpdeskPtikWeb, :live_view

  alias HelpdeskPtik.Accounts
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtikWeb.Layouts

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

        categories = Helpdesk.list_categories_with_details()
        statistics = Helpdesk.get_category_statistics()
        all_notifications_user = Helpdesk.get_all_notification_by_user(current_user.id)
        notification_user = Helpdesk.get_notifications_by_user(current_user.id)
        {:ok,
         socket
         |> assign(:current_path, "/admin/categories")
         |> assign(:current_user, current_user)
         |> assign(:categories, [])
         |> assign(:total_technicians, 0)
         |> assign(:total_tickets, 0)
         |> assign(:show_category_modal, false)
         |> assign(:show_delete_modal, false)
         |> assign(:selected_category, nil)
         |> assign(:notifications, notification_user)
         |> assign(:all_notifications_user, all_notifications_user)
         |> assign(:show_notifications, false)
         |> assign(:show_all_notifications, false)
         |> assign(:sidebar_collapsed, false)
         |> assign(:mobile_sidebar_open, false)
         |> assign(:show_profile, false)
         |> assign(:categories, categories)
         |> assign(:total_technicians, statistics.total_technicians)
         |> assign(:total_tickets, statistics.total_tickets)
         |> assign(:category_form, to_form(%{"name" => "", "description" => ""}, as: :category))
         |> assign(:available_technicians, Helpdesk.list_technicians())
         |> assign(:selected_technician_ids, [])
         |> assign(:show_modal_delete, false)
        }
    end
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
  def handle_event("validate-category", %{"category" => params}, socket) do
    {:noreply,
    assign(
      socket,
      :category_form,
      to_form(params, as: :category)
    )}
  end

  @impl true
  def handle_event("new-category", _, socket) do
    {:noreply,
    socket
    |> assign(:selected_category, nil)
    |> assign(:selected_technician_ids, [])
    |> assign(
      :category_form,
      to_form(
        %{"name" => "", "description" => ""},
        as: :category
      )
    )
    |> assign(:show_category_modal, true)}
  end

  @impl true
  def handle_event("edit-category", %{"id" => id}, socket) do
    category_id = String.to_integer(id)

    category = Helpdesk.get_category_ticket(category_id)

    technician_ids =
        Helpdesk.list_category_technician_ids(category_id)
        |> Enum.map(&to_string/1)

    {:noreply,
    socket
    |> assign(:selected_category, category)
    |> assign(:selected_technician_ids, technician_ids)
    |> assign(:show_category_modal, true)
    |> assign(
      :category_form,
      to_form(
        %{
          "name" => category.name,
          "description" => category.description || ""
        },
        as: :category
      )
    )
    }
  end

  def handle_event("save-category", %{"category" => params}, socket) do
    category = socket.assigns.selected_category
    technician_ids = socket.assigns.selected_technician_ids

    case Helpdesk.save_category_with_technicians(
          category,
          params,
          technician_ids
        ) do
      {:ok, _saved_category} ->
        categories = Helpdesk.list_categories_with_details()

        {:noreply,
        socket
        |> assign(:categories, categories)
        |> assign(:selected_category, nil)
        |> assign(:show_category_modal, false)
        |> put_flash(:info, "Kategori berhasil disimpan.")}

      {:error, reason} ->
        message =
          case reason do
            :invalid_technician -> "Terdapat teknisi yang tidak valid."
            :invalid_technician_ids -> "ID teknisi tidak valid."
            _ -> "Gagal menyimpan kategori. Periksa kembali data yang dimasukkan."
          end

        {:noreply, put_flash(socket, :error, message)}
    end
  end

  @impl true
  def handle_event("close-modal-category", _, socket) do
    {:noreply,
    socket
    |> assign(:show_category_modal, false)
    |> assign(:show_delete_modal, false)
    |> assign(:selected_category, nil)
    |> assign(:selected_technician_ids, [])
    |> assign(
      :category_form,
      to_form(%{"name" => "", "description" => ""}, as: :category)
    )}
  end

  @impl true
  def handle_event("toggle-category-technician", %{"id" => id}, socket) do
    selected_ids = socket.assigns.selected_technician_ids

    updated_ids =
      if id in selected_ids do
        List.delete(selected_ids, id)
      else
        [id | selected_ids]
      end

    {:noreply, assign(socket, :selected_technician_ids, updated_ids)}
  end

  @impl true
  def handle_event("confirm-delete-category", %{"id" => id}, socket) do
    category = Helpdesk.get_category_ticket(String.to_integer(id))

    {:noreply,
    socket
    |> assign(:selected_category, category)
    |> assign(:show_delete_modal, true)}
  end

  @impl true
  def handle_event("delete-category", _, socket) do
    category = socket.assigns.selected_category

    case Helpdesk.delete_category(category) do
      {:ok, _} ->
        categories = Helpdesk.list_categories_with_details()
        statistics = Helpdesk.get_category_statistics()

        {:noreply,
        socket
        |> assign(:categories, categories)
        |> assign(:total_technicians, statistics.total_technicians)
        |> assign(:total_tickets, statistics.total_tickets)
        |> assign(:selected_category, nil)
        |> assign(:show_delete_modal, false)
        |> put_flash(:info, "Kategori berhasil dihapus.")}

      {:error, _changeset} ->
        {:noreply,
        put_flash(socket, :error, "Gagal menghapus kategori.")}
    end
  end

  @impl true
  def handle_info({:notifications, notifications}, socket) do
    {:noreply,
      socket
      |> update(:notifications, fn notifications_info ->
        [notifications | notifications_info]
      end)
  }
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="flex min-h-screen bg-gray-50 font-poppins text-gray-900 dark:bg-gray-900 dark:text-white">

      <Layouts.sidebar_admin
        current_user={@current_user}
        current_path={@current_path}
        sidebar_collapsed={@sidebar_collapsed}
        mobile_sidebar_open={@mobile_sidebar_open}
      />

      <div class={[
        "flex min-h-screen min-w-0 flex-1 flex-col transition-[margin] duration-300",
        @sidebar_collapsed && "lg:ml-16",
        !@sidebar_collapsed && "lg:ml-60"
      ]}>

        <Layouts.navbar
          title="Manajemen Kategori"
          description="Kelola kategori layanan dan teknisi pengampu Helpdesk."
          current_user={@current_user}
          notifications={@notifications}
          all_notifications_user={@all_notifications_user}
          show_notifications={@show_notifications}
          show_all_notifications={@show_all_notifications}
          show_profile={@show_profile}
          sidebar_collapsed={@sidebar_collapsed}
          mobile_sidebar_open={@mobile_sidebar_open}
        />

        <main class="min-w-0 flex-1 space-y-5 px-4 py-5 sm:px-6">

          <div class="flex flex-wrap items-center justify-between gap-4">
            <div>
              <h1 class="mt-2 text-xl font-bold text-gray-900 dark:text-white">
                Manajemen Kategori
              </h1>

              <p class="mt-1 text-sm text-gray-500 dark:text-gray-400">
                Kelola kategori layanan dan pembagian keahlian teknisi.
              </p>
            </div>

            <button
              type="button"
              phx-click="new-category"
              class="inline-flex h-10 items-center gap-2 rounded-lg bg-blue-600 px-4 text-sm font-medium text-white shadow-sm transition hover:bg-blue-700"
            >
              <.icon name="hero-plus" class="size-4"/>
              Tambah Kategori
            </button>
          </div>

          <div class="grid grid-cols-1 gap-4 sm:grid-cols-3">

            <div class="rounded-xl border border-gray-200 bg-white p-5 shadow-sm dark:border-gray-800 dark:bg-gray-950">
              <div class="flex items-center justify-between">
                <p class="text-sm text-gray-500">
                  Total Kategori
                </p>

                <div class="flex size-10 items-center justify-center rounded-lg bg-blue-50 text-blue-600 dark:bg-blue-950 dark:text-blue-400">
                  <.icon name="hero-squares-2x2" class="size-5"/>
                </div>
              </div>

              <p class="mt-3 text-2xl font-bold text-gray-900 dark:text-white">
                {length(@categories)}
              </p>

              <p class="mt-1 text-xs text-gray-400">
                Kategori layanan terdaftar
              </p>
            </div>

            <div class="rounded-xl border border-gray-200 bg-white p-5 shadow-sm dark:border-gray-800 dark:bg-gray-950">
              <div class="flex items-center justify-between">
                <p class="text-sm text-gray-500">
                  Teknisi Pengampu
                </p>

                <div class="flex size-10 items-center justify-center rounded-lg bg-purple-50 text-purple-600 dark:bg-purple-950 dark:text-purple-400">
                  <.icon name="hero-users" class="size-5"/>
                </div>
              </div>

              <p class="mt-3 text-2xl font-bold text-gray-900 dark:text-white">
                {@total_technicians}
              </p>

              <p class="mt-1 text-xs text-gray-400">
                Teknisi dengan keahlian terdaftar
              </p>
            </div>

            <div class="rounded-xl border border-gray-200 bg-white p-5 shadow-sm dark:border-gray-800 dark:bg-gray-950">
              <div class="flex items-center justify-between">
                <p class="text-sm text-gray-500">
                  Total Tiket
                </p>

                <div class="flex size-10 items-center justify-center rounded-lg bg-green-50 text-green-600 dark:bg-green-950 dark:text-green-400">
                  <.icon name="hero-ticket" class="size-5"/>
                </div>
              </div>

              <p class="mt-3 text-2xl font-bold text-gray-900 dark:text-white">
                {@total_tickets}
              </p>

              <p class="mt-1 text-xs text-gray-400">
                Tiket dari seluruh kategori
              </p>
            </div>

          </div>

          <div class="space-y-4">

            <div class="flex flex-wrap items-center justify-between gap-3">
              <div>
                <h2 class="text-base font-semibold text-gray-900 dark:text-white">
                  Daftar Kategori Layanan
                </h2>

                <p class="mt-1 text-xs text-gray-500">
                  Pilih kategori untuk mengelola informasi dan teknisi pengampu.
                </p>
              </div>

              <span class="rounded-lg bg-blue-50 px-3 py-1.5 text-xs font-semibold text-blue-600 dark:bg-blue-950 dark:text-blue-400">
                {length(@categories)} Kategori
              </span>
            </div>

            <div class="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-3">

              <%= for item <- @categories do %>

                <div class="group flex flex-col rounded-xl border border-gray-200 bg-white p-5 shadow-sm transition duration-200 hover:-translate-y-0.5 hover:border-blue-300 hover:shadow-md dark:border-gray-800 dark:bg-gray-950 dark:hover:border-blue-800">
                  <div class="flex items-center justify-between">

                    <div class="flex size-11 items-center justify-center rounded-xl bg-blue-50 text-blue-600 dark:bg-blue-950 dark:text-blue-400">
                     <%= case item.category.name do %>
                          <% "Hardware" -> %>
                              <iconify-icon icon="tabler:device-desktop" class="text-xl"></iconify-icon>

                            <% "Software" -> %>
                            <.icon name="hero-code-bracket-square" class="size-5"/>

                            <% "Network" -> %>
                              <iconify-icon icon="tabler:wifi" class="text-xl"></iconify-icon>

                            <% "SIAKAD" -> %>
                              <.icon name="hero-document-chart-bar" class="size-5" />

                            <% _ -> %>
                              <.icon name="hero-user-circle" class="size-5" />
                        <% end %>
                    </div>

                    <span class="rounded-lg bg-gray-100 px-2.5 py-1 text-xs font-semibold text-gray-600 dark:bg-gray-800 dark:text-gray-300">
                      {item.ticket_count} Tiket
                    </span>

                  </div>

                  <div class="mt-4">
                    <h3 class="text-base font-semibold text-gray-900 dark:text-white">
                      {item.category.name}
                    </h3>

                    <p class="mt-1 min-h-10 text-xs leading-relaxed text-gray-500 dark:text-gray-400">
                      {item.category.description || "Belum ada deskripsi kategori."}
                    </p>
                  </div>

                  <div class="my-4 border-t border-gray-100 dark:border-gray-800"></div>

                  <div class="flex-1">

                    <div class="mb-3 flex items-center justify-between">
                      <div class="flex items-center gap-2">
                        <.icon name="hero-users" class="size-4 text-gray-400"/>

                        <span class="text-xs font-semibold text-gray-700 dark:text-gray-300">
                          Teknisi Pengampu
                        </span>
                      </div>

                      <span class="text-xs text-gray-400">
                        {length(item.technicians)} Teknisi
                      </span>
                    </div>

                    <%= if item.technicians == [] do %>

                      <div class="flex items-center gap-2 rounded-lg border border-dashed border-gray-200 bg-gray-50 p-3 dark:border-gray-800 dark:bg-gray-900">
                        <.icon name="hero-user-minus" class="size-4 text-gray-400"/>

                        <p class="text-xs text-gray-400">
                          Belum ada teknisi pengampu.
                        </p>
                      </div>

                    <% else %>

                      <div class="flex flex-wrap gap-2">
                        <%= for technician <- Enum.take(item.technicians, 3) do %>

                          <span class="inline-flex items-center gap-1.5 rounded-full bg-blue-50 px-2.5 py-1.5 text-xs font-medium text-blue-700 dark:bg-blue-950 dark:text-blue-300">
                            <.icon name="hero-user-circle" class="size-3.5"/>
                            {technician.technician_name}
                          </span>

                        <% end %>

                        <%= if length(item.technicians) > 3 do %>
                          <span class="rounded-full bg-gray-100 px-2.5 py-1.5 text-xs font-medium text-gray-600 dark:bg-gray-800 dark:text-gray-300">
                            +{length(item.technicians) - 3} lainnya
                          </span>
                        <% end %>
                      </div>

                    <% end %>

                  </div>

                  <div class="mt-5 flex items-center justify-between border-t border-gray-100 pt-4 dark:border-gray-800">

                    <span class="text-xs text-gray-400">
                      Kategori Layanan
                    </span>

                    <div class="flex items-center gap-2">

                      <button
                        type="button"
                        phx-click="edit-category"
                        phx-value-id={item.category.id}
                        title="Edit kategori"
                        class="flex items-center gap-1.5 rounded-lg border border-gray-200 px-3 py-2 text-xs font-medium text-gray-600 transition hover:border-blue-200 hover:bg-blue-50 hover:text-blue-600 dark:border-gray-700 dark:text-gray-300 dark:hover:border-blue-900 dark:hover:bg-blue-950"
                      >
                        <.icon name="hero-pencil-square" class="size-4"/>
                        Edit
                      </button>

                      <button
                        type="button"
                        phx-click="confirm-delete-category"
                        phx-value-id={item.category.id}
                        title="Hapus kategori"
                        class="flex size-9 items-center justify-center rounded-lg border border-gray-200 text-red-500 transition hover:border-red-200 hover:bg-red-50 dark:border-gray-700 dark:hover:border-red-900 dark:hover:bg-red-950"
                      >
                        <.icon name="hero-trash" class="size-4"/>
                      </button>

                    </div>
                  </div>

                </div>

              <% end %>

              <%= if @categories == [] do %>
                <div class="col-span-full flex flex-col items-center justify-center rounded-xl border border-dashed border-gray-300 bg-white py-16 dark:border-gray-700 dark:bg-gray-950">

                  <div class="flex size-14 items-center justify-center rounded-xl bg-gray-100 dark:bg-gray-900">
                    <.icon name="hero-folder-open" class="size-7 text-gray-400"/>
                  </div>

                  <p class="mt-3 text-sm font-semibold text-gray-700 dark:text-gray-200">
                    Belum Ada Kategori
                  </p>

                  <p class="mt-1 text-xs text-gray-400">
                    Tambahkan kategori layanan untuk mulai mengelola Helpdesk.
                  </p>

                  <button
                    type="button"
                    phx-click="new-category"
                    class="mt-4 flex items-center gap-2 rounded-lg bg-blue-600 px-4 py-2 text-xs font-medium text-white hover:bg-blue-700"
                  >
                    <.icon name="hero-plus" class="size-4"/>
                    Tambah Kategori
                  </button>

                </div>
              <% end %>

              <button
                type="button"
                phx-click="new-category"
                class="flex min-h-64 flex-col items-center justify-center rounded-xl border border-dashed border-gray-300 bg-gray-50/50 p-5 text-center transition hover:border-blue-400 hover:bg-blue-50/50 dark:border-gray-700 dark:bg-gray-950/50 dark:hover:bg-blue-950/20"
              >
                <div class="flex size-12 items-center justify-center rounded-full bg-blue-100 text-blue-600 dark:bg-blue-950 dark:text-blue-400">
                  <.icon name="hero-plus" class="size-6"/>
                </div>

                <p class="mt-3 text-sm font-semibold text-gray-700 dark:text-gray-200">
                  Tambah Kategori Baru
                </p>

                <p class="mt-1 max-w-48 text-xs leading-relaxed text-gray-400">
                  Tambahkan kategori layanan baru ke dalam sistem Helpdesk.
                </p>
              </button>

            </div>
          </div>

        </main>
      </div>
    </div>

    <Layouts.flash_group flash={@flash}/>
    <Layouts.modal_category
      selected_category={@selected_category}
      show_category_modal={@show_category_modal}
      category_form={@category_form}
      available_technicians={@available_technicians}
      selected_technician_ids={@selected_technician_ids} />
    <Layouts.modal_delete_category
      selected_category={@selected_category}
      show_delete_modal={@show_delete_modal} />

     <Layouts.modal_delete show_modal_delete={@show_modal_delete} />
    """
  end


end

defmodule HelpdeskPtik.Helpdesk do
  @moduledoc """
    The Helpdesk context.
  """
  import Ecto.Query
  alias HelpdeskPtikWeb.Helper.HelperTask
  alias HelpdeskPtik.EmailVerificationCodes
  alias HelpdeskPtik.RegistrationRequest
  alias HelpdeskPtik.TicketHistory
  alias HelpdeskPtik.Repo
  alias HelpdeskPtik.Accounts.User
  alias HelpdeskPtik.Helpdesk.Ticket
  alias HelpdeskPtik.Helpdesk.Category
  alias HelpdeskPtik.Helpdesk.TicketCounter
  alias HelpdeskPtik.Helpdesk.TechnicianSkill
  alias HelpdeskPtik.Helpdesk.TicketMessage
  alias HelpdeskPtik.Helpdesk.NotificationTicket
  alias HelpdeskPtik.Helpdesk.TicketAttachment
  alias HelpdeskPtik.Helpdesk.TicketSession
  alias HelpdeskPtik.Helpdesk.TicketFeedback
  alias HelpdeskPtik.Helpdesk.StudentProfile
  alias HelpdeskPtik.Helpdesk.StaffProfile
  alias HelpdeskPtikWeb.Presence


  def change_user_profile(user, attrs \\ %{}) do
    User.profile_changeset(user, attrs)
  end

  def update_user_profile_admin(user, attrs) do
    user
    |> User.profile_changeset(attrs)
    |> Repo.update()
  end

  def list_users_by_role(role) do
    Repo.all(
      from u in User,
        where: u.role == ^role
    )
  end

  def get_user_with_profiles(user_id) do
    User
    |> Repo.get(user_id)
    |> case do
      nil ->
        nil

      user ->
        Repo.preload(user, [:student_profile, :staff_profile])
    end
  end

  def get_student_profile(user_id) do
    Repo.one(
      from sp in StudentProfile,
      where: sp.user_id == ^user_id,
      preload: [:user],
      select: sp
    )
  end

  def list_technicians do
    Repo.all(
      from u in User,
        where: u.role == "technician",
        order_by: [asc: u.name],
        select: %{
          id: u.id,
          name: u.name,
          email: u.email
        }
    )
  end

  def get_technician_profile(technician_id) do
    from(u in User,
    preload: [:staff_profile],
      where: u.id == ^technician_id)
      |> Repo.one()
  end

  def list_users_with_profiles do
    Repo.all(
      from u in User,
        order_by: [desc: u.inserted_at],
        preload: [:student_profile, :staff_profile],
        where: u.role != "admin"
    )
  end

  def update_user(user, attrs) do
    user
    |> User.profile_changeset(attrs)
    |> Repo.update()
  end

  def update_student_profile_admin(%StudentProfile{} = student_profile, attrs) do
    student_profile
      |> StudentProfile.changeset(attrs)
      |> Repo.update()
  end

   def update_staff_profile_admin(%StaffProfile{} = staff_profile, attrs) do
    staff_profile
      |> StaffProfile.changeset(attrs)
      |> Repo.update()
  end

  def insert_student_profile(attrs) do
    %StudentProfile{}
      |> StudentProfile.changeset(attrs)
      |> Repo.insert()
  end

  def insert_staff_profile(attrs) do
    %StaffProfile{}
      |> StaffProfile.changeset(attrs)
      |> Repo.insert()
  end

  def insert_profile_user(user_id, attrs, profile) do
    attrs = Map.put(attrs, "user_id", user_id)

    if profile == "student" do
      insert_student_profile(attrs)
    else
      insert_staff_profile(attrs)
    end
  end

  def list_categories do
    Repo.all(
      from c in Category,
        order_by: [asc: c.name]
    )
  end


  def update_category_technicians(category_id, technician_ids) do
    technician_ids =
      technician_ids
      |> Enum.map(&to_string/1)
      |> Enum.uniq()
      |> Enum.map(&String.to_integer/1)

    Repo.transaction(fn ->
      existing_ids =
        Repo.all(
          from ts in TechnicianSkill,
            where: ts.skill_id == ^category_id,
            select: ts.technician_id
        )

      remove_ids = existing_ids -- technician_ids
      add_ids = technician_ids -- existing_ids

      if remove_ids != [] do
        Repo.delete_all(
          from ts in TechnicianSkill,
            where: ts.skill_id == ^category_id,
            where: ts.technician_id in ^remove_ids
        )
      end

      Enum.each(add_ids, fn technician_id ->
        Repo.insert!(%TechnicianSkill{
          technician_id: technician_id,
          skill_id: category_id
        })
      end)

      :ok
    end)
  end

  def list_categories_with_details do
    categories =
      Repo.all(
        from c in Category,
          left_join: t in assoc(c, :tickets),
          group_by: c.id,
          order_by: [asc: c.name],
          select: %{
            category: c,
            ticket_count: count(t.id)
          }
      )

    Enum.map(categories, fn item ->
      technicians =
        Repo.all(
          from ts in TechnicianSkill,
            join: u in User,
            on: u.id == ts.technician_id,
            where: ts.skill_id == ^item.category.id,
            where: u.role == "technician",
            order_by: [asc: u.name],
            select: %{
              technician_id: u.id,
              technician_name: u.name,
              technician_email: u.email
            }
        )

      Map.put(item, :technicians, technicians)
    end)
  end

  def get_category_statistics do
    total_technicians =
      Repo.one(
        from u in User,
          where: u.role == "technician",
          select: count(u.id)
      )

    total_tickets =
      Repo.one(
        from t in HelpdeskPtik.Helpdesk.Ticket,
          select: count(t.id)
      )

    %{
      total_technicians: total_technicians,
      total_tickets: total_tickets
    }
  end


 def insert_technician_skill(attrs) do
  %TechnicianSkill{}
  |> TechnicianSkill.changeset(attrs)
  |> Repo.insert()
  end

  def insert_technician_skills(technician_id, skill_ids) do
    Enum.reduce_while(skill_ids, {:ok, []}, fn skill_id, {:ok, acc} ->
      attrs = %{
        technician_id: technician_id,
        skill_id: skill_id
      }

      case insert_technician_skill(attrs) do
        {:ok, technician_skill} ->
          {:cont, {:ok, [technician_skill | acc]}}

        {:error, changeset} ->
          {:halt, {:error, changeset}}
      end
    end)
  end

  def get_category_technician(technician_id) do
    from(u in User,
      join: ts in TechnicianSkill,
      on: ts.technician_id == u.id,
      join: c in Category,
      on: c.id == ts.skill_id,
      where: ts.technician_id == ^technician_id,
      select: %{
        name_technician: u.name,
        role: u.role,
        category_name: c.name,
        description: c.description
      }
    )
    |> Repo.all()
  end

  def get_ticket_new(user_id) do
    from(t in Ticket,
    join: c in Category,
    on: c.id == t.category_id,
    join: u in User,
    on: u.id == t.user_id,
    join: tech in User,
    on: tech.id == t.technician_id,
    limit: 3,
    order_by: [desc: t.inserted_at],
    where:
        t.user_id == ^user_id,
    select: %{
      id: t.id,
      ticket_number: t.ticket_number,
      title: t.title,
      description: t.description,
      status: t.status,
      priority: t.priority,
      category_name: c.name,
      role_user: u.role,
      name_user: u.name,
      technician_id: t.technician_id,
      user_id: t.user_id,
      created_at: t.inserted_at,
      category_id: t.category_id,
      inserted_at: t.inserted_at,
      updated_at: t.updated_at,
      name_technician: tech.name,
      email_user: u.email,
      resolution_summary: t.resolution_summary
    }
  )
  |> Repo.all()
  end

  def list_category_technician_ids(category_id) do
    Repo.all(
        from ts in TechnicianSkill,
          where: ts.skill_id == ^category_id,
          select: ts.technician_id
      )
      |> Enum.map(&to_string/1)
  end

  def save_category_with_technicians(category, attrs, technician_ids) do
    with {:ok, technician_ids} <- normalize_technician_ids(technician_ids) do
      Repo.transaction(fn ->
        valid_ids =
          Repo.all(
            from u in User,
              where:
                u.id in ^technician_ids and
                  u.role == "technician",
              select: u.id
          )

        if length(valid_ids) != length(technician_ids) do
          Repo.rollback(:invalid_technician)
        end
        saved_category =
          case category do
            nil ->
              case %Category{}
                  |> Category.changeset(attrs)
                  |> Repo.insert() do
                {:ok, result} -> result
                {:error, changeset} -> Repo.rollback(changeset)
              end

            %Category{} = existing_category ->
              case existing_category
                  |> Category.changeset(attrs)
                  |> Repo.update() do
                {:ok, result} -> result
                {:error, changeset} -> Repo.rollback(changeset)
              end
          end

        existing_ids =
          Repo.all(
            from ts in TechnicianSkill,
              where: ts.skill_id == ^saved_category.id,
              select: ts.technician_id
          )

        remove_ids = Enum.reject(existing_ids, &(&1 in technician_ids))
        add_ids = Enum.filter(technician_ids, &(&1 not in existing_ids))

        if remove_ids != [] do
          Repo.delete_all(
            from ts in TechnicianSkill,
              where:
                ts.skill_id == ^saved_category.id and
                  ts.technician_id in ^remove_ids
          )
        end

        Enum.each(add_ids, fn technician_id ->
          case %TechnicianSkill{}
              |> TechnicianSkill.changeset(%{
                technician_id: technician_id,
                skill_id: saved_category.id
              })
              |> Repo.insert() do
            {:ok, _} -> :ok
            {:error, changeset} -> Repo.rollback(changeset)
          end
        end)

        saved_category
      end)
    end
  end

  def delete_category(category) do
    Repo.transaction(fn ->
      Repo.delete_all(
        from ts in TechnicianSkill,
          where: ts.skill_id == ^category.id
      )

      Repo.delete_all(
        from t in Ticket,
          where: t.category_id == ^category.id
      )

      case Repo.delete(category) do
        {:ok, _} -> :ok
        {:error, changeset} -> Repo.rollback(changeset)
      end
    end)
  end

  defp normalize_technician_ids(ids) when is_list(ids) do
    result =
      Enum.reduce_while(ids, {:ok, []}, fn id, {:ok, acc} ->
        case id do
          value when is_integer(value) and value > 0 ->
            {:cont, {:ok, [value | acc]}}

          value when is_binary(value) ->
            case Integer.parse(value) do
              {number, ""} when number > 0 ->
                {:cont, {:ok, [number | acc]}}

              _ ->
                {:halt, {:error, :invalid_technician_ids}}
            end

          _ ->
            {:halt, {:error, :invalid_technician_ids}}
        end
      end)

    case result do
      {:ok, normalized} ->
        {:ok, Enum.uniq(normalized)}

      error ->
        error
    end
  end

  defp normalize_technician_ids(_), do: {:error, :invalid_technician_ids}

  def get_technicians_by_category(category_id) do
    from(ts in TechnicianSkill,
      join: u in User,
      on: ts.technician_id == u.id,
      where:
        ts.skill_id == ^category_id and
          u.role == "technician",
      order_by: [asc: u.name],
      select: %{
        technician_id: u.id,
        technician_name: u.name,
        technician_email: u.email
      }
    )
    |> Repo.all()
  end

  def list_tickets_user(user_id) do
    from(t in Ticket,
      join: c in Category,
      on: c.id == t.category_id,
      join: tech in User,
      on: tech.id == t.technician_id,
      where: t.user_id == ^user_id and is_nil(t.user_archive_at) and is_nil(t.user_cancelled_at),
      order_by: [
        desc: fragment("CASE WHEN ? = true THEN 1 ELSE 0 END", t.user_pin_condition),
        asc: fragment("CASE WHEN ? IS NULL THEN 0 ELSE 1 END", t.read_at),
        desc: t.inserted_at
      ],
      select: %{
        id: t.id,
        ticket_number: t.ticket_number,
        title: t.title,
        description: t.description,
        status: t.status,
        priority: t.priority,
        category_name: c.name,
        category_id: c.id,
        inserted_at: t.inserted_at,
        pin_condition: t.pin_condition,
        resolution_summary: t.resolution_summary,
        name_technician: tech.name,
        user_pin_condition: t.user_pin_condition,
        user_cancelled_at: t.user_cancelled_at,
        user_deleted_at: t.user_deleted_at,
        technician_deleted_at: t.technician_deleted_at
      }
      )
      |> Repo.all()
  end

  def list_ticket_technician(technician_id) do
    from(t in Ticket,
    join: c in Category,
    on: c.id == t.category_id,
    where: t.technician_id == ^technician_id and is_nil(t.archive_at)  and is_nil(t.user_cancelled_at),
    order_by: [
      desc: fragment("CASE WHEN ? = true THEN 1 ELSE 0 END", t.pin_condition),
      asc: fragment("CASE WHEN ? IS NULL THEN 0 ELSE 1 END", t.read_at),
      desc: t.inserted_at
    ],
    select: %{
      id: t.id,
      ticket_number: t.ticket_number,
      title: t.title,
      description: t.description,
      status: t.status,
      priority: t.priority,
      category_name: c.name,
      category_id: c.id,
      inserted_at: t.inserted_at,
      read_at: t.read_at,
      pin_condition: t.pin_condition,
      resolution_summary: t.resolution_summary,
      user_cancelled_at: t.user_cancelled_at,
      user_deleted_at: t.user_deleted_at,
      technician_deleted_at: t.technician_deleted_at
    })
    |> Repo.all()
  end

  def get_all_ticket do
    from(t in Ticket,
      join: c in Category,
      on: c.id == t.category_id,
       where: is_nil(t.archive_at)  and is_nil(t.user_cancelled_at),
      select: %{
        id: t.id,
        ticket_number: t.ticket_number,
        title: t.title,
        description: t.description,
        status: t.status,
        user_id: t.user_id,
        category_name: c.name,
        inserted_at: t.inserted_at,
        read_at: t.read_at,
        archive_at: t.archive_at,
        priority: t.priority,
        pin_condition: t.pin_condition,
        resolution_summary: t.resolution_summary,
        user_cancelled_at: t.user_cancelled_at,
        user_deleted_at: t.user_deleted_at,
        technician_deleted_at: t.technician_deleted_at
      })
     |> Repo.all()
  end

  def all_ticket_archive(technician_id) do
   from(t in Ticket,
    join: c in Category,
    on: c.id == t.category_id,
    where: t.technician_id == ^technician_id and not is_nil(t.archive_at) and is_nil(t.user_deleted_at),
    select: %{
      id: t.id,
      ticket_number: t.ticket_number,
      title: t.title,
      description: t.description,
      status: t.status,
      priority: t.priority,
      user_id: t.user_id,
      category_name: c.name,
      created_at: t.inserted_at,
      read_at: t.read_at,
      archive_at: t.archive_at,
      pin_condition: t.pin_condition,
      resolution_summary: t.resolution_summary,
      inseted_at: t.inserted_at,
      updated_at: t.updated_at
    })
    |> Repo.all()
  end

  def all_ticket_archive_user(user_id) do
   from(t in Ticket,
    join: c in Category,
    on: c.id == t.category_id,
    join: tech in User,
    on: tech.id == t.technician_id,
    where: t.user_id == ^user_id and not is_nil(t.user_archive_at) and is_nil(t.user_deleted_at),
    select: %{
      id: t.id,
      ticket_number: t.ticket_number,
      title: t.title,
      description: t.description,
      status: t.status,
      priority: t.priority,
      user_id: t.user_id,
      category_name: c.name,
      created_at: t.inserted_at,
      read_at: t.read_at,
      user_archive_at: t.user_archive_at,
      pin_condition: t.pin_condition,
      user_pin_condition: t.user_pin_condition,
      resolution_summary: t.resolution_summary,
      technician_id: t.technician_id,
      technician_name: tech.name,
      technician_role: tech.role,
      inserted_at: t.inserted_at,
      updated_at: t.updated_at
    })
    |> Repo.all()
  end

  def get_user_ticket(ticket_id) do
    from(t in Ticket, join: u in User,
    on: u.id == t.user_id,
    where: t.id == ^ticket_id,
    select: %{
      id: u.id,
      name: u.name,
      role: u.role})
      |> Repo.one()
  end

  def get_technician_ticket(ticket_id) do
    from(t in Ticket, join: u in User,
    on: u.id == t.technician_id,
    where: t.id == ^ticket_id,
    select: %{
      id: u.id,
      name: u.name,
      role: u.role})
      |> Repo.one()
  end

  def get_ticket_for_user_record(ticket_id, user_id) do
    from(t in Ticket,
      where: t.id == ^ticket_id and t.user_id == ^user_id
    )
    |> Repo.one()
  end

  def get_ticket_for_technician_record(ticket_id, technician_id) do
    from(t in Ticket,
      where: t.id == ^ticket_id and t.technician_id == ^technician_id
    )
    |> Repo.one()
  end


def get_ticket_for_technician(ticket_id, technician_id) do
  from(t in Ticket,
    join: c in Category,
    on: c.id == t.category_id,
    join: u in User,
    on: u.id == t.technician_id,
    join: us in User,
    on: t.user_id == us.id,
    where:
      t.id == ^ticket_id and
        t.technician_id == ^technician_id,
    select: %{
      id: t.id,
      ticket_number: t.ticket_number,
      title: t.title,
      description: t.description,
      status: t.status,
      priority: t.priority,
      category_name: c.name,
      role_user: us.role,
      name_technician: u.name,
      technician_id: t.technician_id,
      user_id: t.user_id,
      created_at: t.inserted_at,
      category_id: t.category_id,
      inserted_at: t.inserted_at,
      updated_at: t.updated_at,
      name_user: us.name,
      email_user: us.email,
      pin_condition: t.pin_condition,
      resolution_summary: t.resolution_summary,
      user_cancelled_at: t.user_cancelled_at,
      user_deleted_at: t.user_deleted_at,
      technician_deleted_at: t.technician_deleted_at
    }
  )
  |> Repo.one()
  end


  def get_ticket_for_user(ticket_id, user_id) do
    from(t in Ticket,
    join: c in Category,
    on: c.id == t.category_id,
    join: u in User,
    on: u.id == t.user_id,
    join: tech in User,
    on: tech.id == t.technician_id,
    where:
      t.id == ^ticket_id and
        t.user_id == ^user_id,
    select: %{
      id: t.id,
      ticket_number: t.ticket_number,
      title: t.title,
      description: t.description,
      status: t.status,
      priority: t.priority,
      category_name: c.name,
      role_user: u.role,
      name_user: u.name,
      technician_id: t.technician_id,
      user_id: t.user_id,
      created_at: t.inserted_at,
      category_id: t.category_id,
      inserted_at: t.inserted_at,
      updated_at: t.updated_at,
      name_technician: tech.name,
      email_user: u.email,
      resolution_summary: t.resolution_summary,
      user_pin_condition: t.user_pin_condition,
      user_cancelled_at: t.user_cancelled_at,
      user_deleted_at: t.user_deleted_at,
      technician_deleted_at: t.technician_deleted_at
    }
  )
  |> Repo.one()
  end

  def get_ticket_for_admin(ticket_id) do
    from(t in Ticket,
    join: c in Category,
    on: c.id == t.category_id,
    join: u in User,
    on: u.id == t.user_id,
    join: tech in User,
    on: tech.id == t.technician_id,
    where:
      t.id == ^ticket_id,
    select: %{
      id: t.id,
      ticket_number: t.ticket_number,
      title: t.title,
      description: t.description,
      status: t.status,
      priority: t.priority,
      category_name: c.name,
      role_user: u.role,
      name_user: u.name,
      technician_id: t.technician_id,
      user_id: t.user_id,
      created_at: t.inserted_at,
      category_id: t.category_id,
      inserted_at: t.inserted_at,
      updated_at: t.updated_at,
      name_technician: tech.name,
      email_user: u.email,
      first_response_at: t.first_response_at,
      resolved_at: t.resolved_at,
      resolution_summary: t.resolution_summary,
      user_pin_condition: t.user_pin_condition,
      user_cancelled_at: t.user_cancelled_at,
      user_deleted_at: t.user_deleted_at,
      technician_deleted_at: t.technician_deleted_at
    }
  )
  |> Repo.one()
  end

  def get_ticket_for_admin_by_id(id) do
    Repo.get(Ticket, id)
  end

  def get_user(id) do
    user = Repo.get!(User, id)
    user
  end

  def get_all_users() do
    from(u in User,
      where: u.role not in ["technician", "admin"]
    )
    |> Repo.all()
  end

  def create_ticket(attrs) do
    today = Date.utc_today()

    Repo.transaction(fn ->
      %TicketCounter{date: today, last_number: 0}
      |> Repo.insert!(on_conflict: :nothing, conflict_target: [:date])

      counter =
        Repo.one(
          from c in TicketCounter,
            where: c.date == ^today,
            lock: "FOR UPDATE"
        )

        next_number = counter.last_number + 1

        counter
        |> TicketCounter.changeset(%{
          last_number: next_number
        })
        |> Repo.update!()

        ticket_number =
          "TKT-#{Date.to_iso8601(today) |> String.replace("-", "")}-#{String.pad_leading("#{next_number}", 3, "0")}"

        time_now = DateTime.utc_now() |> DateTime.truncate(:second)
        {response_second, resolution_second} = HelperTask.sla_targets(Map.get(attrs, "priority"))

        attrs =
          attrs
            |> Map.put("ticket_number", ticket_number)
            |> Map.put("status", "open")
            |> Map.put("response_due_at", DateTime.add(time_now, response_second, :second))
            |> Map.put("resolution_due_at", DateTime.add(time_now, resolution_second, :second))

        ticket =
          %Ticket{}
          |> Ticket.changeset(attrs)
          |> Repo.insert!()

        data_log_ticket = %{action: "system",
          title: "Create Ticket",
          label: "ticket",
          user_id: ticket.user_id,
          description: "Create ticket #{ticket_number}"}

        case add_history_ticket(ticket.id, data_log_ticket) do
          {:ok, _history_ticket} -> ticket
          {:error, changeset} -> Repo.rollback(changeset)
        end
      end)
  end

  def update_ticket(%Ticket{} = ticket, attrs) do
    ticket
    |> Ticket.changeset(attrs)
    |> Repo.update()
  end

  def update_status_ticket(ticket_id, status, user_id) do
    Repo.transaction(fn ->
      ticket = Repo.get!(Ticket, ticket_id)
      old_status = ticket.status
      time_now = DateTime.utc_now() |> DateTime.truncate(:second)

      time_attrs =
        cond do
          is_nil(ticket.first_response_at) and status == "on_progress" ->
            %{first_response_at: time_now}
          is_nil(ticket.resolved_at) and status == "done" ->
            %{resolved_at: time_now}
          true -> %{}
        end

      updated_ticket =
        case ticket
            |> Ticket.changeset(Map.merge(%{status: status}, time_attrs))
            |> Repo.update() do
          {:ok, updated_ticket} ->
            updated_ticket

          {:error, changeset} ->
            Repo.rollback(changeset)
        end

      history_attrs = %{
        action: "technician",
        title: "Update Status Ticket",
        label: "status",
        user_id: user_id,
        description: "Update status ticket #{ticket.ticket_number}, #{old_status} ke #{status}"
      }

      history =
        case add_history_ticket(ticket_id, history_attrs) do
          {:ok, history} ->
            history

          {:error, changeset} ->
            Repo.rollback(changeset)
        end

      %{
        ticket: updated_ticket,
        history: history,
        old_status: old_status
      }
    end)
  end

  def delete_ticket(%Ticket{} = ticket) do
    Repo.delete(ticket)
  end

  def change_ticket(%Ticket{} = ticket, attrs \\ %{}) do
    Ticket.changeset(ticket, attrs)
  end

 def history_ticket_new(id) do
  from(th in TicketHistory,
    where: th.ticket_id == ^id,
    order_by: [desc: th.inserted_at],
    limit: 3
  )
  |> Repo.all()
  end

  def history_ticket(id) do
    from(th in TicketHistory,
      where: th.ticket_id == ^id,
      order_by: [desc: th.inserted_at]
    )
    |> Repo.all()
  end


  def list_ticket_messages(ticket_id) do
    from(m in TicketMessage,
      where: m.ticket_id == ^ticket_id,
      order_by: [asc: m.inserted_at],
      preload: [:user]
    )
    |> Repo.all()
  end

  def create_ticket_message(attrs) do
    %TicketMessage{}
    |> TicketMessage.changeset(attrs)
    |> Repo.insert()
  end


  def read_ticket_status(ticket_id) do
    ticket = Repo.get!(Ticket, ticket_id)

    ticket
      |> Ticket.changeset(%{read_at: DateTime.utc_now()})
      |> Repo.update()
  end

  def add_history_ticket(ticket_id, attrs) do
    attrs =
      attrs
      |> Map.put(:ticket_id, ticket_id)

    %TicketHistory{}
      |> TicketHistory.changeset(attrs)
      |> Repo.insert()
  end

  def insert_notifications(attrs, user_id) do
    attrs =
      attrs
        |> Map.put(:user_id, user_id)

    %NotificationTicket{}
      |> NotificationTicket.changeset(attrs)
      |> Repo.insert()
  end

  def get_notifications_by_user(user_id) do
    from(nt in NotificationTicket,
    where: nt.user_id == ^user_id,
    order_by: [desc: nt.inserted_at],
    limit: 3)
    |> Repo.all()
  end

  def get_all_notification_by_user(user_id) do
    from(nt in NotificationTicket,
    where: nt.user_id == ^user_id,
    order_by: [desc: nt.inserted_at])
      |> Repo.all()
  end

  def read_notification(ticket_id) do
    ticket = Repo.get!(NotificationTicket, ticket_id)

    if is_nil(ticket.read_at) do
      ticket
        |> NotificationTicket.changeset(%{read_at: DateTime.utc_now()})
        |> Repo.update()
    else
      {:ok, ticket}
    end
  end

  def delete_notification(id) do
    notification = Repo.get!(NotificationTicket, id)
    notification
      |> Repo.delete()
  end

  @spec get_category_ticket(any()) :: any()
  def get_category_ticket(id) do
    Repo.get(Category, id)
  end

  def filter_ticket(all_ticket, search) do
    search = String.downcase(search)

    Enum.filter(all_ticket, fn ticket ->
      String.contains?(
        String.downcase(ticket.ticket_number), search
      ) or
      String.contains?(
        String.downcase(ticket.title), search
      ) or
      String.contains?(
        String.downcase(ticket.description), search
      ) or
      String.contains?(
        String.downcase(get_technician_ticket(ticket.id).name), search
      )
    end)
  end

  def filter_ticket_search_user(all_ticket, search) do
    search = String.downcase(search)

    Enum.filter(all_ticket, fn ticket ->
      String.contains?(
        String.downcase(ticket.ticket_number), search
      ) or
      String.contains?(
        String.downcase(ticket.title), search
      )
    end)
  end

  def filter_registrations(all_registrations, search) do
    search = String.downcase(search)

    Enum.filter(all_registrations, fn registrations ->
      String.contains?(
        String.downcase(registrations.name), search
      ) or
      String.contains?(
        String.downcase(registrations.nim), search
      ) or
      String.contains?(
        String.downcase(registrations.email), search
      )
    end)
  end


  def filter_registrations_dropdown(registrations, status, date_range) do
    registrations
    |> filter_status_registrations(status)
    |> filter_date_registrations(date_range)
  end

  defp filter_status_registrations(registrations, ""), do: registrations
  defp filter_status_registrations(registrations, status) do
    Enum.filter(registrations, fn register ->
      String.downcase(register.status) == String.downcase(status)
    end)
  end

  def filter_ticket_dropdown(tickets, category, priority, date_range) do
    tickets
      |> filter_category(category)
      |> filter_priority(priority)
      |> filter_date(date_range)
  end

  defp filter_category(tickets, ""), do: tickets
  defp filter_category(tickets, category) do
    Enum.filter(tickets, fn ticket ->
      String.downcase(ticket.category_name) == String.downcase(category)
    end)
  end

  defp filter_priority(tickets, ""), do: tickets
  defp filter_priority(tickets, priority) do
    Enum.filter(tickets, fn ticket ->
      String.downcase(ticket.priority) == String.downcase(priority)
    end)
  end

  defp filter_date(tickets, date_range) when date_range in [nil, ""], do: tickets
  defp filter_date(tickets, date_range) do
    days = String.to_integer(date_range)

    now =
      DateTime.utc_now()
      |> DateTime.add(7 * 3600, :second)
      |> DateTime.to_date()

    Enum.filter(tickets, fn ticket ->
      created_at =
        case ticket.inserted_at do
          %DateTime{} = datetime ->
            datetime

          %NaiveDateTime{} = datetime ->
            DateTime.from_naive!(datetime, "Etc/UTC")
        end

      created_date =
        created_at
        |> DateTime.add(7 * 3600, :second)
        |> DateTime.to_date()

      case days do
        1 ->
          Date.compare(created_date, now) == :eq

        _ ->
          diff = Date.diff(now, created_date)
          diff >= 0 and diff < days
      end
    end)
  end


  defp filter_date_registrations(registrations, date_range) when date_range in [nil, ""], do: registrations
  defp filter_date_registrations(registrations, date_range) do
    days = String.to_integer(date_range)

    now =
      DateTime.utc_now()
      |> DateTime.add(7 * 3600, :second)
      |> DateTime.to_date()

    Enum.filter(registrations, fn register ->
      created_at =
        case register.inserted_at do
          %DateTime{} = datetime ->
            datetime

          %NaiveDateTime{} = datetime ->
            DateTime.from_naive!(datetime, "Etc/UTC")
        end

      created_date =
        created_at
        |> DateTime.add(7 * 3600, :second)
        |> DateTime.to_date()

      case days do
        1 ->
          Date.compare(created_date, now) == :eq

        _ ->
          diff = Date.diff(now, created_date)
          diff >= 0 and diff < days
      end
    end)
  end


  def restore_ticket_archived(ticket_id, current_user) do
    query =
      case current_user.role do
        "admin" ->
          Repo.get_by(Ticket, id: ticket_id)
        "technician" ->
          Repo.get_by(Ticket, id: ticket_id, technician_id: current_user.id)

          _ -> nil
      end

      case query do
        nil -> {:error, :not_authorized}
        %Ticket{archive_at: nil} -> {:error, :not_archived}
        ticket ->
          ticket
            |> Ticket.changeset(%{archive_at: nil})
            |> Repo.update()

      end
  end

  def add_data_archive(ticket_id, technician_id) do
    ticket = Repo.get_by(Ticket, id: ticket_id, technician_id: technician_id)
    case ticket do
      nil ->
      {:error, :not_authorized}

      ticket ->
        if is_nil(ticket.archive_at) do
          ticket
          |> Ticket.changeset(%{archive_at: DateTime.utc_now()})
          |> Repo.update()
        else
          {:ok, ticket}
        end
      end
  end

  def add_data_archive_user(ticket_id, user_id) do
    ticket = Repo.get_by(Ticket, id: ticket_id, user_id: user_id)
    case ticket do
      nil ->
      {:error, :not_authorized}

      ticket ->
        if is_nil(ticket.user_archive_at) do
          ticket
          |> Ticket.changeset(%{user_archive_at: DateTime.utc_now()})
          |> Repo.update()
        else
          {:ok, ticket}
        end
      end
  end

  def edit_ticket(ticket_id, attrs) do
    Ticket
      |> Repo.get(ticket_id)
      |> Ticket.changeset(attrs)
      |> Repo.update()
  end

  def read_message(id_ticket) do
    from(tm in TicketMessage,
    where: tm.ticket_id == ^id_ticket and is_nil(tm.read_at))
      |> Repo.update_all(set: [read_at: DateTime.utc_now()])
  end

  def register_user(attrs) do
    %RegistrationRequest{}
      |> RegistrationRequest.changeset(attrs)
      |> Repo.insert()
  end

  def get_request_registration(email) do
    Repo.get_by(RegistrationRequest, email: email)
  end

  def get_request_registration_nim(nim) do
    Repo.get_by(RegistrationRequest, nim: nim)
  end

  def insert_email_verification_codes(struct_email_verif, attrs) do
    struct_email_verif
      |> EmailVerificationCodes.changeset(attrs)
      |> Repo.insert()
  end

  def update_email_verification_codes(struct_email_verif, attrs) do
    struct_email_verif
      |> EmailVerificationCodes.changeset(attrs)
      |> Repo.update()
  end

  def get_email_verification_otp(email) do
    Repo.get_by(EmailVerificationCodes, email: email)
  end

  def update_registration_request(registration_request, attrs) do
    registration_request
      |> RegistrationRequest.changeset(attrs)
      |> Repo.update()
  end

  def get_registration_request do
    from(r in RegistrationRequest,
      where: r.show_req == true,
      order_by: [desc: r.inserted_at])
      |> Repo.all()
  end

  def get_some_registration_request(num) do
    from(r in RegistrationRequest,
      where: r.show_req == true,
      order_by: [desc: r.inserted_at],
      limit: ^num)
      |> Repo.all()
  end

  def get_registration_request_by_id(id) do
    Repo.get!(RegistrationRequest, id)
  end

  def count_ticket do
    from(t in Ticket,
    select: count(t.id))
    |> Repo.one()
  end

  def count_ticket_today do
    today = Date.utc_today()

    from(t in Ticket,
      where: fragment("date(?)", t.inserted_at) == ^today,
      select: count(t.id)
    )
    |> Repo.one()
  end

  def get_count_status_registration(params) do
    from(r in RegistrationRequest,
      where: r.status == ^params,
      select: count(r.id))
    |> Repo.one()
  end

  def get_all_ticket_and_user do
    from(t in Ticket,
    join: c in Category,
    on: t.category_id == c.id,
    order_by: [asc: t.inserted_at],
    preload: [:user, :category])
    |> Repo.all()
  end

  def insert_attachment(ticket_id, attrs) do
    attrs =
      attrs
        |> Map.put(:ticket_id, ticket_id)

    %TicketAttachment{}
      |> TicketAttachment.changeset(attrs)
      |> Repo.insert()
  end

  def get_attachment_by_id(id) do
    from(ta in TicketAttachment,
      where: ta.ticket_id == ^id,
      select: %{
        filename: ta.filename,
        object_key: ta.object_key,
        mine_type: ta.mine_type,
        size: ta.size,
        inserted_at: ta.inserted_at,
        updated_at: ta.updated_at,
      })
      |> Repo.all()
  end

  def get_ticket_sessions_by_id(id) do
    from(ts in TicketSession,
    join: u in User,
    on: ts.created_by_id == u.id,
    join: t in Ticket,
    on:  ts.ticket_id == t.id,
    where: ts.ticket_id == ^id,
    order_by: [desc: ts.inserted_at],
    select: %{
      id: ts.id,
      ticket_number: t.ticket_number,
      ticket_id: ts.ticket_id,
      technician_id: ts.technician_id,
      created_by_id: ts.created_by_id,
      name_created: u.name,
      scheduled_at: ts.scheduled_at,
      method: ts.method,
      location: ts.location,
      meeting_url: ts.meeting_url,
      status: ts.status,
      notes: ts.notes,
      goals: ts.goals,
      started_at: ts.started_at,
      ended_at: ts.ended_at,
      inserted_at: ts.inserted_at,
      updated_at: ts.updated_at,
    })
    |> Repo.all()
  end

  def get_session_ticket_new(ticket_id) do
    from(ts in TicketSession,
    join: u in User,
    on: ts.created_by_id == u.id,
    join: technician in User,
    on: ts.technician_id == technician.id,
    join: t in Ticket,
    on:  ts.ticket_id == t.id,
    where: ts.ticket_id == ^ticket_id,
    order_by: [desc: ts.inserted_at],
    limit: 1,
    select: %{
      id: ts.id,
      ticket_id: ts.ticket_id,
      ticket_number: t.ticket_number,
      technician_id: ts.technician_id,
      created_by_id: ts.created_by_id,
      name_technician: technician.name,
      name_created: u.name,
      scheduled_at: ts.scheduled_at,
      method: ts.method,
      location: ts.location,
      meeting_url: ts.meeting_url,
      status: ts.status,
      notes: ts.notes,
      goals: ts.goals,
      started_at: ts.started_at,
      ended_at: ts.ended_at,
      inserted_at: ts.inserted_at,
      updated_at: ts.updated_at,
    })
    |> Repo.one()
  end

  def get_session_ticket(id, ticket_id) do
    from(ts in TicketSession,
    join: u in User,
    on: ts.created_by_id == u.id,
    join: technician in User,
    on: ts.technician_id == technician.id,
    join: t in Ticket,
    on:  ts.ticket_id == t.id,
    where: ts.id == ^id and t.id == ^ticket_id,
    select: %{
      id: ts.id,
      ticket_id: ts.ticket_id,
      ticket_number: t.ticket_number,
      technician_id: ts.technician_id,
      created_by_id: ts.created_by_id,
      name_technician: technician.name,
      name_created: u.name,
      scheduled_at: ts.scheduled_at,
      method: ts.method,
      location: ts.location,
      meeting_url: ts.meeting_url,
      status: ts.status,
      notes: ts.notes,
      goals: ts.goals,
      started_at: ts.started_at,
      ended_at: ts.ended_at,
      inserted_at: ts.inserted_at,
      updated_at: ts.updated_at,
    })
    |> Repo.one()
  end

  def get_session_ticket_user(user_id) do
    from(ts in TicketSession,
      join: u in User, on: ts.created_by_id == u.id,
      left_join: technician in User, on: ts.technician_id == technician.id,
      join: t in Ticket, on: ts.ticket_id == t.id,
      where: t.user_id == ^user_id and ts.status == "scheduled",
      order_by: [desc: ts.inserted_at],
      limit: 1,
      select: %{
        id: ts.id,
        ticket_id: ts.ticket_id,
        ticket_number: t.ticket_number,
        technician_id: ts.technician_id,
        created_by_id: ts.created_by_id,
        name_technician: technician.name,
        name_created: u.name,
        scheduled_at: ts.scheduled_at,
        method: ts.method,
        location: ts.location,
        meeting_url: ts.meeting_url,
        status: ts.status,
        notes: ts.notes,
        goals: ts.goals,
        started_at: ts.started_at,
        ended_at: ts.ended_at,
        inserted_at: ts.inserted_at,
        updated_at: ts.updated_at
      }
    )
    |> Repo.one()
  end

  def get_all_session_ticket_user(user_id) do
    from(ts in TicketSession,
    join: u in User,
    on: ts.created_by_id == u.id,
    join: technician in User,
    on: ts.technician_id == technician.id,
    join: t in Ticket,
    on:  ts.ticket_id == t.id,
    order_by: [desc: ts.inserted_at],
    where: u.id == ^user_id and ts.status == "scheduled" or ts.status == "resolved",
    select: %{
      id: ts.id,
      ticket_id: ts.ticket_id,
      ticket_number: t.ticket_number,
      technician_id: ts.technician_id,
      created_by_id: ts.created_by_id,
      name_technician: technician.name,
      name_created: u.name,
      scheduled_at: ts.scheduled_at,
      method: ts.method,
      location: ts.location,
      meeting_url: ts.meeting_url,
      status: ts.status,
      notes: ts.notes,
      goals: ts.goals,
      started_at: ts.started_at,
      ended_at: ts.ended_at,
      inserted_at: ts.inserted_at,
      updated_at: ts.updated_at,
    })
    |> Repo.all()
  end

  def get_session_active(ticket_id) do
    from(ts in TicketSession,
      join: u in User,
      on: ts.created_by_id == u.id,
      join: technician in User,
      on: ts.technician_id == technician.id,
      join: t in Ticket,
      on: ts.ticket_id == t.id,
      where:
        ts.ticket_id == ^ticket_id and
          (ts.status == "requested" or ts.status == "scheduled"),
      order_by: [desc: ts.inserted_at],
      limit: 1,
      select: %{
        id: ts.id,
        ticket_id: ts.ticket_id,
        ticket_number: t.ticket_number,
        technician_id: ts.technician_id,
        created_by_id: ts.created_by_id,
        name_technician: technician.name,
        name_created: u.name,
        scheduled_at: ts.scheduled_at,
        method: ts.method,
        location: ts.location,
        meeting_url: ts.meeting_url,
        status: ts.status,
        notes: ts.notes,
        goals: ts.goals,
        started_at: ts.started_at,
        ended_at: ts.ended_at,
        inserted_at: ts.inserted_at,
        updated_at: ts.updated_at
      }
    )
    |> Repo.all()
  end


  def get_some_history_ticket(ticket_id) do
    from(th in TicketHistory,
    where: th.ticket_id == ^ticket_id,
    limit: 5
  )
  |> Repo.all()
  end

  def delete_attachment(object_key, current_user, ticket_id) do
    Repo.transaction(fn ->
      {deleted_count, _} =
        from(ta in TicketAttachment,
          where: ta.object_key == ^object_key
        )
        |> Repo.delete_all()

      if deleted_count == 0 do
        Repo.rollback(:attachment_not_found)
      end

      history_attrs =
        case current_user.role do
          "technician" ->
            %{
              action: "technician",
              title: "Menghapus Lampiran",
              label: "attachment",
              user_id: current_user.id,
              description: "Menghapus lampiran ticket."
            }
          "user" ->
             %{
              action: "user",
              title: "Menghapus Lampiran",
              label: "attachment",
              user_id: current_user.id,
              description: "Menghapus lampiran ticket."
            }
          _ ->
            %{
              action: "admin",
              title: "Menghapus Lampiran",
              label: "attachment",
              user_id: current_user.id,
              description: "Menghapus lampiran ticket."
            }
        end


        history =
          case add_history_ticket(ticket_id, history_attrs) do
            {:ok, history} ->
              history

            {:error, changeset} ->
              Repo.rollback(changeset)
          end

      %{
        deleted_count: deleted_count,
        history: history
      }
    end)
  end

  def get_technician_by_ticket_id(ticket_id) do
    from(t in Ticket,
    join: u in User,
    on: u.id == t.technician_id,
    where: t.id == ^ticket_id,
    select: u
    )
    |> Repo.all()
  end

  def add_ticket_session(attrs) do
    %TicketSession{}
      |> TicketSession.changeset(attrs)
      |> Repo.insert()
  end

  def edit_ticket_session(id, attrs) do
    ts = Repo.get(TicketSession, id)
    ts
      |> TicketSession.changeset(attrs)
      |> Repo.update()
  end

  def get_session_mentoring(id) do
    Repo.get!(TicketSession, id)
  end

  def delete_ticket_session(session_id) do
    session = Repo.get(TicketSession, session_id)
    session
      |> Repo.delete()
  end

  def sum_rating(technician_id) do
    query =
      from(tf in TicketFeedback,
      where: tf.technician_id == ^technician_id,
      select: %{sum_rating: sum(tf.rating)}
      )

    Repo.one(query)
  end

  def get_rating_technician(technician_id) do
    from(tf in TicketFeedback, where: tf.technician_id == ^technician_id)
    |> Repo.all()
  end

  def get_technician_rating_chart(technician_id, period \\ 30) do
    query =
      from(tf in TicketFeedback,
        where: tf.technician_id == ^technician_id,
        group_by: fragment("DATE(?)", tf.inserted_at),
        order_by: fragment("DATE(?)", tf.inserted_at),
        select: {
          type(fragment("DATE(?)", tf.inserted_at), :date),
          avg(tf.rating)
        }
      )

    query =
      case period do
        :all ->
          query

        days when is_integer(days) ->
          start_date =
            DateTime.add(DateTime.utc_now(), -days, :day)

          from f in query,
            where: f.inserted_at >= ^start_date
      end

    Repo.all(query)
    |> Enum.map(fn {inserted_at, rating} ->
      %{
        inserted_at: inserted_at,
        rating: Decimal.to_float(rating)
      }
    end)
  end


def get_technician_rating_distribution(technician_id, period \\ 30) do
    query =
      from(tf in TicketFeedback,
        where: tf.technician_id == ^technician_id,
        group_by: tf.rating,
        select: {tf.rating, count(tf.id)}
      )

    query =
      case period do
        :all ->
          query

        days when is_integer(days) ->
          start_date = DateTime.add(DateTime.utc_now(), -days, :day)

          from tf in query,
            where: tf.inserted_at >= ^start_date
      end

    counts =
      Repo.all(query)
      |> Map.new()

    total =
      Enum.reduce(Map.values(counts), 0, &(&1 + &2))

    Enum.map(5..1//-1, fn rating ->
      count = Map.get(counts, rating, 0)

      percentage =
        if total > 0 do
          round(count / total * 100)
        else
          0
        end

      %{
        rating: rating,
        count: count,
        percentage: percentage
      }
    end)
  end


  def get_stats_dashboard_technician(technician_id) do
    ticket_stats =
      from(t in Ticket,
        where:
          t.technician_id == ^technician_id and
          t.status == "done" and
          not is_nil(t.resolved_at),
        select: {
          count(t.id),
          avg(
            fragment(
              "EXTRACT(EPOCH FROM (? - ?))",
              t.resolved_at,
              t.first_response_at
            )
          )
        }
      )
      |> Repo.one()

    {total_ticket_done, avg_resolution_seconds} = ticket_stats

    feedback_stats =
      from(tf in TicketFeedback,
        where: tf.technician_id == ^technician_id,
        select: {
          count(tf.id),
          avg(tf.rating)
        }
      )
      |> Repo.one()

    {total_reviews, avg_rating} = feedback_stats

    avg_resolution_seconds =
      if avg_resolution_seconds do
        Decimal.to_float(avg_resolution_seconds)
      else
        nil
      end

    avg_rating =
      if avg_rating do
        Decimal.to_float(avg_rating)
      else
        0.0
      end


    %{
      total_ticket_done: total_ticket_done,
      avg_resolution_hours:
        if(avg_resolution_seconds,
          do: Float.round(avg_resolution_seconds / 3600, 2),
          else: nil
        ),
      avg_rating: Float.round(avg_rating, 1),
      total_reviews: total_reviews
    }
  end

  def get_comment_technician(technician_id) do
    from(tf in TicketFeedback,
      join: u in User,
      on: tf.user_id == u.id,
      join: t in Ticket,
      on: t.id == tf.ticket_id,
      where: tf.technician_id == ^technician_id,
      select: %{
        comment: tf.comment,
        rating: tf.rating,
        inserted_at: tf.inserted_at,
        ticket_id: tf.ticket_id,
        name_user: u.name,
        role_user: u.role,
        ticket_status: t.status
      }
    )
    |> Repo.all()
  end

  def get_commnet_technician(technician_id) do
    from(tf in TicketFeedback,
      join: u in User,
      on: tf.user_id == u.id,
      join: t in Ticket,
      on: t.id == tf.ticket_id,
      where: tf.technician_id == ^technician_id,
      select: %{
        comment: tf.comment,
        rating: tf.rating,
        inserted_at: tf.inserted_at,
        ticket_id: tf.ticket_id,
        name_user: u.name,
        role_user: u.role,
        ticket_status: t.status
      }
    )
    |> Repo.all()
  end


  def get_comment_technician_limit(technician_id) do
    from(tf in TicketFeedback,
      join: u in User,
      on: tf.user_id == u.id,
      join: t in Ticket,
      on: t.id == tf.ticket_id,
      where: tf.technician_id == ^technician_id,
      order_by: [desc: tf.inserted_at],
      limit: 3,
      select: %{
        comment: tf.comment,
        rating: tf.rating,
        inserted_at: tf.inserted_at,
        ticket_id: tf.ticket_id,
        name_user: u.name,
        role_user: u.role,
        ticket_status: t.status
      }
    )
    |> Repo.all()
  end

  def insert_feedback(attrs) do
    %TicketFeedback{}
      |> TicketFeedback.changeset(attrs)
      |> Repo.insert()
  end

  def get_feedback(ticket_id) do
    from(tf in TicketFeedback,
      join: u in User,
      on: tf.user_id == u.id,
      join: t in Ticket,
      on: t.id == tf.ticket_id,
      where: tf.ticket_id == ^ticket_id,
      order_by: [desc: tf.inserted_at],
      limit: 3,
      select: %{
        comment: tf.comment,
        rating: tf.rating,
        inserted_at: tf.inserted_at,
        ticket_id: tf.ticket_id,
        name_user: u.name,
        role_user: u.role,
        ticket_status: t.status
      }
    )
    |> Repo.one()
  end

  def get_all_history_technician_limit(technician_id) do
    from(th in TicketHistory,
      where: th.user_id == ^technician_id,
      limit: 3,
      order_by: [desc: th.inserted_at],
      select: th
    )
    |> Repo.all()
  end

  def pin_ticket_func(ticket_id, action) do
    case action do
      "pin" ->
        case Repo.get(Ticket, ticket_id) do
          nil ->
            {:error, :not_found}

          ticket ->
            ticket
            |> Ticket.changeset(%{pin_condition: true})
            |> Repo.update()
          end
        "unpin" ->
          case Repo.get(Ticket, ticket_id) do
            nil ->
              {:error, :not_found}

            ticket ->
              ticket
              |> Ticket.changeset(%{pin_condition: nil})
              |> Repo.update()
          end
    end
  end

  def pin_ticket_func_user(ticket_id, action) do
    case action do
      "pin" ->
        case Repo.get(Ticket, ticket_id) do
          nil ->
            {:error, :not_found}

          ticket ->
            ticket
            |> Ticket.changeset(%{user_pin_condition: true})
            |> Repo.update()
          end
        "unpin" ->
          case Repo.get(Ticket, ticket_id) do
            nil ->
              {:error, :not_found}

            ticket ->
              ticket
              |> Ticket.changeset(%{user_pin_condition: nil})
              |> Repo.update()
          end
    end
  end

  def filter_users(all_users, search) do
    search = String.downcase(search)

    Enum.filter(all_users, fn user ->
      String.contains?(String.downcase(user.name), search
      ) or
      String.contains?(String.downcase(user.email), search
      )
    end)
  end

  def get_ticket_monthly_comparison(user_id, status) do
    today =
      DateTime.utc_now()
      |> DateTime.add(7 * 3600, :second)
      |> DateTime.to_date()

    current_month =
      Date.new!(today.year, today.month, 1)

    previous_month_date =
      Date.add(current_month, -1)

    previous_month =
      Date.new!(
        previous_month_date.year,
        previous_month_date.month,
        1
      )

    next_month =
      Date.add(Date.end_of_month(current_month), 1)

    current_count =
      count_ticket_by_period(
        user_id,
        current_month,
        next_month,
        status
      )

    previous_count =
      count_ticket_by_period(
        user_id,
        previous_month,
        current_month,
        status
      )

    difference = current_count - previous_count

    %{
      current: current_count,
      previous: previous_count,
      difference: difference,
      trend:
        cond do
          difference > 0 -> :up
          difference < 0 -> :down
          true -> :neutral
        end
      }
  end

  defp count_ticket_by_period(user_id, start_date, end_date, status) do
    start_at = convert_wib_to_utc(start_date)
    end_at = convert_wib_to_utc(end_date)

    if status == "" do
      Ticket
        |> where([t], t.user_id == ^user_id)
        |> where(
          [t],
          t.inserted_at >= ^start_at and
          t.inserted_at < ^end_at
        )
        |> Repo.aggregate(:count, :id)
    else
      Ticket
        |> where([t], t.user_id == ^user_id)
        |> where([t], t.status == ^status)
        |> where(
          [t],
          t.inserted_at >= ^start_at and
          t.inserted_at < ^end_at
        )
        |> Repo.aggregate(:count, :id)

    end


  end

  defp convert_wib_to_utc(date) do
    date
    |> NaiveDateTime.new!(~T[00:00:00])
    |> DateTime.from_naive!(
      "Etc/UTC",
      Calendar.UTCOnlyTimeZoneDatabase
    )
    |> DateTime.add(-7 * 3600, :second)
  end

  def get_message_unread(user_id) do
    from(tm in TicketMessage,
      join: t in Ticket,
      on: t.id == tm.ticket_id,
      where: t.user_id == ^user_id and tm.user_id != ^user_id and is_nil(tm.read_at),
      select: tm
    )
    |> Repo.all()
  end

  def update_user_profile(user, attrs) do
    cond do
      user.student_profile != nil ->
        update_student_profile(user, attrs)

      user.staff_profile != nil ->
        update_staff_profile(user, attrs)

      true ->
        {:error, :profile_not_found}
    end
  end

  defp update_student_profile(user, attrs) do
    user_changeset =
      User.profile_changeset(user, %{
        name: attrs["name"]
      })

    student_changeset =
      StudentProfile.changeset(user.student_profile, %{
        nim: attrs["nim"],
        faculty: attrs["faculty"],
        study_program: attrs["study_program"],
        academic_year: attrs["academic_year"],
        phone: attrs["phone"]
      })

    case Repo.update(user_changeset) do
      {:ok, updated_user} ->
        case Repo.update(student_changeset) do
          {:ok, _updated_profile} ->
            {:ok, get_user_with_profiles(updated_user.id)}

          {:error, changeset} ->
            {:error, changeset}
        end

      {:error, changeset} ->
        {:error, changeset}
    end
  end

  defp update_staff_profile(user, attrs) do
    user_changeset =
      User.profile_changeset(user, %{
        name: attrs["name"]
      })

    staff_changeset =
      StaffProfile.changeset(user.staff_profile, %{
        nip: attrs["nip"],
        nidn: attrs["nidn"],
        position: attrs["position"],
        department: attrs["department"],
        phone: attrs["phone"]
      })

    case Repo.update(user_changeset) do
      {:ok, updated_user} ->
        case Repo.update(staff_changeset) do
          {:ok, _updated_profile} ->
            {:ok, get_user_with_profiles(updated_user.id)}

          {:error, changeset} ->
            {:error, changeset}
        end

      {:error, changeset} ->
        {:error, changeset}
    end
  end

  def delete_ticket_admin(%Ticket{} = ticket) do
    Repo.transaction(fn ->
      from(m in TicketMessage, where: m.ticket_id == ^ticket.id)
      |> Repo.delete_all()

      from(a in TicketAttachment, where: a.ticket_id == ^ticket.id)
      |> Repo.delete_all()

      from(n in NotificationTicket, where: n.ticket_id == ^ticket.id)
      |> Repo.delete_all()

      from(tf in TicketFeedback, where: tf.ticket_id == ^ticket.id)
      |> Repo.delete_all()

      from(th in TicketHistory, where: th.ticket_id == ^ticket.id)
      |> Repo.delete_all()

      from(ts in TicketSession, where: ts.ticket_id == ^ticket.id)
      |> Repo.delete_all()

      case Repo.delete(ticket) do
        {:ok, deleted} -> deleted
        {:error, changeset} -> Repo.rollback(changeset)
      end
    end)
  end

  def delete_registration_request(registration_id) do
    registration = Repo.get(RegistrationRequest, registration_id)

    if is_nil(registration) do
      {:error, :not_found}
    else
      Repo.transaction(fn ->
        from(e in EmailVerificationCodes,
          where: e.registration_request_id == ^registration_id
        )
        |> Repo.delete_all()

        case Repo.delete(registration) do
          {:ok, deleted} -> deleted
          {:error, changeset} -> Repo.rollback(changeset)
        end
      end)
    end
  end

  def delete_user(user_id) do
    user = Repo.get(User, user_id)

    if is_nil(user) do
      {:error, :not_found}
    else
      Repo.transaction(fn ->
        ticket_ids =
          from(t in Ticket,
            where: t.user_id == ^user_id,
            select: t.id
          )
          |> Repo.all()

        if ticket_ids != [] do
          from(nt in NotificationTicket, where: nt.ticket_id in ^ticket_ids)
          |> Repo.delete_all()

          from(tf in TicketFeedback, where: tf.ticket_id in ^ticket_ids)
          |> Repo.delete_all()

          from(th in TicketHistory, where: th.ticket_id in ^ticket_ids)
          |> Repo.delete_all()

          from(tm in TicketMessage, where: tm.ticket_id in ^ticket_ids)
          |> Repo.delete_all()

          from(ts in TicketSession, where: ts.ticket_id in ^ticket_ids)
          |> Repo.delete_all()
        end

        from(nt in NotificationTicket, where: nt.user_id == ^user_id)
        |> Repo.delete_all()

        from(sp in StaffProfile, where: sp.user_id == ^user_id)
        |> Repo.delete_all()

        from(stp in StudentProfile, where: stp.user_id == ^user_id)
        |> Repo.delete_all()

        from(ts in TechnicianSkill, where: ts.technician_id == ^user_id)
        |> Repo.delete_all()

        from(tf in TicketFeedback, where: tf.user_id == ^user_id)
        |> Repo.delete_all()

        from(th in TicketHistory, where: th.user_id == ^user_id)
        |> Repo.delete_all()

        from(tm in TicketMessage, where: tm.user_id == ^user_id)
        |> Repo.delete_all()

        from(ts in TicketSession,
          where: ts.created_by_id == ^user_id or ts.technician_id == ^user_id
        )
        |> Repo.delete_all()

        from(t in Ticket, where: t.user_id == ^user_id)
        |> Repo.delete_all()

        case Repo.delete(user) do
          {:ok, deleted} -> deleted
          {:error, changeset} -> Repo.rollback(changeset)
        end
      end)
    end
  end


def user_active_in_ticket?(user_id, ticket_id) do
  topic = "user:#{user_id}:active_chat"

  Presence.list(topic)
  |> Enum.any?(fn {_key, presence} ->
    Enum.any?(presence.metas, fn meta ->
      to_string(meta.ticket_id) == to_string(ticket_id)
    end)
  end)
end

def technician_active_in_ticket?(technician_id, ticket_id) do
  topic = "technician:#{technician_id}:active_chat"

  Presence.list(topic)
  |> Enum.any?(fn {_key, presence} ->
    Enum.any?(presence.metas, fn meta ->
      to_string(meta.ticket_id) == to_string(ticket_id)
    end)
  end)
end

end

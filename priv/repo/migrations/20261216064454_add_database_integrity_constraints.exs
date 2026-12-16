
defmodule HelpdeskPtik.Repo.Migrations.AddDatabaseIntegrityConstraints do
  use Ecto.Migration

  def up do

    create unique_index(
      :student_profiles,
      [:user_id],
      name: :student_profiles_user_id_unique
    )


    create unique_index(
      :student_profiles,
      [:nim],
      name: :student_profiles_nim_unique
    )


    create unique_index(
      :staff_profiles,
      [:user_id],
      name: :staff_profiles_user_id_unique
    )

    create unique_index(
      :staff_profiles,
      [:nip],
      name: :staff_profiles_nip_unique
    )

    create unique_index(
      :staff_profiles,
      [:nidn],
      name: :staff_profiles_nidn_unique
    )

    create unique_index(
      :technician_skills,
      [:technician_id, :skill_id],
      name: :technician_skills_unique_pair
    )

    create unique_index(
      :ticket_feedbacks,
      [:ticket_id],
      name: :ticket_feedbacks_ticket_id_unique
    )

    create constraint(
      :ticket_feedbacks,
      :ticket_feedbacks_rating_range,
      check: "rating >= 1 AND rating <= 5"
    )

  end

  def down do

    drop constraint(
      :ticket_feedbacks,
      :ticket_feedbacks_rating_range
    )

    drop index(
      :ticket_feedbacks,
      [:ticket_id],
      name: :ticket_feedbacks_ticket_id_unique
    )

    drop index(
      :technician_skills,
      [:technician_id, :skill_id],
      name: :technician_skills_unique_pair
    )

    drop index(
      :staff_profiles,
      [:nidn],
      name: :staff_profiles_nidn_unique
    )

    drop index(
      :staff_profiles,
      [:nip],
      name: :staff_profiles_nip_unique
    )

    drop index(
      :staff_profiles,
      [:user_id],
      name: :staff_profiles_user_id_unique
    )

    drop index(
      :student_profiles,
      [:nim],
      name: :student_profiles_nim_unique
    )

    drop index(
      :student_profiles,
      [:user_id],
      name: :student_profiles_user_id_unique
    )
  end
end

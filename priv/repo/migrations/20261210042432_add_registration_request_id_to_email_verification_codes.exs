
defmodule HelpdeskPtik.Repo.Migrations.AddRegistrationRequestIdToEmailVerificationCodes do
  use Ecto.Migration

  def up do
    execute("""
    UPDATE email_verification_codes AS evc
    SET registration_request_id = rr.id
    FROM registration_request AS rr
    WHERE LOWER(evc.email) = LOWER(rr.email)
      AND evc.registration_request_id IS NULL
    """)
  end

  def down do
    :ok
  end
end

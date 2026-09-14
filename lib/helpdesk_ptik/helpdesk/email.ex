defmodule HelpdeskPtik.Helpdesk.Email do
  import Swoosh.Email

  def test_email do
    new()
    |> to("230411100181@student.trunojoyo.ac.id")
    |> from({"Helpdesk TIK", "230411100181@student.trunojoyo.ac.id"})
    |> subject("Test email menggunakan smtp")
    |> text_body("""
    Halo,

    Ini adalah email percobaan dari Helpdesk PTIK.

    Jika kamu menerima email ini, konfigurasi SMTP berhasil.

    Regards,
    Helpdesk PTIK
    """)
  end
end

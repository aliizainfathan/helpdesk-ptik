defmodule HelpdeskPtik.Helpdesk.Email do
  import Swoosh.Email
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtik.Helpdesk

  def send_otp(otp, params) do
    email = params["email"]
    name = params["name"]
    new()
      |> to(email)
      |> from({"Helpdesk TIK", "230411100181@student.trunojoyo.ac.id"})
      |> subject("Helpdesk PTIK - Kode OTP berhasil dibuat")
      |> text_body(
        """
          Halo #{name},

          Berikut merupakan kode OTP yang berhasil di generate.
          Silahkan masukkan kode tersebut ke field form aplikasi untuk melanjutkan proses registrasi.

          Kode OTP
          #{otp}

          Terima kasih,
          Helpdesk PTIK
          Universitas Trunojoyo Madura
        """
      )
  end

  def ticket_created(ticket) do
    user = Accounts.get_user!(ticket.user_id)

    new()
      |> to(user.email)
      |> from({"Helpdesk TIK", "230411100181@student.trunojoyo.ac.id"})
      |> subject("Helpdesk PTIK - Ticket #{ticket.ticket_number} Berhasil Dibuat")
      |> text_body(
        """
          Halo #{user.name},

          Ticket kamu berhasil dibuat di Helpdesk PTIK.

          Detail Ticket
          -------------
          Nomor Ticket : #{ticket.ticket_number}
          Judul        : #{ticket.title}
          Kategori     : #{Helpdesk.get_category_ticket(ticket.category_id).name}
          Prioritas    : #{ticket.priority}
          Status       : #{ticket.status}

          Silakan masuk ke aplikasi Helpdesk PTIK untuk melihat perkembangan ticket kamu.

          Terima kasih,
          Helpdesk PTIK
          Universitas Trunojoyo Madura
        """
      )
  end

  def update_status(ticket) do
    user = Accounts.get_user!(ticket.user_id)

    message =
      cond do
      ticket.status == "on_progress" ->
        "Ticket kamu sedang ditangani oleh teknisi Helpdesk PTIK."
      ticket.status == "done" ->
        "Ticket kamu telah selesai ditangani oleh teknisi Helpdesk PTIK."
      true ->
        "Status ticket kamu telah diperbarui."

    end
    new()
      |> to(user.email)
      |> from({"Helpdesk TIK", "230411100181@student.trunojoyo.ac.id"})
      |> subject("Helpdesk PTIK - Status Ticket #{ticket.ticket_number} Telah Berubah")
      |> text_body(
        """
          Halo #{user.name},

          #{message}

          Detail Ticket
          -------------
          Nomor Ticket : #{ticket.ticket_number}
          Judul        : #{ticket.title}
          Kategori     : #{Helpdesk.get_category_ticket(ticket.c_id).name}
          Prioritas    : #{ticket.priority}
          Status       : #{ticket.status}

          Silakan masuk ke aplikasi Helpdesk PTIK untuk melihat perkembangan ticket kamu.

          Terima kasih,
          Helpdesk PTIK
          Universitas Trunojoyo Madura
        """
      )
  end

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

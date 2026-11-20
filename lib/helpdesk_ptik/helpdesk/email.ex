defmodule HelpdeskPtik.Helpdesk.Email do
  import Swoosh.Email
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtik.Helpdesk

  def session_mentoring_created(ticket, session) do
    new()
    |> to(ticket.email_user)
    |> from({"Helpdesk TIK", "helpdesk@trunojoyo.ac.id"})
    |> subject("Helpdesk PTIK - Jadwal Sesi Pendampingan")
    |> html_body("""
      <h2>Pendampingan Telah Dijadwalkan</h2>

      <p>Halo #{ticket.name_user},</p>

      <p>
        Teknisi telah membuat jadwal sesi pendampingan
        untuk ticket <strong>#{ticket.ticket_number}</strong>.
      </p>

      <p><strong>Detail Sesi:</strong></p>
      <ul>
        <li>Tanggal: #{session.scheduled_at}</li>
        <li>Metode: #{session.method}</li>
        <li>Lokasi: #{session.location}</li>
      </ul>

      <p>Silakan buka Helpdesk PTIK untuk melihat detail sesi pendampingan.</p>
    """)
  end

  def session_mentoring_approved(ticket, session) do
    new()
    |> to(ticket.email_user)
    |> from({"Helpdesk TIK", "helpdesk@trunojoyo.ac.id"})
    |> subject("Helpdesk PTIK - Jadwal Sesi Pendampingan")
    |> html_body("""
      <h2>Pendampingan Telah Disetujui</h2>

      <p>Halo #{ticket.name_user},</p>

      <p>
        Teknisi telah menyetujui jadwal sesi pendampingan
        untuk ticket <strong>#{ticket.ticket_number}</strong>.
      </p>

      <p><strong>Detail Sesi:</strong></p>
      <ul>
        <li>Tanggal: #{session.scheduled_at}</li>
        <li>Metode: #{session.method}</li>
        <li>Lokasi: #{session.location}</li>
      </ul>

      <p>Silakan buka Helpdesk PTIK untuk melihat detail sesi pendampingan.</p>
    """)
  end

  def registration_declined(email, reason) do
    new()
    |> to(email)
    |> from({"Helpdesk UPT TIK UTM", "230411100181@student.trunojoyo.ac.id"})
    |> subject("Registrasi ditolak- Helpdesk UPT TIK")
    |> text_body("""
        Halo, #{email}

        Proses permintaan pembuatan akun ke Helpdesk UPT TIK Anda ditolak oleh admin PTIK.

        Admin PTIK telah melakukan peninjauan terkait dengan kesesuaian data anda,
        berikut merupakan catatan dari Admin PTIK:

        "#{reason}"

        Selanjutnya silahkan untuk melakukan registrasi ulang agar dapat menggunakan layanan HELPDESK PTIK.

        Terima kasih telah melakukan registrasi pada Helpdesk UPT TIK.

        Hormat kami,
        Helpdesk UPT TIK
        Universitas Trunojoyo Madura
    """)
  end

  def registration_accepted(email) do
    new()
    |> to(email)
    |> from({"Helpdesk UPT TIK UTM", "230411100181@student.trunojoyo.ac.id"})
    |> subject("Registrasi disetujui- Helpdesk UPT TIK")
    |> text_body("""
        Halo, #{email}

        Proses permintaan pembuatan akun ke Helpdesk UPT TIK Anda telah disetujui oleh admin PTIK.

        Selanjutnya, anda dapat menggunakan layanan pengaduan di site HELPDESK PTIK.
        Jangan lupa login terlebih dahulu sebelum menggunakan layanan.

        Terima kasih telah melakukan registrasi pada Helpdesk UPT TIK.

        Hormat kami,
        Helpdesk UPT TIK
        Universitas Trunojoyo Madura
    """)
  end
  def send_email_verif_account(email) do
    new()
    |> to(email)
    |> from({"Helpdesk UPT TIK UTM", "230411100181@student.trunojoyo.ac.id"})
    |> subject("Permintaan Registrasi - Helpdesk UPT TIK")
    |> text_body("""
        Halo, #{email}

        Proses permintaan pembuatan akun ke Helpdesk UPT TIK Anda telah berhasil.

        Selanjutnya, silakan menunggu response dari admin untuk pengaktifan akun anda.

        Terima kasih telah melakukan registrasi pada Helpdesk UPT TIK.

        Hormat kami,
        Helpdesk UPT TIK
        Universitas Trunojoyo Madura
    """)
  end
  def send_otp(email, otp) do
    new()
    |> to(email)
    |> from({"Helpdesk UPT TIK UTM", "230411100181@student.trunojoyo.ac.id"})
    |> subject("Kode Verifikasi Email - Helpdesk UPT TIK")
    |> html_body("""
    <div style="font-family: Arial, sans-serif;">
      <h2>Verifikasi Email</h2>

      <p>
        Gunakan kode OTP berikut untuk melanjutkan
        proses registrasi akun Helpdesk UPT TIK:
      </p>

      <div style="
        font-size: 32px;
        font-weight: bold;
        letter-spacing: 8px;
        margin: 24px 0;
      ">
        #{otp}
      </div>

      <p>
        Kode ini berlaku selama <strong>5 menit</strong>.
      </p>

      <p>
        Jangan berikan kode ini kepada siapa pun.
      </p>
    </div>
    """)
    |> text_body("""
    Verifikasi Email - Helpdesk UPT TIK

    Kode OTP Anda:

    #{otp}

    Kode ini berlaku selama 5 menit.

    Jangan berikan kode ini kepada siapa pun.
    """)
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

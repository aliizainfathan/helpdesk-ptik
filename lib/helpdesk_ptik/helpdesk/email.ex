defmodule HelpdeskPtik.Helpdesk.Email do
  import Swoosh.Email
  alias HelpdeskPtik.Accounts
  alias HelpdeskPtik.Helpdesk
  alias HelpdeskPtikWeb.Helper.HelperTask



  def session_mentoring_created(ticket, session) do
    {tanggal, jam} =
      HelperTask.convert_utc_datetime(session.scheduled_at)

    {tanggal_dibuat, jam_dibuat} =
      HelperTask.convert_utc_datetime(session.inserted_at)

    scheduled_at = "#{tanggal}, pukul #{jam} WIB"
    created_at = "#{tanggal_dibuat}, pukul #{jam_dibuat} WIB"

    method =
      case session.method do
        "online" -> "Online"
        "remote" -> "Online"
        "onsite" -> "Tatap Muka"
        value -> to_string(value || "-")
      end

    location = session.location || "-"

    new()
    |> to(ticket.email_user)
    |> from({"Helpdesk UPT TIK UTM", "helpdesk@trunojoyo.ac.id"})
    |> subject("Helpdesk PTIK - Jadwal Sesi Pendampingan")
    |> html_body("""
      <!DOCTYPE html>
      <html>
        <body style="
          margin: 0;
          padding: 0;
          background-color: #f1f5f9;
          font-family: Arial, Helvetica, sans-serif;
          color: #334155;
        ">

          <div style="
            max-width: 600px;
            margin: 30px auto;
            background-color: #ffffff;
            border-radius: 12px;
            overflow: hidden;
            border: 1px solid #e2e8f0;
          ">

            <div style="
              background-color: #1d4ed8;
              padding: 32px 24px;
              text-align: center;
              color: #ffffff;
            ">
              <h1 style="margin: 0; font-size: 24px;">
                Helpdesk UPT TIK
              </h1>

              <p style="
                margin: 8px 0 0;
                font-size: 13px;
                color: #dbeafe;
              ">
                UNIVERSITAS TRUNOJOYO MADURA
              </p>
            </div>

            <div style="padding: 32px 28px;">

              <div style="text-align: center; margin-bottom: 24px;">
                <span style="
                  display: inline-block;
                  padding: 10px 18px;
                  border-radius: 30px;
                  background-color: #dcfce7;
                  color: #15803d;
                  font-size: 12px;
                  font-weight: bold;
                ">
                  SESI BERHASIL DIJADWALKAN
                </span>
              </div>

              <h2 style="
                margin: 0 0 16px;
                color: #0f172a;
                font-size: 22px;
              ">
                Halo, #{ticket.name_user}!
              </h2>

              <p style="
                font-size: 14px;
                line-height: 1.8;
                color: #475569;
              ">
                Kabar baik! Teknisi Helpdesk UPT TIK telah membuat
                jadwal sesi pendampingan untuk membantu menyelesaikan
                permasalahan yang kamu laporkan.
              </p>

              <div style="
                background-color: #eff6ff;
                border-left: 4px solid #2563eb;
                padding: 16px;
                border-radius: 6px;
                margin: 24px 0;
              ">
                <p style="
                  margin: 0 0 6px;
                  font-size: 12px;
                  color: #64748b;
                ">
                  NOMOR TIKET
                </p>

                <strong style="
                  font-size: 18px;
                  color: #1d4ed8;
                ">
                  #{ticket.ticket_number}
                </strong>
              </div>

              <h3 style="
                margin: 0 0 14px;
                font-size: 16px;
                color: #0f172a;
              ">
                Detail Sesi Pendampingan
              </h3>

              <table style="
                width: 100%;
                border-collapse: collapse;
                font-size: 14px;
              ">
                <tr>
                  <td style="
                    padding: 12px 8px;
                    color: #64748b;
                    border-bottom: 1px solid #e2e8f0;
                    width: 35%;
                  ">
                    Tanggal
                  </td>

                  <td style="
                    padding: 12px 8px;
                    color: #0f172a;
                    font-weight: bold;
                    border-bottom: 1px solid #e2e8f0;
                  ">
                    #{scheduled_at}
                  </td>
                </tr>

                <tr>
                  <td style="
                    padding: 12px 8px;
                    color: #64748b;
                    border-bottom: 1px solid #e2e8f0;
                  ">
                    Metode
                  </td>

                  <td style="
                    padding: 12px 8px;
                    color: #0f172a;
                    font-weight: bold;
                    border-bottom: 1px solid #e2e8f0;
                  ">
                    #{method}
                  </td>
                </tr>

                <tr>
                  <td style="
                    padding: 12px 8px;
                    color: #64748b;
                  ">
                    Lokasi
                  </td>

                  <td style="
                    padding: 12px 8px;
                    color: #0f172a;
                    font-weight: bold;
                  ">
                    #{location}
                  </td>
                </tr>
              </table>

              <div style="
                background-color: #fffbeb;
                border: 1px solid #fde68a;
                border-radius: 8px;
                padding: 16px;
                margin-top: 24px;
              ">
                <p style="
                  margin: 0;
                  font-size: 13px;
                  line-height: 1.7;
                  color: #92400e;
                ">
                  <strong>Informasi:</strong><br>
                  Silakan buka aplikasi Helpdesk PTIK untuk melihat
                  informasi lengkap sesi pendampingan. Pastikan kamu
                  hadir sesuai jadwal yang telah ditentukan.
                </p>
              </div>

              <p style="
                margin-top: 28px;
                font-size: 14px;
                line-height: 1.7;
                color: #475569;
              ">
                Terima kasih telah menggunakan layanan Helpdesk UPT TIK.
                Kami siap membantu menyelesaikan kendala teknologi informasi
                yang kamu alami.
              </p>

              <p style="
                margin-top: 24px;
                font-size: 11px;
                color: #94a3b8;
              ">
                Email dikirim pada: #{created_at}
              </p>

            </div>

            <div style="
              background-color: #f8fafc;
              border-top: 1px solid #e2e8f0;
              padding: 22px;
              text-align: center;
            ">
              <p style="
                margin: 0;
                font-size: 13px;
                font-weight: bold;
                color: #1e293b;
              ">
                Helpdesk UPT TIK - UTM
              </p>

              <p style="
                margin: 8px 0 0;
                font-size: 11px;
                color: #94a3b8;
              ">
                Email ini dikirim secara otomatis.
                Mohon tidak membalas email ini.
              </p>

              <p style="
                margin: 8px 0 0;
                font-size: 11px;
                color: #94a3b8;
              ">
                © Universitas Trunojoyo Madura
              </p>
            </div>

          </div>

        </body>
      </html>
      """)
      |> text_body("""
        HELPDESK UPT TIK - UTM
        SESI PENDAMPINGAN BERHASIL DIJADWALKAN

        Halo, #{ticket.name_user}!

        Teknisi Helpdesk UPT TIK telah membuat jadwal sesi pendampingan
        untuk tiket yang kamu laporkan.

        DETAIL TIKET
        Nomor Tiket: #{ticket.ticket_number}

        DETAIL SESI PENDAMPINGAN
        Tanggal: #{scheduled_at}
        Metode: #{method}
        Lokasi: #{location}

        Email dikirim pada: #{created_at}

        INFORMASI
        Silakan buka aplikasi Helpdesk PTIK untuk melihat informasi
        lengkap sesi pendampingan. Pastikan kamu hadir sesuai jadwal.

        Terima kasih telah menggunakan layanan Helpdesk UPT TIK.

        © Universitas Trunojoyo Madura
        """)
  end


  def session_mentoring_approved(ticket, session) do
    {tanggal, jam} =
      HelperTask.convert_utc_datetime(session.scheduled_at)

    {tanggal_dibuat, jam_dibuat} =
      HelperTask.convert_utc_datetime(session.inserted_at)

    scheduled_at = "#{tanggal}, pukul #{jam} WIB"
    created_at = "#{tanggal_dibuat}, pukul #{jam_dibuat} WIB"

    method =
      case session.method do
        "online" -> "Online"
        "remote" -> "Online"
        "onsite" -> "Tatap Muka"
        value -> to_string(value || "-")
      end

    location = session.location || "-"

    new()
    |> to(ticket.email_user)
    |> from({"Helpdesk UPT TIK UTM", "helpdesk@trunojoyo.ac.id"})
    |> subject("Helpdesk PTIK - Sesi Pendampingan Telah Disetujui")
    |> html_body("""
      <!DOCTYPE html>
      <html>
        <body style="
          margin: 0;
          padding: 0;
          background-color: #f1f5f9;
          font-family: Arial, Helvetica, sans-serif;
          color: #334155;
        ">

          <div style="
            max-width: 600px;
            margin: 30px auto;
            background-color: #ffffff;
            border-radius: 12px;
            overflow: hidden;
            border: 1px solid #e2e8f0;
          ">

            <!-- HEADER -->
            <div style="
              background-color: #1d4ed8;
              padding: 32px 24px;
              text-align: center;
              color: #ffffff;
            ">
              <h1 style="margin: 0; font-size: 24px;">
                Helpdesk UPT TIK
              </h1>

              <p style="
                margin: 8px 0 0;
                font-size: 13px;
                color: #dbeafe;
              ">
                UNIVERSITAS TRUNOJOYO MADURA
              </p>
            </div>

            <!-- CONTENT -->
            <div style="padding: 32px 28px;">

              <div style="text-align: center; margin-bottom: 24px;">
                <span style="
                  display: inline-block;
                  padding: 10px 18px;
                  border-radius: 30px;
                  background-color: #dcfce7;
                  color: #15803d;
                  font-size: 12px;
                  font-weight: bold;
                ">
                  SESI PENDAMPINGAN TELAH DISETUJUI
                </span>
              </div>

              <h2 style="
                margin: 0 0 16px;
                color: #0f172a;
                font-size: 22px;
              ">
                Halo, #{ticket.name_user}!
              </h2>

              <p style="
                font-size: 14px;
                line-height: 1.8;
                color: #475569;
              ">
                Kabar baik! Permintaan sesi pendampingan untuk
                permasalahan yang kamu laporkan telah disetujui
                oleh teknisi Helpdesk UPT TIK.
              </p>

              <!-- TICKET INFO -->
              <div style="
                background-color: #eff6ff;
                border-left: 4px solid #2563eb;
                padding: 16px;
                border-radius: 6px;
                margin: 24px 0;
              ">
                <p style="
                  margin: 0 0 6px;
                  font-size: 12px;
                  color: #64748b;
                ">
                  NOMOR TIKET
                </p>

                <strong style="
                  font-size: 18px;
                  color: #1d4ed8;
                ">
                  #{ticket.ticket_number}
                </strong>
              </div>

              <h3 style="
                margin: 0 0 14px;
                font-size: 16px;
                color: #0f172a;
              ">
                Detail Sesi Pendampingan
              </h3>

              <table style="
                width: 100%;
                border-collapse: collapse;
                font-size: 14px;
              ">
                <tr>
                  <td style="
                    padding: 12px 8px;
                    color: #64748b;
                    border-bottom: 1px solid #e2e8f0;
                    width: 35%;
                  ">
                    Tanggal
                  </td>

                  <td style="
                    padding: 12px 8px;
                    color: #0f172a;
                    font-weight: bold;
                    border-bottom: 1px solid #e2e8f0;
                  ">
                    #{scheduled_at}
                  </td>
                </tr>

                <tr>
                  <td style="
                    padding: 12px 8px;
                    color: #64748b;
                    border-bottom: 1px solid #e2e8f0;
                  ">
                    Metode
                  </td>

                  <td style="
                    padding: 12px 8px;
                    color: #0f172a;
                    font-weight: bold;
                    border-bottom: 1px solid #e2e8f0;
                  ">
                    #{method}
                  </td>
                </tr>

                <tr>
                  <td style="
                    padding: 12px 8px;
                    color: #64748b;
                  ">
                    Lokasi
                  </td>

                  <td style="
                    padding: 12px 8px;
                    color: #0f172a;
                    font-weight: bold;
                  ">
                    #{location}
                  </td>
                </tr>
              </table>

              <div style="
                background-color: #fffbeb;
                border: 1px solid #fde68a;
                border-radius: 8px;
                padding: 16px;
                margin-top: 24px;
              ">
                <p style="
                  margin: 0;
                  font-size: 13px;
                  line-height: 1.7;
                  color: #92400e;
                ">
                  <strong>Informasi:</strong><br>
                  Sesi pendampingan telah disetujui.
                  Silakan buka aplikasi Helpdesk PTIK untuk melihat
                  informasi lengkap dan mempersiapkan sesi pendampingan
                  sesuai jadwal yang telah ditentukan.
                </p>
              </div>

              <p style="
                margin-top: 28px;
                font-size: 14px;
                line-height: 1.7;
                color: #475569;
              ">
                Terima kasih telah menggunakan layanan Helpdesk UPT TIK.
                Kami siap membantu menyelesaikan kendala teknologi informasi
                yang kamu alami.
              </p>

              <p style="
                margin-top: 24px;
                font-size: 11px;
                color: #94a3b8;
              ">
                Jadwal dibuat pada: #{created_at}
              </p>

            </div>

            <div style="
              background-color: #f8fafc;
              border-top: 1px solid #e2e8f0;
              padding: 22px;
              text-align: center;
            ">
              <p style="
                margin: 0;
                font-size: 13px;
                font-weight: bold;
                color: #1e293b;
              ">
                Helpdesk UPT TIK - UTM
              </p>

              <p style="
                margin: 8px 0 0;
                font-size: 11px;
                color: #94a3b8;
              ">
                Email ini dikirim secara otomatis.
                Mohon tidak membalas email ini.
              </p>

              <p style="
                margin: 8px 0 0;
                font-size: 11px;
                color: #94a3b8;
              ">
                © Universitas Trunojoyo Madura
              </p>
            </div>

          </div>

        </body>
      </html>
      """)
      |> text_body("""
        HELPDESK UPT TIK - UTM
        SESI PENDAMPINGAN TELAH DISETUJUI

        Halo, #{ticket.name_user}!

        Permintaan sesi pendampingan untuk permasalahan yang kamu
        laporkan telah disetujui oleh teknisi Helpdesk UPT TIK.

        DETAIL TIKET
        Nomor Tiket: #{ticket.ticket_number}

        DETAIL SESI PENDAMPINGAN
        Tanggal: #{scheduled_at}
        Metode: #{method}
        Lokasi: #{location}

        Jadwal dibuat pada: #{created_at}

        INFORMASI
        Silakan buka aplikasi Helpdesk PTIK untuk melihat informasi
        lengkap dan mempersiapkan sesi pendampingan sesuai jadwal.

        Terima kasih telah menggunakan layanan Helpdesk UPT TIK.

        © Universitas Trunojoyo Madura
        """)
  end



  def registration_declined(email, reason) do
    new()
    |> to(email)
    |> from({"Helpdesk UPT TIK UTM", "helpdesk@trunojoyo.ac.id"})
    |> subject("Registrasi Ditolak - Helpdesk UPT TIK")
    |> html_body("""
    <!DOCTYPE html>
    <html>
      <body style="
        margin: 0;
        padding: 0;
        background-color: #f1f5f9;
        font-family: Arial, Helvetica, sans-serif;
        color: #334155;
      ">

        <div style="
          max-width: 600px;
          margin: 30px auto;
          background-color: #ffffff;
          border-radius: 12px;
          overflow: hidden;
          border: 1px solid #e2e8f0;
        ">

          <div style="
            background-color: #1d4ed8;
            padding: 32px 24px;
            text-align: center;
            color: #ffffff;
          ">
            <h1 style="margin: 0; font-size: 24px;">
              Helpdesk UPT TIK
            </h1>

            <p style="
              margin: 8px 0 0;
              font-size: 13px;
              color: #dbeafe;
            ">
              UNIVERSITAS TRUNOJOYO MADURA
            </p>
          </div>

          <div style="padding: 32px 28px;">

            <div style="text-align: center; margin-bottom: 24px;">
              <span style="
                display: inline-block;
                padding: 10px 18px;
                border-radius: 30px;
                background-color: #fee2e2;
                color: #b91c1c;
                font-size: 12px;
                font-weight: bold;
              ">
                REGISTRASI TIDAK DISETUJUI
              </span>
            </div>

            <h2 style="
              margin: 0 0 16px;
              color: #0f172a;
              font-size: 22px;
            ">
              Halo!
            </h2>

            <p style="
              font-size: 14px;
              line-height: 1.8;
              color: #475569;
            ">
              Terima kasih telah melakukan registrasi pada layanan
              Helpdesk UPT TIK Universitas Trunojoyo Madura.
            </p>

            <p style="
              font-size: 14px;
              line-height: 1.8;
              color: #475569;
            ">
              Setelah melalui proses peninjauan dan verifikasi data
              oleh Admin PTIK, mohon maaf, permohonan pembuatan akun
              Helpdesk kamu belum dapat disetujui.
            </p>

            <div style="
              background-color: #fef2f2;
              border-left: 4px solid #dc2626;
              padding: 18px;
              border-radius: 6px;
              margin: 24px 0;
            ">
              <p style="
                margin: 0 0 10px;
                font-size: 12px;
                font-weight: bold;
                color: #991b1b;
              ">
                CATATAN DARI ADMIN PTIK
              </p>

              <p style="
                margin: 0;
                font-size: 14px;
                line-height: 1.8;
                color: #7f1d1d;
                white-space: pre-line;
              ">
                #{reason || "Tidak ada keterangan tambahan."}
              </p>
            </div>

            <h3 style="
              margin: 0 0 12px;
              font-size: 16px;
              color: #0f172a;
            ">
              Apa yang harus dilakukan selanjutnya?
            </h3>

            <p style="
              font-size: 14px;
              line-height: 1.8;
              color: #475569;
            ">
              Silakan periksa kembali catatan yang diberikan oleh
              Admin PTIK. Apabila terdapat ketidaksesuaian data,
              lakukan perbaikan terlebih dahulu kemudian ajukan
              registrasi ulang melalui aplikasi Helpdesk UPT TIK.
            </p>

            <div style="
              background-color: #eff6ff;
              border: 1px solid #bfdbfe;
              border-radius: 8px;
              padding: 16px;
              margin-top: 24px;
            ">
              <p style="
                margin: 0;
                font-size: 13px;
                line-height: 1.7;
                color: #1e40af;
              ">
                <strong>Informasi:</strong><br>
                Penolakan ini tidak menutup kesempatan kamu untuk
                mendaftar kembali. Pastikan seluruh data yang
                dimasukkan telah sesuai dan dapat diverifikasi.
              </p>
            </div>

            <p style="
              margin-top: 28px;
              font-size: 14px;
              line-height: 1.7;
              color: #475569;
            ">
              Kami menghargai minat kamu untuk menggunakan layanan
              Helpdesk UPT TIK. Terima kasih atas perhatian dan
              pengertiannya.
            </p>

          </div>

          <!-- FOOTER -->
          <div style="
            background-color: #f8fafc;
            border-top: 1px solid #e2e8f0;
            padding: 22px;
            text-align: center;
          ">
            <p style="
              margin: 0;
              font-size: 13px;
              font-weight: bold;
              color: #1e293b;
            ">
              Helpdesk UPT TIK - UTM
            </p>

            <p style="
              margin: 8px 0 0;
              font-size: 11px;
              color: #94a3b8;
            ">
              Email ini dikirim secara otomatis.
              Mohon tidak membalas email ini.
            </p>

            <p style="
              margin: 8px 0 0;
              font-size: 11px;
              color: #94a3b8;
            ">
              © Universitas Trunojoyo Madura
            </p>
          </div>

        </div>

      </body>
    </html>
    """)
    |> text_body("""
    HELPDESK UPT TIK - UTM
    REGISTRASI TIDAK DISETUJUI

    Halo!

    Terima kasih telah melakukan registrasi pada layanan
    Helpdesk UPT TIK Universitas Trunojoyo Madura.

    Setelah melalui proses peninjauan dan verifikasi data oleh
    Admin PTIK, mohon maaf, permohonan pembuatan akun Helpdesk
    kamu belum dapat disetujui.

    CATATAN DARI ADMIN PTIK
    #{reason || "Tidak ada keterangan tambahan."}

    LANGKAH SELANJUTNYA
    Silakan periksa kembali catatan dari Admin PTIK.
    Apabila terdapat ketidaksesuaian data, lakukan perbaikan
    terlebih dahulu kemudian ajukan registrasi ulang melalui
    aplikasi Helpdesk UPT TIK.

    Penolakan ini tidak menutup kesempatan kamu untuk mendaftar kembali.

    Terima kasih atas perhatian dan pengertiannya.

    Hormat kami,
    Helpdesk UPT TIK
    Universitas Trunojoyo Madura
    """)
  end



  def registration_accepted(email) do
    new()
    |> to(email)
    |> from({"Helpdesk UPT TIK UTM", "helpdesk@trunojoyo.ac.id"})
    |> subject("Registrasi Berhasil Disetujui - Helpdesk UPT TIK")
    |> html_body("""
    <!DOCTYPE html>
    <html>
      <body style="
        margin: 0;
        padding: 0;
        background-color: #f1f5f9;
        font-family: Arial, Helvetica, sans-serif;
        color: #334155;
      ">

        <div style="
          max-width: 600px;
          margin: 30px auto;
          background-color: #ffffff;
          border-radius: 12px;
          overflow: hidden;
          border: 1px solid #e2e8f0;
        ">

          <div style="
            background-color: #1d4ed8;
            padding: 32px 24px;
            text-align: center;
            color: #ffffff;
          ">
            <h1 style="margin: 0; font-size: 24px;">
              Helpdesk UPT TIK
            </h1>

            <p style="
              margin: 8px 0 0;
              font-size: 13px;
              color: #dbeafe;
            ">
              UNIVERSITAS TRUNOJOYO MADURA
            </p>
          </div>

          <div style="padding: 32px 28px;">

            <div style="text-align: center; margin-bottom: 24px;">
              <span style="
                display: inline-block;
                padding: 10px 18px;
                border-radius: 30px;
                background-color: #dcfce7;
                color: #15803d;
                font-size: 12px;
                font-weight: bold;
              ">
                REGISTRASI BERHASIL DISETUJUI
              </span>
            </div>

            <h2 style="
              margin: 0 0 16px;
              color: #0f172a;
              font-size: 22px;
            ">
              Selamat!
            </h2>

            <p style="
              font-size: 14px;
              line-height: 1.8;
              color: #475569;
            ">
              Kabar baik! Permohonan pembuatan akun Helpdesk UPT TIK
              Universitas Trunojoyo Madura telah disetujui oleh
              Admin PTIK setelah melalui proses peninjauan dan
              verifikasi data.
            </p>

            <div style="
              background-color: #eff6ff;
              border-left: 4px solid #2563eb;
              padding: 18px;
              border-radius: 6px;
              margin: 24px 0;
            ">
              <p style="
                margin: 0 0 10px;
                font-size: 12px;
                font-weight: bold;
                color: #1e40af;
              ">
                INFORMASI AKUN
              </p>

              <p style="
                margin: 0;
                font-size: 13px;
                color: #64748b;
              ">
                Email terdaftar
              </p>

              <p style="
                margin: 5px 0 0;
                font-size: 15px;
                font-weight: bold;
                color: #1d4ed8;
                word-break: break-word;
              ">
                #{email}
              </p>
            </div>

            <!-- NEXT STEP -->
            <h3 style="
              margin: 0 0 12px;
              font-size: 16px;
              color: #0f172a;
            ">
              Langkah Selanjutnya
            </h3>

            <p style="
              font-size: 14px;
              line-height: 1.8;
              color: #475569;
            ">
              Sekarang kamu sudah dapat menggunakan layanan
              pengaduan Helpdesk UPT TIK. Silakan masuk ke aplikasi
              menggunakan akun yang telah didaftarkan.
            </p>

            <!-- REMINDER -->
            <div style="
              background-color: #f0fdf4;
              border: 1px solid #bbf7d0;
              border-radius: 8px;
              padding: 16px;
              margin-top: 24px;
            ">
              <p style="
                margin: 0;
                font-size: 13px;
                line-height: 1.7;
                color: #166534;
              ">
                <strong>Informasi:</strong><br>
                Pastikan kamu login terlebih dahulu sebelum
                mengakses layanan pengaduan, membuat tiket,
                dan memantau perkembangan penanganan laporan.
              </p>
            </div>

            <p style="
              margin-top: 28px;
              font-size: 14px;
              line-height: 1.7;
              color: #475569;
            ">
              Terima kasih telah bergabung dengan layanan
              Helpdesk UPT TIK. Kami siap membantu memenuhi
              kebutuhan layanan teknologi informasi kamu.
            </p>

          </div>

          <div style="
            background-color: #f8fafc;
            border-top: 1px solid #e2e8f0;
            padding: 22px;
            text-align: center;
          ">
            <p style="
              margin: 0;
              font-size: 13px;
              font-weight: bold;
              color: #1e293b;
            ">
              Helpdesk UPT TIK - UTM
            </p>

            <p style="
              margin: 8px 0 0;
              font-size: 11px;
              color: #94a3b8;
            ">
              Email ini dikirim secara otomatis.
              Mohon tidak membalas email ini.
            </p>

            <p style="
              margin: 8px 0 0;
              font-size: 11px;
              color: #94a3b8;
            ">
              © Universitas Trunojoyo Madura
            </p>
          </div>

        </div>

      </body>
    </html>
    """)
    |> text_body("""
    HELPDESK UPT TIK - UTM
    REGISTRASI BERHASIL DISETUJUI

    Selamat!

    Permohonan pembuatan akun Helpdesk UPT TIK Universitas
    Trunojoyo Madura telah disetujui oleh Admin PTIK setelah
    melalui proses peninjauan dan verifikasi data.

    INFORMASI AKUN
    Email terdaftar: #{email}

    LANGKAH SELANJUTNYA
    Sekarang kamu sudah dapat menggunakan layanan pengaduan
    Helpdesk UPT TIK.

    Silakan login menggunakan akun yang telah didaftarkan
    sebelum mengakses layanan pengaduan, membuat tiket,
    dan memantau perkembangan penanganan laporan.

    Terima kasih telah bergabung dengan layanan Helpdesk UPT TIK.

    Hormat kami,
    Helpdesk UPT TIK
    Universitas Trunojoyo Madura
    """)
  end

  def send_email_verif_account(email) do
    new()
    |> to(email)
    |> from({"Helpdesk UPT TIK UTM", "helpdesk@trunojoyo.ac.id"})
    |> subject("Permohonan Registrasi Berhasil - Helpdesk UPT TIK")
    |> html_body("""
    <!DOCTYPE html>
    <html>
      <body style="
        margin: 0;
        padding: 20px;
        background-color: #f1f5f9;
        font-family: Arial, Helvetica, sans-serif;
        color: #334155;
      ">
        <div style="
          max-width: 560px;
          margin: 20px auto;
          background-color: #ffffff;
          border: 1px solid #e2e8f0;
          border-radius: 8px;
          overflow: hidden;
        ">

          <div style="
            background-color: #1d4ed8;
            padding: 22px;
            color: #ffffff;
          ">
            <h2 style="margin: 0; font-size: 20px;">
              Helpdesk UPT TIK
            </h2>
            <p style="margin: 6px 0 0; font-size: 12px;">
              Universitas Trunojoyo Madura
            </p>
          </div>

          <div style="padding: 28px;">
            <h3 style="margin-top: 0; color: #0f172a;">
              Permohonan Registrasi Berhasil
            </h3>

            <p style="font-size: 14px; line-height: 1.7;">
              Halo,
            </p>

            <p style="font-size: 14px; line-height: 1.7;">
              Terima kasih telah melakukan registrasi pada layanan
              Helpdesk UPT TIK Universitas Trunojoyo Madura.
            </p>

            <p style="font-size: 14px; line-height: 1.7;">
              Permohonan pembuatan akun kamu telah berhasil dikirim
              dan saat ini sedang menunggu pemeriksaan serta
              verifikasi oleh Admin PTIK.
            </p>

            <p style="font-size: 14px; line-height: 1.7;">
              <strong>Email terdaftar:</strong><br>
              #{email}
            </p>

            <p style="font-size: 14px; line-height: 1.7;">
              Mohon menunggu proses verifikasi. Kamu akan menerima
              pemberitahuan melalui email setelah permohonan
              disetujui atau apabila terdapat ketidaksesuaian data.
            </p>

            <p style="font-size: 14px; line-height: 1.7;">
              Terima kasih atas kepercayaan kamu menggunakan
              layanan Helpdesk UPT TIK.
            </p>

            <p style="font-size: 14px; line-height: 1.7;">
              Hormat kami,<br>
              <strong>Helpdesk UPT TIK</strong><br>
              Universitas Trunojoyo Madura
            </p>
          </div>

          <div style="
            padding: 16px;
            background-color: #f8fafc;
            border-top: 1px solid #e2e8f0;
            text-align: center;
            font-size: 11px;
            color: #94a3b8;
          ">
            Email ini dikirim secara otomatis. Mohon tidak membalas email ini.
            <br>
            © Universitas Trunojoyo Madura
          </div>

        </div>
      </body>
    </html>
    """)
    |> text_body("""
    HELPDESK UPT TIK - UNIVERSITAS TRUNOJOYO MADURA

    Permohonan Registrasi Berhasil

    Halo,

    Terima kasih telah melakukan registrasi pada layanan
    Helpdesk UPT TIK Universitas Trunojoyo Madura.

    Permohonan pembuatan akun kamu telah berhasil dikirim
    dan saat ini sedang menunggu pemeriksaan serta verifikasi
    oleh Admin PTIK.

    Email terdaftar: #{email}

    Mohon menunggu proses verifikasi. Kamu akan menerima
    pemberitahuan melalui email setelah permohonan disetujui
    atau apabila terdapat ketidaksesuaian data.

    Terima kasih.

    Hormat kami,
    Helpdesk UPT TIK
    Universitas Trunojoyo Madura

    Email ini dikirim secara otomatis.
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

  def password_reset_otp(email, otp) do
    new()
    |> to(email)
    |> from({"Helpdesk UPT TIK UTM", "230411100181@student.trunojoyo.ac.id"})
    |> subject("Kode OTP Reset Password - Helpdesk UPT TIK")
    |> html_body("""
    <div style="
      font-family: Arial, sans-serif;
      max-width: 600px;
      margin: auto;
      padding: 24px;
      color: #333;
    ">
      <h2 style="color: #2563eb;">
        Reset Password
      </h2>

      <p>
        Kami menerima permintaan untuk mengatur ulang
        password akun Helpdesk UPT TIK Anda.
      </p>

      <p>
        Gunakan kode OTP berikut untuk melanjutkan
        proses reset password:
      </p>

      <div style="
        font-size: 32px;
        font-weight: bold;
        letter-spacing: 8px;
        margin: 24px 0;
        padding: 16px;
        text-align: center;
        background-color: #eff6ff;
        color: #2563eb;
        border-radius: 8px;
      ">
        #{otp}
      </div>

      <p>
        Kode OTP ini berlaku selama <strong>5 menit</strong>.
      </p>

      <p>
        Jika Anda tidak merasa meminta reset password,
        abaikan email ini dan jangan berikan kode OTP
        kepada siapa pun.
      </p>

      <hr style="border: 1px solid #eee; margin: 24px 0;" />

      <p style="font-size: 12px; color: #888;">
        Email ini dikirim secara otomatis oleh
        Helpdesk UPT TIK UTM.
      </p>
    </div>
    """)
    |> text_body("""
    RESET PASSWORD - HELPDESK UPT TIK

    Kami menerima permintaan untuk mengatur ulang
    password akun Helpdesk UPT TIK Anda.

    Gunakan kode OTP berikut:

    #{otp}

    Kode OTP ini berlaku selama 5 menit.

    Jika Anda tidak merasa meminta reset password,
    abaikan email ini.

    Jangan berikan kode OTP kepada siapa pun.

    Helpdesk UPT TIK UTM
    """)
  end

  def ticket_created(ticket) do
    user = Accounts.get_user!(ticket.user_id)
    category = Helpdesk.get_category_ticket(ticket.category_id)

    ticket_priority =
      case ticket.priority do
        "low" -> "Rendah"
        "medium" -> "Sedang"
        "high" -> "Tinggi"
        "urgent" -> "Penting"
        _ -> "-"
      end

    category_name =
      case category.name do
        "high" ->  "Tinggi"
        "medium" ->  "Sedang"
        "low" ->  "Rendah"
        "urgent" ->  "Penting"
         _ ->  "-"
      end

     ticket_status =
      case ticket.status do
        "open" ->  "Open"
        "on_progress" ->  "Diproses"
        "done" ->  "Selesai"
         _ ->  "-"
      end

    new()
    |> to(user.email)
    |> from({"Helpdesk UPT TIK", "helpdesk@trunojoyo.ac.id"})
    |> subject("Helpdesk PTIK - Ticket #{ticket.ticket_number} Berhasil Dibuat")
    |> html_body("""
    <!DOCTYPE html>
    <html>
      <body style="margin: 0; padding: 20px; background-color: #f1f5f9; font-family: Arial, sans-serif; color: #334155;">
        <div style="max-width: 560px; margin: 20px auto; background: #ffffff; border: 1px solid #e2e8f0; border-radius: 8px; overflow: hidden;">

          <div style="background: #1d4ed8; padding: 20px; color: #ffffff;">
            <h2 style="margin: 0;">Helpdesk UPT TIK</h2>
            <p style="margin: 5px 0 0; font-size: 12px;">Universitas Trunojoyo Madura</p>
          </div>

          <div style="padding: 24px;">
            <h3 style="color: #0f172a;">Ticket Berhasil Dibuat</h3>

            <p>Halo #{user.name},</p>

            <p style="line-height: 1.7;">
              Ticket kamu berhasil dibuat. Berikut detail ticket yang telah dikirimkan:
            </p>

            <table style="width: 100%; border-collapse: collapse; font-size: 14px;">
              <tr>
                <td style="padding: 9px; border-bottom: 1px solid #e2e8f0;">Nomor Ticket</td>
                <td style="padding: 9px; border-bottom: 1px solid #e2e8f0;"><strong>#{ticket.ticket_number}</strong></td>
              </tr>
              <tr>
                <td style="padding: 9px; border-bottom: 1px solid #e2e8f0;">Judul</td>
                <td style="padding: 9px; border-bottom: 1px solid #e2e8f0;">#{ticket.title}</td>
              </tr>
              <tr>
                <td style="padding: 9px; border-bottom: 1px solid #e2e8f0;">Kategori</td>
                <td style="padding: 9px; border-bottom: 1px solid #e2e8f0;">#{category.name}</td>
              </tr>
              <tr>
                <td style="padding: 9px; border-bottom: 1px solid #e2e8f0;">Prioritas</td>
                <td style="padding: 9px; border-bottom: 1px solid #e2e8f0;">#{ticket.priority}</td>
              </tr>
              <tr>
                <td style="padding: 9px;">Status</td>
                <td style="padding: 9px;">#{ticket.status}</td>
              </tr>
            </table>

            <p style="font-size: 14px; line-height: 1.7; margin-top: 24px;">
              Silakan masuk ke aplikasi Helpdesk UPT TIK untuk melihat perkembangan ticket kamu.
            </p>

            <p style="font-size: 14px; line-height: 1.7;">
              Terima kasih,<br>
              <strong>Helpdesk UPT TIK</strong><br>
              Universitas Trunojoyo Madura
            </p>
          </div>

          <div style="padding: 15px; background: #f8fafc; border-top: 1px solid #e2e8f0; text-align: center; font-size: 11px; color: #94a3b8;">
            Email ini dikirim secara otomatis. Mohon tidak membalas email ini.
          </div>

        </div>
      </body>
    </html>
    """)
    |> text_body("""
    HELPDESK UPT TIK - UTM

    Halo #{user.name},

    Ticket kamu berhasil dibuat di Helpdesk UPT TIK.

    DETAIL TICKET
    -------------
    Nomor Ticket : #{ticket.ticket_number}
    Judul        : #{ticket.title}
    Kategori     : #{category_name}
    Prioritas    : #{ticket_priority}
    Status       : #{ticket_status}

    Silakan masuk ke aplikasi Helpdesk UPT TIK untuk melihat perkembangan ticket kamu.

    Terima kasih,
    Helpdesk UPT TIK
    Universitas Trunojoyo Madura
    """)
  end


  def update_status(ticket) do
    user = Accounts.get_user!(ticket.user_id)
    ticket_status =
      case ticket.status do
        "open" ->  "Open"
        "on_progress" ->  "Diproses"
        "done" ->  "Selesai"
         _ ->  "-"
      end

    message =
      case ticket.status do
        "on_progress" -> "Ticket kamu sedang ditangani oleh teknisi Helpdesk UPT TIK."
        "done" -> "Ticket kamu telah selesai ditangani oleh teknisi Helpdesk UPT TIK."
        _ -> "Status ticket kamu telah diperbarui."
      end

    new()
    |> to(user.email)
    |> from({"Helpdesk UPT TIK", "helpdesk@trunojoyo.ac.id"})
    |> subject("Helpdesk PTIK - Status Ticket #{ticket.ticket_number} Telah Berubah")
    |> html_body("""
    <!DOCTYPE html>
    <html>
      <body style="margin: 0; padding: 20px; background-color: #f1f5f9; font-family: Arial, sans-serif; color: #334155;">
        <div style="max-width: 560px; margin: 20px auto; background: #ffffff; border: 1px solid #e2e8f0; border-radius: 8px; overflow: hidden;">

          <div style="background: #1d4ed8; padding: 20px; color: #ffffff;">
            <h2 style="margin: 0;">Helpdesk UPT TIK</h2>
            <p style="margin: 5px 0 0; font-size: 12px;">Universitas Trunojoyo Madura</p>
          </div>

          <div style="padding: 24px;">
            <h3 style="color: #0f172a;">Status Ticket Diperbarui</h3>

            <p>Halo #{user.name},</p>

            <p style="line-height: 1.7;">#{message}</p>

            <table style="width: 100%; border-collapse: collapse; font-size: 14px;">
              <tr>
                <td style="padding: 9px; border-bottom: 1px solid #e2e8f0;">Nomor Ticket</td>
                <td style="padding: 9px; border-bottom: 1px solid #e2e8f0;"><strong>#{ticket.ticket_number}</strong></td>
              </tr>
              <tr>
                <td style="padding: 9px; border-bottom: 1px solid #e2e8f0;">Judul</td>
                <td style="padding: 9px; border-bottom: 1px solid #e2e8f0;">#{ticket.title}</td>
              </tr>
              <tr>
                <td style="padding: 9px;">Status</td>
                <td style="padding: 9px;"><strong>#{ticket_status}</strong></td>
              </tr>
            </table>

            <p style="font-size: 14px; line-height: 1.7; margin-top: 24px;">
              Silakan masuk ke aplikasi Helpdesk UPT TIK untuk melihat perkembangan ticket kamu.
            </p>

            <p style="font-size: 14px; line-height: 1.7;">
              Terima kasih,<br>
              <strong>Helpdesk UPT TIK</strong><br>
              Universitas Trunojoyo Madura
            </p>
          </div>

          <div style="padding: 15px; background: #f8fafc; border-top: 1px solid #e2e8f0; text-align: center; font-size: 11px; color: #94a3b8;">
            Email ini dikirim secara otomatis. Mohon tidak membalas email ini.
          </div>

        </div>
      </body>
    </html>
    """)
    |> text_body("""
    HELPDESK UPT TIK - UTM

    Halo #{user.name},

    #{message}

    DETAIL TICKET
    -------------
    Nomor Ticket : #{ticket.ticket_number}
    Judul        : #{ticket.title}
    Status       : #{ticket_status}

    Silakan masuk ke aplikasi Helpdesk UPT TIK untuk melihat perkembangan ticket kamu.

    Terima kasih,
    Helpdesk UPT TIK
    Universitas Trunojoyo Madura
    """)
  end
end

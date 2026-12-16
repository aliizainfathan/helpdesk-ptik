# Helpdesk PTIK UTM

**Sistem Informasi Layanan Helpdesk dan Manajemen Pengaduan Teknologi Informasi UPT TIK Universitas Trunojoyo Madura**

![Phoenix Framework](https://img.shields.io/badge/Phoenix-1.8-orange?logo=phoenixframework)
![Elixir](https://img.shields.io/badge/Elixir-1.19-purple?logo=elixir)
![LiveView](https://img.shields.io/badge/Phoenix%20LiveView-1.2-purple)
![PostgreSQL](https://img.shields.io/badge/Database-PostgreSQL-blue?logo=postgresql)
![Tailwind CSS](https://img.shields.io/badge/Styling-Tailwind%20CSS-38B2AC?logo=tailwindcss)

## 📖 Tentang Project

**Helpdesk PTIK UTM** merupakan aplikasi berbasis web yang dikembangkan untuk mendukung proses pelayanan, pengaduan, dan penanganan permasalahan teknologi informasi di lingkungan Universitas Trunojoyo Madura, khususnya pada Unit Pelaksana Teknis Teknologi Informasi dan Komunikasi (UPT TIK).

Aplikasi ini dirancang untuk mempermudah civitas akademika dalam menyampaikan kendala terkait layanan teknologi informasi, membantu teknisi dalam mengelola dan menyelesaikan tiket pengaduan, serta memberikan administrator kemampuan untuk mengelola pengguna, kategori layanan, permintaan registrasi, dan aktivitas operasional helpdesk.

Sistem menggunakan mekanisme **Ticketing System** sebagai pusat pengelolaan pengaduan, dilengkapi dengan komunikasi real-time, notifikasi, manajemen pengguna, serta fitur sesi pendampingan teknisi.

Project ini dikembangkan sebagai bagian dari kegiatan magang di UPT TIK Pusat Komputer Universitas Trunojoyo Madura.

## 🎯 Tujuan Pengembangan

- Mempermudah civitas akademika dalam menyampaikan pengaduan permasalahan teknologi informasi.
- Memusatkan pengelolaan pengaduan melalui sistem tiket yang terstruktur.
- Mempermudah teknisi dalam memantau, merespons, dan menyelesaikan permasalahan pengguna.
- Meningkatkan komunikasi antara pengguna dan teknisi melalui fitur percakapan real-time.
- Mempermudah administrator dalam mengelola akun, teknisi, kategori layanan, dan permintaan registrasi.
- Meningkatkan transparansi proses penanganan pengaduan melalui riwayat dan status tiket.

## Fitur Aplikasi

Aplikasi memiliki tiga hak akses utama (role), yaitu User, Teknisi, dan Admin.

### 1. User (Pengguna)

Pengguna merupakan civitas akademika Universitas Trunojoyo Madura yang menggunakan layanan helpdesk untuk menyampaikan permasalahan teknologi informasi.

**Autentikasi dan Akun**
- Registrasi akun melalui proses verifikasi identitas mahasiswa.
- Verifikasi kode OTP melalui email.
- Unggah Kartu Tanda Mahasiswa (KTM) sebagai persyaratan registrasi.
- Login menggunakan email dan password.
- Login menggunakan Google OAuth.
- Lupa password dan reset password menggunakan OTP.
- Pengelolaan profil pengguna.

**Manajemen Tiket**
- Membuat tiket pengaduan baru.
- Memilih kategori layanan.
- Menentukan prioritas permasalahan.
- Menambahkan judul dan deskripsi kendala.
- Mengunggah lampiran pendukung.
- Melihat daftar dan detail tiket.
- Memantau status penanganan tiket.
- Melihat informasi teknisi yang menangani tiket.
- Melihat riwayat perubahan status tiket.
- Mengarsipkan tiket.
- Memulihkan tiket yang telah diarsipkan.
- Mengelola tiket yang telah dihapus melalui mekanisme soft delete.

**Komunikasi**
- Melakukan percakapan langsung dengan teknisi melalui tiket.
- Mengirim dan menerima pesan secara real-time.
- Mendapatkan notifikasi pesan baru.
- Mendapatkan notifikasi perubahan status tiket.
- Melihat riwayat percakapan.

**Sesi Pendampingan**
- Mengajukan sesi pendampingan dengan teknisi.
- Memilih metode pendampingan secara langsung (onsite) atau jarak jauh (remote).
- Menyampaikan alasan dan kebutuhan pendampingan.
- Melihat jadwal sesi pendampingan.
- Mengakses tautan pertemuan online apabila tersedia.
- Memantau status permintaan sesi pendampingan.

### 2. Teknisi (Technician)

Teknisi bertanggung jawab untuk menangani pengaduan dan memberikan solusi atas permasalahan teknologi informasi yang disampaikan oleh pengguna.

**Dashboard dan Manajemen Tiket**
- Melihat ringkasan tiket yang ditangani.
- Melihat seluruh tiket yang tersedia sesuai kewenangan.
- Melihat tiket berdasarkan status penanganan.
- Mengelola tiket dalam tampilan Kanban.
- Melihat detail pengaduan pengguna.
- Melihat lampiran pendukung tiket.
- Memperbarui status tiket.
- Menyampaikan hasil penyelesaian permasalahan.
- Mengisi ringkasan penyelesaian (*resolution summary*).
- Melihat riwayat penanganan tiket.

**Komunikasi dengan Pengguna**
- Melakukan percakapan dengan pengguna melalui tiket.
- Mengirim dan menerima pesan secara real-time.
- Mendapatkan notifikasi pesan baru.
- Menggunakan rekomendasi pesan untuk mempercepat komunikasi.
- Melihat riwayat percakapan dengan pengguna.

**Manajemen Sesi Pendampingan**
- Melihat permintaan sesi pendampingan.
- Menyetujui dan mengatur jadwal pendampingan.
- Menentukan metode pendampingan.
- Menambahkan tautan pertemuan untuk sesi remote.
- Memperbarui status sesi pendampingan.
- Menandai sesi pendampingan yang telah selesai.

**Pengelolaan Tiket**
- Melihat tiket berdasarkan kategori keahlian.
- Memantau tiket yang sedang dalam proses.
- Mengelola tiket yang telah selesai.
- Mengarsipkan tiket sesuai kebutuhan.

### 3. Admin (Administrator)

Administrator memiliki kewenangan untuk mengelola data dan aktivitas operasional aplikasi Helpdesk PTIK.

**Dashboard Administrator**
- Melihat ringkasan aktivitas helpdesk.
- Memantau jumlah tiket.
- Melihat informasi dan aktivitas pengguna.
- Melihat notifikasi administrasi.
- Memantau permintaan registrasi akun.

**Manajemen Pengguna**
- Melihat seluruh data pengguna.
- Melakukan pencarian berdasarkan nama, email, NIM, dan NIP.
- Melakukan penyaringan berdasarkan role dan jenis profil.
- Mengelola data pengguna.
- Melihat informasi profil mahasiswa dan staf.
- Mengelola akun teknisi.
- Mengatur kategori keahlian teknisi.

**Manajemen Kategori Layanan**
- Melihat daftar kategori layanan.
- Menambahkan kategori layanan.
- Mengubah informasi kategori.
- Menghapus kategori yang tidak digunakan.
- Melihat informasi teknisi berdasarkan kategori keahlian.

**Manajemen Registrasi**
- Melihat permintaan registrasi akun baru.
- Memeriksa informasi identitas mahasiswa.
- Melihat dokumen KTM yang diunggah.
- Menyetujui permintaan registrasi.
- Menolak permintaan registrasi.
- Mengelola proses verifikasi akun.

**Manajemen Notifikasi**
- Menerima notifikasi permintaan registrasi.
- Melihat aktivitas administrasi.
- Menandai notifikasi sebagai telah dibaca.
- Mengelola notifikasi.

## Kategori Layanan

Helpdesk PTIK menyediakan empat kategori layanan utama untuk mengelompokkan permasalahan yang disampaikan pengguna.

| Kategori | Deskripsi |
|---|---|
| Layanan | Permasalahan dan permintaan bantuan terkait layanan teknologi informasi UPT TIK. |
| Software Development (SD) | Permasalahan, pengembangan, dan dukungan aplikasi atau perangkat lunak. |
| Site Reliability | Permasalahan terkait keandalan, ketersediaan, dan infrastruktur layanan sistem. |
| Network | Permasalahan konektivitas, jaringan internet, dan infrastruktur jaringan. |

##  Alur Kerja Sistem

Secara umum, proses penanganan pengaduan dalam aplikasi berjalan melalui tahapan berikut:

1. Pengguna melakukan login ke aplikasi.
2. Pengguna membuat tiket pengaduan dengan mengisi informasi permasalahan.
3. Sistem menyimpan tiket dan menentukan teknisi berdasarkan kategori keahlian.
4. Teknisi menerima dan memeriksa tiket yang ditugaskan.
5. Pengguna dan teknisi dapat berkomunikasi melalui fitur percakapan.
6. Teknisi melakukan penanganan terhadap permasalahan.
7. Teknisi memperbarui status tiket dan memberikan ringkasan penyelesaian.
8. Pengguna dapat melihat hasil penanganan tiket.

**Status tiket:**
- `Open` — Tiket baru dibuat dan menunggu penanganan.
- `On Progress` — Tiket sedang ditangani oleh teknisi.
- `Done` — Permasalahan telah diselesaikan.

## Teknologi yang Digunakan

Aplikasi dikembangkan menggunakan teknologi berikut:

| Teknologi | Kegunaan |
|---|---|
| Elixir | Bahasa pemrograman utama untuk backend. |
| Phoenix Framework | Framework pengembangan aplikasi web. |
| Phoenix LiveView | Membangun antarmuka interaktif dan real-time tanpa React. |
| Ecto | ORM dan pengelolaan database. |
| PostgreSQL | Sistem manajemen basis data relasional. |
| Tailwind CSS | Framework styling antarmuka. |
| Heroicons | Ikon antarmuka aplikasi. |
| Iconify | Penyedia koleksi ikon tambahan. |
| MinIO | Penyimpanan objek untuk lampiran dan dokumen. |
| Google OAuth | Autentikasi menggunakan akun Google. |
| Swoosh | Pengelolaan pengiriman email. |
| Phoenix PubSub | Komunikasi dan pembaruan data real-time. |
| Phoenix Presence | Pelacakan kehadiran pengguna pada fitur komunikasi. |

### Arsitektur Teknologi

Aplikasi menggunakan arsitektur berbasis Phoenix LiveView. Interaksi antarmuka diproses melalui server sehingga perubahan data dapat ditampilkan secara langsung tanpa memerlukan framework frontend terpisah seperti React.

##  Tampilan Aplikasi

Aplikasi menyediakan antarmuka yang responsif dengan desain modern dan konsisten.

Fitur antarmuka meliputi:
- Dashboard berdasarkan hak akses pengguna.
- Sidebar navigasi.
- Navbar dan menu profil.
- Mode terang (*Light Mode*) dan mode gelap (*Dark Mode*).
- Komponen modal untuk konfirmasi dan pengelolaan data.
- Notifikasi interaktif.
- Tampilan Kanban untuk pengelolaan tiket teknisi.
- Tampilan responsif untuk berbagai ukuran layar.
- Indikator loading saat proses aplikasi berlangsung.

## Persyaratan Sistem

Sebelum menjalankan aplikasi, pastikan perangkat telah memiliki:

- Elixir dan Erlang/OTP.
- PostgreSQL.
- Git.
- Node.js dan npm untuk kebutuhan asset frontend.
- MinIO atau layanan penyimpanan objek yang kompatibel.
- Akun SMTP untuk pengiriman email.
- Konfigurasi OAuth Google apabila fitur login Google digunakan.

## Instalasi dan Menjalankan Aplikasi

### 1. Clone Repository

```bash
git clone https://github.com/aliizainfathan/helpdesk-ptik.git
```

Masuk ke direktori project:

```bash
cd helpdesk-ptik
```

### 2. Instalasi Dependencies

```bash
mix deps.get
```

### 3. Konfigurasi Environment

Siapkan konfigurasi environment sesuai kebutuhan aplikasi.

Beberapa layanan eksternal yang perlu dikonfigurasi meliputi:

- Database PostgreSQL.
- SMTP untuk pengiriman email.
- Google OAuth Client ID dan Client Secret.
- MinIO Endpoint, Access Key, dan Secret Key.

Sesuaikan nilai konfigurasi dengan environment yang digunakan dan konfigurasi aplikasi pada direktori `config/`.


### 4. Membuat Database

```bash
mix ecto.create
```

### 5. Menjalankan Migrasi Database

```bash
mix ecto.migrate
```

### 6. Menjalankan Aplikasi

```bash
mix phx.server
```

Atau melalui IEx:

```bash
iex -S mix phx.server
```

Aplikasi dapat diakses melalui browser:

```text
http://localhost:4000
```


## Hak Akses Pengguna

Sistem menerapkan pembagian hak akses berdasarkan role.

| Role | Hak Akses |
|---|---|
| User | Membuat tiket, melihat tiket, berkomunikasi dengan teknisi, mengajukan sesi pendampingan, dan mengelola profil. |
| Technician | Mengelola tiket penanganan, berkomunikasi dengan pengguna, dan mengelola sesi pendampingan. |
| Admin | Mengelola pengguna, teknisi, kategori, registrasi, dan aktivitas administrasi. |

## 👨‍💻 Developer

**Helpdesk PTIK UTM**

Dikembangkan sebagai project magang di:

**UPT TIK Pusat Komputer**  
**Universitas Trunojoyo Madura**

Repository:  
https://github.com/aliizainfathan/helpdesk-ptik

## Lisensi

Project ini dikembangkan untuk mendukung kebutuhan layanan teknologi informasi di lingkungan Universitas Trunojoyo Madura.

Penggunaan, distribusi, dan pengembangan lebih lanjut mengikuti ketentuan dari pihak pengelola project dan institusi terkait.

---

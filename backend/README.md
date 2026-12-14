# NewsHub Backend

Folder ini berisi implementasi backend NewsHub menggunakan PHP dan MySQL. Backend menyediakan REST API sebagai penghubung antara aplikasi Flutter dan database.

## 1. Struktur Folder

```text
backend/
├── newshub_api/
│   ├── admin.php
│   ├── auth.php
│   ├── config.php
│   ├── helpers.php
│   ├── index.php
│   ├── interaction.php
│   └── news.php
│
├── schema.sql
└── README.md
```

## 2. Fungsi File

| File | Fungsi |
|---|---|
| index.php | Entry point REST API dan routing |
| config.php | Konfigurasi koneksi database |
| helpers.php | Fungsi bantuan, query, respons JSON, dan autentikasi |
| auth.php | Proses autentikasi |
| news.php | Pengelolaan berita |
| interaction.php | Interaksi pengguna terhadap berita |
| admin.php | Operasi administrasi |
| schema.sql | Struktur dan data awal database |

## 3. Database

Nama database: `newshub_rbac`

Database terdiri dari tujuh tabel:

1. users
2. sessions
3. categories
4. articles
5. comments
6. reactions
7. bookmarks

Import file `schema.sql` melalui phpMyAdmin sebelum menjalankan API.

## 4. Konfigurasi Database

Buat file `newshub_api/config.php` secara lokal.

Sesuaikan host, port, nama database, username, dan password MySQL.

Jangan mengunggah file konfigurasi yang berisi kredensial asli ke GitHub.

## 5. Menjalankan Backend

Buka terminal pada folder backend:

```bash
php -S 0.0.0.0:8000
```

Endpoint utama:

```text
http://localhost:8000/newshub_api/index.php
```

Tes koneksi:

```text
http://localhost:8000/newshub_api/index.php?action=health
```

Tes berita:

```text
http://localhost:8000/newshub_api/index.php?action=articles
```

Tes kategori:

```text
http://localhost:8000/newshub_api/index.php?action=categories
```

## 6. Catatan Pengembangan

- Pastikan MySQL aktif sebelum menjalankan API.
- Gunakan akun database aplikasi dengan hak akses yang sesuai.
- Periksa respons JSON ketika menguji endpoint.
- Gunakan token autentikasi untuk endpoint yang membutuhkan login.
- Sesuaikan konfigurasi CORS dengan origin aplikasi Flutter Web.


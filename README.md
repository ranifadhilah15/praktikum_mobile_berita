# NewsHub

**Aplikasi Berita Digital Berbasis Flutter, PHP, dan MySQL**

<p align="center">
  <strong>Kelompok 3 | Praktikum Pemrograman Mobile</strong>
</p>

## Tentang NewsHub

NewsHub merupakan aplikasi berita digital yang dikembangkan menggunakan Flutter sebagai frontend, PHP sebagai backend, dan MySQL sebagai sistem pengelolaan basis data.

Aplikasi ini menyediakan layanan membaca dan mengelola berita dengan sistem hak akses berdasarkan tiga jenis pengguna, yaitu Guest, Admin, dan Member.

NewsHub mengintegrasikan REST API untuk menghubungkan aplikasi Flutter dengan database MySQL. Sistem ini juga menerapkan autentikasi pengguna dan pengelolaan data berita melalui operasi CRUD (Create, Read, Update, Delete).

## Teknologi yang Digunakan

| Teknologi | Fungsi |
|---|---|
| Flutter | Pengembangan antarmuka aplikasi |
| Dart | Bahasa pemrograman Flutter |
| PHP 8.3 | Pengembangan backend |
| MySQL 8.x | Pengelolaan database |
| PDO | Koneksi PHP dengan MySQL |
| REST API | Komunikasi frontend dan backend |
| Git & GitHub | Version control dan kolaborasi |

## Fitur Aplikasi

### Guest
- Melihat daftar berita.
- Membaca detail berita.
- Menjelajahi kategori berita.
- Mengakses halaman login dan registrasi.

### Member
- Melakukan registrasi dan login.
- Membaca berita.
- Memberikan komentar.
- Memberikan reaksi like dan dislike.
- Menyimpan berita menggunakan fitur bookmark.

### Admin
- Mengakses dashboard Admin.
- Mengelola berita.
- Mengelola kategori.
- Mengelola pengguna.
- Melakukan moderasi komentar.

*Catatan: Fitur mengikuti implementasi pada kode aplikasi.*

## Struktur Proyek

```text
praktikum_berita/
│
├── backend/
│   ├── newshub_api/
│   │   ├── admin.php
│   │   ├── auth.php
│   │   ├── config.php
│   │   ├── helpers.php
│   │   ├── index.php
│   │   ├── interaction.php
│   │   └── news.php
│   │
│   ├── schema.sql
│   └── README.md
│
├── project_berita/
│   ├── lib/
│   │   ├── admin.dart
│   │   ├── api.dart
│   │   ├── auth.dart
│   │   ├── main.dart
│   │   ├── member.dart
│   │   ├── reader.dart
│   │   └── ui.dart
│   │
│   ├── android/
│   ├── ios/
│   ├── web/
│   ├── pubspec.yaml
│   └── pubspec.lock
│
└── README.md
```

## Persyaratan Sistem

Sebelum menjalankan aplikasi, siapkan:

- PHP 8.3 atau versi kompatibel.
- MySQL 8.x atau versi kompatibel.
- Flutter SDK.
- Dart SDK.
- Visual Studio Code.
- Laragon atau server lokal lainnya.
- Google Chrome atau browser yang mendukung Flutter Web.

## Instalasi dan Konfigurasi

### 1. Clone Repository

```bash
git clone https://github.com/ranifadhilah15/praktikum_mobile_berita.git
cd praktikum_mobile_berita
```

### 2. Konfigurasi Database

1. Jalankan MySQL melalui Laragon.
2. Buka phpMyAdmin.
3. Buat database dengan nama `newshub_rbac`.
4. Pilih database tersebut.
5. Import file `backend/schema.sql`.
6. Pastikan tujuh tabel berhasil dibuat.

Tabel database:

- users
- sessions
- categories
- articles
- comments
- reactions
- bookmarks

### 3. Konfigurasi Backend

Buat file `config.php` di dalam folder `backend/newshub_api/`.

File tersebut digunakan untuk mengatur koneksi PHP dengan MySQL menggunakan PDO.

Sesuaikan konfigurasi berikut dengan akun database lokal:

```php
<?php

function db(): PDO
{
    static $connection = null;

    if ($connection instanceof PDO) {
        return $connection;
    }

    $host = '127.0.0.1';
    $port = '3306';
    $dbname = 'newshub_rbac';
    $username = 'USERNAME_DATABASE';
    $password = 'PASSWORD_DATABASE';

    $connection = new PDO(
        "mysql:host=$host;port=$port;dbname=$dbname;charset=utf8mb4",
        $username,
        $password,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false
        ]
    );

    return $connection;
}
```

**Penting:** File `config.php` berisi kredensial database. Jangan mengunggah file tersebut ke repository publik. Pastikan file sudah masuk `.gitignore`.

### 4. Menjalankan Backend

Buka terminal pada folder utama proyek:

```bash
cd backend
php -S 0.0.0.0:8000
```

Endpoint utama:

```text
http://localhost:8000/newshub_api/index.php
```

Pengujian koneksi PHP dan MySQL:

```text
http://localhost:8000/newshub_api/index.php?action=health
```

Pengujian data berita:

```text
http://localhost:8000/newshub_api/index.php?action=articles
```

### 5. Menjalankan Flutter

Buka terminal baru:

```bash
cd project_berita
flutter pub get
flutter run -d chrome
```

Pastikan server PHP dan MySQL tetap aktif selama aplikasi digunakan.

### 6. Konfigurasi URL API

Pengaturan alamat API terdapat pada:

```text
project_berita/lib/api.dart
```

Alamat API berdasarkan perangkat:

| Platform | Base URL |
|---|---|
| Flutter Web | http://localhost:8000/newshub_api/index.php |
| Android Emulator | http://10.0.2.2:8000/newshub_api/index.php |

Sesuaikan alamat API dengan perangkat yang digunakan.

## Struktur Database

Database `newshub_rbac` memiliki tujuh tabel utama:

| Tabel | Keterangan |
|---|---|
| users | Menyimpan data pengguna dan role |
| sessions | Mengelola sesi autentikasi |
| categories | Menyimpan kategori berita |
| articles | Menyimpan data berita |
| comments | Menyimpan komentar |
| reactions | Menyimpan reaksi pengguna |
| bookmarks | Menyimpan berita yang disimpan |

## REST API

Backend menggunakan REST API dengan endpoint utama:

```text
/newshub_api/index.php
```

Parameter `action` digunakan untuk menentukan proses yang dijalankan.

Contoh endpoint:

| Method | Action | Fungsi |
|---|---|---|
| GET | health | Memeriksa koneksi PHP dan MySQL |
| GET | articles | Mengambil daftar berita |
| GET | categories | Mengambil kategori berita |
| POST | login | Login pengguna |
| POST | register | Registrasi pengguna |
| POST | logout | Logout pengguna |

Endpoint lainnya mengikuti implementasi pada masing-masing modul backend.

## Pengujian Sistem

Pengujian aplikasi mencakup:

- Koneksi PHP dengan MySQL.
- Pengambilan data berita dari database.
- Pengambilan kategori berita.
- Registrasi dan login pengguna.
- Pengujian hak akses Guest, Admin, dan Member.
- Operasi CRUD berita.
- Interaksi komentar, like, dislike, dan bookmark.
- Integrasi REST API dengan Flutter.

## Version Control

Pengelolaan source code menggunakan Git dan GitHub.

Repository menerapkan pembagian branch:

- `main`: versi utama proyek.
- `develop`: integrasi pengembangan.
- `feature/*`: pengembangan fitur berdasarkan modul.

Perubahan kode dikelola melalui commit, push, dan Pull Request sesuai alur kolaborasi kelompok.

## Identitas Kelompok

**Kelompok:** 3  
**Mata Kuliah:** Praktikum Pemrograman Mobile  
**Universitas:** Universitas Harapan Bangsa

### Anggota Kelompok

1. Rani Fadhilah
2. Fatimah Zahro
3. Defni Muflikhatun Fajriyah
4. Imam Faozi

## Repository

Source code proyek dapat diakses melalui:

[GitHub - praktikum_mobile_berita](https://github.com/ranifadhilah15/praktikum_mobile_berita)

---

**NewsHub | Kelompok 3**

Aplikasi berita digital berbasis Flutter, PHP, dan MySQL.

# HeelsRent

Sistem Informasi Persewaan Sepatu Heels — aplikasi berbasis web dan mobile untuk mengelola katalog unit sepatu heels, ketersediaan ukuran, tinggi hak, tarif sewa harian, dan transaksi penyewaan pelanggan secara real-time. Proyek individu MK Mobile and Web Application Development, Kelas A1, Semester Ganjil 2026/2027.

## Identitas

- **Nama:** Sandra Dwi Agustina
- **NIM:** 23.01.55.0008
- **Kelas:** A1
- **Mata Kuliah:** Mobile and Web Application Development
- **Pengampu:** Jeffri Alfa Razaq & Dwi Budi Santoso

## Deskripsi Singkat

HeelsRent adalah sistem informasi manajemen persewaan sepatu heels dan ankle boots wanita yang membantu pemilik/admin mengelola inventaris unit, foto katalog, ukuran sepatu, tinggi hak, status ketersediaan, serta pemrosesan pesanan sewa secara digital. Aplikasi dibangun menggunakan Flutter dan di-deploy ke Firebase Hosting agar dapat diakses secara responsif baik melalui perangkat mobile maupun desktop/web (Chrome).

**Masalah yang diselesaikan:**
1. Pencatatan ketersediaan unit heels, ukuran, dan jadwal sewa yang manual serta rentan bentrok jadwal
2. Kurangnya media katalog visual yang menampilkan detail tinggi hak, ukuran, dan harga sewa secara transparan bagi calon penyewa
3. Rekapitulasi transaksi penyewaan dan perubahan status ketersediaan unit yang lambat

**Pengguna utama:** Admin/pemilik persewaan heels (CRUD katalog unit sepatu, unggah tautan foto produk, kelola status ketersediaan & konfirmasi penyewaan). Pengguna sekunder: Pelanggan (eksplorasi katalog bergambar, filter pencarian, pengajuan sewa).

## Tautan

- **Live Web App (Firebase Hosting):** https://heels-rent.web.app
- **Repository GitHub:** https://github.com/sandradwi18/heels_rent
- **Desain Figma (Wireframe Minggu 4):** https://www.figma.com/design/PFLuopLPVjNlw911TWMTyW/23.01.55.0008-HeelsRent-wireframe?node-id=0-1&t=n622tWlYJBH6BSoz-1

## Cara Menjalankan

    # Pastikan Flutter SDK terpasang dan terdeteksi
    flutter doctor

    # Masuk ke folder project
    cd heels_rent

    # Install dependencies
    flutter pub get

    # Jalankan di Chrome (mode development)
    flutter run -d chrome

    # Build & deploy ke Firebase Hosting
    flutter build web --release --no-wasm-dry-run
    firebase deploy --only hosting
### Akun Demo

Aplikasi menggunakan **Firebase Authentication** yang terintegrasi dengan koleksi `users` pada **Cloud Firestore** untuk memisahkan hak akses antara Admin dan Pelanggan. Gunakan kredensial akun simulasi berikut untuk menguji aplikasi pada **`https://heels-rent.web.app`**:

| Peran (Role) | Email | Password | Hak Akses Utama |
|--------------|-------|----------|-----------------|
| **Admin** | `admin@heelsrent.com` | `admin123` | Kelola katalog heels (Tambah, Ubah, Hapus varian & URL foto), ubah status ketersediaan unit, dan konfirmasi/kelola seluruh pesanan sewa |
| **Pelanggan** | `pelanggan@heelsrent.com` | `pelanggan123` | Eksplorasi katalog sepatu heels & ankle boots, cek ukuran/tinggi hak/harga, ajukan pesanan sewa, dan pantau status penyewaan |

### Tabel Uji Coba Sistem 

| # | Skenario Pengujian | Langkah Pengujian | Hasil yang Diharapkan | Hasil Uji |
|---|--------------------|-------------------|-----------------------|-----------|
| 1 | Login Akun Demo Admin | Masuk menggunakan `admin@heelsrent.com` / `admin123` | Masuk ke tampilan Admin dengan tombol **+ Tambah Varian**, ikon Edit, dan Hapus aktif | ✅ Lulus |
| 2 | Login Akun Demo Pelanggan | Masuk menggunakan `pelanggan@heelsrent.com` / `pelanggan123` | Masuk ke tampilan Pelanggan dengan tombol **Sewa Sekarang** pada unit tersedia | ✅ Lulus |
| 3 | CRUD & Sinkronisasi Real-time | Admin menambah/mengubah unit heels dan URL gambar | Perubahan langsung muncul di layar Pelanggan tanpa perlu memuat ulang halaman | ✅ Lulus |
| 4 | Pengajuan Pesanan Sewa | Pelanggan memilih heels tersedia, mengisi tanggal & durasi sewa | Total biaya dihitung otomatis, dokumen masuk ke collection `orders` di Firestore | ✅ Lulus |
| 5 | Persistensi Data & Hosting | Tekan **F5** pada `https://heels-rent.web.app` | Sesi login, daftar katalog bergambar, dan riwayat pesanan tetap tersimpan permanen | ✅ Lulus |

### Akun Simulasi & Login

Aplikasi menggunakan **Firebase Authentication** dengan pemisahan hak akses (*multi-role*) berdasarkan profil pengguna di Cloud Firestore:
- **Pelanggan:** Dapat mendaftar langsung melalui halaman **Daftar** menggunakan email dan password simulasi, lalu login untuk melihat katalog dan membuat pesanan sewa.
- **Admin:** Akun dengan field `peran: "admin"` pada dokumen `users/{uid}` di Cloud Firestore untuk mengakses panel kelola katalog (Tambah, Ubah, Hapus varian heels) dan manajemen pesanan.

## Fitur Utama (MVP)

| No | Fitur | Prioritas | Status |
|----|-------|-----------|--------|
| 1 | Login & Register dengan validasi email/password (Firebase Auth) | Must | ✅ |
| 2 | Multi-role access control (Admin & Pelanggan) | Must | ✅ |
| 3 | Katalog sepatu heels bergambar dengan pencarian & filter | Must | ✅ |
| 4 | CRUD unit heels (kode, nama, ukuran, tinggi hak, harga/hari, URL foto) | Must | ✅ |
| 5 | Pengajuan pesanan sewa dengan validasi tanggal & ketersediaan | Must | ✅ |
| 6 | Sinkronisasi data real-time menggunakan Cloud Firestore (`StreamBuilder`) | Must | ✅ |
| 7 | Tampilan responsif Web & Mobile | Should | ✅ |
| 8 | Deployment produksi online via Firebase Hosting | Should | ✅ |
| 9 | Payment gateway otomatis | Won't | — |
| 10 | Notifikasi WhatsApp otomatis | Won't | — |

## Tech Stack

| Komponen | Teknologi |
|----------|-----------|
| Framework | Flutter (channel stable) |
| Bahasa | Dart |
| State & Data Stream | StreamBuilder + Cloud Firestore Real-time Listeners |
| Target Platform | Web (Chrome / Firebase Hosting) — Mobile Responsive |
| Desain UI | Figma & Material 3 |
| Version Control | Git + GitHub |
| Backend & Hosting | Firebase Spark — Authentication, Cloud Firestore, Firebase Hosting |

## Struktur Database Firestore

Tiga collection aktif di Cloud Firestore untuk mendukung operasional persewaan:

| Collection | Doc ID | Field Utama |
|---|---|---|
| `users` | `uid` Firebase Auth | `id_pengguna`, `nama_lengkap`, `email`, `peran`, `dibuat_pada` |
| `heels` | kode unit (`HR-01` …) | `kode`, `nama`, `size`, `tinggi_hak`, `harga_per_hari`, `tersedia`, `gambar_url`, `dibuat_pada` |
| `orders` | auto-ID | `id_pesanan`, `id_pengguna`, `kode_heels`, `nama_heels`, `nama_pelanggan`, `tanggal_sewa`, `durasi_hari`, `total_harga`, `status`, `dibuat_pada` |

`nama_heels` di-denormalisasi ke dalam dokumen `orders` agar riwayat penyewaan dapat ditampilkan dalam satu kali pembacaan tanpa operasi JOIN.

Security Rules Firestore yang diterapkan:

    rules_version = '2';
    service cloud.firestore {
      match /databases/{database}/documents {
        match /{document=**} {
          allow read, write: if request.auth != null;
        }
      }
    }

## Struktur Project

    heels_rent/
    ├── lib/
    │   ├── main.dart                    # Entry point, UI katalog, form CRUD, & manajemen sewa
    │   ├── firebase_options.dart        # Konfigurasi koneksi proyek Firebase
    │   ├── models/
    │   │   └── heels_item.dart          # Model data unit sepatu heels & pesanan
    │   └── services/
    │       └── layanan_firestore.dart   # Abstraksi CRUD, auto-seed data awal, & stream Firestore
    ├── web/
    │   ├── index.html                   # Entry HTML Flutter Web
    │   └── manifest.json                # Konfigurasi PWA Web App
    ├── test/
    │   └── widget_test.dart             # Pengujian widget aplikasi
    ├── firebase.json                    # Konfigurasi Firebase Hosting
    ├── pubspec.yaml                     # Daftar dependencies Flutter & Firebase
    └── README.md                        # Dokumentasi proyek

## Style Guide

**Warna**

| Elemen | Warna | Kode |
|--------|-------|------|
| Latar layar utama | Krem / Putih lembut | `#FAF7FC` |
| Permukaan kartu | Putih bersih | `#FFFFFF` |
| Aksen utama | Ungu Plum Elegan | `#6D4C8C` |
| Latar badge / aksen lembut | Lavender Muda | `#F3E8FF` |
| Status tersedia | Hijau Lembut | `#2E7D32` / `#E8F5E9` |
| Status disewa / galat | Merah Lembut | `#C62828` / `#FFEBEE` |

**Tipografi & Tata Letak**
- Menggunakan komponen **Material 3** dengan kartu membulat (*rounded cards*), badge kode unit (`HR-xx`), lencana status ketersediaan, serta bingkai gambar proporsional (`BoxFit.contain`) agar siluet sepatu heels tampil utuh.

## Praktikum Cloud Firestore & Deployment

Data katalog dan pesanan tersimpan permanen di Cloud Firestore dan di-hosting secara publik pada **`https://heels-rent.web.app`**.

### Tabel Uji Aplikasi

| # | Kasus uji | Langkah | Hasil yang diharapkan | Status |
|---|-----------|---------|-----------------------|--------|
| 1 | Login & Isolasi Peran | Login sebagai Admin vs Pelanggan | Admin melihat tombol Tambah/Edit/Hapus; Pelanggan melihat tombol Sewa | ✅ Lulus |
| 2 | Tambah Varian Heels | Admin klik **+ Tambah Varian**, isi data & URL gambar | Unit baru muncul real-time di katalog dengan gambar utuh | ✅ Lulus |
| 3 | Pengajuan Sewa | Pelanggan memilih unit tersedia & mengajukan sewa | Dokumen pesanan masuk ke Firestore & status diperbarui | ✅ Lulus |
| 4 | Persistensi Data | Tekan **F5** / *Hard Refresh* di browser | Seluruh data katalog, gambar, dan pesanan tetap tampil | ✅ Lulus |
| 5 | Hosting Produksi | Akses `https://heels-rent.web.app` dari perangkat lain | Aplikasi termuat cepat dan terhubung ke database Firestore | ✅ Lulus |

### Perintah Verifikasi

    flutter analyze
    flutter build web --release --no-wasm-dry-run
    firebase deploy --only hosting

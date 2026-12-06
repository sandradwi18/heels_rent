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

```bash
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

Akun Simulasi & Login
Aplikasi menggunakan Firebase Authentication dengan pemisahan hak akses (multi-role) berdasarkan profil pengguna di Cloud Firestore:

Pelanggan: Dapat mendaftar langsung melalui halaman Daftar menggunakan email dan password simulasi, lalu login untuk melihat katalog dan membuat pesanan sewa.

Admin: Akun dengan field peran: "admin" pada dokumen users/{uid} di Cloud Firestore untuk mengakses panel kelola katalog (Tambah, Ubah, Hapus varian heels) dan manajemen pesanan.


rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}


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
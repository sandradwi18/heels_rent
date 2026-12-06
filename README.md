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

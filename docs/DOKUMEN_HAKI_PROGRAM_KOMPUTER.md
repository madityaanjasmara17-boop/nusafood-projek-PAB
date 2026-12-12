# Dokumen Pendaftaran Hak Cipta Program Komputer (HAKI) — Nusa Food

Dokumen ini disusun sebagai bahan kelengkapan pendaftaran **Hak Cipta Program Komputer** pada Direktorat Jenderal Kekayaan Intelektual (DJKI) melalui portal resmi [`https://e-hakcipta.dgip.go.id/index.php/login`](https://e-hakcipta.dgip.go.id/index.php/login) sesuai panduan **Pertemuan 7** (komponen wajib: **Cover**, **Program**, dan **Manual Penggunaan Program**; batas ukuran berkas PDF maksimal 20 MB saat diunggah).

---

## BAGIAN I — COVER (HALAMAN SAMPUL)

- **Jenis Ciptaan**: Program Komputer (Aplikasi Mobile)
- **Judul Ciptaan**: **Nusa Food — Aplikasi Ensiklopedia Kuliner Tradisional Nusantara**
- **Versi**: 1.0.0
- **Bahasa Pemrograman & Framework**: Dart & Flutter (Material Design 3)
- **Repositori Sumber**: `https://github.com/madityaanjasmara17-boop/nusafood-projek-PAB`
- **Pencipta / Pemegang Hak Cipta**: Tim Pengembang Nusa Food (Program Studi Informatika — Universitas Multi Data Palembang)
- **Tahun Pertama Kali Diumumkan**: 2026

---

## BAGIAN II — PROGRAM KOMPUTER (RINGKASAN & CUPLIKAN KODE SUMBER)

### 2.1 Deskripsi Singkat Program
**Nusa Food** adalah perangkat lunak aplikasi mobile lintas platform berbasis Flutter yang menyajikan ensiklopedia 35 kuliner tradisional Indonesia dari 7 wilayah kepulauan. Program ini menerapkan *Clean Architecture* (`core`, `data`, `logic`, `presentation`), autentikasi lokal dengan hashing SHA-256 (`crypto`), manajemen state reaktif (`provider`), pemantauan konektivitas jaringan real-time (`connectivity_plus`), caching gambar (`cached_network_image`), serta penyimpanan persisten offline (`shared_preferences`).

### 2.2 Struktur Modul Inti Program
- `lib/main.dart`: Titik masuk utama aplikasi, konfigurasi `MultiProvider`, tema dinamis Light/Dark, dan tabel rute (`/splash`, `/onboarding`, `/login`, `/register`, `/main`, `/detail`, `/connectivity`).
- `lib/data/models/food_model.dart` & `user_model.dart`: Entitas data kuliner dan profil pengguna.
- `lib/logic/connectivity_provider.dart`: Layanan pemantau koneksi internet berbasis `connectivity_plus`.
- `lib/presentation/screens/detail/widgets/`: Komponen modular `DetailHeader`, `DetailInfo`, dan `DetailGallery` dengan pratinjau zoom layar penuh.
- `lib/presentation/screens/profile/profile_screen.dart` & `lib/presentation/widgets/profile_info_item.dart`: Manajemen profil, edit nama, pemilih avatar Nusantara, dan *Paspor Rasa Nusantara*.
- `lib/presentation/screens/search/search_screen.dart`: Pencarian *real-time* dengan `ListView.builder` kartu horizontal dan opsi `GridView`.

### 2.3 Cuplikan Kode Sumber Utama (`lib/main.dart`)
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NusaFoodApp());
}
```
*(Seluruh kode sumber lengkap tersedia pada direktori `lib/` dan `assets/` dalam paket repositori ini untuk dikonversi ke lampiran PDF saat pengajuan e-Hak Cipta).*

---

## BAGIAN III — MANUAL PENGGUNAAN PROGRAM

### 3.1 Membuka Aplikasi & Autentikasi
1. Jalankan aplikasi **Nusa Food** pada perangkat Android/iOS/Web.
2. Pada layar **Masuk**, masukkan email & kata sandi terdaftar, ketuk **Daftar Sekarang** untuk membuat akun baru, atau pilih **Jelajahi sebagai Tamu** / **Masuk Cepat dengan Akun Demo (1-Klik)**.

### 3.2 Menjelajahi Kuliner di Beranda
1. Pilih tab **Beranda** untuk melihat daftar kuliner Nusantara.
2. Gunakan chip filter wilayah kepulauan (Sumatera, Jawa, Kalimantan, Sulawesi, Bali, Nusa Tenggara, Maluku & Papua) untuk menyaring hidangan.
3. Ketuk tombol rekomendasi kejutan untuk mendapatkan saran hidangan acak.

### 3.3 Melihat Detail, Galeri, & Mode Masak
1. Ketuk kartu hidangan untuk membuka **Detail Kuliner**.
2. Periksa informasi **Lokasi**, **Jam Sajian**, dan **Kategori** pada kartu metadata.
3. Ketuk **Ringkas / Selengkapnya** pada deskripsi untuk menyesuaikan tampilan teks.
4. Centang bahan pokok dan langkah resep saat memasak, atau ketuk **Mode Masak** untuk tampilan fokus.
5. Gulir ke bagian **Galeri** dan ketuk foto mana pun untuk memperbesarnya (*pinch-to-zoom*).
6. Ketuk ikon **Hati** untuk menyimpan ke Favorit atau ikon **Salin** untuk menyalin resep.

### 3.4 Mencari Hidangan (ListView & GridView)
1. Buka tab **Cari**, lalu ketuk kolom pencarian untuk mengetik nama masakan, kota, bumbu, atau rasa.
2. Gunakan tombol **List / Grid** di sudut kanan hasil untuk beralih tampilan.
3. Ketuk kartu hasil untuk langsung membuka detail dengan animasi transisi *Hero*.

### 3.5 Mengelola Profil & Memeriksa Koneksi Internet
1. Buka tab **Profil** untuk melihat **Paspor Rasa Nusantara** dan statistik aktivitas.
2. Ketuk ikon **Kamera** pada avatar untuk memilih ikon avatar Nusantara, atau ketuk ikon **Pensil** di baris **Nama** untuk memperbarui nama profil.
3. Ketuk **Status Koneksi Internet** untuk memverifikasi kondisi jaringan secara real-time (ikon awan centang hijau saat terhubung, awan silang merah saat luring).
4. Gunakan sakelar **Tema Visual** untuk beralih antara Mode Gelap dan Mode Terang, atau ketuk **Keluar dari Akun** untuk mengakhiri sesi.

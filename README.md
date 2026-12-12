# Nusa Food — Aplikasi Ensiklopedia Kuliner Nusantara (Flutter PAB)

**Nusa Food** adalah aplikasi mobile Flutter berbasis **Material Design 3** dan **Clean Architecture** yang menyajikan 35 kuliner tradisional Indonesia dari 7 wilayah kepulauan Nusantara secara *offline-first*, lengkap dengan autentikasi lokal terenkripsi SHA-256, galeri foto zoomable, pencarian cerdas, profil yang dapat disunting, pemantau koneksi internet real-time, serta dokumentasi rekayasa perangkat lunak & HAKI lengkap.

---

## Fitur Utama

- **Identitas Visual *Rempah Nusantara***: Mendukung **Dark Mode (Charcoal OLED `#121318`)** dan **Light Mode (Warm Sand `#F4F1DE`)** dengan aksen Terracotta `#E07A5F`, Deep Navy Slate `#3D405B`, Forest Emerald `#81B29A`, dan Kunyit Gold `#F2CC8F`, serta ornamen Batik Kawung.
- **5 Layar Inti Sesuai Kurikulum PAB**:
  1. **HomeScreen**: Katalog 35 kuliner khas Nusantara dengan filter kepulauan, kategori, dan rekomendasi kejutan (*Surprise Dish*).
  2. **FoodDetailScreen (Modular 3-Bagian)**: Terdiri dari `DetailHeader` (foto hero paralaks + tombol kembali kaca buram + salin resep + `HeartButton`), `DetailInfo` (3 baris metadata ikon berwarna: Lokasi, Jam Sajian, Kategori + deskripsi *expand/collapse* + checklist bahan & langkah + *Mode Masak Fokus*), dan `DetailGallery` (`CachedNetworkImage` + aset lokal + pratinjau *zoom* layar penuh).
  3. **SearchScreen**: Pencarian *real-time* (debounce 300 ms) lintas nama, kota, provinsi, pulau, bumbu, dan rasa dengan tampilan **`ListView.builder`** kartu horizontal (`ClipRRect`, `Hero`, `GestureDetector`) serta tombol alih **List/GridView**.
  4. **FavoriteScreen**: Penyimpanan favorit persisten per pengguna dengan fitur *Batalkan (Undo)*.
  5. **ProfileScreen**: Banner Batik Kawung dengan `CircleAvatar` + pemilih avatar kamera, baris modular **`ProfileInfoItem`**, **Edit Nama Profil** persisten, **Paspor Rasa Nusantara**, statistik aktivitas, dialog Tentang Aplikasi (`FlutterLogo`), dan konfirmasi keluar akun.
- **Autentikasi Lokal SHA-256 (`LoginScreen` & `RegisterScreen`)**: Validasi `Form`/`TextFormField` dengan `OutlineInputBorder`, toggle visibilitas kata sandi, navigasi `RichText` + `TextSpan` + `TapGestureRecognizer`, Akun Demo 1-Klik, dan Mode Tamu.
- **Pemantau Koneksi Internet (`ConnectivityStatusScreen`)**: Integrasi pustaka `connectivity_plus` + izin `INTERNET` & `ACCESS_NETWORK_STATE` di `AndroidManifest.xml`, menampilkan indikator awan centang hijau (online) dan awan silang merah (offline).

---

## Pustaka Utama (`pubspec.yaml`)

| Pustaka | Kegunaan |
| :--- | :--- |
| `provider` | Manajemen state reaktif (Auth, Food, Favorite, Search, Theme, Connectivity) |
| `shared_preferences` | Penyimpanan lokal persisten (akun, sesi, favorit, tema, riwayat) |
| `crypto` | Enkripsi kata sandi lokal dengan algoritma SHA-256 |
| `google_fonts` | Tipografi modern *Plus Jakarta Sans* |
| `connectivity_plus` | Deteksi status jaringan internet secara *real-time* |
| `cached_network_image` | Pemuatan dan caching gambar daring pada `DetailGallery` |

---

## Dokumentasi Proyek & HAKI

Seluruh dokumentasi sesuai materi perkuliahan tersedia lengkap di repositori ini:

- [`CONTRIBUTING.md`](CONTRIBUTING.md) — Alur kolaborasi tim GitHub & standar **Effective Dart: Documentation**.
- [`docs/DOKUMENTASI_PROSES.md`](docs/DOKUMENTASI_PROSES.md) — 5 kategori Dokumentasi Proses (Perencanaan, Laporan, Standar, Lembar Kerja, Memo).
- [`docs/DOKUMENTASI_PRODUK_USER.md`](docs/DOKUMENTASI_PRODUK_USER.md) — 5 sub-kategori Dokumentasi Pengguna (Functional Description, Installation, Introductory Manual, Reference Manual, Admin Guide).
- [`docs/DOKUMENTASI_PRODUK_SYSTEM.md`](docs/DOKUMENTASI_PRODUK_SYSTEM.md) — SRS, arsitektur sistem, model data, dan *Final Acceptance Test Plan*.
- [`docs/DOKUMEN_HAKI_PROGRAM_KOMPUTER.md`](docs/DOKUMEN_HAKI_PROGRAM_KOMPUTER.md) — Kelengkapan pengajuan e-Hak Cipta Program Komputer DJKI (Cover, Program, Manual Penggunaan).

---

## Cara Menjalankan Proyek

```bash
# 1. Unduh seluruh dependensi
flutter pub get

# 2. Periksa kepatuhan Effective Dart & analisis statis
flutter analyze

# 3. Jalankan pengujian unit & widget
flutter test

# 4. Jalankan aplikasi di emulator atau perangkat
flutter run
```

> **Catatan Pengumpulan Proyek**: Sebelum membuat arsip `.zip` baru, selalu jalankan `flutter clean` agar folder sementara (`build/`, `.dart_tool/`) tidak ikut terkompresi.

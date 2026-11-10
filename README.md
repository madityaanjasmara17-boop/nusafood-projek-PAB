# 🍲 Nusa Food — Eksplorasi Kuliner Nusantara

> **Aplikasi Eksplorasi Kuliner Tradisional Nusantara Berbasis Flutter**  
> Proyek Pemrograman Aplikasi Bergerak (PAB) — Offline-First, Clean Architecture & Fully Responsive Multi-Device.

---

## 🌟 Tentang Proyek

**Nusa Food** adalah aplikasi katalog dan panduan kuliner tradisional Indonesia yang mencakup 35 hidangan legendaris dari 6 wilayah kepulauan (Sumatera, Jawa, Bali & Nusa Tenggara, Kalimantan, Sulawesi, serta Maluku & Papua).

Aplikasi dirancang dengan filosofi **Offline-First**, mengadopsi standar **Clean Architecture** dengan manajemen state **Provider**, autentikasi lokal aman (*Salted SHA-256*), dan desain modern adaptif yang nyaman digunakan di berbagai perangkat (Smartphone, Tablet, Laptop, hingga Desktop).

---

## ✨ Fitur Utama

1. **35+ Ensiklopedia Kuliner Nusantara**:
   - Detail narasi sejarah, filosofi rempah, profil rasa, racikan bumbu otentik, dan langkah memasak terstruktur.
   - Filter kepulauan (*Island Category Chips*) dan filter karakteristik rasa / kategori hidangan.
2. **Desain Responsif Multi-Device**:
   - **Mobile**: Tampilan mobile native 2-kolom dengan floating navigation bar.
   - **Tablet**: Grid adaptif 3-kolom dengan aspect ratio proporsional.
   - **Desktop / Web**: Kontainer tengah estetis (*max-width 1140px*), grid 4-kolom, carousel sinematik, floating dock bar, dan form login luxury card (*max-width 500px*).
3. **Autentikasi Lokal Aman (Tanpa Cloud / Firebase)**:
   - Registrasi dan login offline dengan enkripsi password *Salted SHA-256*.
   - Validasi email *case-insensitive* dan perlindungan duplikasi akun.
   - Fitur *Quick Demo Login* 1-klik untuk kemudahan pengujian dan demonstrasi.
4. **Koleksi Favorit Terisolasi**:
   - Bookmark / favorit hidangan tersimpan aman di penyimpanan lokal perangkat, terisolasi per akun pengguna (`user_favorites_<userId>`).
5. **Pencarian Cerdas Real-time**:
   - Pencarian instan dengan algoritma *Debounce 300ms* (60 FPS smooth typing).
   - Pencarian multi-parameter berdasarkan nama makanan, kota asal, provinsi, kepulauan, dan bumbu/bahan.
6. **Micro-Interactions & Estetika Visual**:
   - Parallax cover header dengan *Hero Photo Transition*.
   - Animasi detak jantung (*Heartbeat Bounce*) pada tombol favorit.
   - Haptic feedback dan tactile click scale (0.96x).

---

## 📁 Struktur Direktori Proyek

Proyek mengikuti konvensi standar aplikasi Flutter:

```text
nusafood-projek-PAB/
├── android/               # Konfigurasi platform Android
├── assets/                # Aset foto kuliner & database lokal
│   ├── data/
│   │   └── foods.json     # Database katalog 35 kuliner Nusantara
│   └── images/            # Foto hidangan kuliner Nusantara
├── ios/                   # Konfigurasi platform iOS
├── lib/                   # Kode sumber Dart (Clean Architecture)
│   ├── core/              # Tema, tipografi, konstanta, & utilitas responsif
│   ├── data/              # Model data & local data sources (Auth, Food, Favorite)
│   ├── logic/             # State Management Provider (Auth, Food, Favorite, Search, Theme)
│   ├── presentation/      # UI screens & reusable widgets
│   └── main.dart          # Entry point aplikasi
├── test/                  # Automated Unit & Widget Test Suites (251 tests)
├── web/                   # Konfigurasi platform Web
├── windows/               # Konfigurasi platform Windows Desktop
├── linux/                 # Konfigurasi platform Linux Desktop
├── macos/                 # Konfigurasi platform macOS Desktop
├── analysis_options.yaml  # Aturan linting Dart & Flutter
├── pubspec.yaml           # Manajemen dependensi dan aset
└── README.md
```

---

## 🚀 Cara Menjalankan Aplikasi

### Prasyarat:
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (versi stable >= 3.0.0)
- [Dart SDK](https://dart.dev/) (termasuk di dalam Flutter)

### Langkah-langkah:

1. **Clone Repositori**:
   ```bash
   git clone https://github.com/madityaanjasmara17-boop/nusafood-projek-PAB.git
   cd nusafood-projek-PAB
   ```

2. **Unduh Dependensi**:
   ```bash
   flutter pub get
   ```

3. **Jalankan Aplikasi**:
   ```bash
   flutter run
   ```
   *(Pilih target emulator Android, iOS Simulator, Chrome Web, atau Windows Desktop).*

---

## 🧪 Pengujian & Kualitas Kode

- **Static Analysis (Linting)**:
  ```bash
  flutter analyze
  ```
  *Status: 0 errors, 0 warnings.*

- **Automated Test Suites**:
  ```bash
  flutter test
  ```
  *Status: Seluruh 251 unit & widget test passed.*

---

## 🛠️ Dependensi Utama

| Paket | Kegunaan |
| :--- | :--- |
| `provider` | State Management reaktif |
| `shared_preferences` | Penyimpanan lokal persisten offline |
| `crypto` | Enkripsi hashing SHA-256 (Password Security) |
| `google_fonts` | Tipografi Playfair Display & Plus Jakarta Sans |

---

## 👤 Pengembang

- **Repository**: [nusafood-projek-PAB](https://github.com/madityaanjasmara17-boop/nusafood-projek-PAB.git)
- **Mata Kuliah**: Pemrograman Aplikasi Bergerak (PAB)

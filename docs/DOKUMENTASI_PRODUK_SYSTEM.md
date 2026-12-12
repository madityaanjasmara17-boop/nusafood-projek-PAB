# Dokumentasi Produk (System Documentation) — Nusa Food

Dokumen ini menyajikan spesifikasi teknis menyeluruh aplikasi **Nusa Food** mulai dari spesifikasi kebutuhan perangkat lunak (SRS), desain arsitektur sistem, model data, antarmuka, hingga rencana pengujian penerimaan akhir (*Final Acceptance Test Plan*) sesuai materi **Pertemuan 7**.

---

## 1. Spesifikasi Kebutuhan Perangkat Lunak (SRS)

### 1.1 Kebutuhan Fungsional
- **FR-01 (Autentikasi Lokal)**: Sistem mampu mendaftarkan pengguna baru, memvalidasi format email & kekuatan kata sandi, melakukan login dengan verifikasi hash SHA-256, serta menyediakan akses tamu.
- **FR-02 (Katalog & Filter Kuliner)**: Sistem memuat 35 hidangan dari `assets/data/foods.json` dan mendukung penyaringan berdasarkan wilayah kepulauan, kategori, dan rating.
- **FR-03 (Detail Modular & Galeri)**: Sistem menampilkan detail kuliner dalam 3 komponen modular (`DetailHeader`, `DetailInfo`, `DetailGallery`) dengan dukungan `CachedNetworkImage`, lightbox zoom, checklist bahan/langkah, dan Mode Masak.
- **FR-04 (Pencarian Multi-Parameter)**: Sistem mencari hidangan secara *real-time* (debounce 300 ms) lintas nama, kota, provinsi, pulau, bahan, dan rasa dengan tampilan `ListView.builder` serta opsi `GridView`.
- **FR-05 (Favorit Persisten)**: Sistem menyimpan dan menghapus hidangan favorit per ID pengguna di `SharedPreferences` dengan fitur *Undo*.
- **FR-06 (Profil & Personalisasi)**: Sistem menampilkan informasi akun melalui `ProfileInfoItem`, mendukung pembaruan nama & preset avatar secara persisten, pelacakan *Paspor Rasa Nusantara*, dan pengalihan tema Light/Dark.
- **FR-07 (Deteksi Koneksi Internet)**: Sistem memantau status jaringan secara *real-time* melalui `connectivity_plus` dan menampilkannya pada `ConnectivityStatusScreen`.

### 1.2 Kebutuhan Non-Fungsional
- **NFR-01 (Offline-First)**: Seluruh konten inti dan autentikasi berjalan 100% tanpa koneksi internet.
- **NFR-02 (Responsivitas)**: Tata letak adaptif untuk ponsel, tablet, dan layar desktop melalui `ResponsiveUtils`.
- **NFR-03 (Keterbacaan & Kualitas Kode)**: Mematuhi aturan Effective Dart di `analysis_options.yaml`.

---

## 2. Arsitektur Sistem (Clean Architecture + Provider)

```text
lib/
├── main.dart                         # Entry point, MultiProvider & route table
├── core/
│   ├── constants/                    # AppColors, AppDimens, AppTypography
│   ├── theme/                        # AppTheme (Material 3 Light & Dark)
│   └── utils/                        # ResponsiveUtils, Validator
├── data/
│   ├── datasources/                  # LocalAuthSource, LocalFoodSource, LocalFavoriteSource
│   └── models/                       # FoodModel, UserModel
├── logic/                            # ChangeNotifier Providers
│   ├── auth_provider.dart            # Login, register, logout, updateProfile
│   ├── connectivity_provider.dart    # Pemantau jaringan connectivity_plus
│   ├── favorite_provider.dart        # Daftar favorit & undo
│   ├── food_provider.dart            # Katalog, filter wilayah/kategori, related foods
│   ├── search_provider.dart          # Pencarian debounce, saran & riwayat
│   └── theme_provider.dart           # Pengelola ThemeMode Light/Dark
└── presentation/
    ├── navigation/                   # MainNavigationScaffold
    ├── screens/
    │   ├── auth/                     # LoginScreen, RegisterScreen
    │   ├── connectivity/             # ConnectivityStatusScreen
    │   ├── detail/                   # FoodDetailScreen + widgets/ (DetailHeader, DetailInfo, DetailGallery)
    │   ├── favorite/                 # FavoriteScreen
    │   ├── home/                     # HomeScreen + widgets/
    │   ├── onboarding/               # OnboardingScreen
    │   ├── profile/                  # ProfileScreen
    │   ├── search/                   # SearchScreen
    │   └── splash/                   # SplashScreen
    └── widgets/                      # ProfileInfoItem, HeartButton, CustomButton, CookingModeSheet, SurpriseDishModal, BatikKawungPainter
```

---

## 3. Desain Model Data

### 3.1 `FoodModel`
| Field | Tipe | Keterangan |
| :--- | :--- | :--- |
| `id` | `String` | Pengenal unik hidangan |
| `name` | `String` | Nama masakan khas |
| `originCity` / `originProvince` / `islandRegion` | `String` | Lokasi geografis asal |
| `category` | `String` | Kategori masakan (Lauk Utama, Sup & Soto, dll.) |
| `rating` | `double` | Penilaian kurasi (0.0–5.0) |
| `imagePath` | `String` | Path aset gambar lokal |
| `servingHours` | `String` | Waktu/jam sajian khas (default: `Setiap hari, 08.00 - 21.00 WIB`) |
| `galleryUrls` | `List<String>` | Daftar URL / path foto tambahan untuk `DetailGallery` |
| `description` / `history` / `funFact` | `String` / `String?` | Narasi rasa, sejarah budaya, dan fakta unik |
| `tasteCharacteristics` / `ingredients` / `recipeSteps` | `List<String>` | Profil rasa, daftar bahan, dan langkah memasak |

### 3.2 `UserModel`
| Field | Tipe | Keterangan |
| :--- | :--- | :--- |
| `id` | `String` | Pengenal unik pengguna lokal |
| `name` | `String` | Nama lengkap pengguna (dapat diubah via Edit Profil) |
| `email` | `String` | Alamat email terdaftar |
| `passwordHash` | `String` | Hash SHA-256 kata sandi |
| `avatarPreset` | `String?` | Kunci ikon avatar Nusantara opsional |

---

## 4. Strategi Pengujian & Final Acceptance Test Plan

### 4.1 Pengujian Otomatis (`test/`)
- **Unit Tests**: Pengujian model (`FoodModel`, `UserModel`), validator, `LocalAuthSource`, `AuthProvider`, `FoodProvider`, `FavoriteProvider`, dan `SearchProvider`.
- **Widget Tests**: Pengujian antarmuka `LoginScreen`, `RegisterScreen`, `HomeScreen`, `FoodDetailScreen`, `SearchScreen`, `FavoriteScreen`, dan `ProfileScreen`.

### 4.2 Final Acceptance Test Plan (Uji Penerimaan Akhir)

| ID Uji | Skenario Pengujian | Langkah Pengujian | Kriteria Lulus |
| :--- | :--- | :--- | :--- |
| **UAT-01** | Registrasi & Login SHA-256 | Daftar akun baru di `RegisterScreen`, keluar, lalu masuk kembali di `LoginScreen` | Akun tersimpan lokal, login berhasil menuju `/main`, teks tautan `RichText` responsif |
| **UAT-02** | Eksplorasi & Filter Beranda | Pilih chip wilayah kepulauan dan kategori di `HomeScreen` | Daftar hidangan tersaring akurat dan foto tampil tanpa error |
| **UAT-03** | Detail Modular & Galeri Zoom | Buka `FoodDetailScreen`, ketuk **Ringkas/Selengkapnya**, ketuk foto di **Galeri** | Metadata 3-baris tampil jelas, deskripsi membuka/menutup, lightbox zoom terbuka |
| **UAT-04** | Pencarian ListView & GridView | Ketik `"Rendang"` di `SearchScreen`, tekan tombol toggle Grid/List, ketuk kartu | Hasil tampil dalam `ListView.builder` dan `GridView`, navigasi Hero ke Detail berjalan mulus |
| **UAT-05** | Favorit & Undo | Ketuk ikon hati pada Detail, cek tab Favorit, hapus dan ketuk **Batalkan** | Status favorit tersimpan persisten dan aksi Undo mengembalikan item |
| **UAT-06** | Edit Profil & Ganti Avatar | Di `ProfileScreen`, ubah nama melalui ikon pensil dan pilih preset avatar kamera | Nama dan avatar langsung terbarui serta bertahan setelah aplikasi dimulai ulang |
| **UAT-07** | Cek Koneksi Internet | Buka **Status Koneksi Internet** dari `ProfileScreen`, matikan/nyalakan Wi-Fi | Ikon berubah antara awan centang hijau (online) dan awan silang merah (offline) |
| **UAT-08** | Tema Adaptif Light/Dark | Alihkan sakelar **Tema Visual** di `ProfileScreen` | Seluruh layar beralih mulus antara palet *Warm Sand* dan *Dark Charcoal OLED* |

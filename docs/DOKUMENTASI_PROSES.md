# Dokumentasi Proses — Proyek Aplikasi Nusa Food

Dokumen ini menghimpun **5 kategori Dokumentasi Proses** sesuai materi **Pertemuan 7 (Kontrol Versi, Dokumentasi Aplikasi, dan HAKI)** untuk memastikan setiap tahapan rekayasa perangkat lunak aplikasi **Nusa Food** tercatat secara transparan dan dapat diaudit.

---

## 1. Perencanaan, Perkiraan, dan Penjadwalan (Plans, Estimates & Schedules)

### 1.1 Ruang Lingkup Proyek
- **Nama Produk**: Nusa Food — Ensiklopedia Kuliner Tradisional Nusantara.
- **Platform Target**: Android, iOS, Web, dan Desktop berbasis Flutter & Dart (Material Design 3).
- **Target Fungsional Utama**: Autentikasi lokal SHA-256, Katalog 35 kuliner dari 7 wilayah kepulauan Indonesia, Detail modular dengan galeri zoom & Mode Masak Fokus, Pencarian real-time ListView/GridView, Favorit persisten, Profil dengan Edit Profil & Paspor Rasa Nusantara, serta Pemantau Koneksi Internet real-time (`connectivity_plus`).

### 1.2 Jadwal Pelaksanaan & Estimasi Upaya

| Fase | Aktivitas Utama | Estimasi Durasi | Luaran (Deliverable) | Status |
| :--- | :--- | :--- | :--- | :--- |
| **Fase 1: Inisiasi & Desain** | Perancangan tema *Rempah Nusantara*, struktur Clean Architecture, dan kurasi dataset 35 kuliner + foto lokal | 1 Minggu | `foods.json`, 36 aset JPEG, `AppColors`, `AppTheme` | Selesai |
| **Fase 2: Inti & Autentikasi** | Implementasi `LocalAuthSource` (SHA-256), `LoginScreen`, `RegisterScreen` (`RichText` + `TapGestureRecognizer`), Onboarding & Splash | 1 Minggu | Modul Auth + Provider + Unit Test | Selesai |
| **Fase 3: Layar Utama & Pencarian** | Implementasi `HomeScreen`, `SearchScreen` (`ListView.builder` + toggle GridView), `FavoriteScreen`, dan `MainNavigationScaffold` | 1,5 Minggu | 4 Tab Navigasi + Debounce Search | Selesai |
| **Fase 4: Detail Modular, Profil & Konektivitas** | Pemecahan `DetailHeader`/`DetailInfo`/`DetailGallery` (`CachedNetworkImage`), `ProfileInfoItem` + Edit Profil + Avatar Picker, `ConnectivityStatusScreen` (`connectivity_plus`) | 1 Minggu | Modul Detail, Profil, dan Koneksi | Selesai |
| **Fase 5: Pengujian, Dokumentasi & HAKI** | Audit Effective Dart, penyusunan Dokumentasi Proses/Produk/HAKI, `flutter clean`, dan pengemasan ZIP rilis | 0,5 Minggu | `docs/`, `CONTRIBUTING.md`, Arsip ZIP | Selesai |

---

## 2. Laporan (Reports)

### 2.1 Laporan Kemajuan Implementasi
- **Arsitektur**: Seluruh modul dipisahkan menjadi `core/`, `data/`, `logic/`, dan `presentation/`.
- **Katalog Data**: 35 hidangan khas Indonesia lengkap dengan lokasi, jam sajian, deskripsi, sejarah, bahan pokok, langkah resep, karakteristik rasa, fakta unik, dan foto lokal.
- **Kepatuhan Materi Perkuliahan (Pertemuan 5–17)**:
  - Pertemuan 5: 5 layar inti (Home, Detail, Search ListView, Favorite, Profile + Edit Profile) + Material Design 3 + ZIP bersih.
  - Pertemuan 7 & 8: Kontrol versi Git/GitHub, Dokumentasi Proses, Produk (User & System), HAKI, dan Effective Dart.
  - Pertemuan 9: `AndroidManifest.xml` (`INTERNET` & `ACCESS_NETWORK_STATE`, label `Nusa Food`) + `connectivity_plus` + Layar Cek Koneksi Internet.
  - Pertemuan 10–14 & 17: Widget dasar + `FlutterLogo`, Detail modular 3-bagian + `CachedNetworkImage` lightbox, `ProfileInfoItem` + Edit Profil, `RichText`/`TapGestureRecognizer` pada Auth, dan `ListView.builder` Search.

### 2.2 Laporan Evaluasi Risiko & Mitigasi
- **Risiko Offline/Jaringan Tidak Stabil**: Dimigasi dengan arsitektur 100% *offline-first* (`assets/data/foods.json`, `assets/images/`, `SharedPreferences`) serta indikator `ConnectivityStatusScreen`.
- **Risiko Konsistensi Kode Tim**: Dimigasi melalui aturan linter Effective Dart di `analysis_options.yaml` dan alur Pull Request di `CONTRIBUTING.md`.

---

## 3. Standar (Standards)

1. **Standar Bahasa & Dokumentasi**: Mengikuti *Effective Dart: Documentation* (`///` doc comments, referensi `[simbol]`, kalimat lengkap) yang ditegakkan melalui `analysis_options.yaml` (`slash_for_doc_comments`, `comment_references`, `prefer_const_constructors`, `prefer_single_quotes`, `avoid_print`).
2. **Standar Antarmuka**: Material Design 3 adaptif (Light Mode *Warm Sand* `#F4F1DE` dan Dark Mode *Charcoal OLED* `#121318`) dengan aksen *Rempah Nusantara* (Terracotta `#E07A5F`, Deep Navy Slate `#3D405B`, Forest Emerald `#81B29A`, Kunyit Gold `#F2CC8F`).
3. **Standar Keamanan Lokal**: Kata sandi pengguna tidak pernah disimpan dalam teks biasa; seluruh kredensial di-hash menggunakan SHA-256 melalui pustaka `crypto`.
4. **Standar Kontrol Versi**: *Conventional Commits* (`feat:`, `fix:`, `docs:`, `refactor:`, `test:`) dengan pemisahan branch fitur dan review PR.

---

## 4. Lembar Kerja (Working Papers)

### 4.1 Catatan Keputusan Teknis (Architecture Decision Record — ADR)
- **ADR-01 — State Management dengan Provider**: Dipilih `provider` (`ChangeNotifierProvider`) karena ringan, mudah diuji secara independen melalui injeksi konstruktor di `NusaFoodApp`, dan sesuai dengan skala aplikasi multi-layar.
- **ADR-02 — Modularisasi DetailScreen**: Komponen `FoodDetailScreen` dipisahkan ke `DetailHeader`, `DetailInfo`, dan `DetailGallery` agar setiap bagian mudah dipelihara, mendukung `CachedNetworkImage` untuk URL eksternal maupun `Image.asset` untuk aset luring.
- **ADR-03 — Kompatibilitas Pengujian Otomatis**: Seluruh `Key` widget pengujian yang ada (Auth, Profile, Search, Logout Dialog) dipertahankan 100% saat pembaruan visual dan penambahan fitur baru.

### 4.2 Lembar Kerja Pemetaan Bahan Ajar ke Kode

| Sumber Materi | Implementasi Utama di Repositori |
| :--- | :--- |
| Pertemuan 5 (Proyek Mahasiswa) | `HomeScreen`, `FoodDetailScreen`, `SearchScreen`, `FavoriteScreen`, `ProfileScreen` (Edit Profil) |
| Pertemuan 7 (Dokumentasi & HAKI) | `docs/DOKUMENTASI_PROSES.md`, `docs/DOKUMENTASI_PRODUK_USER.md`, `docs/DOKUMENTASI_PRODUK_SYSTEM.md`, `docs/DOKUMEN_HAKI_PROGRAM_KOMPUTER.md` |
| Pertemuan 8 (GitHub & Effective Dart) | `CONTRIBUTING.md`, `analysis_options.yaml`, `///` doc comments |
| Pertemuan 9 (Struktur Proyek & Koneksi) | `AndroidManifest.xml`, `ConnectivityProvider`, `ConnectivityStatusScreen` |
| Pertemuan 10–12 (Widget Dasar & Detail) | `DetailHeader`, `DetailInfo`, `DetailGallery` (`CachedNetworkImage` + zoom), `FlutterLogo` |
| Pertemuan 13 (ProfileScreen) | `ProfileInfoItem`, avatar camera picker, edit nama profil |
| Pertemuan 14 (SignIn & SignUp) | `LoginScreen` & `RegisterScreen` (`Form`, `TextFormField`, `obscureText`, `RichText` + `TapGestureRecognizer`) |
| Pertemuan 17 (ListView SearchScreen) | `SearchScreen` (`ListView.builder` kartu horizontal + `Hero` + toggle Grid/List) |

---

## 5. Memo dan Pesan Elektronik (Memos & Electronic Messages)

### Memo Internal #01 — Penetapan Tema & Identitas Visual
- **Tanggal**: 11 Desember 2026
- **Dari**: Tim Pengembang Nusa Food
- **Kepada**: Seluruh Kontributor Repositori `nusafood-projek-PAB`
- **Perihal**: Penyeragaman Palet *Rempah Nusantara* dan Kepatuhan Materi PAB
- **Isi Singkat**: Seluruh layar baru (`ConnectivityStatusScreen`, `DetailGallery`, `ProfileInfoItem`, dan kartu ListView pada `SearchScreen`) wajib menggunakan token warna `AppColors` dan tipografi `AppTypography` agar konsisten pada Mode Terang maupun Mode Gelap.

### Memo Internal #02 — Persiapan Rilis & Pengemasan ZIP
- **Tanggal**: 12 Desember 2026
- **Dari**: Release Maintainer
- **Kepada**: Tim QA & Dokumentasi
- **Perihal**: Instruksi Pengemasan Arsip Rilis Bersih
- **Isi Singkat**: Sebelum mengirimkan arsip `.zip` proyek, pastikan direktori build sementara (`build/`, `.dart_tool/`) dihapus setara `flutter clean` dan seluruh dokumen di folder `docs/` sudah diverifikasi.

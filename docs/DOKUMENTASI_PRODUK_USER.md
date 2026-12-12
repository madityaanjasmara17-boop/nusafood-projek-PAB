# Dokumentasi Produk (User Documentation) — Nusa Food

Dokumen ini memuat **5 sub-kategori Dokumentasi Pengguna (User Documentation)** sesuai materi **Pertemuan 7** untuk membantu pengguna akhir maupun administrator dalam memahami, memasang, dan mengoperasikan aplikasi **Nusa Food**.

---

## 1. Functional Description (Deskripsi Fungsional)

**Nusa Food** adalah aplikasi mobile ensiklopedia kuliner tradisional Indonesia yang memungkinkan pengguna menjelajahi 35 hidangan khas dari 7 wilayah kepulauan Nusantara (Sumatera, Jawa, Kalimantan, Sulawesi, Bali, Nusa Tenggara, Maluku & Papua) secara cepat, interaktif, dan mendukung mode *offline-first*.

### Kemampuan Utama
- **Autentikasi Lokal & Mode Tamu**: Pendaftaran akun baru dan masuk akun dengan penyimpanan kata sandi terenkripsi SHA-256, dilengkapi opsi *Akun Demo 1-Klik* dan *Jelajahi sebagai Tamu*.
- **Eksplorasi Beranda (Home)**: Penelusuran hidangan berdasarkan wilayah kepulauan, kategori masakan, filter rating bintang, serta fitur rekomendasi kejutan (*Surprise Dish*).
- **Detail Kuliner Interaktif**: Menampilkan foto hero paralaks, metadata terstruktur (Lokasi, Jam Sajian, Kategori), deskripsi ringkas/lengkap, sejarah budaya, daftar bahan pokok yang dapat dicentang, langkah resep interaktif, **Mode Masak Fokus**, **Salin Resep 1-Ketuk**, dan **Galeri Foto** dengan pratinjau zoom layar penuh.
- **Pencarian Cerdas (Search)**: Pencarian *real-time* berdasarkan nama masakan, kota, provinsi, pulau, bumbu, atau rasa dengan tampilan **ListView** kartu horizontal maupun **GridView**, riwayat pencarian, dan tag populer.
- **Koleksi Favorit (Favorite)**: Penyimpanan hidangan favorit secara persisten per pengguna lengkap dengan aksi *Batalkan (Undo)* saat menghapus.
- **Profil & Paspor Rasa Nusantara (Profile)**: Pengaturan foto/ikon avatar, **Edit Nama Profil**, pelacak stempel kepulauan (*Paspor Rasa Nusantara*), statistik katalog, pengganti Tema Gelap/Terang, dan **Pemeriksa Koneksi Internet**.

---

## 2. System Installation Document (Dokumen Instalasi Sistem)

### Prasyarat Perangkat & Lingkungan
- **Flutter SDK**: versi `>= 3.4.0` (Channel Stable) dengan Dart SDK `>= 3.4.0 < 4.0.0`.
- **Android**: Android Studio / Android SDK API 21+ (Android 5.0 Lollipop atau lebih baru).
- **iOS (opsional)**: Xcode 15+ dan CocoaPods pada macOS.
- **Web / Desktop (opsional)**: Chrome, Windows, macOS, atau Linux desktop toolchain.

### Langkah Pemasangan dari Arsip ZIP / Repositori
1. Ekstrak file `nusafood-projek-PAB-lengkap.zip` atau kloning repositori:
   ```bash
   git clone https://github.com/madityaanjasmara17-boop/nusafood-projek-PAB.git
   cd nusafood-projek-PAB
   ```
2. Unduh seluruh pustaka dependensi Flutter:
   ```bash
   flutter pub get
   ```
3. Verifikasi analisis statis dan jalankan pengujian otomatis:
   ```bash
   flutter analyze
   flutter test
   ```
4. Jalankan aplikasi pada emulator atau perangkat fisik:
   ```bash
   flutter run
   ```

---

## 3. Introductory Manual (Panduan Pengantar Pengguna Baru)

1. **Splash & Onboarding**: Saat pertama kali dibuka, Nusa Food menampilkan layar sambutan singkat. Ketuk **Mulai Jelajah** untuk menuju halaman Masuk.
2. **Masuk atau Mode Tamu**:
   - Masukkan email dan kata sandi jika sudah memiliki akun.
   - Ketuk **Daftar Sekarang** untuk membuat akun baru.
   - Ketuk **Jelajahi sebagai Tamu** atau **Masuk Cepat dengan Akun Demo (1-Klik)** untuk langsung melihat katalog kuliner.
3. **Menjelajahi Katalog**: Gunakan bilah navigasi bawah untuk berpindah antara tab **Beranda**, **Cari**, **Favorit**, dan **Profil**.
4. **Melihat Resep & Memasak**: Ketuk kartu makanan mana saja untuk membuka detailnya, centang bahan yang sudah siap, atau ketuk **Mode Masak** untuk panduan langkah demi langkah bebas gangguan.

---

## 4. System Reference Manual (Panduan Referensi Fitur Lengkap)

| Fitur / Layar | Aksi Pengguna | Hasil yang Diharapkan |
| :--- | :--- | :--- |
| **Login / Register** | Ketuk ikon mata pada kolom kata sandi | Menampilkan atau menyembunyikan teks kata sandi (`obscureText`). |
| **Login / Register** | Ketuk teks bergaris bawah *Daftar Sekarang* / *Masuk* | Berpindah halaman melalui `RichText` + `TapGestureRecognizer`. |
| **Detail — Deskripsi** | Ketuk **Ringkas / Selengkapnya** | Memperluas atau meringkas paragraf karakteristik rasa. |
| **Detail — Galeri** | Ketuk foto di daftar horizontal **Galeri** | Membuka pratinjau layar penuh yang dapat diperbesar (*pinch-to-zoom*). |
| **Detail — Salin Resep** | Ketuk ikon salin di kanan atas | Menyalin seluruh bahan dan langkah ke papan klip (*clipboard*). |
| **Search — Tampilan** | Ketuk ikon **List** / **Grid** di samping jumlah hasil | Mengubah tata letak hasil pencarian antara `ListView` kartu horizontal dan `GridView`. |
| **Profile — Edit Nama** | Ketuk ikon pensil di baris **Nama** | Membuka dialog ubah nama dan menyimpan perubahan ke `SharedPreferences`. |
| **Profile — Ganti Avatar** | Ketuk ikon kamera pada lingkaran avatar | Membuka *bottom sheet* pilihan ikon avatar Nusantara atau kembali ke inisial. |
| **Profile — Status Koneksi** | Ketuk baris **Status Koneksi Internet** | Membuka layar pemantau jaringan real-time (ikon awan hijau centang / merah silang). |
| **Profile — Tema Visual** | Geser sakelar **Tema Visual** | Beralih seketika antara *Dark Charcoal OLED* dan *Warm Sand Light Mode*. |

---

## 5. System Administrator Guide (Panduan Administrator Sistem)

### Pengelolaan Dataset Kuliner
- Data hidangan disimpan dalam format JSON terstruktur pada `assets/data/foods.json`.
- Setiap entri hidangan wajib memiliki `id` unik, `name`, `originCity`, `originProvince`, `islandRegion`, `category`, `rating`, `imagePath`, `description`, `history`, `ingredients`, `recipeSteps`, serta field opsional `servingHours` dan `galleryUrls`.
- Gambar lokal diletakkan di `assets/images/` dan didaftarkan di `pubspec.yaml`.

### Izin Sistem & Keamanan
- **AndroidManifest.xml** (`android/app/src/main/AndroidManifest.xml`): Memerlukan izin `android.permission.INTERNET` dan `android.permission.ACCESS_NETWORK_STATE` untuk pemeriksaan konektivitas (`connectivity_plus`) serta pemuatan gambar eksternal (`cached_network_image`).
- **Penyimpanan Lokal**: Data akun, sesi aktif, preferensi tema, riwayat pencarian, dan daftar favorit dikelola di `SharedPreferences` perangkat tanpa transmisi data sensitif ke server eksternal.
- **Pemeliharaan Rilis**: Jalankan `flutter clean` sebelum membangun paket rilis (`flutter build apk --release` atau `flutter build appbundle`) maupun sebelum membuat arsip ZIP distribusi.

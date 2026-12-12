# Panduan Kontribusi & Kolaborasi GitHub — Nusa Food

Dokumen ini menetapkan alur kolaborasi Git/GitHub tim dan standar **Effective Dart: Documentation** (Pertemuan 8) untuk menjaga kualitas kode pada proyek **Nusa Food**.

## 1. Alur Kolaborasi Tim di GitHub (Branching & Pull Request)

1. **Inisialisasi Proyek Lokal**: Siapkan repositori lokal (`git init`) dan pastikan `flutter pub get` berhasil.
2. **Hubungkan ke Remote Repository**: Tambahkan origin GitHub (`git remote add origin https://github.com/madityaanjasmara17-boop/nusafood-projek-PAB.git`).
3. **Tambahkan Collaborator**: Pemilik repositori mengundang anggota tim melalui *Settings → Collaborators* di GitHub.
4. **Buat Branch Fitur**: Hindari commit langsung ke `main`. Gunakan penamaan branch deskriptif:
   - `feat/<nama-fitur>` (contoh: `feat/detail-gallery-lightbox`)
   - `fix/<nama-bug>` (contoh: `fix/search-clear-button`)
   - `docs/<topik>` (contoh: `docs/haki-manual`)
5. **Buat Issue & Assign**: Catat setiap tugas/bug sebagai GitHub Issue, beri label, dan tugaskan (*assign*) ke kontributor terkait.
6. **Clone & Kerjakan Tugas**: Anggota tim melakukan `git clone`, berpindah ke branch tugas (`git checkout -b feat/...`), dan mengimplementasikan kode serta pengujian.
7. **Verifikasi Lokal**: Jalankan `flutter analyze` dan `flutter test` sebelum commit.
8. **Commit & Push**: Gunakan pesan commit bergaya *Conventional Commits*:
   - `feat(detail): tambahkan galeri foto horizontal dengan zoom layar penuh`
   - `docs(haki): susun manual penggunaan program untuk e-Hak Cipta`
9. **Buka Pull Request (PR)**: Jelaskan ringkasan perubahan, referensi nomor Issue (`Closes #12`), dan lampirkan tangkapan layar UI jika ada perubahan tampilan.
10. **Code Review**: Minimal satu anggota tim memeriksa kepatuhan arsitektur, pengujian, dan Effective Dart.
11. **Merge ke `main`**: Setelah disetujui dan seluruh cek lulus, lakukan *Squash and Merge* atau *Merge Commit* ke branch `main`.

## 2. Standar Effective Dart: Documentation

Mengacu pada [Effective Dart: Documentation](https://dart.dev/effective-dart/documentation), setiap pustaka, kelas, properti publik, dan metode wajib mematuhi aturan berikut:

- **Gunakan `///` (Doc Comments)**: Jangan gunakan komentar blok `/* ... */` untuk dokumentasi API publik.
- **Format Kalimat Lengkap**: Awali dengan huruf kapital dan akhiri dengan tanda titik (`.`).
- **Ringkasan Satu Kalimat di Paragraf Pertama**: Paragraf pertama harus berdiri sendiri sebagai ringkasan singkat, diikuti baris kosong jika memerlukan penjelasan lanjutan.
- **Kata Kerja Orang Ketiga untuk Metode/Fungsi**: Mulai deskripsi metode dengan kata kerja orang ketiga tunggal (*"Loads..."*, *"Updates..."*, *"Returns..."*).
- **Frasa Nomina untuk Properti Non-Boolean**: Contoh: `/// Full serving hours label displayed on the detail screen.`
- **Awali Properti Boolean dengan `"Whether"`**: Contoh: `/// Whether the device currently has an active internet connection.`
- **Referensi Simbol dengan Kurung Siku `[...]`**: Tulis `[FoodModel]`, `[ConnectivityProvider]`, atau `[updateProfile]` agar terhubung otomatis di `dart doc`.
- **Jelaskan Parameter, Nilai Kembalian, dan Pengecualian dalam Prosa**: Hindari tag bergaya Javadoc (`@param`, `@return`).
- **Letakkan Doc Comment Sebelum Anotasi**: Tulis `/// ...` di atas `@override` atau `@deprecated`.
- **Gunakan `this` alih-alih `the`**: Contoh: `/// Copies this user with selectively replaced fields.`

## 3. Checklist Sebelum Mengumpulkan ZIP Proyek

1. Jalankan `flutter clean` agar direktori `build/` dan `.dart_tool/` tidak memperbesar ukuran arsip.
2. Pastikan `analysis_options.yaml` dan seluruh file di `docs/` lengkap.
3. Kompres folder proyek menjadi arsip `.zip` siap kumpul.

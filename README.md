# SakuKu (`sakuku_app`)

Aplikasi pencatatan keuangan pribadi mahasiswa multiplatform berbasis **Flutter (Android dan Web)** dengan desain antarmuka **Cobalt Studio Grid** yang dibangun langsung di **FigCraft**, lengkap dengan prototype interaktif, isolasi data per akun pengguna, REST API kurs publik live, dan pengujian pada perangkat fisik **Xiaomi 2209116AG (Android 13 / API 33)**.

- **Pengembang**: Iqbal Viandra Putra (NIM `20240810088`)
- **Program Studi**: S1 Teknik Informatika, Fakultas Ilmu Komputer, Universitas Kuningan
- **Mata Kuliah**: Pemrograman Multiplatform (Modul 10: Proyek Akhir, Pengujian, dan Rilis Multiplatform)
- **Dosen Pengampu**: Dede Husen, M.Kom.
- **Repositori**: https://github.com/Chevalie2303/sakuku_app
- **Target Portofolio**: https://portofoliofkom.my.id

## Sistem Desain: Cobalt Studio Grid (FigCraft)

Berkas sumber desain dan prototype interaktif tersedia di [`design/sakuku_uiux.figcraft`](design/sakuku_uiux.figcraft) dengan 15 ekspor PNG 2x di [`design/exports/`](design/exports/).

- **Halaman FigCraft (4)**: Design System & Komponen, Aplikasi Mobile (7 layar + prototype `Alur Utama SakuKu`), Responsif Tablet & Desktop, dan UI States (Empty, Loading, Error).
- **Token Warna (`SakuKu Tokens`, 22 variabel)**:
  - Canvas `#F4F6FA`, Surface `#FFFFFF`, Surface Subtle `#EBF0F7`
  - Brand Primary `#1D4ED8`, Brand Dark `#1E3A8A`, Brand Soft `#EFF6FF`
  - Income `#047857`, Expense `#BE123C`, Amber Accent `#B45309`
  - Text Primary `#0F172A`, Text Secondary `#475569`, Border Strong `#64748B`
- **Tipografi**: `DM Sans` (Regular, Medium, SemiBold, Bold) dibundel di `assets/fonts/`.
- **Radius**: `6 px` (chip), `8 px` (tombol/input), `12 px` (kartu), `16 px` (hero card & modal).
- **Audit FigCraft**: `design.audit` skor `89/100` (`high: 0`, `medium: 0`, `low: 23` hanya dari batas non-teks `1 px` `#DCE3EE` dan `#64748B` untuk rasio kontras WCAG 1.4.11). QA visual PNG: `15/15 PASS`.

## Fitur Utama (Ketentuan Modul 10)

1. **Autentikasi Lokal**: Login, Register, dan Logout (dengan dialog konfirmasi) memakai SQLite tabel `users` dan sesi `SharedPreferences`.
2. **Isolasi Data per Pengguna**: Kolom `user_email` pada tabel SQLite `transaksi` versi 2 (dilengkapi migrasi `onUpgrade`). Setiap operasi baca, ubah, dan hapus disaring dengan `LOWER(user_email) = ?` serta disinkronkan lewat `TransaksiProvider.syncUser(email)`.
3. **Dashboard Ringkasan**: Kartu saldo Deep Cobalt, indikator **Rasio Belanja** dari data nyata, ringkasan pemasukan/pengeluaran, pintasan cepat, dan daftar aktivitas terbaru.
4. **CRUD Transaksi**: Tambah dan ubah melalui `FormTransaksiSheet` (Bottom Sheet di mobile, Dialog di tablet/desktop), hapus dengan konfirmasi, pencarian, filter jenis (`Semua`, `Masuk`, `Keluar`), ringkasan nominal terfilter, serta state Loading, Error, Empty, dan Filtered-Empty (`Reset Filter`).
5. **REST API Publik (Live)**: `KursPage` mengambil data nilai tukar USD ke `IDR, EUR, JPY, MYR, SGD` dari `https://api.frankfurter.dev/v1/latest` lengkap dengan preset `$1/$10/$50/$100`, pemformatan ribuan Rupiah/kurs, dan state Loading/Error (`Coba Lagi`)/Empty.
6. **Profil & Pembuat**: Menampilkan identitas akun aktif, ringkasan jumlah catatan lokal dan saldo, tombol keluar, serta identitas pembuat aplikasi.
7. **Navigasi Responsif 3 Tahap**: `LayoutBuilder` pada `MainShellPage` mengatur `NavigationBar` (`< 720 px`), `NavigationRail` kompak (`720-1023 px`), dan sidebar diperluas (`>= 1024 px`).

## Akun Demo UAS

- Email: `iqbal@uniku.ac.id`
- Kata sandi: `password123`

Tersedia tombol **Isi Demo** di halaman Login. Akun demo memiliki 3 transaksi awal (`Rp 730.000`, `Rasio Belanja 51%`). Akun baru yang mendaftar lewat **Buat Akun** selalu dimulai dari `0 catatan` (`Rp 0`, `Rasio Belanja 0%`).

## Hasil Pengujian & Build

| Tahap | Perintah / Perangkat | Hasil |
| :--- | :--- | :--- |
| Static Analysis | `flutter analyze --no-fatal-infos` | `0 error`, `0 warning`, `0 info` |
| Unit & Widget Tests | `flutter test` | `8/8` lulus (model, CRUD, isolasi per user, Login/Register/Logout, Kurs states & `$50`, Profil, responsif 390/768/1280) |
| Web Build | `flutter build web` | Lulus (Wasm dry run berhasil) |
| Android Release APK | `flutter build apk --release` | Lulus (`49,4 MB`, `51.826.354` byte) |
| Uji Fisik Android 13 | Xiaomi 2209116AG (`API 33`) | Akun baru `Rp 0` -> `Rp 600.000`; akun demo tetap `Rp 730.000` (tanpa kebocoran) -> tambah `-Rp 45.000` menjadi `4 catatan` (`Rp 685.000`); filter `Keluar` (`3 catatan`) -> `Semua` (`4 catatan`); API Frankfurter live `2026-12-28` (`18.448,00 IDR`, `$10 = Rp 184.480`) |

## Struktur Proyek

```text
sakuku_app/
|-- assets/fonts/                         # DM Sans (Regular, Medium, SemiBold, Bold)
|-- design/                               # sakuku_uiux.figcraft + exports/ (15 PNG 2x)
|-- android/app/src/main/AndroidManifest.xml
|-- lib/
|   |-- main.dart                         # MultiProvider + buildSakuKuTheme() + syncUser
|   |-- theme/app_theme.dart              # Token Cobalt Studio Grid & formatter angka
|   |-- models/                           # user_account.dart, transaksi.dart, kurs_rate.dart
|   |-- services/                         # db_helper.dart (SQLite v2), kurs_service.dart
|   |-- providers/                        # auth_provider.dart, transaksi_provider.dart
|   |-- widgets/form_transaksi_sheet.dart # Modal/Dialog CRUD transaksi
|   +-- pages/                            # login, register, main_shell, dashboard, transaksi, kurs, profile
+-- test/widget_test.dart                 # 8 pengujian otomatis
```

## Menjalankan Proyek

```bash
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter run
```

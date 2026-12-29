# SakuKu

Aplikasi pencatatan keuangan harian mahasiswa berbasis Flutter (Android dan Web).

## Fitur

- Login, register, dan logout dengan penyimpanan lokal (SQLite dan `SharedPreferences`).
- Data transaksi dan saldo terpisah untuk setiap akun pengguna.
- Beranda ringkasan saldo, pemasukan, pengeluaran, dan aktivitas terbaru.
- Tambah, ubah, hapus, cari, dan filter transaksi (`Semua`, `Masuk`, `Keluar`).
- Info kurs USD ke Rupiah dan beberapa mata uang lain dari Frankfurter API.
- Tampilan responsif untuk mobile, tablet, dan desktop.
- Halaman profil pembuat aplikasi.

## Desain UI/UX

File desain dan prototype tersedia di [`design/sakuku_uiux.figcraft`](design/sakuku_uiux.figcraft) beserta ekspor gambar di [`design/exports/`](design/exports/).

## Akun Demo

- Email: `iqbal@uniku.ac.id`
- Kata sandi: `password123`

## Cara Menjalankan

```bash
flutter pub get
flutter test
flutter run
```

## Pembuat

- Nama: Iqbal Viandra Putra
- NIM: 20240810088
- Program Studi: S1 Teknik Informatika
- Universitas: Universitas Kuningan

# Batanghari Bites

**Batanghari Bites** adalah aplikasi mobile berbasis Flutter untuk katalog dan pemesanan kuliner serta oleh-oleh khas Jambi (olahan durian, dodol & camilan, minuman & herbal, serta paket hemat). Aplikasi ini membantu pengguna menjelajahi katalog produk, melihat detail produk, mengatur keranjang belanja, melakukan proses *checkout*, memantau riwayat/status pesanan, dan mengelola data produk secara langsung di perangkat.

## Identitas Pengembang & Proyek
- **Nama:** Tasya Agustin
- **NIM:** 701240022
- **Kelas / Program Studi:** 5A / Sistem Informasi
- **Mata Kuliah:** Pemrograman Mobile (UAS)
- **Repositori:** `uas-mobile-701240022-batanghari-bites`

## Fitur Utama Aplikasi
- **Katalog & Pencarian Produk:** Menampilkan daftar kuliner dan oleh-oleh khas Jambi dengan fitur pencarian serta filter kategori (`Semua`, `Olahan Durian`, `Dodol & Camilan`, `Minuman & Herbal`, `Paket Hemat`).
- **Detail Produk:** Menampilkan informasi lengkap produk dan tombol penambahan item ke keranjang belanja.
- **Keranjang Belanja & Checkout:** Mengatur jumlah item (tambah/kurang/hapus), menghitung total pesanan, dan mengisi form *checkout* dengan validasi input.
- **Riwayat & Status Pesanan (`Pesanan saya`):** Menampilkan daftar pesanan yang sudah dibuat beserta status pesanannya.
- **Kelola Produk (`Kelola produk` / CRUD):** Menambah produk baru, mengubah data produk yang ada, dan menghapus produk.

## Tangkapan Layar (Screenshots)
![Beranda](screenshots/beranda.jpeg)
![Detail Produk](screenshots/detail_produk.jpeg)
![Keranjang](screenshots/keranjang.jpeg)
![Checkout](screenshots/cekout.jpeg)
![Pesanan Saya](screenshots/pesanan.jpeg)
![Tambah Produk](screenshots/tambah_produk.jpeg)
![Produk Berhasil Ditambahkan](screenshots/produk_berhasil_ditambahkan.jpeg)
![Perbarui Produk](screenshots/perbarui_produk.jpeg)
![Produk Berhasil Diperbarui](screenshots/produk_berhasil_diperbarui.jpeg)
![Hapus Produk](screenshots/hapus_produk.jpeg)

## Teknologi & Arsitektur
- **Framework & Bahasa:** Flutter (Dart SDK)
- **State Management:** `provider`
- **Penyimpanan Data Lokal:** SQLite menggunakan paket `sqflite` dan `path`
- **Launcher Icon:** `flutter_launcher_icons` (`assets/images/logo.png`)

## Rilis & Unduhan APK (`v1.0.0`)
- **Versi Rilis:** `v1.0.0`
- **Nama File APK:** `BatanghariBites_701240022_v1.0.0.apk`
- **Tautan GitHub Release:** https://github.com/tasyaagustin12/uas-mobile-701240022-batanghari-bites/releases/tag/v1.0.0

## Pengujian Perangkat Fisik
Aplikasi **Batanghari Bites** (`v1.0.0`) telah dipasang dan diuji secara fungsional pada perangkat fisik berikut:
- **Merek & Tipe Perangkat:** OPPO A53 (`CPH2127`)
- **Sistem Operasi:** Android 12
- **Hasil Pengujian:** Seluruh alur utama (katalog & pencarian/filter, detail produk, keranjang & *checkout*, riwayat/status pesanan, serta CRUD kelola produk) berjalan normal di perangkat.

## Cara Menjalankan Proyek dari Source Code
1. Pastikan **Flutter SDK** dan perangkat Android fisik (atau target pengujian yang didukung) sudah terpasang dan siap digunakan.
2. Masuk ke folder proyek:
   ```bash
   cd uas-mobile-701240022-batanghari-bites
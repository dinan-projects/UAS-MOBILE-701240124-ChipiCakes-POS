# ChipiCakes-POS

ChipiCakes-POS merupakan aplikasi kasir digital berbasis mobile yang dikembangkan untuk membantu UMKM, khususnya toko kue, dalam mengelola transaksi penjualan, data produk, stok barang, dan laporan penjualan secara terkomputerisasi.

Aplikasi ini dikembangkan menggunakan Flutter dan Dart dengan database lokal SQLite.

## Identitas Mahasiswa

| Keterangan | Informasi |
|---|---|
| Nama | Silvia Restu Dinanti |
| NIM | 701240124 |
| Kelas | 5D Sistem Informasi |
| Program Studi | Sistem Informasi |
| Mata Kuliah | Pemrograman Mobile |
| Universitas | UIN Sulthan Thaha Saifuddin Jambi |

## Latar Belakang

Toko kue memiliki aktivitas penjualan yang cukup padat dengan berbagai jenis produk dan harga yang berbeda. Pengelolaan transaksi secara manual dapat menyebabkan kesalahan perhitungan, pencatatan penjualan yang terlewat, serta kesulitan dalam memantau stok produk.

Oleh karena itu, ChipiCakes-POS dikembangkan sebagai solusi untuk membantu kasir dalam melakukan transaksi, mengelola produk, serta melihat riwayat dan laporan penjualan dengan lebih mudah dan efisien.

## Tujuan Aplikasi

- Mempermudah proses transaksi penjualan.
- Membantu pengelolaan data produk dan stok.
- Mengurangi kesalahan dalam perhitungan transaksi.
- Menyimpan riwayat transaksi secara terkomputerisasi.
- Mempermudah pemantauan laporan penjualan.

## Fitur Aplikasi

### 1. Login dan Logout
- Autentikasi kasir.
- Validasi username dan password.
- Penyimpanan sesi login.
- Logout dengan konfirmasi.

### 2. Dashboard
- Menampilkan ringkasan penjualan.
- Menampilkan jumlah produk.
- Menampilkan total stok.
- Menampilkan jumlah transaksi.
- Akses cepat untuk memulai transaksi.

### 3. Manajemen Produk
- Menambahkan produk.
- Mengedit data produk.
- Menghapus produk.
- Menampilkan gambar produk.
- Pencarian produk.
- Filter berdasarkan kategori.
- Pengurutan produk berdasarkan nama dan harga.

### 4. Transaksi Kasir
- Memilih produk.
- Mengatur jumlah pembelian.
- Menghitung total pembayaran.
- Memilih metode pembayaran.
- Menyimpan transaksi.
- Mengurangi stok produk secara otomatis setelah transaksi berhasil.

### 5. Riwayat Transaksi
- Menampilkan daftar transaksi.
- Melihat detail transaksi.
- Menampilkan informasi produk yang dibeli.
- Menampilkan total transaksi dan metode pembayaran.

### 6. Laporan Penjualan
- Menampilkan ringkasan penjualan.
- Menampilkan pendapatan.
- Menampilkan jumlah transaksi.

### 7. Akun
- Menampilkan informasi akun kasir.
- Melakukan logout dari aplikasi.

## Teknologi yang Digunakan

| Teknologi | Fungsi |
|---|---|
| Flutter 3.47.4 | Pengembangan antarmuka aplikasi mobile |
| Dart 3.13.3 | Bahasa pemrograman |
| SQLite | Penyimpanan database lokal |
| Provider | State management |
| Sqflite | Integrasi database SQLite |
| Shared Preferences | Penyimpanan sesi login |
| Git | Version control |
| GitHub | Penyimpanan dan pengelolaan source code |
| Visual Studio Code | Code editor |

## Struktur Folder

```text
chipicakes_pos/
│
├── android/
├── assets/
├── lib/
│   ├── database/
│   ├── models/
│   ├── providers/
│   ├── screens/
│   │   ├── auth/
│   │   ├── dashboard/
│   │   ├── products/
│   │   ├── pos/
│   │   ├── transactions/
│   │   ├── reports/
│   │   └── account/
│   ├── theme/
│   ├── utils/
│   ├── widgets/
│   └── main.dart
│
├── screenshots/
├── test/
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

## Screenshot Aplikasi

### 1. Halaman Login
Halaman untuk melakukan autentikasi sebelum masuk ke aplikasi.

![Halaman Login](screenshots/login.jpeg)

### 2. Halaman Dashboard
Halaman utama yang menampilkan ringkasan data penjualan dan produk.

![Halaman Dashboard](screenshots/dashboard.jpeg)

### 3. Halaman Produk
Halaman untuk mengelola data produk toko kue.

![Halaman Produk](screenshots/produk.jpeg)

### 4. Halaman Kasir
Halaman untuk melakukan transaksi penjualan.

![Halaman Kasir](screenshots/kasir.jpeg)

### 5. Halaman Riwayat Transaksi
Halaman untuk melihat transaksi yang telah dilakukan.

![Halaman Riwayat](screenshots/riwayat_transaksi.jpeg)

### 6. Halaman Laporan
Halaman untuk melihat ringkasan hasil penjualan.

![Halaman Laporan](screenshots/laporan.jpeg)

## Cara Menjalankan Aplikasi

### Prasyarat

Pastikan perangkat telah menginstal:

- Flutter SDK
- Dart SDK
- Android Studio atau Visual Studio Code
- Android Emulator atau perangkat Android
- Git

### Langkah Instalasi

1. Clone repository ini.

```bash
git clone https://github.com/dinan-projects/UAS-MOBILE-701240124-ChipiCakes-POS 
```

2. Masuk ke direktori project.

```bash
cd UAS-MOBILE-701240124-ChipiCakes-POS
```

3. Install seluruh dependency.

```bash
flutter pub get
```

4. Jalankan aplikasi.

```bash
flutter run
```

## Download APK

Aplikasi dapat diunduh melalui halaman GitHub Releases.

[Download APK ChipiCakes-POS](https://github.com/dinan-projects/UAS-MOBILE-701240124-ChipiCakes-POS/releases/tag/v1.0.0)

## Video Demonstrasi

Link video demonstrasi aplikasi:

[Link Youtube](https://youtu.be/cCBnZlm1fpw?is=c_6b3L3gQcpGXer7)

## Kesimpulan

ChipiCakes-POS merupakan aplikasi kasir digital berbasis mobile yang dirancang untuk membantu UMKM toko kue dalam mengelola proses penjualan secara lebih mudah, cepat, dan terstruktur.

Dengan menggunakan Flutter, SQLite, dan Provider, aplikasi ini mampu mengelola data produk, transaksi, riwayat penjualan, serta laporan secara lokal tanpa memerlukan koneksi internet.

## Pengembang

Silvia Restu Dinanti

NIM: 701240124

Kelas: 5D Sistem Informasi

UIN Sulthan Thaha Saifuddin Jambi

---

Project ini dibuat untuk memenuhi Ujian Akhir Semester (UAS) Mata Kuliah Pemrograman Mobile.
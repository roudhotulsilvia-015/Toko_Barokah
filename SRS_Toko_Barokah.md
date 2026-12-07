# SOFTWARE REQUIREMENTS SPECIFICATION (SRS)

## Aplikasi Kasir Toko Barokah

**Versi:** 1.0  
**Tanggal:** 5 Desember 2026  
**Platform:** Android dan Web  

---

## 1. Pendahuluan

### 1.1 Tujuan
Dokumen ini menjelaskan kebutuhan fungsional dan non-fungsional Aplikasi Kasir Toko Barokah. Dokumen menjadi acuan pengembangan, pengujian, dan evaluasi sistem.

### 1.2 Lingkup Produk
Aplikasi Kasir Toko Barokah merupakan aplikasi POS yang digunakan untuk mengelola penjualan, stok barang, riwayat transaksi, struk transaksi, laporan penjualan, serta profil toko. Sistem mendukung dua peran pengguna, yaitu **Owner** dan **Kasir**, serta menyimpan data melalui Supabase.

### 1.3 Definisi dan Akronim

| Istilah | Definisi |
|---|---|
| POS | Point of Sale atau sistem kasir |
| Owner | Pengguna yang mengelola toko dan melihat laporan |
| Kasir | Pengguna yang melayani transaksi penjualan |
| SRS | Software Requirements Specification |
| Supabase | Platform backend dan database PostgreSQL untuk penyimpanan data |
| TRX | Kode unik transaksi |
| BRG | Kode unik barang |

### 1.4 Teknologi
- Framework: Flutter/Dart
- Database: Supabase PostgreSQL
- Sinkronisasi: Supabase Realtime
- Target: Android dan Web

## 2. Deskripsi Umum

### 2.1 Perspektif Produk
Aplikasi adalah sistem mandiri berbasis Flutter dengan penyimpanan data terpusat melalui Supabase. Sistem dapat digunakan oleh owner dan kasir melalui akun berbeda.

### 2.2 Fitur Utama
1. Login berdasarkan peran pengguna.
2. Mengelola barang dan stok.
3. Melakukan pencarian barang.
4. Menambah barang ke keranjang.
5. Memproses pembayaran tunai atau non-tunai.
6. Menghitung kembalian menggunakan algoritma greedy.
7. Menampilkan dan menyimpan struk transaksi.
8. Menampilkan riwayat transaksi.
9. Menampilkan dashboard dan laporan penjualan.
10. Mengekspor laporan dalam format CSV dan Excel.
11. Mengubah profil toko.

### 2.3 Karakteristik Pengguna
- **Owner:** memahami pengelolaan barang, stok, laporan, dan pengaturan toko.
- **Kasir:** memahami proses pencarian barang, keranjang, pembayaran, dan pencetakan struk.

### 2.4 Batasan
- Data memerlukan koneksi internet untuk sinkronisasi Supabase.
- Autentikasi saat ini menggunakan akun statis pada aplikasi.
- Layanan cetak hanya menampilkan struk dan informasi siap dicetak.
- Pembayaran non-tunai memerlukan konfirmasi manual kasir.

## 3. Persyaratan Fungsional

| ID | Persyaratan |
|---|---|
| FR-01 | Sistem harus menampilkan layar splash saat aplikasi dibuka. |
| FR-02 | Sistem harus menyediakan login untuk peran Kasir dan Owner. |
| FR-03 | Sistem harus menolak login jika username, password, atau peran tidak sesuai. |
| FR-04 | Sistem harus mengarahkan pengguna ke POS Kasir atau Dashboard Owner sesuai peran. |
| FR-05 | Sistem harus menampilkan daftar barang beserta nama, kode, harga, stok, dan foto. |
| FR-06 | Sistem harus menyediakan pencarian barang berdasarkan nama atau kode. |
| FR-07 | Owner harus dapat menambah barang baru beserta foto, harga, dan stok. |
| FR-08 | Owner harus dapat mengubah informasi barang. |
| FR-09 | Owner harus dapat menghapus barang. |
| FR-10 | Sistem harus menampilkan peringatan barang dengan stok menipis. |
| FR-11 | Kasir harus dapat menambah dan mengurangi jumlah barang pada keranjang. |
| FR-12 | Sistem harus mencegah jumlah barang melebihi stok tersedia. |
| FR-13 | Sistem harus menghitung total belanja berdasarkan harga dan jumlah barang. |
| FR-14 | Sistem harus mendukung pembayaran Tunai. |
| FR-15 | Sistem harus mendukung pembayaran Non-Tunai, meliputi QRIS dan Transfer Bank. |
| FR-16 | Sistem harus menolak transaksi tunai jika uang diterima kurang dari total belanja. |
| FR-17 | Sistem harus memerlukan konfirmasi pembayaran non-tunai dari kasir. |
| FR-18 | Sistem harus menghitung dan menampilkan pecahan kembalian tunai. |
| FR-19 | Sistem harus membuat ID transaksi unik menggunakan format `TRX-` disertai waktu dalam milidetik. |
| FR-20 | Sistem harus mengurangi stok sesuai jumlah barang yang dibeli setelah transaksi selesai. |
| FR-21 | Sistem harus menyimpan transaksi beserta seluruh item transaksinya ke database. |
| FR-22 | Sistem harus menampilkan struk yang berisi toko, nomor transaksi, tanggal, item, total, metode, kasir, dan kembalian. |
| FR-23 | Sistem harus menampilkan riwayat seluruh transaksi. |
| FR-24 | Sistem harus mencegah pemrosesan transaksi berulang yang menggunakan ID transaksi sama. |
| FR-25 | Sistem harus menampilkan dashboard total penjualan, jumlah transaksi, total produk, dan stok menipis. |
| FR-26 | Sistem harus menampilkan laporan harian dan bulanan. |
| FR-27 | Sistem harus memfilter laporan berdasarkan metode pembayaran: Semua, Tunai, QRIS, atau Transfer Bank. |
| FR-28 | Sistem harus menampilkan grafik atau ringkasan produk terlaris. |
| FR-29 | Sistem harus mengekspor laporan ke CSV dan Excel. |
| FR-30 | Owner harus dapat mengubah nama toko, pemilik, alamat, dan nomor telepon. |
| FR-31 | Sistem harus menyinkronkan perubahan barang, transaksi, dan profil toko secara realtime. |
| FR-32 | Pengguna harus dapat logout dari aplikasi. |

## 4. Alur Utama Pengguna

### 4.1 Login
1. Pengguna membuka aplikasi.
2. Sistem menampilkan splash screen selama 3 detik.
3. Pengguna memilih peran Kasir atau Owner.
4. Pengguna memasukkan username dan password.
5. Sistem memvalidasi data.
6. Jika valid, pengguna diarahkan ke POS atau dashboard sesuai peran.

### 4.2 Transaksi Penjualan
1. Kasir memilih barang dari daftar.
2. Kasir menambahkan barang ke keranjang.
3. Kasir meninjau jumlah dan total belanja.
4. Kasir memilih Tunai atau Non-Tunai.
5. Untuk pembayaran Tunai, kasir memasukkan uang yang diterima.
6. Untuk QRIS atau Transfer Bank, kasir memastikan pembayaran diterima.
7. Sistem memvalidasi pembayaran.
8. Sistem membuat transaksi, memperbarui stok, menyimpan data, dan menampilkan struk.

### 4.3 Pengelolaan Stok
1. Owner membuka menu Stok Barang.
2. Owner dapat mencari, menambah, mengubah, atau menghapus barang.
3. Sistem menyimpan perubahan ke Supabase.
4. Sistem memperbarui daftar barang pada aplikasi.

### 4.4 Pengelolaan Laporan
1. Owner membuka menu Laporan.
2. Sistem menampilkan ringkasan penjualan dan daftar transaksi.
3. Owner dapat memfilter laporan.
4. Owner dapat mengekspor laporan ke CSV atau Excel.

## 5. Data yang Digunakan

### 5.1 Entitas Barang
- ID
- Kode barang
- Nama barang
- Harga
- Stok
- Foto URL atau gambar Base64

### 5.2 Entitas Transaksi
- ID transaksi
- Tanggal transaksi
- Metode pembayaran
- Total
- Uang diterima
- Kembalian
- Nama kasir

### 5.3 Entitas Item Transaksi
- ID transaksi terkait
- Kode barang
- Nama barang
- Harga
- Jumlah

### 5.4 Entitas Profil Toko
- Nama toko
- Nama pemilik
- Alamat
- Nomor telepon

## 6. Persyaratan Non-Fungsional

| Kategori | Persyaratan |
|---|---|
| Performa | Sistem menampilkan hasil pencarian secara responsif dan dapat digunakan pada perangkat Android maupun browser. |
| Keamanan | Akses dibatasi berdasarkan peran Kasir atau Owner. |
| Kemudahan Penggunaan | Antarmuka menggunakan navigasi sederhana, ikon jelas, dan responsif. |
| Ketersediaan | Data tersimpan pada layanan Supabase dan dapat dimuat kembali saat aplikasi dibuka. |
| Konsistensi | Format tanggal, mata uang Rupiah, dan status stok ditampilkan secara konsisten. |
| Keandalan | Sistem mencegah transaksi duplikat dan menjaga sinkronisasi stok serta riwayat transaksi. |
| Portabilitas | Sistem dapat dibangun untuk Android dan Web. |
| Pemeliharaan | Struktur kode dipisahkan menjadi model, layanan, algoritma, tema, dan layar. |

## 7. Algoritma Utama

### 7.1 Greedy Algorithm
Digunakan untuk menghitung pecahan kembalian tunai. Sistem memilih pecahan terbesar terlebih dahulu dari urutan:

`100.000, 50.000, 20.000, 10.000, 5.000, 2.000, 1.000`

### 7.2 Sequential/Filter Search
Digunakan untuk mencari barang berdasarkan nama atau kode barang. Pencarian dilakukan pada seluruh daftar barang dan memfilter hasil yang cocok.

### 7.3 Binary Search
Tersedia untuk pencarian berdasarkan kode barang pada daftar yang sudah terurut secara ascending. Implementasi ini dapat digunakan bila data barang dijamin terurut.

## 8. Batasan Sistem dan Catatan Pengujian

- Koneksi internet dibutuhkan untuk Supabase.
- Akun default perlu dipastikan untuk pengujian.
- Pengujian pembayaran harus mencakup nominal kurang, cukup, dan melebihi total.
- Pengujian stok harus mencakup stok tersedia, habis, dan kurang dari jumlah belanja.
- Pengujian duplikasi perlu memastikan satu ID transaksi hanya menghasilkan satu riwayat.
- Pengujian ekspor dilakukan pada platform yang mendukung penyimpanan file.

---

**Catatan:** Dokumen ini menggambarkan kondisi implementasi saat ini. Fitur autentikasi Supabase, cetak fisik printer, notifikasi, dan akun kasir dinamis dapat menjadi pengembangan lanjutan jika diperlukan.

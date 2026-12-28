# Produk Kasirio

Apa yang dibangun, untuk siapa, dan aturan yang tidak boleh dilanggar. Logikanya ditulis di [ATURAN-BISNIS.md](ATURAN-BISNIS.md), dan tampilannya mengikuti [prototipe](../prototipe/README.md).

## Ringkasan

Kasirio adalah aplikasi kasir dan pengelolaan toko untuk UMKM Indonesia. Kasir bisa berjualan tanpa internet, dan pemilik bisa mengatur toko dari komputer.

- **Tagline:** Dari Transaksi Menuju Pertumbuhan
- **Kalimat pemasaran:** Kasir yang tidak pernah terkunci.
- **Harga:** gratis, semua fitur aktif, tanpa batas barang dan nota.

## Dua aplikasi

| Aplikasi | Dipakai oleh | Internet |
|---|---|---|
| **Kasir** | Pemilik, pengelola, kasir, admin stok. Aplikasi yang dipasang di HP, tablet, dan komputer | Tidak wajib |
| **Back Office** | Pemilik dan pengelola. Di browser komputer, bisa juga di HP | Wajib |

Kasir tidak boleh bergantung pada Back Office. Kalau Back Office atau server mati, kasir tetap bisa jualan.

Akun ditawarkan saat aplikasi pertama dibuka, tetapi boleh dilewati. Akun dibutuhkan untuk perangkat kedua, Back Office, dan cadangan di server.

## Pengguna

### Jenis toko

1. **Toko obat dan kosmetik:** barang banyak, dicari lewat nama, dijual per strip atau per kotak.
2. **Kelontong dan grosir:** satuan dus dan karung, harga beli banyak, kasbon.
3. **Kedai dan warung makan:** pilihan dan tambahan menu, nomor meja, struk dapur.

### Peran bawaan

| Peran | Izin bawaan |
|---|---|
| **Pemilik** | Semua, dan tidak bisa dikurangi. Hanya Pemilik yang mengatur staf dan hak akses |
| **Pengelola** | Semua izin di daftar, kecuali halaman khusus Pemilik |
| **Admin stok** | Lihat stok, ubah stok, stok opname, tambah dan ubah barang, pembelian, bayar hutang |
| **Kasir** | Jualan, lihat stok, terima kasbon |

Izin bisa diubah per staf. Daftarnya ada di [ATURAN-BISNIS.md](ATURAN-BISNIS.md#hak-akses).

## Aturan utama

Kalau dua aturan bertentangan, nomor yang lebih kecil menang.

1. **Kasir tidak pernah terkunci.** Internet, server, shift, absensi, versi aplikasi, dan status akun tidak boleh menghalangi jualan. Paling jauh hanya mengingatkan.
2. **Nota selesai tidak pernah diubah atau dihapus.** Pembatalan dan retur dicatat sebagai nota baru yang merujuk nota asal.
3. **Stok selalu punya riwayat.** Setiap perubahan stok punya alasan, waktu, dan pelaku.
4. **Angka harus sama di semua tempat.** Kasir, Back Office, dan laporan memakai hitungan yang sama.
5. **Data milik pemilik toko.** Data selalu bisa diunduh.
6. **Tindakan penting meninggalkan jejak.** Siapa, kapan, apa, dan alasannya tercatat.
7. **Bahasa sehari-hari.** Tidak ada istilah teknis di layar.

## Menu aplikasi Kasir

| Kelompok | Menu |
|---|---|
| Di luar kelompok, paling atas | **Transaksi (Kasir)** |
| Kelola Toko | Pembelian Supplier, Manajemen, Keuangan, Hutang Piutang, PPOB |
| Operasional | Laporan, Absensi, Shift |
| Akun dan Bantuan | Toko Online, Pengaturan, Back Office, Pusat Bantuan, Ajak Teman, Status Akun |

Menu yang tidak diizinkan untuk seorang staf tidak ditampilkan. PPOB masih berupa halaman "Segera hadir".

### Isi Manajemen

| Bagian | Isi |
|---|---|
| Barang | Barang dan jasa, kategori, tipe harga, cek data, nomor seri, obat racikan |
| Stok | Manajemen stok, stok opname, daftar belanja, kedaluwarsa, barang titipan |
| Orang | Pelanggan, tipe pelanggan, supplier |
| Uang | Kasbon, hutang, diskon, pajak, biaya |
| Penjualan | Pesanan pelanggan, surat jalan, resep dan etiket, promosi, poin, komisi |

**Fitur Toko** di Pengaturan menentukan menu mana yang tampil. Pilihan jenis toko (kelontong, grosir sembako, apotek dan toko obat, rumah makan, lainnya) menyalakan fitur yang cocok, dan setiap fitur bisa diatur sendiri. Mematikan fitur tidak menghapus datanya.

### Isi Pengaturan

| Bagian | Isi |
|---|---|
| Toko | Identitas, jenis usaha, Fitur Toko, lokasi, metode modal, kurangi stok yang sudah dipesan, mode stok pesanan, kode barang otomatis |
| Transaksi | Jual menurut nominal, transaksi terlewat, tab Tersedia, scan terus, nomor meja, daftar atau kotak, keterangan barang, pencarian kode, pilihan tipe harga, perkiraan untung, nomor urut struk |
| Pembayaran | Cara bayar dan MDR, pajak bawaan, biaya layanan, pembulatan |
| Printer dan struk | Printer, isi struk, struk dapur |
| Staf | Staf, hak akses (hanya pemilik) |
| Lainnya | Template pesan, notifikasi, data, versi, keluar, hapus data |

### Alur jualan

1. **Barang:** cari, scan, atau pilih kategori. Barang yang punya pilihan membuka dialog satuan, varian, tipe harga, atau tambahan.
2. **Keranjang:** ubah jumlah, harga, diskon, dan catatan. Lihat promosi, diskon, pajak, layanan, dan biaya. Dari sini nota bisa ditahan sebagai pesanan.
3. **Bayar:** pilih pelanggan, cara bayar, kasbon, poin, dan komisi. Isi uang diterima. Nomor seri ditanyakan di sini kalau barangnya memakainya.
4. **Selesai:** kembalian, cetak, kirim struk, dan nota baru.

## Menu Back Office

Dasbor, Transaksi, Barang, Stok, Pelanggan, Keuangan, Laporan, Cabang, Toko online, Staf, Plugin, Integrasi, Pengaturan.

**Plugin** adalah sakelar untuk menyalakan fitur yang tidak dibutuhkan semua toko. Semuanya gratis: harga grosir, promosi, meja dan dapur, toko online, cetak label, cabang, poin, dan absensi. Mematikan plugin menyembunyikan menunya, tetapi datanya tetap tersimpan. Toko online tidak bisa dimatikan selama ada pesanan berjalan, dan cabang tidak bisa dimatikan selama ada kiriman stok di jalan.

## Tidak dibangun

- Kasir versi browser, untuk saat ini. Browser hanya untuk Back Office.
- Mode wajib internet, wajib shift, atau wajib absen sebelum jualan.
- Langganan, koin, atau fitur yang dikunci berbayar.
- Iklan, misi berhadiah, dan survei di dalam aplikasi.
- Pinjaman atau pembiayaan.
- Menolak nota lama untuk dilunasi atau diretur karena umurnya.
- Mengubah atau menghapus nota yang sudah selesai.

## Ukuran berhasil

| Ukuran | Target |
|---|---|
| Transaksi tanpa internet | Selalu berhasil |
| Data hilang atau ganda setelah pengiriman | 0 |
| Kasir terhalang jualan karena aplikasi | 0 kejadian |
| Bayar tunai setelah barang masuk keranjang | Paling banyak 3 ketukan |
| Lebar HP terkecil | 360 px, tanpa bagian yang terpotong |

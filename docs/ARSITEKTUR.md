# Arsitektur

Usulan rancangan teknis untuk aplikasi baru. **Belum disetujui pemilik.** Pilihan teknologi ditetapkan di awal tahap 1.

## Gambaran

```
apps/kasir  ──────┐                        ┌── PostgreSQL
(data di perangkat)│── internet ── apps/server
apps/back-office ─┘                        └── berkas dan cadangan
        │
        └── packages/inti dipakai oleh ketiganya
```

| Bagian | Tugas |
|---|---|
| `packages/inti` | Hitungan harga, nota, retur, stok, kasbon, shift, poin, dan hak akses. Tanpa layar, database, atau jaringan |
| `apps/kasir` | Layar kasir. Menyimpan data di perangkat lebih dulu, lalu mengirimnya |
| `apps/back-office` | Layar pengelolaan di browser. Membaca langsung dari server |
| `apps/server` | Akun, penyimpanan pusat, pengiriman data, laporan gabungan, integrasi |

## Usulan teknologi

| Kebutuhan | Usulan | Alasan |
|---|---|---|
| Bahasa | TypeScript di semua bagian | Satu inti hitungan untuk semua aplikasi |
| Layar | React dan Vite | Bisa jalan di browser dan dibungkus menjadi aplikasi Android |
| Data di perangkat | IndexedDB | Tersedia di browser dan bisa menampung banyak nota |
| Android | Capacitor | Dibutuhkan untuk printer Bluetooth dan putar layar |
| Server | Node.js | Bisa memakai `packages/inti` langsung |
| Database | PostgreSQL | Cocok untuk catatan uang dan stok |

## Aturan offline

1. Setiap tindakan kasir disimpan di perangkat dulu, lalu dianggap selesai.
2. Perubahan masuk antrean dan dikirim sendiri saat ada internet.
3. Pengiriman yang diulang tidak boleh menggandakan data.
4. Dua perangkat yang menjual barang yang sama sama-sama diterima, karena stok berupa riwayat yang dijumlahkan.
5. Data yang ditolak server tidak hilang. Data itu ditampilkan ke pemilik beserta alasannya.
6. Izin staf dan PIN tetap bisa diperiksa tanpa internet.

Layar hanya menampilkan "Mode Online", "Mode Offline", dan jumlah data yang belum terkirim.

## Aturan server

- Setiap permintaan hanya bisa membaca data usahanya sendiri. Ini dijaga di database, tidak hanya di kode.
- Server menghitung ulang total nota dan memeriksa ulang izin.
- Laporan panjang memakai ringkasan harian, supaya tetap cepat untuk toko dengan ratusan ribu nota.
- Rahasia hanya ada di variabel lingkungan server. Server menolak berjalan kalau rahasia wajib kosong.
- Database dicadangkan setiap hari, dan pemulihannya diuji.

## Perangkat

Printer, kamera, scanner, lokasi, dan tombol bagikan diakses lewat satu lapisan. Layar tidak memanggil perangkat langsung.

| Fitur | Android | Browser komputer | iPhone |
|---|---|---|---|
| Printer Bluetooth | Ya | Tergantung browser | Terbatas |
| Printer jaringan | Ya | Lewat cetak browser | Lewat cetak browser |
| Putar layar | Ya | Tidak perlu | Umumnya tidak bisa |
| Scan kamera | Ya | Ya | Ya |

Tabel ini perkiraan awal dan harus diuji di perangkat sungguhan. Tombol yang tidak didukung perangkat tidak ditampilkan.

## Alamat

| Alamat | Isi |
|---|---|
| `kasirio.com` | Halaman pengenalan |
| `app.kasirio.com/pos` | Aplikasi Kasir |
| `app.kasirio.com/admin` | Back Office |

Alamat ini mengikuti contoh di prototipe. Alamat toko online untuk pembeli belum ditentukan.

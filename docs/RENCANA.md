# Rencana Kerja

Urutan membangun Kasirio dari awal. Setiap tahap harus bisa dicoba sebelum tahap berikutnya dimulai.

Status: ✅ selesai · 🟡 berjalan · ⚪ belum mulai

| Tahap | Isi | Status |
|---|---|---|
| 0. Persiapan | Dokumen, prototipe, repo baru | 🟡 |
| 1. Kerangka | Proyek, model data, menu, komponen | ⚪ |
| 2. Jualan | Kasir sampai struk, shift | ⚪ |
| 3. Barang | Barang lengkap, stok, pembelian | ⚪ |
| 4. Uang | Kasbon, hutang, keuangan, laporan | ⚪ |
| 5. Tim | Server, banyak perangkat, hak akses, Back Office | ⚪ |
| 6. Tambahan | Promosi, poin, komisi, absensi, toko online, cabang, integrasi | ⚪ |

Aplikasi Kasir dibuat dan diuji di Android dulu. Versi Windows menyusul setelah tahap 2 lulus di Android.

Layar tiap tahap ada di [PETA-LAYAR.md](PETA-LAYAR.md).

## Tahap 0: Persiapan

- [x] Prototipe versi 1 disimpan di repo
- [x] Dokumen baru ditulis dari prototipe
- [ ] Pemilik menyetujui dokumen
- [x] Pertanyaan yang menghalangi tahap 1 dijawab ([KEPUTUSAN.md](KEPUTUSAN.md))
- [ ] Layar yang belum ada di prototipe digambar

## Tahap 1: Kerangka

- [ ] Proyek Flutter untuk Kasir, inti Dart, dan contoh hitungan, beserta pemeriksaan otomatis
- [ ] Model data di perangkat, sudah siap untuk banyak toko dan pengiriman data
- [ ] Warna, huruf, dan komponen dasar
- [ ] Menu samping, profil, ganti kasir dengan PIN, kode pemulihan PIN
- [ ] Toko baru yang masih kosong

**Selesai jika:** aplikasi bisa dipasang di HP Android, dibuka tanpa internet, dan berganti kasir dengan PIN.

## Tahap 2: Jualan

- [ ] Barang dasar: nama, kode, harga, satuan, stok
- [ ] Kasir: cari, scan, keranjang, diskon, pajak, biaya
- [ ] Bayar: tunai, QRIS, transfer, kartu, kasbon, pisah bayar, pisah nota
- [ ] Pesanan tertahan, batal nota, retur, dan tukar barang
- [ ] Struk di layar dan printer
- [ ] Shift dan uang laci
- [ ] Laporan penjualan dan ringkasan harian sederhana

**Selesai jika:** satu hari jualan penuh bisa dijalankan tanpa internet, uang laci cocok, dan struk tercetak di printer sungguhan.

## Tahap 3: Barang

- [ ] Satuan besar, varian, pilihan, tambahan, paket, jasa
- [ ] Harga beli banyak, tipe harga, tipe pelanggan
- [ ] Impor dan unduh Excel
- [ ] Stok opname dan riwayat stok
- [ ] Pembelian supplier, draf, retur, penyesuaian harga jual

**Selesai jika:** 5.000 barang bisa diimpor sekaligus, pencarian tetap cepat, dan stok selalu sama dengan riwayatnya.

## Tahap 4: Uang

- [ ] Kasbon dan hutang dengan jatuh tempo
- [ ] Keuangan, kas, dan bank
- [ ] Semua laporan inti dan unduhannya

**Selesai jika:** angka semua laporan saling cocok pada data uji yang sama.

## Tahap 5: Tim

- [ ] Inti TypeScript yang lulus semua contoh hitungan
- [ ] Akun, server, dan pengiriman data
- [ ] Menghubungkan toko tanpa akun ke akun baru
- [ ] Banyak perangkat dalam satu toko
- [ ] Hak akses di aplikasi dan di server
- [ ] Back Office inti
- [ ] Cadangan harian dan uji pemulihan

**Selesai jika:** dua perangkat berjualan tanpa internet lalu terhubung, tanpa data hilang atau ganda.

## Tahap 6: Tambahan

- [ ] Promosi, poin, komisi
- [ ] Absensi
- [ ] Toko online dan QR meja
- [ ] Cabang dan pindah stok
- [ ] Plugin dan integrasi
- [ ] PPOB, kalau sudah diputuskan

Urutan di dalam tahap ini ditentukan dari masukan toko yang memakai.

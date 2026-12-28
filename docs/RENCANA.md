# Rencana Kerja

Urutan membangun Kasirio dari awal. Setiap tahap harus bisa dicoba sebelum tahap berikutnya dimulai.

Status: ✅ selesai · 🟡 berjalan · ⚪ belum mulai

| Tahap | Isi | Status |
|---|---|---|
| 0. Persiapan | Dokumen, prototipe, repo baru | 🟡 |
| 1. Kerangka | Proyek, model data, menu, komponen | ✅ |
| 2. Jualan | Kasir sampai struk, shift | ✅ |
| 3. Barang | Barang lengkap, stok, pembelian | ⚪ |
| 4. Uang | Kasbon, hutang, keuangan, laporan | ⚪ |
| 5. Tim | Server, banyak perangkat, hak akses, Back Office | ⚪ |
| 6. Tambahan | Promosi, poin, komisi, absensi, toko online, cabang, integrasi | ⚪ |

Aplikasi Kasir dibuat dan diuji di Android dulu. Versi Windows menyusul setelah tahap 2 lulus di Android.

Layar tiap tahap ada di [PETA-LAYAR.md](PETA-LAYAR.md).

## Tahap 0: Persiapan

- [x] Prototipe versi 1 disimpan di repo
- [x] Dokumen baru ditulis dari prototipe
- [x] Logika aplikasi acuan dipelajari dan ditulis di [ATURAN-BISNIS.md](ATURAN-BISNIS.md)
- [ ] Hitungan di prototipe disesuaikan ([KEPUTUSAN.md](KEPUTUSAN.md#yang-berubah-dari-prototipe))
- [ ] Pemilik menyetujui dokumen
- [x] Pertanyaan yang menghalangi tahap 1 dijawab ([KEPUTUSAN.md](KEPUTUSAN.md))
- [ ] Layar yang belum ada di prototipe digambar

## Tahap 1: Kerangka

Dikerjakan dalam lima PR, disetujui 26 Desember 2026:

- [x] Proyek Flutter untuk Kasir, inti Dart, dan contoh hitungan, beserta pemeriksaan otomatis
- [x] Warna, huruf, dan komponen dasar
- [x] Data di perangkat: usaha, toko, perangkat, staf, pengaturan, dan aktivitas. Sudah siap untuk banyak toko
- [x] Toko baru, PIN pemilik, kode pemulihan, dan lupa PIN
- [x] Menu samping, ganti kasir, staf sederhana, dan pengaturan
- [x] Dicoba di HP Android sungguhan, dalam mode pesawat

Menu yang halamannya belum jadi tidak ditampilkan.

**Selesai jika:** aplikasi bisa dipasang di HP Android, dibuka tanpa internet, dan berganti kasir dengan PIN.

## Tahap 2: Jualan

Dikerjakan dalam 12 tugas, disetujui 27 Desember 2026. Hasil tiap tugas digabung ke branch lokal `tahap-2`, lalu diunggah sebagai satu PR setelah semuanya selesai.

| Gelombang | Tugas |
|---|---|
| A | 1. Hitungan jualan · 2. Tabel dan migrasi |
| B | 3. Barang dan stok · 4. Kasir dan keranjang |
| C | 5. Bayar dan nota selesai |
| D | 6. Pesanan tertahan · 7. Struk dan printer · 8. Shift dan uang laci |
| E | 9. Batal, retur, dan tukar barang · 10. Cadangan, layar Pembuka, dan ruang khusus nota |
| F | 11. Laporan dan Ringkasan Harian |
| G | 12. Uji akhir, `CHANGELOG.md`, dan `SECURITY.md` |

Batasnya:

- Pesanan tertahan memakai mode **Stok fisik**. Mode **Stok dipesan** menyusul setelah layarnya digambar.
- Kasbon hanya dicatat. Pembayaran dan batasnya di tahap 4.

- [x] Barang dasar: nama, kode, harga, satuan, stok
- [x] Kasir: cari, scan, keranjang, diskon, pajak, biaya layanan, biaya, pembulatan
- [x] Lapisan stok dan metode modal
- [x] Bayar: tunai, QRIS, transfer, kartu, MDR, kasbon, dan bagi dua cara bayar
- [x] Pesanan tertahan dengan mode Stok fisik, pisah nota, dan gabung pesanan
- [x] Batal nota, retur, dan tukar barang
- [x] Struk di layar dan printer, struk yang gagal, dan cetak ulang
- [x] Ruang khusus nota dan pengingat penyimpanan
- [x] Shift dan uang laci
- [x] Laporan penjualan dan ringkasan harian sederhana
- [x] Kasir yang masih kosong, langkah pertama, dan Ketik harga saja
- [x] Layar Pembuka, simpan cadangan, pengingatnya, dan kembalikan dari cadangan
- [x] `CHANGELOG.md`, dimulai saat versi pertama dipasang di toko uji
- [x] `SECURITY.md`: cara melaporkan celah keamanan
- [x] Dicoba di HP dan printer sungguhan ([UJI-TAHAP-2.md](UJI-TAHAP-2.md))
- [x] Pelaporan celah secara pribadi dinyalakan pemilik di pengaturan repo, sebelum dipakai toko sungguhan

**Selesai jika:** satu hari jualan penuh bisa dijalankan tanpa internet, uang laci cocok, dan struk tercetak di printer sungguhan. Langkahnya ada di [UJI-TAHAP-2.md](UJI-TAHAP-2.md).

## Sebelum dibagikan ke umum

Tidak terikat pada satu tahap.

- [ ] `LICENSE`, sebelum promosi. Jenisnya menunggu keputusan pemilik ([KEPUTUSAN.md](KEPUTUSAN.md))
- [ ] Kebijakan privasi, sebelum masuk Play Store

## Sebelum tahap 3

- [ ] PIN pemilik tanpa akun dan tanpa kode pemulihan, dan Jualan sebagai kasir

## Tahap 3: Barang

- [ ] Multi satuan, varian, nomor seri dan garansi, pilihan, tambahan, paket atau resep, bahan baku, jasa
- [ ] Fitur Toko, kedaluwarsa per kiriman, dan daftar belanja
- [ ] Memecah satuan barang yang sudah tersimpan
- [ ] Harga beli banyak, tipe harga, tipe pelanggan
- [ ] Impor dan unduh Excel
- [ ] Stok opname dan riwayat stok
- [ ] Pembelian supplier, draf, retur, penyesuaian harga jual

**Selesai jika:** 5.000 barang bisa diimpor sekaligus, pencarian tetap cepat, dan stok selalu sama dengan riwayatnya.

## Tahap 4: Uang

- [ ] Kasbon dan hutang dengan jatuh tempo, menu Hutang Piutang, dan batas kasbon pelanggan
- [ ] PIN untuk kasbon baru saat kasbon lama lewat jatuh tempo, dan tempo bawaan per pelanggan
- [ ] Pesanan pelanggan dengan uang muka
- [ ] Barang titipan, surat jalan, dan faktur
- [ ] Keuangan, kas, dan bank
- [ ] Semua laporan inti dan unduhannya

**Selesai jika:** angka semua laporan saling cocok pada data uji yang sama.

## Tahap 5: Tim

- [ ] Inti TypeScript yang lulus semua contoh hitungan
- [ ] Akun (Google, email, dan kode lewat email), server, dan pengiriman data
- [ ] Membuat dan memulihkan PIN pemilik lewat akun
- [ ] Data yang perlu diperiksa pemilik
- [ ] Pengingat versi baru, dan pengiriman yang ditahan untuk versi terlalu lama
- [ ] Menghubungkan toko tanpa akun ke akun baru, dengan PIN pemilik kalau sudah dibuat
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
- [ ] Resep, etiket, racikan, dan rekap obat, setelah diperiksa apoteker
- [ ] PPOB, kalau sudah diputuskan

Urutan di dalam tahap ini ditentukan dari masukan toko yang memakai.

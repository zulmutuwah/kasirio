# Aturan Bisnis

Hitungan dan aturan yang dipakai prototipe. Ini acuan untuk menulis `packages/inti_dart`, `packages/inti_ts`, dan contoh pengujinya. Hal yang belum diputuskan ada di [KEPUTUSAN.md](KEPUTUSAN.md).

## Angka

- Uang selalu rupiah bulat. Tidak ada pecahan rupiah yang disimpan.
- Jumlah barang boleh pecahan sampai tiga angka di belakang koma, misalnya 22,5 kg.
- Pembulatan hasil persen memakai pembulatan biasa ke rupiah terdekat.

## Harga satu baris barang

Harga normal ditentukan berurutan:

1. **Tipe harga** yang dipilih kasir. Kalau tidak dipilih, ikut tipe pelanggan. Kalau tidak ada, Eceran.
2. Untuk tipe selain Eceran, pakai **harga khusus barang** di tipe itu (hanya untuk satuan dasar). Kalau tidak ada, harga dihitung dari persen tipe harga dan dibulatkan ke Rp 100 terdekat.
3. Untuk Eceran dengan satuan dasar, kalau jumlahnya mencapai batas, pakai **harga beli banyak**.
4. **Tambahan** (misalnya telur) ditambahkan ke harga.

Kasir yang berizin bisa mengganti harga untuk nota itu saja. Satuan besar, misalnya dus, punya harga sendiri dan isi yang tetap.

**Jual menurut nominal** (bisa dinyalakan): kasir mengetik Rp 10.000, lalu jumlah barangnya dihitung.

### Potongan per baris

Potongan kasir + potongan promosi + diskon tetap barang. Jumlahnya tidak boleh melebihi harga kotor baris. Diskon tetap barang tidak dipakai kalau kasir mengisi diskon sendiri.

## Total nota

| Urutan | Bagian | Cara hitung |
|---|---|---|
| 1 | Subtotal | Jumlah semua baris setelah potongan baris |
| 2 | Diskon nota | Rupiah atau persen dari subtotal, paling banyak sebesar subtotal |
| 3 | Potongan poin | Poin dipakai × nilai poin, paling banyak sebesar sisa setelah diskon |
| 4 | **Dasar** | Subtotal − diskon − potongan poin |
| 5 | Biaya layanan | Persen dari dasar, kalau dinyalakan |
| 6 | Pajak | Persen dari dasar. Biaya layanan tidak ikut dikenai pajak |
| 7 | Biaya lain | Rupiah tetap, atau persen dari dasar |
| 8 | Pembulatan | Hanya untuk bayar tunai penuh, kalau dinyalakan |
| 9 | **Total** | Dasar + layanan + pajak + biaya lain + pembulatan |

Pembulatan punya kelipatan (bawaan Rp 100) dan arah: terdekat, ke bawah, atau ke atas.

**Untung nota** = total − pajak − modal barang. Belum dikurangi biaya toko seperti listrik dan gaji.

## Pembayaran

- Cara bayar: Tunai, QRIS, Transfer, Kartu debit, Kasbon, dan cara lain yang ditambahkan toko. Minimal satu harus menyala.
- **Pisah bayar:** satu nota dengan dua cara bayar.
- **Kasbon** wajib memilih pelanggan. Jatuh temponya tanpa batas, 7, 14, atau 30 hari.
- Tunai yang kurang bisa dicatat sebagai kasbon.
- **Pisah nota:** sebagian barang dibayar, sisanya masuk Pesanan Tertahan.
- **Catat transaksi terlewat** untuk nota yang ditulis tangan. Stok tidak berubah.

Saat nota selesai, dalam satu kesatuan: nota tersimpan, stok berkurang, kasbon dan poin pelanggan berubah, dan uang tunai masuk hitungan shift.

## PIN pemilik

PIN terdiri dari 4 sampai 6 angka. Diminta saat:

- membatalkan nota atau meretur barang
- potongan lebih dari 10%, termasuk kalau harga diturunkan langsung
- membatalkan catatan keuangan
- memperbaiki jam absen
- menghapus semua data di perangkat
- menjual di bawah harga beli, **kalau pengamannya dinyalakan** (bawaan mati)

Kalau pemilik lupa PIN, ada dua cara membuat yang baru:

- masuk ulang dengan akun pemilik, atau
- memakai **kode pemulihan** yang diberikan saat PIN dibuat. Cara ini tidak butuh akun atau internet.

Kode pemulihan hanya ditampilkan sekali, hanya bisa dipakai sekali, dan diganti kode baru setiap PIN pemilik dibuat ulang. Di perangkat, PIN dan kode disimpan sebagai hash. Pembuatan ulang PIN masuk catatan aktivitas.

## Pembatalan dan retur

- Dicatat sebagai nota baru dengan alasan. Nota asal tidak berubah.
- Stok kembali, untung dan pajak berkurang, dan kasbon ikut disesuaikan.
- Nilai retur satu barang adalah bagiannya dari total nota, termasuk potongan. Retur terakhir memakai sisa nilai, supaya jumlah semua retur sama persis dengan total nota.
- Nota yang sudah diretur sebagian tidak bisa dibatalkan. Sisanya diretur.
- **Tukar barang** adalah retur yang dilanjutkan dengan nota baru.

## Barang

| Jenis | Stok |
|---|---|
| Barang | Dihitung |
| Jasa | Tidak dihitung |
| Paket | Tidak punya stok sendiri. Saat terjual, stok isinya yang berkurang |

- Kode dan nama barang tidak boleh sama dengan barang lain. Satuan besar bisa punya kode sendiri.
- **Varian** punya harga, stok, dan kode masing-masing. Di kasir tampil sebagai satu barang.
- **Pilihan** (dingin atau panas) tidak punya stok sendiri. **Tambahan** punya harga jual dan modal.
- Barang yang menjadi isi paket tidak bisa dihapus sebelum dikeluarkan dari paket itu.
- Barang yang dihapus hilang dari daftar, tetapi nota dan laporan lamanya tetap ada.

## Stok

- Alasan perubahan: stok awal, terjual, pembelian, retur, retur ke supplier, barang datang, rusak, kedaluwarsa, hilang, dipakai sendiri, koreksi, stok opname, dikirim, diterima.
- **Stok opname:** isi hitungan fisik, lihat selisih dan nilainya, lalu simpan. Hanya barang yang berbeda yang disesuaikan.
- **Impor Excel:** tampilkan hasilnya dulu. Kode yang sudah ada diperbarui, tetapi stoknya tidak berubah.

## Pembelian

- Bisa per satuan dasar atau satuan besar. Ada potongan per barang, potongan nota, pajak, dan biaya.
- Potongan, pajak, dan biaya **dibagi ke harga beli tiap barang** menurut nilainya.
- Setelah disimpan, stok bertambah dan harga beli barang diganti dengan yang terbaru. Kalau berubah, aplikasi menawarkan penyesuaian harga jual.
- Pembayaran tunai, transfer, hutang, atau sebagian. Hutang wajib memilih supplier.
- **Draf** belum mengubah stok atau hutang.
- Nota pembelian tidak bisa diubah. Koreksinya lewat retur ke supplier, yang lebih dulu mengurangi sisa hutang nota itu.

## Kasbon dan hutang

- Sisa selalu sama dengan jumlah catatannya.
- Pembayaran hutang ke supplier melunasi nota yang paling dulu jatuh tempo, kecuali satu nota dipilih langsung.

## Keuangan

- Setiap uang masuk atau keluar punya tempat: tunai, bank, atau akun lain. Laci kasir bagian dari uang tunai.
- Penjualan dan pembelian masuk sendiri, jadi tidak dicatat ulang.
- Memindahkan uang dan menyesuaikan saldo tidak mengubah laba.
- Pengeluaran **belum dibayar** masuk hutang. Pemasukan belum dibayar masuk kasbon.
- Catatan tidak bisa diubah. Kalau salah, batalkan dengan alasan dan PIN, lalu catat ulang. Catatan yang sudah punya pembayaran tidak bisa dibatalkan.
- Pajak dan tambahan modal bukan untung.
- **Modal toko** = uang + nilai stok + kasbon pelanggan − hutang ke supplier.

## Shift

- Seharusnya di laci = uang awal + penjualan tunai + kas masuk − kas keluar.
- Uang awal terisi dari uang yang ditinggal shift sebelumnya.
- Tutup shift bisa mengetik jumlah atau menghitung lembar. Uang yang ditinggal tidak boleh melebihi isi laci.
- Selisih masuk catatan aktivitas dan menyesuaikan saldo uang tunai.
- Hitungan bisa disembunyikan dari kasir sampai shift ditutup.
- Belum buka shift hanya menampilkan pengingat.

## Absensi

- Absen masuk dan pulang, dengan foto dan lokasi kalau dinyalakan.
- Di luar area toko tetap bisa absen, tetapi wajib mengisi keterangan.
- Telat dihitung kalau melewati toleransi (bawaan 10 menit).
- Izin, sakit, cuti, dan tidak hadir dicatat terpisah. Perbaikan jam menyimpan jam lamanya.

## Promosi, poin, komisi

- **Promosi:** diskon persen, potongan rupiah per barang, atau beli X gratis 1. Berlaku untuk semua barang, satu kategori, atau satu barang, dengan belanja minimal dan waktu berlaku. Bisa berjalan sendiri atau dipilih kasir.
- **Poin:** 1 poin per kelipatan belanja, atau sekali per nota. Dipakai sebagai potongan atau ditukar hadiah.
- **Komisi:** persen dari omzet tanpa pajak, persen dari untung, atau rupiah per nota. Tidak pernah minus.

## Toko online

Status: Baru → Diproses → Dikirim (kalau diantar) → Selesai. Bisa Ditolak atau Dibatalkan.

- Harga dikunci saat pembeli memesan.
- Nota dibuat dan stok berkurang **saat uang diterima**. Sebelum itu, barangnya ditandai sedang dipesan.
- Stok yang kurang memberi peringatan, tetapi toko tetap boleh menerima.
- Ongkos ke kurir dicatat sebagai pengeluaran.
- QR meja: pembeli memesan dari meja, lalu dibayar di kasir.

## Cabang

- Daftar barang dan harga sama di semua toko. Stok, kasir, dan laci sendiri-sendiri.
- Saat stok dikirim, stok toko asal langsung berkurang. Stok toko tujuan bertambah setelah dihitung dan diterima.
- Jumlah diterima tidak boleh melebihi yang dikirim. Kekurangannya tercatat.
- Kiriman yang belum diterima bisa dibatalkan, dan stoknya kembali.

## Hak akses

| Kelompok | Izin |
|---|---|
| Kasir | Jualan, Beri diskon, Ubah harga saat jualan, Batalkan nota, Terima kasbon |
| Barang | Lihat stok, Ubah stok, Tambah dan ubah barang, Hapus barang, Pembelian |
| Laporan | Lihat laporan, Lihat harga beli dan laba, Unduh laporan |
| Keuangan | Keuangan, Batalkan catatan keuangan |
| Pengaturan | Ubah pengaturan toko, Atur printer dan struk |

- Tanpa izin **Lihat harga beli dan laba**, modal dan untung tidak tampil di mana pun, kecuali di Pembelian.
- Halaman terkunci bisa dibuka sekali dengan PIN pemilik. Pembukaannya tercatat, lalu terkunci lagi setelah pindah halaman.
- Staf yang dinonaktifkan tidak bisa masuk, tetapi catatannya tetap ada.
- Server memeriksa ulang semua izin. Menyembunyikan tombol saja tidak cukup.

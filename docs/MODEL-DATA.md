# Model Data

Semua data yang dibutuhkan [aturan bisnis](ATURAN-BISNIS.md) dan layar di prototipe. Dirancang lengkap sejak tahap 1, tetapi tabelnya dibuat saat tahapnya membutuhkan. Nama tabel di sini adalah usulan dan ditetapkan saat tabelnya dibuat.

## Aturan umum

- **ID** dibuat di perangkat (UUID v7), supaya bisa dibuat tanpa internet.
- **Nomor untuk manusia** terpisah dari ID. Nota: `TRX-YYYYMMDD-<kode perangkat>-<urut>`, misalnya `TRX-20261225-A1-0004`.
- Setiap tabel punya `usaha_id`, `dibuat_pada`, `diubah_pada`, dan `dihapus_pada`. Data dihapus dengan ditandai, tidak dibuang.
- Uang disimpan sebagai bilangan bulat rupiah. Jumlah barang disimpan sebagai bilangan bulat per seribu, misalnya 22,5 kg = 22500.
- Tabel bertanda **T** hanya boleh ditambah, tidak pernah diubah atau dihapus.
- Nama, harga, dan modal barang disalin ke baris nota, supaya nota lama tidak ikut berubah.

## Usaha dan orang

| Tabel | Isi penting |
|---|---|
| `usaha` | Nama, jenis, pemilik |
| `toko` | Nama, alamat, telepon, kota, motto, logo, penanggung jawab. Satu usaha bisa punya beberapa toko |
| `perangkat` | Kode (A1, B2), nama, toko, terakhir terhubung |
| `perangkat_ini` | Penunjuk ke `perangkat`: yang mana perangkat ini, dan staf yang sedang bertugas. Staf kosong berarti terkunci. Hanya satu baris, tidak dikirim ke server, dan tidak ikut cadangan |
| `akun` | Email, sudah dikonfirmasi atau belum. Kata sandi hanya ada di server, sebagai hash |
| `staf` | Nama, peran, PIN dan kode pemulihan tersimpan sebagai hash, kode sudah dipastikan atau belum, aktif, aturan komisi |
| `percobaan_pin` | Berapa kali salah mengisi PIN atau kode, dan menunggu sampai kapan. Hanya di perangkat, tidak dikirim ke server, dan tidak ikut cadangan |
| `staf_izin` | Izin tiap staf |
| `aktivitas` **T** | Siapa, kapan, tindakan, keterangan, siapa yang menyetujui |
| `pengaturan` | Per usaha, per toko, dan per perangkat |

Sudah dibuat di tahap 1: `usaha`, `toko`, `perangkat`, `perangkat_ini`, `staf`, `percobaan_pin`, `aktivitas`, dan `pengaturan`.

- Pemilik adalah staf dengan peran Pemilik. Satu usaha punya satu pemilik, dan peran itu tidak bisa diberikan atau dilepas.
- Peran lain: Pengelola, Admin stok, dan Kasir.
- Menyusul: logo toko bersama foto, aturan komisi di tahap 6, serta `akun` dan `staf_izin` di tahap 5.

## Barang

| Tabel | Isi penting |
|---|---|
| `kategori` | Nama |
| `barang` | Nama, kode, jenis (biasa, jasa, multi satuan, varian, paket atau resep, tambahan), mencatat nomor seri atau tidak, lama garansi, mencatat kedaluwarsa atau tidak, penitip, stok dihitung atau tidak, satuan, berat, keterangan, poin didapat, poin tukar, harga beli, harga jual, stok minimum, diskon tetap, rak, tampil di kasir, foto, digabung ke barang mana |
| `barang_varian` | Induk, nama varian. Setiap varian adalah satu `barang` dengan harga, stok, dan kode sendiri |
| `barang_satuan` | Nama satuan besar, isi dalam satuan terkecil, harga jual, kode |
| `barang_pecah` **T** | Barang, pemecahan sebelumnya, satuan lama, satuan baru, isi, waktu, pelaku |
| `barang_pilihan`, `barang_tambahan` | Pilihan tanpa stok; tambahan yang boleh dipilih untuk barang itu, merujuk `barang` jenis tambahan |
| `barang_isi` | Isi paket atau bahan baku, dan jumlahnya |
| `barang_seri` | Nomor seri, tanggal, catatan, status (ada, terjual, keluar), nota |
| `tipe_harga` | Nama tipe |
| `harga_banyak` | Barang, tipe harga (kosong = harga biasa), jumlah minimum, harga |

**Memecah satuan.** Setiap baris yang menyimpan jumlah atau harga per satuan terkecil juga menyimpan pemecahan terakhir yang berlaku saat dicatat (kosong = belum pernah dipecah). Ini berlaku untuk `stok_riwayat`, `stok_lapisan`, `nota_baris`, `pembelian_baris`, dan baris kiriman atau stok opname. `nota_modal` mengikuti `nota_baris`-nya.

- Jumlah menurut satuan terkecil sekarang = jumlah tercatat × isi semua pemecahan sesudahnya. Tabel bertanda **T** tidak perlu diubah.
- Catatan dari perangkat yang terlambat dihitung dengan cara yang sama.
- Barang yang dipecah dua kali, misalnya Kotak ke Strip lalu ke Tablet, dikali dua kali.

## Stok

| Tabel | Isi penting |
|---|---|
| `stok_riwayat` **T** | Barang, **toko**, jumlah (+/−), satuan yang dipakai dan isinya, alasan, rujukan, pelaku |
| `stok_lapisan` | Barang, toko, tanggal masuk, jumlah awal, sisa, harga beli asli, modal, rujukan |
| `stok_kiriman` | Barang, toko, tanggal kedaluwarsa, nomor batch, jumlah, sisa, rujukan. Terpisah dari `stok_lapisan`, karena urutan keluarnya berbeda |
| `pesanan_supplier`, `pesanan_supplier_baris` | Supplier, barang, satuan, jumlah, status, pembelian yang dihasilkan |
| `titipan_bayar` **T** | Penitip, jumlah, sumber uang |
| `stok_opname`, `stok_opname_baris` | Tercatat, terhitung, selisih, nilai |
| `pindah_stok`, `pindah_stok_baris` | Toko asal dan tujuan, status, dikirim, diterima |

**Stok = jumlah `stok_riwayat` per barang per toko**, setelah dihitung ke satuan terkecil sekarang. Angka stok yang ditampilkan adalah salinan yang bisa dihitung ulang. Jumlah sisa `stok_lapisan` juga harus sama dengan stok, kecuali saat stok minus. Kolom toko ada sejak awal, supaya menu Cabang tidak membongkar data lama.

## Penjualan

| Tabel | Isi penting |
|---|---|
| `nota` **T** | Nomor, nomor urut struk, jenis (jual, batal, retur, tukar poin, terlewat), nota asal, alasan, toko, perangkat, kasir, shift, pelanggan, staf pelayan, semua bagian total beserta persennya, tipe pelanggan, untung, MDR, komisi |
| `nota_baris` **T** | Barang, nama, satuan dan isi, jumlah, harga, potongan, modal, tipe harga, harga sementara atau tidak, pilihan, tambahan, nomor seri, promosi, catatan |
| `nota_modal` **T** | Baris nota, lapisan, jumlah, harga beli. Dipakai untuk untung dan retur |
| `nota_bayar` **T** | Cara bayar, jumlah, dan MDR. Satu nota bisa punya dua baris |
| `nota_biaya` **T** | Nama biaya dan jumlah |
| `nota_kiriman` **T** | Baris nota, `stok_kiriman`, jumlah. Dipakai saat retur |
| `pesanan_pelanggan` | Nomor, pemesan, telepon, tanggal diambil, isi keranjang, catatan, status (menunggu, diambil, batal), nota. Uang mukanya ada di `uang_catatan` |
| `surat_jalan`, `surat_jalan_baris`, `surat_jalan_riwayat` **T** | Nota, penerima, alamat, pengirim, kendaraan, status; barang dan jumlahnya |
| `pesanan_tertahan` | Jenis (umum, makan di tempat, online, QR meja), nama, meja, catatan, isi keranjang, pembuat, diarsipkan |
| `cara_bayar` | Nama, aktif, masuk ke akun uang mana, MDR persen, MDR rupiah |
| `diskon`, `pajak`, `biaya` | Pilihan cepat di kasir |

## Pembelian

| Tabel | Isi penting |
|---|---|
| `supplier` | Nama, telepon |
| `pembelian` **T** | Nomor, jenis (beli, retur), nota asal, supplier, total, cara bayar, jatuh tempo |
| `pembelian_baris` **T** | Barang, satuan, jumlah, harga, potongan, harga beli akhir |
| `pembelian_draf` | Isi yang belum disimpan sebagai pembelian |

## Pelanggan dan uang

| Tabel | Isi penting |
|---|---|
| `pelanggan`, `tipe_pelanggan` | Nama, telepon, alamat, tipe, batas kasbon, tempo kasbon. Tipe menentukan tipe harga |
| `kasbon_catatan` **T** | Pelanggan, jumlah (+/−), rujukan, cara bayar, jatuh tempo |
| `hutang_catatan` **T** | Supplier, pembelian, jumlah (+/−), sumber uang |
| `akun_uang` | Tunai, bank, dan lainnya, dengan saldo awal |
| `uang_catatan` **T** | Akun, jumlah (+/−), kelompok, tanggal, keterangan, foto, rujukan |
| `uang_pindah` **T** | Dari, ke, jumlah. Dipakai juga untuk penyesuaian saldo |

Pembatalan catatan ditulis sebagai catatan pembalik. Sisa kasbon, hutang, dan saldo selalu dihitung dari catatannya.

## Kasir dan staf

| Tabel | Isi penting |
|---|---|
| `laci`, `shift` | Laci, staf, uang awal, seharusnya, terhitung, ditinggal, catatan |
| `shift_kas` **T** | Semua gerakan uang laci: waktu, jenis, jumlah, saldo setelahnya, rujukan |
| `jam_kerja`, `jadwal` | Nama jam kerja, jam mulai dan selesai, jadwal per hari |
| `absensi`, `absensi_perbaikan` **T** | Jam masuk dan pulang, foto, jarak, keterangan, izin; jam lama dan baru |

## Penjualan tambahan

| Tabel | Isi penting |
|---|---|
| `promosi` | Nama, belanja minimal, penghubung syarat (dan, atau), kelipatan, tipe pelanggan, tanggal, jam, hari, aktif |
| `promosi_syarat` | Barang atau kategori, jumlah minimum. Paling banyak dua |
| `promosi_hadiah` | Barang, jumlah, dan harga; atau diskon persen atau rupiah |
| `poin_aturan` | Belanja minimal, jumlah poin, kelipatan; ukuran penukaran menjadi potongan |
| `poin_catatan` **T** | Poin didapat, dipakai, dan diperbaiki, dengan saldo setelahnya |
| `komisi` | Nama, persen atau rupiah, sebelum atau sesudah diskon, staf |
| `pesanan_online`, `pesanan_online_baris`, `pesanan_online_riwayat` **T** | Pembeli, cara kirim, ongkos, kurir, resi, harga terkunci, status, nota |
| `meja_qr` | Meja, jumlah orang, aktif |

## Printer, plugin, dan integrasi

| Tabel | Isi penting |
|---|---|
| `cetak_struk` **T** | Nota, printer, perangkat, waktu, berhasil atau gagal, sebab. Dipakai untuk daftar Struk Belum Tercetak dan tulisan CETAK ULANG |
| `data_ditolak` | Data yang ditolak server, alasannya, dan cara penyelesaiannya |
| `printer` | Sambungan (Bluetooth, USB, jaringan), lebar kertas, lembar, cetak otomatis, kategori |
| `plugin` | Plugin yang menyala |
| `integrasi`, `kunci_api`, `webhook`, `kiriman` | Layanan tersambung, kunci tersimpan sebagai hash, alamat kabar, riwayat kiriman |

Kalau barang sudah digabung, nota dari perangkat yang belum menerima kabarnya tetap diterima. Stoknya mengurangi barang hasil gabungan.

## Yang harus selalu benar

1. Stok di layar = jumlah riwayat stok, dalam satuan terkecil sekarang.
2. Sisa kasbon dan hutang = jumlah catatannya.
3. Jumlah `nota_bayar` = total nota.
4. Total semua retur satu nota tidak melebihi total nota itu.
5. Saldo akun = saldo awal + semua catatan dan pindahan.
6. Jumlah `nota_modal` satu baris = jumlah barang baris itu, untuk barang yang stoknya dihitung.
7. Nomor seri yang berstatus ada tidak melebihi stok barang itu. Selisihnya adalah nomor yang belum diisi.
8. Jumlah sisa `stok_kiriman` tidak melebihi stok barang itu. Selisihnya adalah stok yang belum bertanggal.
8. Saldo poin tidak pernah minus dan sama dengan jumlah catatannya.
9. Isi laci = jumlah `shift_kas` shift itu.
10. Jumlah stok keluar dan masuk pada pindah stok hanya berbeda sebesar kekurangan yang tercatat.
11. Memecah satuan tidak mengubah nilai lapisan stok.

Setiap butir wajib punya test.

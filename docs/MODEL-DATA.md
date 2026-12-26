# Model Data

Semua data yang dibutuhkan layar di prototipe. Dirancang lengkap sejak tahap 1, walaupun layarnya dibuat bertahap. Nama tabel di sini adalah usulan dan ditetapkan saat tahap 1.

## Aturan umum

- **ID** dibuat di perangkat (UUID v7), supaya bisa dibuat tanpa internet.
- **Nomor untuk manusia** terpisah dari ID. Nota: `TRX-YYYYMMDD-<kode perangkat>-<urut>`, misalnya `TRX-20261225-A1-0004`.
- Setiap tabel punya `usaha_id`, `dibuat_pada`, `diubah_pada`, dan `dihapus_pada`. Data dihapus dengan ditandai, tidak dibuang.
- Uang disimpan sebagai bilangan bulat rupiah. Jumlah barang disimpan sebagai desimal tiga angka.
- Tabel bertanda **T** hanya boleh ditambah, tidak pernah diubah atau dihapus.
- Nama, harga, dan modal barang disalin ke baris nota, supaya nota lama tidak ikut berubah.

## Usaha dan orang

| Tabel | Isi penting |
|---|---|
| `usaha` | Nama, jenis, pemilik |
| `toko` | Nama, alamat, telepon, kota, motto, logo, penanggung jawab. Satu usaha bisa punya beberapa toko |
| `perangkat` | Kode (A1, B2), nama, toko, terakhir terhubung |
| `staf` | Nama, peran, PIN dan kode pemulihan tersimpan sebagai hash, aktif, aturan komisi |
| `staf_izin` | Izin tiap staf |
| `aktivitas` **T** | Siapa, kapan, tindakan, keterangan, siapa yang menyetujui |
| `pengaturan` | Per usaha, per toko, dan per perangkat |

## Barang

| Tabel | Isi penting |
|---|---|
| `kategori` | Nama |
| `barang` | Nama, kode, jenis (barang, jasa, paket), satuan, harga beli, harga jual, stok minimum, diskon tetap, rak, tampil di kasir, foto |
| `barang_varian` | Induk, nama varian. Setiap varian adalah satu `barang` dengan harga, stok, dan kode sendiri |
| `barang_satuan` | Nama satuan besar, isi, harga jual, kode |
| `barang_pilihan`, `barang_tambahan` | Pilihan tanpa stok; tambahan dengan harga dan modal |
| `barang_isi` | Isi paket dan jumlahnya |
| `harga_banyak` | Jumlah minimum dan harga |
| `tipe_harga`, `barang_tipe_harga` | Persen bawaan dan harga khusus per barang |

## Stok

| Tabel | Isi penting |
|---|---|
| `stok_riwayat` **T** | Barang, **toko**, jumlah (+/−), alasan, rujukan, pelaku |
| `stok_opname`, `stok_opname_baris` | Tercatat, terhitung, selisih, nilai |
| `pindah_stok`, `pindah_stok_baris` | Toko asal dan tujuan, status, dikirim, diterima |

**Stok = jumlah `stok_riwayat` per barang per toko.** Angka stok yang ditampilkan adalah salinan yang bisa dihitung ulang. Kolom toko ada sejak awal, supaya menu Cabang tidak membongkar data lama.

## Penjualan

| Tabel | Isi penting |
|---|---|
| `nota` **T** | Nomor, jenis (jual, batal, retur), nota asal, alasan, toko, perangkat, kasir, shift, pelanggan, semua bagian total, untung |
| `nota_baris` **T** | Barang, nama, satuan dan isi, jumlah, harga, potongan, modal, pilihan, tambahan, promosi, catatan |
| `nota_bayar` **T** | Cara bayar dan jumlah. Satu nota bisa punya dua baris |
| `nota_biaya` **T** | Nama biaya dan jumlah |
| `pesanan_tertahan` | Nama, meja, catatan, isi keranjang |
| `cara_bayar` | Nama, aktif, masuk ke akun uang mana |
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
| `pelanggan`, `tipe_pelanggan` | Nama, telepon, alamat, tipe. Tipe menentukan tipe harga |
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
| `shift_kas` **T** | Kas masuk dan keluar selama shift |
| `jam_kerja`, `jadwal` | Nama jam kerja, jam mulai dan selesai, jadwal per hari |
| `absensi`, `absensi_perbaikan` **T** | Jam masuk dan pulang, foto, jarak, keterangan, izin; jam lama dan baru |

## Penjualan tambahan

| Tabel | Isi penting |
|---|---|
| `promosi` | Jenis, nilai, sasaran, belanja minimal, waktu, otomatis |
| `poin_catatan` **T**, `poin_hadiah` | Poin didapat dan dipakai; hadiah yang bisa ditukar |
| `pesanan_online`, `pesanan_online_baris`, `pesanan_online_riwayat` **T** | Pembeli, cara kirim, ongkos, kurir, resi, harga terkunci, status, nota |
| `meja_qr` | Meja, jumlah orang, aktif |

## Printer, plugin, dan integrasi

| Tabel | Isi penting |
|---|---|
| `printer` | Sambungan (Bluetooth, USB, jaringan), lebar kertas, lembar, cetak otomatis, kategori |
| `plugin` | Plugin yang menyala |
| `integrasi`, `kunci_api`, `webhook`, `kiriman` | Layanan tersambung, kunci tersimpan sebagai hash, alamat kabar, riwayat kiriman |

## Yang harus selalu benar

1. Stok di layar = jumlah riwayat stok.
2. Sisa kasbon dan hutang = jumlah catatannya.
3. Jumlah `nota_bayar` = total nota.
4. Total semua retur satu nota tidak melebihi total nota itu.
5. Saldo akun = saldo awal + semua catatan dan pindahan.
6. Jumlah stok keluar dan masuk pada pindah stok hanya berbeda sebesar kekurangan yang tercatat.

Setiap butir wajib punya test.

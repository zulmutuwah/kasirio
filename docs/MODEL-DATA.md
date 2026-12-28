# Model Data

Semua data yang dibutuhkan [aturan bisnis](ATURAN-BISNIS.md) dan layar di prototipe. Dirancang lengkap sejak tahap 1, tetapi tabelnya dibuat saat tahapnya membutuhkan. Nama tabel yang belum dibuat adalah usulan. Tabel tahap 1 dan 2 sudah dibuat, dan kolom lengkapnya ada di `apps/kasir/lib/data/tabel`.

## Aturan umum

- **ID** dibuat di perangkat (UUID v7), supaya bisa dibuat tanpa internet.
- **Nomor untuk manusia** terpisah dari ID. Nota: `TRX-YYYYMMDD-<kode perangkat>-<urut>`, misalnya `TRX-20261225-A1-0004`.
- Setiap tabel punya `usaha_id`, `dibuat_pada`, `diubah_pada`, dan `dihapus_pada`. Data dihapus dengan ditandai, tidak dibuang.
- Persen disimpan perseratus persen, misalnya 11% = 1100 dan 0,7% = 70.
- Uang disimpan sebagai bilangan bulat rupiah. Jumlah barang disimpan sebagai bilangan bulat per seribu, misalnya 22,5 kg = 22500.
- Tabel bertanda **T** hanya boleh ditambah, tidak pernah diubah atau dihapus. Database di perangkat menolaknya, jadi tabel ini tidak punya `diubah_pada` dan `dihapus_pada`.
- Nama, harga, dan modal barang disalin ke baris nota, supaya nota lama tidak ikut berubah.

## Usaha dan orang

| Tabel | Isi penting |
|---|---|
| `usaha` | Nama, jenis, pemilik |
| `toko` | Nama, alamat, telepon, kota, motto, logo, penanggung jawab. Satu usaha bisa punya beberapa toko |
| `perangkat` | Kode (A1, B2), nama, toko, terakhir terhubung |
| `perangkat_ini` | Penunjuk ke `perangkat`: yang mana perangkat ini, dan staf yang sedang bertugas. Staf kosong berarti terkunci. Hanya satu baris, tidak dikirim ke server, dan tidak ikut cadangan |
| `akun` | Email, sudah dikonfirmasi atau belum, nomor HP, dan cara masuk (Google atau kata sandi). Kata sandi hanya ada di server, sebagai hash |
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

Sudah dibuat di tahap 2: `kategori` dan `barang`. Kolom `barang` untuk jenis, nomor seri, garansi, kedaluwarsa, penitip, poin, foto, dan penggabungan menyusul bersama fiturnya.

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

Sudah dibuat di tahap 2: `stok_riwayat`, `stok`, dan `stok_lapisan`.

| Tabel | Isi penting |
|---|---|
| `stok_riwayat` **T** | Barang, **toko**, jumlah (+/−), satuan yang dipakai dan isinya, alasan, baris nota, pelaku |
| `stok` | Salinan jumlah `stok_riwayat` per barang per toko. Diisi sendiri oleh database, tidak pernah ditulis aplikasi |
| `stok_lapisan` | Barang, toko, tanggal masuk, jumlah yang datang, sisa, harga beli asli, **modal seluruh sisa**, catatan stok masuk yang membuatnya |
| `stok_kiriman` | Barang, toko, tanggal kedaluwarsa, nomor batch, jumlah, sisa, rujukan. Terpisah dari `stok_lapisan`, karena urutan keluarnya berbeda |
| `pesanan_supplier`, `pesanan_supplier_baris` | Supplier, barang, satuan, jumlah, status, pembelian yang dihasilkan |
| `titipan_bayar` **T** | Penitip, jumlah, sumber uang |
| `stok_opname`, `stok_opname_baris` | Tercatat, terhitung, selisih, nilai |
| `pindah_stok`, `pindah_stok_baris` | Toko asal dan tujuan, status, dikirim, diterima |

**Stok = jumlah `stok_riwayat` per barang per toko**, setelah dihitung ke satuan terkecil sekarang. Angka stok yang ditampilkan adalah salinan yang bisa dihitung ulang, yaitu tabel `stok`. Jumlah sisa `stok_lapisan` juga harus sama dengan stok, kecuali saat stok minus. Kolom toko ada sejak awal, supaya menu Cabang tidak membongkar data lama.

**Modal disimpan sebagai jumlah rupiah untuk seluruh sisa**, bukan per barang. Rata-rata sering tidak bulat, jadi modal per barang yang dibulatkan membuat modal terjual ditambah sisanya berbeda dari nilai belinya. Modal per barang untuk ditampilkan = modal sisa ÷ sisa.

## Penjualan

| Tabel | Isi penting |
|---|---|
| `nota` **T** | Nomor, nomor urut struk, jenis (jual, batal, retur, terlewat; tukar poin menyusul), nota asal, alasan, waktu jualan, toko, perangkat, kasir, yang menyetujui, shift, pelanggan, pesanan, meja, keterangan, semua bagian total beserta persennya, untung, MDR. Menyusul: tipe pelanggan, staf pelayan, komisi |
| `nota_baris` **T** | Baris asal (untuk retur), barang, nama, kode, satuan dan isi, stok dihitung atau tidak, jumlah, harga, harga sebelum diganti kasir, diskon, subtotal, modal (kosong = tidak diketahui), catatan. Menyusul: tipe harga, pilihan, tambahan, nomor seri, promosi |
| `nota_modal` **T** | Baris nota, urutan keluarnya, lapisan (kosong = harga beli di data barang), jumlah, harga beli asli, nilai modal. Dipakai untuk untung dan retur |
| `nota_bayar` **T** | Cara bayar, jumlah tanpa kembalian, uang yang diterima, dan MDR. Satu nota bisa punya dua baris. Bagian yang dikasbonkan juga satu baris, berjenis kasbon |
| `nota_biaya` **T** | Nama biaya dan jumlah |
| `nota_kiriman` **T** | Baris nota, `stok_kiriman`, jumlah. Dipakai saat retur |
| `pesanan_pelanggan` | Nomor, pemesan, telepon, tanggal diambil, isi keranjang, catatan, status (menunggu, diambil, batal), nota. Uang mukanya ada di `uang_catatan` |
| `surat_jalan`, `surat_jalan_baris`, `surat_jalan_riwayat` **T** | Nota, penerima, alamat, pengirim, kendaraan, status; barang dan jumlahnya |
| `pesanan_tertahan` | Jenis (umum, makan di tempat, online, QR meja), nama, meja, catatan, pelanggan, diskon, layanan, pajak, pembuat, selesai, diarsipkan |
| `pesanan_baris`, `pesanan_biaya` | Isi pesanan: barang, nama, satuan dan isi, jumlah, harga, harga sebelum diganti, nominal yang diketik, diskon, catatan; nama biaya dan jumlah |
| `keranjang`, `keranjang_baris`, `keranjang_biaya` | Keranjang yang sedang diisi, paling banyak satu per perangkat. Isinya sama dengan pesanan tertahan, ditambah pesanan yang sedang dibuka (kosong = jualan baru). Hanya di perangkat, tidak dikirim ke server, dan tidak ikut cadangan. Isinya dibuang langsung, tanpa ditandai |
| `cara_bayar` | Per toko: jenis (tunai, QRIS, transfer, kartu, lainnya), nama, aktif, urutan, MDR persen, MDR rupiah. Akun uang tujuannya menyusul di tahap 4 |
| `diskon`, `pajak`, `biaya` | Per toko, pilihan cepat di kasir. Satu pajak bisa menjadi bawaan, dan biaya bisa masuk sendiri ke setiap nota |

Sudah dibuat di tahap 2: `nota` beserta baris, modal, bayar, dan biayanya, `pesanan_tertahan` dan `keranjang` beserta baris dan biayanya, `cara_bayar`, `diskon`, `pajak`, dan `biaya`.

**Menyimpan nota.** Baris, modal, bayar, dan biaya disimpan dulu, lalu notanya, semuanya dalam satu transaksi. Saat nota masuk, database mencocokkan rinciannya dan menolak kalau berbeda. Setelah itu rinciannya tidak bisa ditambah. Riwayat stok, kasbon, dan uang laci ditulis di transaksi yang sama.

**Batal dan retur.** Semua jumlah barang dan rupiahnya disimpan minus, termasuk setiap bagian total dan modalnya. Jadi omzet, pajak, dan untung cukup dijumlahkan. MDR yang berkurang dicatat di notanya saja, karena uangnya bisa kembali lewat cara bayar lain. Untuk tukar barang, nota jual yang baru menunjuk nota returnya sebagai nota asal.

**Cara bayar bawaan** (Tunai, QRIS, Transfer, Kartu) dibuat bersama toko baru, dan ditambahkan ke toko lama saat datanya diperbarui dari versi 1.

## Pembelian

| Tabel | Isi penting |
|---|---|
| `supplier` | Nama, telepon |
| `pembelian` **T** | Nomor, jenis (beli, retur), nota asal, supplier, total, cara bayar, jatuh tempo |
| `pembelian_baris` **T** | Barang, satuan, jumlah, harga, potongan, harga beli akhir |
| `pembelian_draf` | Isi yang belum disimpan sebagai pembelian |

## Pelanggan dan uang

Sudah dibuat di tahap 2: `pelanggan` (nama, telepon, alamat) dan `kasbon_catatan`. Tipe, batas, tempo, dan cara bayar kasbon menyusul.

| Tabel | Isi penting |
|---|---|
| `pelanggan`, `tipe_pelanggan` | Nama, telepon, alamat, tipe, batas kasbon, tempo kasbon. Tipe menentukan tipe harga |
| `kasbon_catatan` **T** | Pelanggan, jumlah (+/−), nota yang dikasbonkan, nota retur yang menguranginya, cara bayar, jatuh tempo, keterangan |
| `hutang_catatan` **T** | Supplier, pembelian, jumlah (+/−), sumber uang |
| `akun_uang` | Tunai, bank, dan lainnya, dengan saldo awal |
| `uang_catatan` **T** | Akun, jumlah (+/−), kelompok, tanggal, keterangan, foto, rujukan |
| `uang_pindah` **T** | Dari, ke, jumlah. Dipakai juga untuk penyesuaian saldo |

Pembatalan catatan ditulis sebagai catatan pembalik. Sisa kasbon, hutang, dan saldo selalu dihitung dari catatannya.

## Kasir dan staf

Sudah dibuat di tahap 2: `laci`, `shift`, dan `shift_kas`. Toko baru dan toko dari versi 1 langsung punya satu laci, "Laci utama".

| Tabel | Isi penting |
|---|---|
| `laci`, `shift` | Laci, staf, uang awal, seharusnya, terhitung, ditinggal, catatan. Satu laci dan satu staf hanya punya satu shift berjalan |
| `shift_kas` **T** | Semua gerakan uang laci, termasuk uang awal: waktu, jenis, jumlah (+/−), saldo setelahnya, keterangan, nota |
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

## Printer, cadangan, plugin, dan integrasi

Sudah dibuat di tahap 2: `printer`, `printer_kategori`, `cetak_struk`, dan `cadangan_catatan`.

| Tabel | Isi penting |
|---|---|
| `cetak_struk` **T** | Nota, printer, perangkat, waktu, lembar, hasil (terkirim, gagal, dilewati), sebab. Dipakai untuk daftar Struk Belum Tercetak dan tulisan CETAK ULANG. "Kosongkan daftar" dicatat sebagai dilewati |
| `cadangan_catatan` **T** | Cadangan yang berhasil dibuat: waktu, jenis (disimpan pemilik, otomatis), nama file, ukuran. Dipakai untuk pengingat cadangan |
| `data_ditolak` | Data yang ditolak server, alasannya, dan cara penyelesaiannya |
| `printer` | Per perangkat: sambungan (Bluetooth, USB, jaringan), alamat, lebar kertas, huruf per baris, baris kosong, lembar, printer utama, cetak otomatis, struk pembeli, struk dapur |
| `printer_kategori` | Kategori yang dicetak di struk dapur. Kosong berarti semua |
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

Database di perangkat menjaga sendiri sebagian butir itu lewat `apps/kasir/lib/data/tabel/aturan.drift`: stok sama dengan riwayatnya, jumlah bayar sama dengan total nota, retur tidak melebihi nota, jumlah modal sama dengan jumlah barang, dan isi laci sama dengan catatannya. Sisa kasbon tidak punya salinan, jadi selalu dihitung dari catatannya. Sisa lapisan yang sama dengan stok dijaga oleh kode yang menyimpannya.

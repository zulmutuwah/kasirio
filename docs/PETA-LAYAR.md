# Peta Layar

Semua halaman di prototipe versi 1, ditambah layar awal dari versi 2, layar gangguan dari versi 3, layar tambah barang dari versi 4, dan layar memecah satuan dari versi 6 dan 7. Pilihan satuan di Back Office ada di versi 8, dan [kebutuhan khusus toko](#kebutuhan-khusus-toko) di versi 9, serta [modal, promosi, dan izin rinci](#modal-promosi-dan-izin-rinci) di versi 10. Pendaftaran yang berlaku ada di versi 11. Hutang Piutang dan PIN sementara ada di versi 12. Halaman yang tidak ada di sini tidak dibuat sebelum disetujui pemilik. Layar yang masih perlu digambar ada di [KEPUTUSAN.md](KEPUTUSAN.md#belum-ada-di-prototipe).

- **Kode** adalah nama halaman di dalam berkas prototipe.
- **Izin** adalah izin yang dibutuhkan staf. Tanda "-" berarti terbuka untuk semua.
- **Tahap** mengikuti [RENCANA.md](RENCANA.md).

# Aplikasi Kasir

## Layar awal

Disetujui 26 Desember 2026, dan PIN sementara 28 Desember 2026. Setiap berkas `LAH` (HP) punya pasangan `LAP` (layar lebar). Seluruh alurnya ada di `LAHPembuka` dan `LAPPembuka`.

| Layar | Berkas | Isi | Tahap |
|---|---|---|---|
| Pembuka | `LAHPembuka` | Lanjut dengan Google, daftar dengan email, masuk, Nanti saja, atau kembalikan dari cadangan | 2, tanpa akun |
| Buat akun | `LAHGoogle`, `LAHDaftar`, `LAHDaftarSalah`, `LAHDaftarAda`, `LAHDaftarLuring` | Google, atau email, nomor HP, dan kata sandi, termasuk salah isi, email sudah dipakai, dan tanpa internet | 5 |
| Masuk | `LAHMasuk`, `LAHMasukSalah` | Google, atau email dan kata sandi | 5 |
| Masuk dengan kode | `LAHMintaKode`, `LAHKodeEmail`, `LAHKodeEmailSalah` | Kode 6 angka lewat email, juga untuk yang lupa kata sandi | 5 |
| Pilih toko | `LAHPilihToko` | Toko yang ada di akun, atau buat toko baru | 5 |
| Mengambil data toko | `LAHAmbil`, `LAHAmbilPutus` | Kemajuan, dan keadaan internet terputus | 5 |
| Toko baru | `LAHTokoBaru` | Nama toko. Jenis usaha, nomor HP, dan alamat boleh kosong | 1 |
| Buat PIN pemilik, tanpa akun | `LAHSPin`, `LAHSUlang`, `LAHSProfil` | Saat menambah staf pertama, atau dari Profil dan PIN | Sebelum 3 |
| Lupa PIN, tanpa akun | `LAHSLupaAda`, `LAHSLupaTanpa`, `LAHSKasir` | Menjelaskan bahwa PIN belum bisa dibuat ulang, dan Jualan sebagai kasir | Sebelum 3 |
| Buat PIN pemilik | `LAHPerluAkun`, `LAHPin`, `LAHPinUlang` | Menggantikan yang tanpa akun. Butuh akun lebih dulu | 5 |
| Lupa PIN lewat akun | `LAHLupaPin`, `LAHLupaPinKode`, `LAHLewatAkun`, `LAHPinBaru` | Pakai kode ke email atau kata sandi akun, lalu buat PIN baru | 5 |
| Ganti kasir | `LAHKunci`, `LAHIsiPin`, `LAHPinSalah`, `LAHPinTunggu` | Pilih orang dan isi PIN | 1 |
| Kasir masih kosong | `LAHKosong`, `LAHBarangKosong` | Langkah pertama, Ketik harga saja, dan tambah barang | 2 |
| Pengingat cadangan | `LAHIngat` | Muncul setelah penjualan pertama | 2 |
| Kembalikan dari cadangan | `LAHPulih`, `LAHPulihSalah`, `LAHPulihIsi` | Pilih file dan periksa isinya | 2 |
| Hubungkan ke akun | `LAHData`, `LAHHubungPin`, `LAHTerhubung`, `LAHKonfirmasi` | Hubungkan toko setelah mengisi PIN, dan konfirmasi email | 5 |

Papan kode pemulihan dan tautan email di versi 2 tidak berlaku lagi. Daftarnya ada di [prototipe](../prototipe/README.md).

Rincian di gambar yang belum ditanyakan khusus ke pemilik:

- Kata sandi minimal 8 huruf atau angka.
- PIN yang mudah ditebak hanya diberi peringatan.
- Staf tanpa PIN langsung masuk. Kalau staf lupa PIN, pemilik membuatkan yang baru.
- Menutup aplikasi tidak mengganti orang yang bertugas. Kalau terkunci, tetap terkunci saat dibuka lagi.
- Perangkat baru mengambil nota 30 hari terakhir.
- Sisa kesempatan baru disebut setelah 3 kali salah.
- Panduan "Langkah pertama" berisi 4 langkah dan bisa dibuka lagi dari menu.

## Layar gangguan

Disetujui 26 Desember 2026. Setiap berkas `LGH` (HP) punya pasangan `LGP` (layar lebar). Seluruh alurnya ada di `LGHPrinter` dan `LGPPrinter`.

| Layar | Berkas | Isi | Tahap |
|---|---|---|---|
| Struk tidak tercetak | `LGHPrinter`, `LGHKertas`, `LGHTercetak`, `LGHPilih`, `LGHAntre` | Cetak lagi, pakai printer lain, atau lanjut jualan | 2 |
| Struk Belum Tercetak | `LGHBelum` | Pilih struk yang mau dicetak | 2 |
| Periksa printer | `LGHBantu` | Langkah memeriksa printer | 2 |
| Nota lama dan cetak ulang | `LGHRinci`, `LGHUlang` | Cetak ulang dari rincian nota | 2 |
| Data perlu diperiksa | `LGHData`, `LGHPeriksa`, `LGHKode`, `LGHIzin`, `LGHHapus`, `LGHSelisih` | Data yang ditolak server dan pilihannya | 5 |
| Penyimpanan perangkat | `LGHRuang`, `LGHKritis` | Pengingat saat ruang hampir penuh dan hampir habis | 2 |
| Versi aplikasi | `LGHVersi`, `LGHBaru`, `LGHPasang`, `LGHLama` | Versi baru tersedia, isinya, siap dipasang, dan terlalu lama | 5 |

Rincian di gambar yang belum ditanyakan khusus ke pemilik:

- Struk bisa dicetak di printer lain untuk satu kali, tanpa mengubah printer utama.
- Cetak ulang bisa 1 sampai 3 lembar. Cetak ulang yang gagal tidak masuk daftar Struk Belum Tercetak.
- Pengingat penyimpanan mulai muncul di bawah 300 MB, dan genting di bawah 50 MB.
- Pengingat versi baru hanya muncul saat pesanan kosong. Unduhannya berjalan sambil jualan.
- Hanya satu pita pengingat yang tampil pada satu waktu.

## Tambah barang dan multi satuan

Disetujui 26 Desember 2026. Setiap berkas `TBH` (HP) punya pasangan `TBP` (komputer). Halaman isiannya adalah `barangform`.

| Berkas | Isi | Tahap |
|---|---|---|
| `TBHIsi` | Isian barang, dimulai dari Jenis barang | 2 |
| `TBHSatuan`, `TBHTambah` | Daftar satuan dan tambah satuan | 3 |
| `TBHCek` | Satuan yang nama, isi, atau kodenya sama ditolak | 3 |
| `TBHHarga` | Harga setiap satuan di Rincian Barang (`barang`) | 3 |
| `TBHKasir` | Pilih satuan saat jualan | 3 |

Yang berbeda dari gambar selama tahap 2:

- Jenis barang baru ada dua: Barang biasa, dan Jasa atau tanpa stok. Foto, scan kode, dan Tambah cepat menyusul di tahap 3.
- Manajemen hanya berisi halaman yang sudah jadi.
- Barang dan Jasa memakai susunan yang sama di HP dan layar lebar.
- Mengubah stok memakai dialog, dari Manajemen Stok dan dari Rincian Barang.

## Memecah satuan

Disetujui 26 Desember 2026. Setiap berkas `PSH` (HP) punya pasangan `PSP` (komputer).

| Berkas | Isi | Tahap |
|---|---|---|
| `PSHRincian` | Tombol Pecah satuan di Rincian Barang. Tombolnya juga ada di Ubah barang | 3 |
| `PSHIsi` | Isian satuan kecil | 3 |
| `PSHCek`, `PSHBagi` | Periksa hasil, termasuk modal yang tidak habis dibagi | 3 |
| `PSHLuring` | Tanpa internet: belum bisa memecah, tetapi jualan tetap jalan | 3 |
| `PSHRiwayat` | Riwayat stok setelah dipecah | 3 |
| `PSHKasir` | Pilih satuan di kasir setelah dipecah | 3 |

Rincian di gambar yang belum ditanyakan khusus ke pemilik:

- Poin untuk menukar hadiah dibulatkan ke atas kalau tidak habis dibagi: 45 poin per Kotak menjadi 5 poin per Strip.

## Kebutuhan khusus toko

Disetujui 26 Desember 2026, prototipe versi 9. Setiap berkas berhuruf ketiga `H` (HP) punya pasangan `P` (komputer). Tahapnya masih usulan. Menunya hanya tampil kalau fiturnya dinyalakan di Fitur Toko, kecuali Daftar Belanja.

| Layar | Kode | Berkas | Izin | Tahap |
|---|---|---|---|---|
| Fitur Toko | `fitur` | `TKHFitur` | Ubah pengaturan toko | 3 |
| Jual timbangan | `kasir` | `TKHKasir` | Jualan | 2 |
| Harga beli banyak | `kasir` | `TGHKasir` | Jualan | 3 |
| Pilih satuan di Manajemen Stok | `stok` | `TKHStok` | Ubah stok | 3 |
| Daftar Belanja, kirim pesanan ke supplier | `belanja` | `TKHBelanja`, `TKHPesan` | Pembelian | 3 |
| Kedaluwarsa, dan tanggalnya saat barang datang | `kedaluwarsa` | `TAHLewat`, `TAHDatang` | Lihat stok | 3 |
| Nomor Seri dan garansi | `seri` | `TLHSeri`, `TLHJual`, `TLHGaransi` | Lihat stok | 3 |
| Bahan baku dan takarannya | `barang`, `barangform` | `TLHBahan`, `TLHResep` | Tambah dan ubah barang | 3 |
| Barang Titipan | `titipan` | `TKHTitip` | Pembelian | 4 |
| Pesanan Pelanggan | `jemput` | `TLHPesan`, `TLHJemput`, `TLHAmbil` | Jualan | 4 |
| Batas kasbon | `kasir`, `pdetail` | `TGHBatas`, `TGHPelanggan` | Jualan | 4 |
| Surat Jalan | `kirim`, `kirimbaru`, `kirimdet` | `TGHKirim`, `TGHJalan` | Jualan | 4 |
| Faktur | `faktur` | `TGHFaktur` | Jualan | 4 |
| Potongan Bank, dan Laba Rugi yang menguranginya | `lmdr`, `llaba` | `TLHLaba` | Lihat laporan; Lihat harga beli dan laba | 4 |
| Izin lebih rinci | `akses` | `TLHIzin` | Pemilik | 5 |
| Pilih staf yang melayani | `kasir`, `komisi` | `TLHLayan` | Jualan | 6 |
| Promosi hari dan jam | `promoform` | `TLHPromo` | Promosi dan poin | 6 |
| Data obat, Resep, Etiket Obat, Obat Racikan | `barangform`, `resep`, `etiket`, `racik` | `TAHBarang`, `TAHKasir`, `TAHResep`, `TAHDaftar`, `TAHEtiket`, `TAHRacik` | Jualan; data obat: Tambah dan ubah barang | 6, setelah [diperiksa apoteker](KEPUTUSAN.md#perlu-diperiksa-apoteker) |
| Rekap psikotropika dan narkotika | `lobat` | `TLHObat` | Lihat laporan | 6, setelah diperiksa apoteker |

## Modal, promosi, dan izin rinci

Disetujui 26 Desember 2026, prototipe versi 10. Setiap berkas `TLH` (HP) punya pasangan `TLP` (komputer).

| Layar | Kode | Berkas | Izin | Tahap |
|---|---|---|---|---|
| Metode Modal | `modalset` | `TLHModal` | Lihat: Ubah pengaturan toko. Ganti: Pemilik | 2 |
| Lapisan stok, ubah harga beli | `barang` | `TLHLapis` | Lihat harga beli dan laba. Ubah: Pemilik | 2 |
| Nomor urut struk | `strukset` | `TLHUrut` | Atur printer dan struk | 2 |
| Pilih nomor seri yang kembali | `retur` | `TLHKembali` | Retur barang | 3 |
| Stok yang masih bebas dijual | `kasir`, `trxset` | `TLHBebas` | Jualan; Ubah pengaturan toko | 4 |
| Izin saat membuat nota | `akses` | `TLHRinci` | Pemilik | 5 |
| Promosi dua barang | `promoform` | `TLHDua` | Promosi dan poin | 6 |
| Ukuran tukar poin | `poin` | `TLHPoin` | Promosi dan poin | 6 |

## Transaksi (Kasir)

| Layar | Kode | Isi | Izin | Tahap |
|---|---|---|---|---|
| Transaksi Kasir | `kasir` | Daftar barang, cari, scan, pesanan, bayar, dan layar selesai. Pesanan Tertahan dan menu titik tiga ada di kanan atas | Jualan | 2 |
| Pisah Nota | `pisah` | Pilih barang yang dibayar sekarang, sisanya ditahan | Jualan | 2 |
| Batalkan Transaksi | `batal` | Kosongkan pesanan atau batalkan nota | Batalkan nota | 2 |
| Daftar Nota | - | Cari nota lama, lalu cetak, retur, atau batalkan | Jualan | 2 |
| Retur Barang | `retur` | Pilih barang dan jumlah yang dikembalikan, atau tukar | Retur barang | 2 |

## Manajemen

| Layar | Kode | Isi | Izin | Tahap |
|---|---|---|---|---|
| Manajemen | `manajemen` | Pintu ke semua data barang, orang, uang, dan penjualan | - | 2 |
| Barang dan Jasa | `produk` | Cari, saring, dan urutkan barang | Lihat stok | 2 |
| Rincian Barang | `barang` | Harga, stok, untung, riwayat stok, dan penjualan satu barang | Lihat stok | 2 |
| Isi Data Barang | `barangform` | Jenis barang dulu, lalu isian yang sesuai. Isian yang jarang dipakai ada di "Isian lain" | Tambah dan ubah barang | 2 |
| Pecah Satuan | `pecah` | Isi nama satuan kecil, isi, harga jual, dan kode | Pemilik | 3 |
| Periksa Hasil | `pecahcek` | Angka sebelum dan sesudah. Harga beli banyak dan harga tipe bisa dibetulkan, lalu isi PIN pemilik | Pemilik | 3 |
| Tambah Cepat | `instan` | Isi banyak barang dengan cepat | Tambah dan ubah barang | 3 |
| Tampilan Daftar Barang | `dbset` | Pilih keterangan yang tampil di daftar barang | Ubah pengaturan toko | 3 |
| Kategori Barang | `kategori` | Tambah, ubah nama, dan hapus kategori | Lihat stok | 2 |
| Manajemen Stok | `stok` | Tambah dan kurangi stok dengan alasan | Lihat stok | 2 |
| Stok Opname | `opname` | Riwayat hitung stok | Stok opname | 3 |
| Hitung Stok | `opbaru` | Isi hitungan fisik, lihat selisih | Stok opname | 3 |
| Hasil Hitung Stok | `opdet` | Selisih dan nilainya per barang | Stok opname | 3 |
| Cek Data Barang | `cekdata` | Barang dengan harga janggal | Tambah dan ubah barang | 3 |
| Tipe Harga | `tipeharga` | Eceran, grosir, dan tipe lain | Tambah dan ubah barang | 3 |
| Harga per Barang | `tipedet` | Harga khusus tiap barang untuk satu tipe | Tambah dan ubah barang | 3 |
| Pelanggan | `pelanggan` | Daftar dan pencarian pelanggan | Jualan | 2 |
| Rincian Pelanggan | `pdetail` | Belanja, kasbon, dan poin satu pelanggan | Jualan | 4 |
| Tipe Pelanggan | `tipepel` | Tipe pelanggan dan tipe harganya | Ubah pengaturan toko | 3 |
| Supplier | `supplier` | Daftar supplier | Pembelian | 3 |
| Rincian Supplier | `sdetail` | Pembelian dan hutang satu supplier | Pembelian | 3 |
| Kasbon Pelanggan | `kasbon` | Kasbon, jatuh tempo, ingatkan, dan bayar | Terima kasbon | 4 |
| Rincian Kasbon | `kdetail` | Buku kasbon satu pelanggan | Terima kasbon | 4 |
| Hutang ke Supplier | `hutang` | Hutang per supplier, jatuh tempo, dan bayar | Bayar hutang | 4 |
| Diskon, Pajak, Biaya | `potongan` | Pilihan cepat diskon, pajak, dan biaya | Promosi dan poin | 2 |
| Promosi | `promosi` | Daftar promosi | Promosi dan poin | 6 |
| Isi Promosi | `promoform` | Jenis, sasaran, syarat, dan waktu | Promosi dan poin | 6 |
| Poin Pelanggan | `poin` | Aturan, hadiah, dan riwayat poin | Promosi dan poin | 6 |
| Komisi Staf | `komisi` | Cara hitung dan jumlah komisi staf | Promosi dan poin | 6 |

## Pembelian Supplier

| Layar | Kode | Isi | Izin | Tahap |
|---|---|---|---|---|
| Pembelian | `pembelian` | Pilih barang, isi jumlah, periksa, dan bayar | Pembelian | 3 |
| Riwayat Pembelian | `belirwt` | Semua pembelian dan retur | Pembelian | 3 |
| Nota Pembelian | `belidet` | Rincian, bayar hutang, retur, dan beli lagi | Pembelian | 3 |
| Retur ke Supplier | `beliretur` | Pilih barang yang dikembalikan | Pembelian | 3 |
| Sesuaikan Harga Jual | `beliharga` | Sesuaikan harga jual setelah harga beli berubah | Tambah dan ubah barang | 3 |
| Draf Pembelian | `belidraf` | Pembelian yang belum disimpan | Pembelian | 3 |
| Rincian Draf | `belidd` | Isi satu draf | Pembelian | 3 |

## Hutang Piutang

Menu sendiri di bawah Keuangan. Kasbon Pelanggan dan Hutang ke Supplier di Manajemen tetap ada. Setiap berkas `TGH` (HP) punya pasangan `TGP` (komputer).

| Layar | Kode | Berkas | Isi | Izin | Tahap |
|---|---|---|---|---|---|
| Hutang Piutang | `hutpiut` | `TGHHutang` | Jumlah piutang dan hutang, dan yang lewat atau dekat jatuh tempo | Terima kasbon atau Bayar hutang | 4 |
| Buat kasbon | `hutpiut` | `TGHKasbonBaru` | Pilih atau tambah pelanggan, lalu isi jumlahnya | Terima kasbon | 4 |
| Catat hutang | `hutpiut` | `TGHHutangBaru` | Pilih atau tambah supplier, lalu isi jumlahnya | Bayar hutang | 4 |

## Keuangan

| Layar | Kode | Isi | Izin | Tahap |
|---|---|---|---|---|
| Keuangan | `keuangan` | Pemasukan, pengeluaran, dan ringkasannya | Keuangan | 4 |
| Catat Keuangan | `keucatat` | Catat uang masuk atau keluar, termasuk yang belum dibayar | Keuangan | 4 |
| Rincian Catatan | `keudet` | Rincian dan pembatalan catatan | Keuangan | 4 |
| Kas dan Bank | `keukas` | Saldo tiap tempat uang, pindah, dan sesuaikan | Keuangan | 4 |
| Uang Masuk Keluar | `keuakun` | Uang masuk dan keluar satu tempat uang | Keuangan | 4 |

## Shift

| Layar | Kode | Isi | Izin | Tahap |
|---|---|---|---|---|
| Shift Kasir | `shiftp` | Buka shift, uang laci, kas masuk dan keluar | - | 2 |
| Tutup Shift | `shiftt` | Ketik jumlah atau hitung lembar | - | 2 |
| Rincian Shift | `shiftd` | Rincian satu shift | - | 2 |
| Pengaturan Shift | `shatur` | Laci, pengingat, dan hitungan tersembunyi | Ubah pengaturan toko | 2 |

## Laporan

| Layar | Kode | Isi | Izin | Tahap |
|---|---|---|---|---|
| Laporan | `laphub` | Daftar laporan dengan kotak cari | Lihat laporan | 2 |
| Laporan Penjualan | `laporan` | Riwayat nota | Lihat laporan | 2 |
| Ringkasan Harian | `lharian` | Ringkasan satu hari | Lihat laporan | 2 |
| Laporan Transaksi | `lnota` | Cari nota, atau buka per tahun, bulan, dan tanggal | Lihat laporan | 2 |
| Laporan Shift | `lshift` | Riwayat shift dan selisih | Lihat laporan | 2 |
| Laporan Umum | `lumum` | Nota, omzet, untung, jam, dan cara bayar | Lihat laporan | 4 |
| Ringkasan Mingguan | `lminggu` | Barang terlaris, jam ramai, dan kasbon terdekat | Lihat laporan | 4 |
| Laba Rugi | `llaba` | Omzet sampai untung bersih | Lihat harga beli dan laba | 4 |
| Arus Keuangan | `larus` | Semua uang masuk dan keluar | Keuangan | 4 |
| Metode Pembayaran | `lmetode` | Jumlah per cara bayar | Lihat laporan | 4 |
| Rincian Pembayaran | `lmdet` | Nota untuk satu cara bayar | Lihat laporan | 4 |
| Penjualan per Barang | `lbarang` | Jumlah, omzet, dan untung per barang | Lihat laporan | 4 |
| Rincian Penjualan | `lbdet` | Grafik dan nota satu barang | Lihat laporan | 4 |
| Penjualan per Kategori | `lkat` | Penjualan per kategori | Lihat laporan | 4 |
| Arus Stok | `lstok` | Stok masuk, keluar, dan sisa | Lihat laporan | 4 |
| Riwayat Stok | `lsdet` | Riwayat stok satu barang | Lihat laporan | 4 |
| Laporan Pembelian | `lbeli` | Pembelian per supplier dan barang | Lihat laporan | 4 |
| Sisa Modal | `lmodal` | Modal yang masih berupa stok | Lihat harga beli dan laba | 4 |
| Umur Stok | `lumur` | Lama barang tersimpan | Lihat laporan | 4 |
| Rincian Umur Stok | `ludet` | Umur stok satu barang | Lihat laporan | 4 |
| Bahan dan Isi Paket | `lbahan` | Pemakaian isi paket | Lihat laporan | 4 |
| Cicilan Kasbon | `lcicil` | Pembayaran kasbon | Lihat laporan | 4 |
| Laporan Pajak | `lpajak` | Pajak yang diterima | Lihat laporan | 4 |
| Biaya dan Pembulatan | `lbiaya` | Biaya tambahan, layanan, dan pembulatan | Lihat laporan | 4 |
| Tambahan Pilihan | `ltambah` | Tambahan yang terjual | Lihat laporan | 4 |
| Tipe Pelanggan | `ltipe` | Penjualan per tipe pelanggan | Lihat laporan | 4 |
| Pengunjung | `lramai` | Pembeli per jam, hari, dan tanggal | Lihat laporan | 4 |
| Unduh Laporan | `lunduh` | Unduh laporan per bulan | Unduh laporan | 4 |
| Laporan Promosi | `lpromo` | Pemakaian promosi | Lihat laporan | 6 |
| Laporan Poin | `lpoin` | Poin didapat dan dipakai | Lihat laporan | 6 |
| Laporan Komisi | `lkomisi` | Komisi per staf | Lihat laporan | 6 |
| Rincian Komisi | `lkdet` | Nota yang memberi komisi | Lihat laporan | 6 |
| Laporan PPOB | `lppob` | Halaman "Segera hadir" | Lihat laporan | 6 |

## Pengaturan

| Layar | Kode | Isi | Izin | Tahap |
|---|---|---|---|---|
| Pengaturan | `sethub` | Daftar pengaturan dengan kotak cari | - | 1 |
| Toko | `pengaturan` | Identitas toko yang tampil di struk | Ubah pengaturan toko | 1 |
| Profil dan PIN | `profil` | Profil, PIN, dan ganti kasir | - | 1 |
| Transaksi | `trxset` | Tampilan kasir, pengaman harga, dan nota terlewat | Ubah pengaturan toko | 2 |
| Pembayaran | `bayarset` | Cara bayar, biaya layanan, dan pembulatan | Ubah pengaturan toko | 2 |
| Printer | `printer` | Daftar printer | Atur printer dan struk | 2 |
| Tambah Printer | `prnadd` | Tambah lewat Bluetooth, USB, atau jaringan | Atur printer dan struk | 2 |
| Atur Printer | `prnedit` | Kertas, lembar, cetak otomatis, dan kategori | Atur printer dan struk | 2 |
| Struk | `strukset` | Isi struk dengan contoh langsung | Atur printer dan struk | 2 |
| Template Pesan | `pesan` | Isi pesan setelah belanja dan penagihan | Ubah pengaturan toko | 4 |
| Notifikasi | `notif` | Pilihan pemberitahuan | Ubah pengaturan toko | 4 |
| Staf dan Hak Akses | `staf` | Daftar staf, PIN, dan status aktif | Pemilik | 1: nama, peran, dan PIN. Sisanya 5 |
| Hak Akses | `akses` | Izin per staf | Pemilik | 5 |
| Data dan Sinkronisasi | `data` | Kirim data, cadangan, dan perangkat toko | - | 5 |
| Lainnya | `tentang` | Versi, keluar, dan hapus data | - | 1 |

Yang berbeda dari gambar selama tahap 1:

- Kotak cari di Pengaturan menyusul saat isinya sudah banyak.
- Lainnya berisi versi dan lisensi. Hapus data belum dibuat, dan keluar bersama akun.
- Nomor HP staf belum ditanyakan.
- Pusat Bantuan hanya menjelaskan yang sudah ada di aplikasi. Hubungi kami menunggu nomor dan alamat bantuan.
- Halaman tanpa izin disembunyikan. Membukanya sekali dengan PIN pemilik menyusul bersama hak akses di tahap 5.

Yang berbeda dari gambar di Transaksi Kasir dan halamannya, tahap 2 (tangkapan layar di [gambar/kasir](gambar/kasir)):

- Kasir adalah halaman pertama setelah masuk. Yang tidak berizin Jualan masuk ke Pengaturan.
- Kolom cari selalu tampil di HP, bukan di balik ikon.
- Pelanggan, Meja, Diskon, Pajak, Biaya, dan Catatan ada di dalam keranjang, dan tulisannya memuat isinya. Peran tanpa izin diskon tidak melihat tombol Diskon.
- Barang yang ditimbang atau diukur menanyakan jumlahnya dulu, dengan pilihan ¼ sampai 2. Jumlah pecahan bisa diketik untuk semua barang.
- "Jual menurut nominal" tampil sebagai pilihan **Uang pembeli**.
- Mengosongkan keranjang boleh untuk semua yang berjualan, dengan Urungkan. Izin Batalkan nota hanya untuk nota yang sudah jadi.
- Di HP, Tambah barang dan Ketik harga saja ada di menu titik tiga, supaya Pesanan Tertahan muat di kanan atas.
- Transaksi (`trxset`) belum berisi scan terus-menerus dan nota terlewat. Kamera selalu tetap menyala sampai Selesai ditekan. Layanan dan pembulatan diatur di Pembayaran.

Yang berbeda dari gambar di pesanan tertahan, tahap 2 (tangkapan layar di [gambar/pesanan](gambar/pesanan)):

- Pesanan Tertahan adalah halaman sendiri dengan kotak cari. Pilihannya Semua, Umum, Makan di tempat, dan Arsip. Toko online dan QR meja menyusul bersama fiturnya.
- Menekan pesanan menampilkan isinya dulu, beserta stok yang kurang dan harga yang berubah.
- Pisah nota bisa dibuka dari keranjang yang belum ditahan, dan langsung lanjut ke pembayaran.
- Gabung menampilkan hasil dan totalnya sebelum disetujui.
- Semua yang berizin Jualan bisa memakai pesanan. Izin rincinya menyusul di tahap 5.

Yang berbeda dari gambar di pembayaran, tahap 2 (tangkapan layar di [gambar/bayar](gambar/bayar)):

- Uang diterima sudah terisi uang pas, dan angka pertama yang ditekan menggantikannya.
- Kasbon dan Bagi dua berada sejajar dengan cara bayar. Sisa uang tunai yang kurang bisa langsung dicatat sebagai kasbon.
- Potongan bank tidak ditampilkan ke kasir.
- Setelah selesai, HP kembali ke daftar barang.
- Cetak dan bagikan struk tampil setelah fiturnya disambungkan. Poin, komisi, dan nomor seri menyusul bersama fiturnya.
- Nomor urut struk diatur di Transaksi (`trxset`), bukan di halaman struk. Saklar kasbon ada di Pembayaran (`bayarset`).

Yang berbeda dari gambar di printer dan struk, tahap 2 (tangkapan layar di [gambar/struk](gambar/struk)):

- Isi struk dan Struk Belum Tercetak dibuka dari halaman Printer. Kasir bisa membuka halaman ini untuk memeriksa printer, tetapi tidak mengaturnya.
- Tambah Printer hanya menampilkan cara sambung yang bekerja di perangkat itu. Bluetooth hanya menampilkan printer yang sudah dipasangkan di pengaturan perangkat.
- Kategori per printer dan struk dapur menyusul.
- Saklar cetak otomatis hanya ada di printer utama.
- Huruf per baris dan baris kosong di akhir bisa diatur, karena ukuran setiap printer berbeda.
- Logo, poin, dan kode QR di struk menyusul bersama fiturnya.
- Rincian Nota dibuka dari Daftar Nota dan Struk Belum Tercetak.

Yang berbeda dari gambar di shift, tahap 2 (tangkapan layar di [gambar/shift](gambar/shift)):

- Riwayat Shift sederhana ada di halaman Shift Kasir. Laporan Shift (`lshift`) ada di menu Laporan.
- Pengingat tampil sebagai pita di atas layar kasir, setelah pita struk yang belum tercetak kalau ada. Kalau ditutup, tampil lagi setelah aplikasi dibuka ulang.
- Rincian Shift memuat setiap gerakan uang dengan isi laci setelahnya.
- Hitungan lembar hanya membantu menjumlahkan dan tidak disimpan.
- Rekap bisa dicetak di printer utama atau dibagikan sebagai teks.
- Pilihan laci hanya tampil kalau tokonya punya lebih dari satu.

Yang berbeda dari gambar di batal nota dan retur, tahap 2 (tangkapan layar di [gambar/nota](gambar/nota)):

- Daftar Nota adalah halaman sendiri di menu, supaya kasir bisa mencari nota tanpa izin laporan. Daftarnya tidak memuat jumlah penjualan, karena itu ada di Laporan Penjualan.
- Batal dan retur dibuka dari Rincian Nota, yang juga menampilkan nota terkaitnya.
- Pembagian uang kembali dan kasbon yang berkurang tampil sebelum disimpan.
- Tukar barang kembali ke Transaksi Kasir, dengan pengingat selisih yang ditambah atau dikembalikan. Kaitannya hilang kalau aplikasi mati sebelum nota barunya dibayar, tetapi returnya tetap tersimpan.
- Rincian Nota tetap menampilkan total satu nota, juga saat hitungan shift disembunyikan.
- Struk batal dan retur tidak tercetak otomatis.
- Nomor seri dan poin menyusul bersama fiturnya.

Yang berbeda dari gambar di laporan, tahap 2 (tangkapan layar di [gambar/laporan](gambar/laporan)):

- Menu Laporan hanya memuat empat laporan yang sudah jadi. Kotak carinya menyusul saat laporannya bertambah di tahap 4.
- Grafiknya batang untuk satu angka saja: omzet, untung, atau transaksi. Batangnya bisa ditekan untuk melihat angkanya.
- Rincian dari omzet ke untung ada di Ringkasan Harian dan Laporan Penjualan. Penjualan yang harga modalnya tidak diketahui ditulis terpisah.
- Ringkasan Harian belum memuat hutang ke supplier, karena pembelian baru ada di tahap 3.
- Laporan Shift memisahkan uang kurang dan uang lebih, supaya tidak saling menutupi.
- Unduh laporan menyusul di tahap 4, jadi tombolnya belum ada.

Yang berbeda dari gambar di Pembuka, cadangan, dan penyimpanan, tahap 2 (tangkapan layar di [gambar/cadangan](gambar/cadangan)):

- Pembuka berisi Mulai toko baru dan Kembalikan dari cadangan. Tombol akun menyusul di tahap 5.
- Cadangan dan Penyimpanan punya halaman sendiri di Pengaturan sampai Data dan Sinkronisasi dibuat. Cadangan hanya tampil untuk pemilik.
- Cadangan bisa disimpan ke file atau dibagikan, dan bisa dikunci dengan kata sandi. File terkunci meminta kata sandinya sebelum isinya tampil.
- Kalimat tentang foto barang belum ditampilkan, karena foto barang belum ada.
- Pengingat genting hanya menulis "Jualan tetap jalan" di halaman Penyimpanan, dan hanya kalau ruang khusus notanya memang ada.

## Absensi

| Layar | Kode | Isi | Izin | Tahap |
|---|---|---|---|---|
| Absensi | `absensi` | Absensi hari ini, riwayat, jadwal, dan rekap | - | 6 |
| Absen | `absf` | Foto, lokasi, dan keterangan | - | 6 |
| Rincian Absensi | `absd` | Rincian dan perbaikan jam | - | 6 |
| Pengaturan Absensi | `absatur` | Foto, lokasi, jarak, dan toleransi telat | Ubah pengaturan toko | 6 |

## Toko Online

| Layar | Kode | Isi | Izin | Tahap |
|---|---|---|---|---|
| Toko Online | `online` | Pesanan, barang yang tampil, dan status toko | Jualan | 6 |
| Rincian Pesanan | `olrinci` | Terima, tolak, kirim, dan selesaikan pesanan | Jualan | 6 |
| Atur Toko Online | `olatur` | Cara kirim, ongkos, cara bayar, dan rekening | Ubah pengaturan toko | 6 |
| QR Pesan di Meja | `olqr` | QR untuk memesan dari meja | Jualan | 6 |
| Lihat sebagai Pembeli | `olcoba` | Tampilan dari sisi pembeli | Jualan | 6 |

## Lainnya

| Layar | Kode | Isi | Izin | Tahap |
|---|---|---|---|---|
| PPOB | `ppob` | Halaman "Segera hadir" | Jualan | 6 |
| Status Akun | `akun` | Paket gratis dan fitur aktif | - | 1 |
| Ajak Teman | `ajak` | Bagikan tautan Kasirio | - | 6 |
| Pusat Bantuan | `bantuan` | Panduan dan hubungi kami | - | 1 |

# Back Office

Semua layar juga ada dalam versi HP.

| Bagian | Layar | Tahap |
|---|---|---|
| Inti | Dasbor; Dasbor, sebulan; Daftar barang; Pilih banyak barang; Ubah harga sekaligus; Cetak label; Impor Excel; Periksa hasil impor; Ubah barang; Stok barang; Ubah stok; Riwayat stok; Stok opname; Laba rugi; Penjualan barang; Rincian nota; Laporan shift; Nilai stok; Daftar staf; Hak akses staf; Catatan aktivitas; Data toko; Isi struk; Perangkat; Tanpa internet | 5 |
| Transaksi, keuangan, dan pelanggan | Transaksi, penjualan; Transaksi, pembelian; Rincian pembelian; Catat pembelian; Transaksi, retur; Retur ke supplier; Catatan keuangan; Catat pengeluaran; Hutang ke supplier; Bayar hutang; Piutang pelanggan; Kas dan bank; Daftar pelanggan; Rincian pelanggan; Poin dan hadiah | 5 |
| Laporan, cabang, dan absensi | Semua laporan; Laporan pajak; Laporan modal toko; Laporan jam ramai; Laporan poin; Cabang, ringkasan; Pindah stok; Pindahkan stok; Terima kiriman; Stok tiap toko; Daftar toko; Rekap absensi; Absensi satu hari; Pembayaran dan pajak | 5, kecuali laporan poin, cabang, dan absensi di tahap 6 |
| Toko online, plugin, dan integrasi | Pesanan online; Jawab pesanan; Barang di toko online; Pengaturan toko online; Plugin; Integrasi; Sambungkan layanan; Kunci API dan webhook; Atur webhook; Riwayat kiriman | 6 |

Papan **Ubah barang** (`BOPForm`, `BOHForm`) berubah di prototipe versi 5: sekarang memuat multi satuan.

**Memecah satuan** disetujui 26 Desember 2026, tahap 5, hanya untuk pemilik. Dibuka dari Ubah barang lewat tiga dialog: `pecah`, `pecahcek`, dan `pecahya`. Setiap berkas `PBH` (HP) punya pasangan `PBP` (komputer).

| Berkas | Isi |
|---|---|
| `PBHUbah` | Tombol Pecah satuan di Ubah barang |
| `PBHIsi` | Isian satuan kecil |
| `PBHCek`, `PBHBagi` | Periksa hasil, termasuk modal yang tidak habis dibagi |
| `PBHYa` | Konfirmasi terakhir, tanpa PIN |
| `PBHRiwayat` | Riwayat stok setelah dipecah |
| `PBHKirim` | Kiriman antar toko setelah dipecah |

**Pilihan satuan** di Ubah stok dan Catat pembelian disetujui 26 Desember 2026, tahap 5. Setiap berkas `PBHS` (HP) punya pasangan `PBPS` (komputer).

| Berkas | Isi |
|---|---|
| `PBHSMasuk` | Ubah stok: barang masuk atau keluar per satuan |
| `PBHSSama` | Ubah stok: samakan dengan hitungan tiap satuan |
| `PBHSBeli`, `PBHSDaftar` | Catat pembelian: satuan, jumlah, dan harga beli, lalu daftar barang yang dibeli |
| `PBHSCatat` | Riwayat stok mencatat satuan yang dipakai |

**Kebutuhan khusus toko** disetujui 26 Desember 2026, prototipe versi 9. Setiap berkas `TOH` (HP) punya pasangan `TOP` (komputer). Tahapnya masih usulan.

| Berkas | Isi | Tahap |
|---|---|---|
| `TOHLewat`, `TOHDatang` | Kedaluwarsa, dan tanggalnya saat mencatat pembelian | 5 |
| `TOHPerlu` | Stok, Perlu dibeli | 5 |
| `TOHVarian`, `TOHPaket` | Tambah barang dengan varian, dan paket atau resep | 5 |
| `TOHBatas` | Batas kasbon pelanggan | 5 |
| `TOHJalan` | Transaksi, Surat jalan | 5 |
| `TOHTitip` | Keuangan, Titipan | 5 |
| `TOHLaba` | Laba rugi dengan potongan bank | 5 |
| `TOHIzin` | Izin staf lebih rinci | 5 |
| `TOHResep`, `TOHObat` | Buku resep dan rekap obat khusus | 6, setelah diperiksa apoteker |

**Modal, promosi, dan izin rinci** disetujui 26 Desember 2026, prototipe versi 10.

| Berkas | Isi | Tahap |
|---|---|---|
| `TOHJasa` | Tambah jasa | 5 |
| `TOHModal`, `TOHLapis` | Metode modal, dan harga beli tiap barang masuk. Mengganti hanya untuk pemilik | 5 |
| `TOHUrut` | Nomor urut struk | 5 |
| `TOHIzinRinci` | Izin saat membuat nota | 5 |
| `TOHPromo`, `TOHPromoIsi` | Pelanggan, Promosi | 6 |
| `TOHPoin` | Ukuran tukar poin | 6 |

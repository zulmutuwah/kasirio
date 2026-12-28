# Arsitektur

Flutter untuk Kasir dan aturan akun sudah diputuskan pemilik (26 Desember 2026). Bagian lain masih usulan.

## Gambaran

```
apps/kasir (Flutter) ─────┐                       ┌── PostgreSQL
(data di perangkat)       ├── internet ── apps/server
apps/back-office (web) ───┘                       └── berkas dan cadangan

packages/inti_dart  dipakai apps/kasir
packages/inti_ts    dipakai apps/server dan apps/back-office
packages/contoh_hitungan  menguji keduanya
```

| Bagian | Tugas |
|---|---|
| `apps/kasir` | Layar kasir. Menyimpan data di perangkat lebih dulu, lalu mengirimnya |
| `apps/back-office` | Layar pengelolaan di browser. Membaca langsung dari server |
| `apps/server` | Akun, penyimpanan pusat, pengiriman data, laporan gabungan, integrasi |
| `packages/inti_dart`, `packages/inti_ts` | Hitungan harga, nota, retur, stok, kasbon, shift, poin, dan hak akses. Tanpa layar, database, atau jaringan |
| `packages/contoh_hitungan` | Soal dan jawaban hitungan untuk menguji kedua inti |

## Teknologi

| Kebutuhan | Pilihan | Status |
|---|---|---|
| Aplikasi Kasir | Flutter (Dart) | Diputuskan |
| Back Office | TypeScript, React, Vite | Usulan |
| Server | TypeScript, Node.js | Usulan |
| Data di perangkat | SQLite, lewat paket `drift` | Diputuskan |
| Database server | PostgreSQL | Usulan |

## Susunan file aplikasi Kasir

File dikelompokkan per fitur. Hitungan, data, dan perangkat dipisah dari layar.

```
apps/kasir/
├── pubspec.yaml         daftar paket
├── android/             izin, ikon, dan nama aplikasi (windows/ menyusul)
├── assets/              logo dan huruf
├── lib/
│   ├── main.dart        pintu masuk
│   ├── aplikasi/        menu, perpindahan layar, dan pemeriksaan izin
│   ├── tampilan/        warna, huruf, dan komponen
│   ├── data/
│   │   ├── tabel/       satu file per kelompok tabel
│   │   ├── migrasi/     perubahan tabel antar versi
│   │   └── simpanan/    baca dan tulis data
│   ├── perangkat/       printer, kamera, scanner, lokasi, dan bagikan
│   ├── kirim_data/      antrean ke server, satu file per jenis data
│   └── fitur/           satu folder per fitur
└── test/                mengikuti susunan lib/
```

| Folder di `fitur/` | Isi | Mulai tahap |
|---|---|---|
| `awal` | Toko baru, PIN, dan kode pemulihan | 1 |
| `staf`, `pengaturan` | Staf, ganti kasir, dan pengaturan | 1 |
| `kasir` | Barang, keranjang, pesanan tertahan, bayar, dan selesai | 2 |
| `barang` | Barang dan jasa, kategori, stok, dan metode modal | 2 |
| `pelanggan`, `shift`, `laporan` | Sesuai namanya | 2 |
| `potongan` | Diskon, Pajak, Biaya | 2 |
| `nota` | Daftar nota, batal nota, retur, dan tukar barang | 2 |
| `struk` | Printer, isi struk, struk gagal, dan rincian nota | 2 |
| `pembelian` | Pembelian supplier dan supplier | 3 |
| `kasbon`, `keuangan` | Kasbon, hutang, kas, dan bank | 4 |

Fitur tahap 6 mendapat foldernya sendiri saat dibuat. `perangkat/` dimulai di tahap 1 untuk folder data, dan `kirim_data/` di tahap 5.

Fitur yang membuka halaman fitur lain memakai titik sambung, bukan memanggilnya langsung. Untuk kasir ada di `aplikasi/sambungan.dart`: Tambah barang, Bayar, Tahan, dan Atur printer. Yang kosong tidak tampil di layar. Tahan diisi di `aplikasi/sambungan_pesanan.dart`, sedangkan printer dan struk di `aplikasi/sambungan_struk.dart`. Pengingat shift di kasir dan cetak rekap di printer utama ada di `aplikasi/sambungan_shift.dart`. Batal, retur, dan tukar barang dari Rincian Nota ada di `aplikasi/sambungan_nota.dart`.

### Printer

Struk disusun sekali oleh `susunStruk`, lalu dipakai layar, gambar yang dibagikan, dan printer. `Pencetak` mencetak di belakang layar, satu per satu untuk setiap printer, jadi kasir tidak pernah menunggu. Setiap cara sambung mengikuti `JalurPrinter` di `perangkat/printer.dart` dan selalu selesai dalam waktu terbatas.

| Sambungan | Cara kerja | Batas saat ini |
|---|---|---|
| Bluetooth | `JembatanPrinter.kt`, hanya printer yang sudah dipasangkan di pengaturan perangkat | Android saja. Bluetooth LE belum didukung |
| USB | `JembatanPrinter.kt`, printer yang mengaku sebagai printer USB | Android saja. Izinnya ditanyakan lagi setiap kabel dicabut. Dua printer dengan model yang sama tidak bisa dibedakan |
| Jaringan | Langsung dari Dart ke alamat IP, porta 9100 | Alamatnya diketik, belum dicari sendiri |

Printer di Windows baru bisa lewat jaringan. Izin Android untuk printer: `BLUETOOTH_CONNECT` (Android 12 ke atas), `BLUETOOTH` (Android 11 ke bawah), dan `INTERNET` untuk printer jaringan. Tidak ada izin lokasi.

Kalau aplikasi mati tepat saat struk sedang dikirim, pencetakan itu tidak tercatat. Notanya tetap ada, dan Rincian Nota menulis "Belum pernah tercetak".

Keranjang hanya diubah lewat `KendaliKeranjang`. Setiap perubahan langsung tampil, lalu ditulis satu per satu di belakangnya. Kalau perubahan datang lebih cepat dari penulisannya, yang ditulis berikutnya adalah isi yang paling baru.

Angka laporan hanya dibaca lewat `PembacaLaporan`, yang memeriksa izin dan menjumlahkan semua nota di database dalam satu bacaan. Batas hari, bulan, dan masa sebelumnya dihitung oleh `Masa` di `inti_dart`. Daftar laporannya ada di `aplikasi/halaman_laporan.dart`.

Nota hanya disimpan lewat `SimpananNota`, dalam satu transaksi dengan stok, kasbon, uang laci, dan pengosongan keranjang. ID notanya dibuat saat layar bayar dibuka, jadi mengulang simpan tidak membuat nota kedua. Uang laci hanya ditulis lewat `UangLaci`, yang menolak shift yang sudah ditutup. Buka dan tutup shift lewat `SimpananShift`, yang juga menyaring hitungan tersembunyi sebelum sampai ke layar. Nota lengkap dibaca lewat `PembacaNota`. Batal dan retur disimpan lewat `SimpananRetur` dengan cara yang sama: satu transaksi, dan ID dibuat saat layarnya dibuka.

Pesanan tertahan hanya diubah lewat `SimpananPesanan`. Menahan dan membuka pesanan mengubah keranjang dalam transaksi yang sama, dan pesanan ditutup di transaksi notanya. Layarnya ada di `fitur/kasir/pesanan/`.

Contoh isi satu fitur:

```
fitur/kasir/
├── layar_kasir.dart     yang dilihat kasir
├── kendali_kasir.dart   yang terjadi saat tombol ditekan
└── bagian/              kotak barang, baris keranjang, dan dialog
```

Aturannya:

1. Layar tidak menghitung uang atau stok, dan tidak membuka database langsung. Hitungan ada di `packages/inti_dart`.
2. Nota, riwayat stok, dan uang laci disimpan sekaligus: semuanya berhasil atau semuanya batal.
3. Satu fitur tidak mengambil isi folder fitur lain. Yang dipakai bersama dipindah ke `tampilan/`, `data/`, atau `packages/inti_dart`.
4. Satu fitur hanya punya satu tempat. Kode lama dihapus saat penggantinya dipakai.
5. File yang lebih dari sekitar 400 baris dipertimbangkan untuk dipecah.
6. Folder dibuat saat dibutuhkan, bukan disiapkan kosong.

## Hitungan ditulis dua kali

Kasir memakai Dart, sedangkan server dan Back Office memakai TypeScript. Supaya angkanya tetap sama:

1. Semua contoh hitungan ditulis sekali di `packages/contoh_hitungan`.
2. Kedua inti wajib menghasilkan jawaban yang sama persis sampai rupiah terakhir.
3. Perubahan aturan hitungan mengubah contoh dan kedua inti dalam PR yang sama, sejak inti TypeScript ada.
4. Jumlah barang dihitung sebagai bilangan bulat per seribu, supaya pecahan di kedua bahasa tidak berbeda.

Kalau hitungan server berbeda dari Kasir, nota tetap diterima dan selisihnya ditandai untuk diperiksa. Uang sudah diterima di toko, jadi notanya tidak boleh ditolak.

## Akun

- Saat pertama dibuka, aplikasi menawarkan daftar akun atau masuk, dengan tombol **Nanti saja**.
- Daftar dengan Google, atau dengan email, nomor HP, dan kata sandi. Nomor HP wajib kalau tidak memakai Google, dan tidak diverifikasi.
- Masuk dengan Google, kata sandi, atau kode 6 angka lewat email. Kodenya berlaku 10 menit, dan mati setelah 5 kali salah.
- Nomor HP belum dipakai untuk masuk atau menerima kode.
- Tanpa akun, semua fitur di perangkat itu tetap jalan. Akun dibutuhkan untuk perangkat kedua, Back Office, dan cadangan di server.
- Toko yang dibuat tanpa akun bisa dihubungkan ke akun kapan saja tanpa kehilangan data. Kalau akun itu sudah punya toko, toko ini masuk sebagai toko baru dan tidak digabung.
- Email yang didaftarkan sendiri dikonfirmasi dengan kode 6 angka yang sama. Selama belum dikonfirmasi, jualan tetap jalan. Kode bisa dikirim ulang, dan email bisa diganti, di halaman Data dan Sinkronisasi.
- Kalau email yang belum dikonfirmasi kemudian dipakai masuk lewat Google, kata sandi lamanya dibatalkan. Kalau tidak, orang yang mendaftarkan email itu lebih dulu bisa ikut masuk.
- Toko yang sudah punya PIN pemilik meminta PIN itu sebelum dihubungkan ke akun.
- Setelah akun ada, membuat PIN pemilik butuh akun dengan email yang sudah dikonfirmasi. PIN yang lupa dibuat ulang lewat kode ke email atau kata sandi akun. Caranya butuh internet, dan pemilik diberi tahu lewat email.
- Layar akun baru dinyalakan setelah server ada di tahap 5. Sebelum itu tidak ada tombol akun. Layar Pembuka hanya berisi **Mulai toko baru** dan **Kembalikan dari cadangan**.

## Cadangan tanpa akun

- Toko tanpa akun diingatkan menyimpan cadangan setelah penjualan pertama, lalu seminggu sekali sampai cadangan disimpan. Pengingat tidak menghalangi jualan.
- **Kembalikan dari cadangan** ada di layar Pembuka dan tidak butuh internet. Isi cadangan (nama toko, tanggal, jumlah barang, pelanggan, dan nota) ditampilkan dulu sebelum dipakai.
- File yang salah, rusak, atau dari Kasirio yang lebih baru ditolak tanpa mengubah data di perangkat.
- PIN lama tetap berlaku. Kode pemulihan dari versi lama tidak berlaku lagi.
- Perangkat baru memakai kode perangkat baru yang diacak, misalnya K47, supaya nomor notanya tidak kembar dengan perangkat lama, atau dengan perangkat lain yang memakai cadangan yang sama. Kemungkinan dua perangkat mendapat kode yang sama sekitar 1 banding 2.000.
- Kalau pemilik punya PIN, perangkat baru mulai dalam keadaan terkunci. Printer dipasangkan lagi. Pengaturan perangkat yang lain ikut.
- Hanya pemilik yang boleh menyimpan cadangan, dengan PIN kalau sudah dibuat. Pengingatnya tetap tampil saat kasir bertugas.
- Cadangan boleh dikunci dengan kata sandi, paling sedikit 8 huruf. Kata sandi yang lupa tidak bisa dipulihkan siapa pun. Cadangan tanpa kata sandi bisa dibaca siapa saja yang memegang filenya.

Cara kerjanya:

- Isi database disalin dengan `VACUUM INTO` lewat sambungan terpisah, jadi salinannya utuh walaupun kasir sedang menyimpan nota. Yang hanya berlaku di perangkat (petugas, percobaan PIN, keranjang, printer) dibuang dari salinan.
- File `.kasirio` berisi tanda pengenal, versi, lalu database yang dipadatkan. Tanpa kata sandi, isinya dijaga SHA-256. Dengan kata sandi, isinya dikunci ChaCha20-Poly1305, dan kuncinya dibuat dengan Argon2id (32 MiB, 3 putaran).
- Pengembalian disiapkan di file terpisah: dibuka, diperiksa, dinaikkan ke versi terbaru, lalu diberi kode perangkat baru. Data di perangkat baru diganti di langkah terakhir dengan satu kali ganti nama. Perangkat yang sudah punya toko ditolak.
- Memilih dan menyimpan file memakai jendela file Android lewat kode sendiri, tanpa paket baru dan tanpa izin penyimpanan. Windows menyusul bersama versi Windows, dan sampai saat itu tombolnya tidak tampil.

## Perangkat baru dengan akun

Data diambil berurutan: pengaturan dan staf, barang dan stok, pelanggan dan kasbon, lalu nota. Jualan bisa dimulai setelah barang selesai. Kalau internet terputus, yang sudah diambil tetap tersimpan dan sisanya dilanjutkan sendiri.

## Aturan offline

1. Setiap tindakan kasir disimpan di perangkat dulu, lalu dianggap selesai.
2. Perubahan masuk antrean dan dikirim sendiri saat ada internet.
3. Pengiriman yang diulang tidak boleh menggandakan data.
4. Dua perangkat yang menjual barang yang sama sama-sama diterima, karena stok berupa riwayat yang dijumlahkan.
5. Data yang ditolak server tidak hilang. Data itu ditampilkan ke pemilik beserta alasannya.
6. Izin staf dan PIN tetap bisa diperiksa tanpa internet.

Layar hanya menampilkan "Mode Online", "Mode Offline", dan jumlah data yang belum terkirim.

## Penyimpanan perangkat

- Setiap simpanan ditulis sampai ke disk sebelum dianggap selesai, supaya data tidak hilang saat baterai habis.
- Data toko tidak ikut cadangan otomatis Android. Kalau ikut, datanya terkirim ke akun Google, dan dua perangkat bisa memakai kode yang sama. Pindah perangkat memakai cadangan Kasirio atau akun.
- Data dari aplikasi yang lebih baru tidak dibuka oleh aplikasi lama, supaya tidak rusak.
- Kasirio menyisihkan ruang khusus 40 MB di file `ruang-nota.bin`, supaya nota tetap bisa disimpan saat perangkat penuh. Dengan data contoh, satu nota berisi 5 baris memakai sekitar 7 KB, jadi 5.000 nota butuh sekitar 34 MB. Perlu diukur lagi dengan data sungguhan.
- Kalau database gagal menulis karena penuh, ruang itu dilepas 4 MB, lalu seluruh simpanannya diulang. Setelah ada ruang lagi, ruang khususnya diisi kembali. Ruang khusus tidak disisihkan kalau akibatnya sisa penyimpanan kurang dari 50 MB.
- Kalau ruang khusus juga habis, nota ditolak dengan pesan yang jelas dan keranjangnya tetap ada.
- Pengingat muncul saat sisanya di bawah 300 MB, dan menjadi genting di bawah 50 MB. Kalau ditutup, muncul lagi besok. Saat genting, foto barang baru belum disimpan (menyusul bersama fitur foto), tetapi jualan tetap jalan.

## PIN

- Disimpan sebagai hash Argon2id (19 MiB, 2 putaran) dengan garam acak. Ukurannya ikut tertulis di hash, jadi bisa dinaikkan tanpa membuat PIN lama tidak berlaku.
- Setiap percobaan dihitung salah dulu, baru diperiksa. Menutup aplikasi tidak memberi kesempatan tambahan.
- PIN pemilik diperiksa lagi saat menyimpan perubahan modal, bukan hanya di layar.
- Kolom kode pemulihan di tabel `staf` tidak dipakai lagi, tetapi dibiarkan supaya data dan cadangan lama tetap terbuka. Isinya dikosongkan saat PIN pemilik diganti.
- PIN menahan orang di toko, bukan orang yang membongkar isi perangkat. PIN 4 angka tetap bisa ditebak kalau file datanya sudah diambil.

## Versi aplikasi

- Pengingat versi baru tidak menghalangi jualan.
- Data dicadangkan otomatis sebelum versi baru dipasang. Kalau pembaruan dipasang dari luar aplikasi, misalnya lewat Play Store, cadangan dibuat saat versi baru pertama dibuka, sebelum datanya diubah.
- Cadangan otomatis hanya dibuat kalau versi baru mengubah susunan data, satu untuk setiap versi lama, dan disimpan di perangkat tanpa kata sandi. Kalau gagal dibuat, misalnya karena penyimpanan penuh, data tidak diubah dan aplikasi menjelaskan cara memperbaikinya.
- Versi yang terlalu lama tetap bisa jualan. Pengiriman data ditahan sampai aplikasi diperbarui, dan datanya tetap tersimpan di perangkat.

## Aturan server

- Setiap permintaan hanya bisa membaca data usahanya sendiri. Ini dijaga di database, tidak hanya di kode.
- Server menghitung ulang total nota dan memeriksa ulang izin.
- Laporan panjang memakai ringkasan harian, supaya tetap cepat untuk toko dengan ratusan ribu nota.
- Rahasia hanya ada di variabel lingkungan server. Server menolak berjalan kalau rahasia wajib kosong.
- Database dicadangkan setiap hari, dan pemulihannya diuji.

## Perangkat

Android dibuat lebih dulu, lalu Windows. iPhone belum dijadwalkan.

Printer, kamera, scanner, lokasi, dan tombol bagikan diakses lewat satu lapisan. Layar tidak memanggil perangkat langsung.

- Alat scan USB dan Bluetooth bekerja seperti papan ketik. `perangkat/alat_scan.dart` mengumpulkan ketikan cepat sampai Enter atau Tab, selama tidak ada kolom yang sedang diisi dan tidak ada dialog di depan.
- Scan kamera ada di `perangkat/kamera_ponsel.dart`, memakai paket `mobile_scanner` yang bekerja tanpa internet. Hanya berkas itu yang mengenal paketnya. Di perangkat yang belum bisa, `penyediaScanKamera` kosong dan tombolnya tidak tampil.
- Kode yang sama dihitung lagi setelah hilang 1,2 detik dari kamera. Kalau ada beberapa kode, barcode garis didahulukan, dan yang meragukan dilewati.
- Pembaca kode di Android adalah ML Kit dari Google. Gambar dan isi kodenya diolah di HP, tetapi ML Kit bisa mengirim data teknis (jenis HP, versi aplikasi, kecepatan, dan kode kesalahan) ke Google saat ada internet. Ini wajib ditulis di kebijakan privasi dan formulir Data safety sebelum aplikasi terbit ([keterangan Google](https://developers.google.com/ml-kit/android-data-disclosure)).

| Fitur | Android | Komputer Windows | iPhone |
|---|---|---|---|
| Printer Bluetooth | Ya | Perlu diuji | Terbatas |
| Printer USB | Perlu diuji | Ya | Tidak |
| Printer jaringan | Ya | Ya | Ya |
| Putar layar | Ya | Tidak perlu | Terbatas |
| Scan kamera | Ya | Memakai alat scan | Ya |

Tabel ini perkiraan awal dan harus diuji di perangkat sungguhan. Tombol yang tidak didukung perangkat tidak ditampilkan. Aplikasi iPhone hanya bisa dibuat dengan komputer Mac atau layanan build.

## Alamat

| Alamat | Isi |
|---|---|
| `kasirio.com` | Halaman pengenalan dan tautan unduh |
| `app.kasirio.com/admin` | Back Office |

Browser hanya melayani Back Office. Prototipe masih menampilkan `app.kasirio.com/pos` untuk Kasir di browser, tetapi alamat itu tidak dipakai. Alamat toko online untuk pembeli belum ditentukan.

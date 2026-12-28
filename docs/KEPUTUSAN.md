# Keputusan dan Pertanyaan

## Sudah diputuskan

| Tanggal | Keputusan |
|---|---|
| 26 Des 2026 | Kasirio dibangun ulang dari nol. Tidak ada kode proyek lama yang disalin atau ditulis ulang. |
| 26 Des 2026 | Prototipe menjadi acuan utama. Semua dokumen lama diganti. |
| 26 Des 2026 | Proyek baru memakai folder dan repo baru dengan riwayat bersih. |
| 26 Des 2026 | Aplikasi Kasir dibangun dengan Flutter. Back Office dan server tetap terpisah, jadi hitungan ditulis dan diuji dua kali ([alasannya](#alasan-memilih-flutter)). |
| 26 Des 2026 | Browser hanya melayani Back Office. Untuk saat ini tidak ada Kasir versi browser. |
| 26 Des 2026 | Membuat akun ditawarkan di awal, tetapi boleh dilewati dengan "Nanti saja". |
| 26 Des 2026 | Pemilik masuk dengan email dan kata sandi. |
| 26 Des 2026 | Aplikasi Kasir dibuat untuk Android dulu, lalu Windows. iPhone belum dijadwalkan. |
| 26 Des 2026 | Aplikasi memberi kode pemulihan saat PIN pemilik dibuat, supaya toko tanpa akun tetap bisa membuat ulang PIN. |
| 26 Des 2026 | Logika, menu, dan alur mengikuti aplikasi acuan yang ditetapkan pemilik. Prototipe tetap menjadi acuan tampilan dan bahasa. |
| 26 Des 2026 | Stok kurang saat jualan hanya diberi peringatan. Penjualan tetap boleh diteruskan. |
| 26 Des 2026 | Metode modal awal untuk toko baru adalah rata-rata. Pemilik toko bisa menggantinya. |
| 26 Des 2026 | Gambar layar gangguan aplikasi Kasir disetujui: 21 layar untuk HP dan layar lebar, disimpan di prototipe versi 3 ([PETA-LAYAR.md](PETA-LAYAR.md#layar-gangguan)). |
| 26 Des 2026 | Struk yang gagal tercetak masuk daftar "Struk Belum Tercetak". Struk tidak dicetak sendiri saat printer tersambung lagi. |
| 26 Des 2026 | Struk kedua diberi tulisan "CETAK ULANG" kalau struk pertama sudah terkirim ke printer. |
| 26 Des 2026 | Data yang ditolak server hanya diselesaikan pemilik. Nota selalu diterima. |
| 26 Des 2026 | Dua barang berkode sama boleh digabung, dan tidak bisa dipisah lagi. |
| 26 Des 2026 | Kasirio menyisihkan ruang khusus supaya nota tetap bisa disimpan saat perangkat penuh. |
| 26 Des 2026 | Versi yang terlalu lama tetap bisa jualan. Pengiriman datanya ditahan sampai aplikasi diperbarui. |
| 26 Des 2026 | Data dicadangkan otomatis sebelum versi baru dipasang. |
| 26 Des 2026 | Gambar layar tambah barang dan multi satuan disetujui: 6 layar untuk HP dan 6 untuk komputer, disimpan di prototipe versi 4 ([PETA-LAYAR.md](PETA-LAYAR.md#tambah-barang-dan-multi-satuan)). |
| 26 Des 2026 | Jenis barang menjadi isian pertama saat menambah barang dan menentukan isian berikutnya. Barang lama hanya bisa diganti antara Barang biasa dan Multi satuan. |
| 26 Des 2026 | Isian dengan lebih dari 4 pilihan, atau yang daftarnya bisa bertambah, memakai dropdown. Lebih dari 8 pilihan diberi kolom cari. |
| 26 Des 2026 | Isi satuan boleh ditulis berantai (1 Dus = 10 Kotak). Yang disimpan adalah isinya dalam satuan terkecil. |
| 26 Des 2026 | Nama, isi, dan kode setiap satuan dalam satu barang tidak boleh sama. |
| 26 Des 2026 | Harga beli boleh diisi per satuan mana pun. Modal per satuan terkecil dihitung dari situ dan dibulatkan ke rupiah. |
| 26 Des 2026 | Harga satuan yang di bawah modal, atau lebih mahal daripada eceran, hanya diberi peringatan dan tetap bisa disimpan. |
| 26 Des 2026 | Stok awal boleh diisi campuran, misalnya 2 Dus + 3 Kotak + 5 Strip. |
| 26 Des 2026 | Di kasir, beberapa satuan dari satu barang bisa dimasukkan sekaligus. Memindai kode satuan langsung memasukkan satuan itu. |
| 26 Des 2026 | Form barang di Back Office memakai aturan multi satuan yang sama dengan aplikasi Kasir. Gambarnya disimpan di prototipe versi 5. |
| 26 Des 2026 | Barang yang sudah tersimpan bisa dipecah ke satuan yang lebih kecil. Barangnya tetap sama, nilai stoknya tidak berubah, dan nota lama tidak berubah ([aturannya](ATURAN-BISNIS.md#memecah-satuan)). |
| 26 Des 2026 | Memecah satuan hanya bisa dilakukan pemilik dan tidak bisa dibatalkan. Kalau toko memakai lebih dari satu perangkat, perlu internet. |
| 26 Des 2026 | Gambar layar memecah satuan disetujui: 7 layar untuk HP dan 7 untuk komputer, disimpan di prototipe versi 6 ([PETA-LAYAR.md](PETA-LAYAR.md#memecah-satuan)). |
| 26 Des 2026 | Gambar memecah satuan di Back Office disetujui: 7 layar untuk HP dan 7 untuk komputer, disimpan di prototipe versi 7. Back Office tidak meminta PIN, karena pemilik sudah masuk dengan akunnya. |
| 26 Des 2026 | Ubah stok dan Catat pembelian di Back Office bisa memakai satuan mana pun yang dimiliki barang. Gambarnya disimpan di prototipe versi 8. |
| 26 Des 2026 | Gambar layar awal aplikasi Kasir disetujui: 37 layar untuk HP dan layar lebar ([PETA-LAYAR.md](PETA-LAYAR.md#layar-awal)). |
| 26 Des 2026 | PIN pemilik ditawarkan setelah toko baru dibuat dan boleh dilewati. Kalau dilewati, PIN dibuat saat pertama kali dibutuhkan. |
| 26 Des 2026 | Kode pemulihan terdiri dari 12 huruf dan angka. Aplikasi meminta 4 huruf terakhirnya untuk memastikan kode tersimpan, dan langkah ini boleh dilewati. |
| 26 Des 2026 | Salah PIN atau kode 5 kali: tunggu 1 menit. Staf lain tetap bisa masuk dan jualan. |
| 26 Des 2026 | Lupa PIN tanpa kode dan tanpa akun: PIN tidak bisa dibuat ulang, tetapi jualan tetap jalan. |
| 26 Des 2026 | Toko tanpa akun diingatkan menyimpan cadangan setelah penjualan pertama, lalu seminggu sekali sampai cadangan disimpan. |
| 26 Des 2026 | Toko yang dihubungkan ke akun yang sudah punya toko masuk sebagai toko baru, tidak digabung. |
| 26 Des 2026 | Email akun baru perlu dikonfirmasi, tanpa menghalangi jualan. |
| 26 Des 2026 | Toko tanpa akun bisa pindah perangkat lewat "Kembalikan dari cadangan". |
| 26 Des 2026 | Kasir bisa menjual tanpa memilih barang dari daftar lewat "Ketik harga saja". Stok tidak dihitung. |
| 26 Des 2026 | Di perangkat baru, jualan bisa dimulai setelah pengaturan, staf, dan barang selesai diambil. |
| 26 Des 2026 | PIN pemilik wajib dibuat sebelum menambah staf pertama. |
| 26 Des 2026 | Penjualan lewat "Ketik harga saja" masuk omzet, tetapi untungnya tidak dihitung. |
| 26 Des 2026 | Nama paket aplikasi Android adalah `com.kasirio.kasir`. Tidak bisa diganti setelah terbit di Play Store. |
| 26 Des 2026 | Halaman staf sederhana (nama, peran, PIN) dibuat di tahap 1, supaya ganti kasir bisa dipakai. Hak akses rinci tetap di tahap 5. |
| 26 Des 2026 | Salinan prototipe versi 2, termasuk layar awal, disimpan di samping versi 1 ([prototipe](../prototipe/README.md)). |
| 26 Des 2026 | Gambar kebutuhan toko kelontong, grosir, dan apotek disetujui, beserta nomor seri, pesanan pelanggan, bahan baku, dan izin yang lebih rinci. Disimpan di prototipe versi 9 ([PETA-LAYAR.md](PETA-LAYAR.md#kebutuhan-khusus-toko)). |
| 26 Des 2026 | Tanggal kedaluwarsa dicatat per kiriman, dan kiriman yang paling dekat tanggalnya dihitung keluar lebih dulu ([aturannya](ATURAN-BISNIS.md#kedaluwarsa)). |
| 26 Des 2026 | Nomor seri dan bahan baku adalah sakelar di isian barang, bukan pilihan Jenis barang. |
| 26 Des 2026 | Nomor seri ditanyakan saat bayar dan boleh diisi nanti. |
| 26 Des 2026 | Barang pesanan pelanggan mengurangi stok saat diambil, bukan saat dipesan. Uang mukanya belum dihitung sebagai untung sampai barangnya diambil ([aturannya](ATURAN-BISNIS.md#pesanan-pelanggan)). |
| 26 Des 2026 | Promosi bisa dibatasi jumlah beli, tipe pelanggan, hari, dan jam. Semuanya harus terpenuhi. |
| 26 Des 2026 | Komisi masuk ke staf yang melayani. Kalau tidak dipilih, masuk ke pembuat nota. |
| 26 Des 2026 | Izin utama menjadi 21. Batas diskon tanpa PIN bisa diatur untuk setiap staf, bawaannya 10%. |
| 26 Des 2026 | Barang titipan dibayar hanya untuk yang laku, dan pembayarannya bukan biaya toko. |
| 26 Des 2026 | Kasbon yang melewati batas pelanggan meminta PIN pemilik. |
| 26 Des 2026 | Gambar metode modal, lapisan stok, promosi dua barang, tukar poin, nomor urut struk, dan izin saat membuat nota disetujui. Disimpan di prototipe versi 10 ([PETA-LAYAR.md](PETA-LAYAR.md#modal-promosi-dan-izin-rinci)). |
| 26 Des 2026 | Harga beli tiap barang masuk bisa diperbaiki pemilik untuk stok yang belum terjual. Nota lama tidak berubah. |
| 26 Des 2026 | Dalam metode rata-rata, modal semua stok dicampur dulu, baru stoknya dikurangi ([contohnya](ATURAN-BISNIS.md#metode-rata-rata)). Aturan sebelumnya membuat total modal salah. |
| 26 Des 2026 | Nomor urut struk kembali ke 1 setiap hari, kecuali toko memilih yang lain. Dua perangkat bisa punya nomor urut yang sama, tetapi nomor nota tidak pernah sama. |
| 27 Des 2026 | Harga dan modal untuk jumlah pecahan dibulatkan ke rupiah terdekat, sekali per baris. Jual menurut nominal membulatkan jumlahnya, dan yang ditagih tetap sebesar yang diketik. |
| 27 Des 2026 | Barang yang datang menutup stok minus dulu. Modal nota lama tidak berubah ([aturannya](ATURAN-BISNIS.md#stok-minus)). |
| 27 Des 2026 | Retur sebagian mengembalikan modal yang terakhir keluar lebih dulu, ke lapisan asalnya. MDR berkurang sesuai bagian yang diretur. |
| 27 Des 2026 | Metode harga terakhir mengurangi lapisan stok paling lama. |
| 27 Des 2026 | Scan kamera memakai paket `mobile_scanner`, dengan pembaca yang menyatu di aplikasi supaya jalan tanpa internet. |
| 27 Des 2026 | Batas diskon staf dihitung per baris dan untuk seluruh nota, tanpa diskon bawaan dan promosi ([aturannya](ATURAN-BISNIS.md#batas-diskon-staf)). Batas harga modal ikut memeriksa diskon nota. |
| 27 Des 2026 | Pisah nota hanya mengosongkan diskon, layanan, dan biaya di nota yang dipisah. Sisa pesanannya tidak berubah. |
| 27 Des 2026 | Di nota yang berisi Ketik harga saja, diskon nota, layanan, dan pembulatan masuk untung hanya sebesar bagian barang yang modalnya diketahui. |
| 27 Des 2026 | Keranjang yang sedang diisi muncul lagi setelah aplikasi mati ([aturannya](ATURAN-BISNIS.md#keranjang-yang-sedang-diisi)). |
| 27 Des 2026 | Tutup shift hanya menyimpan jumlah uangnya. Rincian lembar uang tidak disimpan. |
| 27 Des 2026 | Printer Bluetooth dan USB memakai kode sendiri, tanpa paket baru dan tanpa izin lokasi. Printer Bluetooth dipasangkan dulu di pengaturan perangkat ([batasnya](ARSITEKTUR.md#printer)). |
| 27 Des 2026 | Cadangan boleh dikunci dengan kata sandi, bawaannya tidak. Kata sandi yang lupa membuat cadangan itu tidak bisa dibuka siapa pun. |
| 27 Des 2026 | Memilih dan menyimpan file cadangan memakai kode sendiri di Android, tanpa paket baru. Windows menyusul bersama versi Windows. |
| 27 Des 2026 | Hanya pemilik yang boleh menyimpan cadangan, dengan PIN kalau sudah dibuat. Pengingatnya tetap tampil saat kasir bertugas. |
| 27 Des 2026 | Setelah cadangan disimpan, pengingatnya muncul lagi kalau cadangan terakhir lebih dari 7 hari dan ada penjualan baru. |
| 27 Des 2026 | Uang retur dari nota dengan dua cara bayar dikembalikan lewat cara pertama dulu, bukan dibagi menurut jumlahnya. |
| 27 Des 2026 | Versi untuk dicoba di akhir tahap 2 adalah 0.2.0. |
| 27 Des 2026 | PIN untuk kasbon baru saat kasbon lama lewat jatuh tempo, dan tempo bawaan per pelanggan, dibuat di tahap 4. |
| 26 Des 2026 | Akun dibuat dengan Google, atau dengan email, nomor HP, dan kata sandi. Nomor HP wajib kalau tidak memakai Google, dan tidak diverifikasi. Menggantikan pendaftaran dengan email dan kata sandi saja. Akun tetap boleh dilewati ([aturannya](ARSITEKTUR.md#akun)). |
| 26 Des 2026 | Masuk dengan Google, kata sandi, atau kode 6 angka lewat email. Kode ini menggantikan tautan lupa kata sandi dan tautan konfirmasi email. Kode ke nomor HP ditunda karena biayanya. |
| 26 Des 2026 | Kode pemulihan dihapus. Menggantikan semua keputusan tentang kode pemulihan di atas. |
| 28 Des 2026 | Akun dan server tetap dibuat di tahap 5. Tahap 3 dan 4 tidak menunggunya. |
| 28 Des 2026 | PIN pemilik tidak ditawarkan saat toko dibuat. PIN dibuat saat menambah staf pertama, atau dari Profil dan PIN. Sampai tahap 5, PIN dibuat tanpa akun. |
| 28 Des 2026 | Selama PIN belum dibuat, tindakan pemilik cukup dikonfirmasi biasa dan tetap dicatat. |
| 28 Des 2026 | Sampai akun ada, PIN yang lupa tidak bisa dibuat ulang. Aplikasi mengatakannya saat PIN dibuat. |
| 28 Des 2026 | Kalau PIN pemilik lupa, aplikasinya terkunci, dan tidak ada staf aktif yang bisa jualan, tombol "Jualan sebagai kasir" membuat staf bernama Kasir tanpa PIN, dan mencatatnya. |
| 28 Des 2026 | Mulai tahap 5, toko yang sudah punya PIN mengisi PIN sebelum dihubungkan ke akun, supaya staf tidak bisa mengambil alih toko. PIN yang lupa sebelum toko terhubung tetap tidak bisa dibuat ulang. |
| 28 Des 2026 | Menu Hutang Piutang ditambah di bawah Keuangan. Kasbon dan Hutang di Manajemen tetap ada. Toko Online pindah ke Akun dan Bantuan, di atas Pengaturan. |
| 28 Des 2026 | Pelanggan atau supplier baru bisa ditambah langsung di isian Buat kasbon dan Catat hutang ([aturannya](ATURAN-BISNIS.md#kasbon-dan-hutang)). |
| 28 Des 2026 | Gambar versi 11 (pendaftaran) dan versi 12 (Hutang Piutang dan PIN sementara) disetujui ([PETA-LAYAR.md](PETA-LAYAR.md#layar-awal)). |

Urutan acuan kalau berbeda: aturan utama di [PRODUK.md](PRODUK.md#aturan-utama), lalu [ATURAN-BISNIS.md](ATURAN-BISNIS.md), lalu prototipe. Bagian yang masih usulan di [ARSITEKTUR.md](ARSITEKTUR.md) dan isi [RENCANA.md](RENCANA.md) menunggu persetujuan pemilik.

## Alasan memilih Flutter

- **Satu kode untuk Android dan Windows.** Android dibuat dulu, Windows menyusul, dan iPhone tetap mungkin.
- **Jalan tanpa internet.** Aplikasi terpasang dan datanya disimpan di perangkat, sesuai aturan "Kasir tidak pernah terkunci".
- **Akses perangkat toko.** Printer dan kamera lebih leluasa dijangkau daripada lewat browser.
- **Tampilan seragam** di berbagai merek HP.

Kekurangan yang diterima:

- Hitungan ditulis dua kali kalau server dan Back Office memakai TypeScript. Keduanya diuji dengan `packages/contoh_hitungan`.
- Dukungan printer belum pasti, terutama Bluetooth di Windows dan USB di Android. Keduanya perlu diuji di printer sungguhan.

Pilihan lain yang dibandingkan:

| Pilihan | Kenapa tidak dipilih |
|---|---|
| React Native | Hitungan bisa ditulis sekali, tetapi dukungan Windows terpisah dari proyek utamanya |
| Aplikasi web | Akses printer terbatas, dan data di browser lebih berisiko terhapus |
| Kotlin khusus Android | Versi Windows butuh banyak pekerjaan tambahan |

## Yang berubah dari prototipe

Hitungan di prototipe perlu disesuaikan dengan tabel ini.

| Bagian | Di prototipe | Sekarang |
|---|---|---|
| Pajak | Biaya layanan tidak dikenai pajak | Biaya layanan ikut dikenai pajak |
| Pembulatan | Hanya tunai, arah bisa dipilih | Semua cara bayar, selalu ke atas |
| Diskon nota dan poin | Bisa dipakai bersama | Hanya satu diskon nota |
| Promosi barang | Ditambahkan ke diskon baris | Menggantikan diskon baris |
| Tipe harga | Persen dari harga biasa, atau harga khusus | Harga per barang untuk setiap tipe, lengkap dengan harga beli banyak |
| Untung nota | Biaya lain ikut dihitung | Biaya lain bukan untung. MDR dan komisi mengurangi untung |
| Harga beli dari pembelian | Pajak dan biaya ikut dibagi | Hanya diskon yang dibagi |
| Jual di bawah modal | Pengaman bawaan mati | Pengaman bawaan menyala untuk staf |
| Poin dari belanja | Satu poin per kelipatan | Jumlah poin bisa diatur, ditambah poin per barang |
| Komisi | Dari omzet, untung, atau rupiah | Dari subtotal sebelum atau sesudah diskon, atau rupiah |
| Jenis barang | Barang biasa, multi satuan, varian, paket, jasa | Ditambah tambahan berstok |
| Gabung pesanan | Barang yang pengaturannya berbeda tetap terpisah | Barang yang sama dijumlahkan, dan pengaturannya kembali ke bawaan |
| MDR | Hanya persen | Persen ditambah rupiah tetap |

## Tidak diikuti dari aplikasi acuan

Bagian ini melanggar aturan utama, jadi tidak dibangun:

- wajib internet, wajib shift, atau wajib absen sebelum jualan
- mengubah atau menghapus nota yang sudah selesai
- shift dan absensi yang tidak bisa dipakai tanpa internet
- fitur berbayar, koin, iklan, misi, survei, dan pembiayaan
- layanan dan pembulatan dikembalikan utuh pada retur sebagian
- menolak penjualan karena catatan stok kurang
- pesanan berisi tambahan yang tidak bisa dipisah
- cicilan dan retur yang ditolak karena nota lebih tua dari 5 tahun

## Perlu dijawab sebelum tahap 4

| Pertanyaan | Saran |
|---|---|
| Barang titipan dan uang muka pesanan ikut menghitung Nilai stok dan Modal toko? | Stok titipan tidak ikut, karena bukan milik toko. Uang muka yang barangnya belum diambil dan uang penitip yang belum dibayar mengurangi Modal toko |

## Perlu diperiksa apoteker

Alur resep, etiket, racikan, dan rekap psikotropika serta narkotika sudah digambar, tetapi **belum diperiksa apoteker**. Bagian ini tidak dibuat sebelum diperiksa. Rekapnya hanya membantu mengisi laporan dan bukan format resmi pemerintah.

## Perlu dijawab sebelum tahap 5

| Pertanyaan | Saran |
|---|---|
| Bahasa untuk server dan Back Office? | TypeScript, karena keduanya bisa memakai satu hitungan |
| Ubah stok di Back Office meminta harga beli saat alasannya Barang datang? Aturannya mewajibkan, tetapi gambarnya belum memintanya dan mengarahkan ke Catat pembelian | Ya, terisi dari harga beli terakhir dan bisa diganti, karena stok baru butuh modal |

## Bisa dijawab belakangan

| Pertanyaan | Tahap |
|---|---|
| Ambil seluruh riwayat nota dari aplikasi lama, atau hanya barang, pelanggan, dan saldo? | 3 |
| Alamat toko online untuk pembeli | 6 |
| Poin ditarik kembali saat nota diretur? Di aplikasi acuan tidak otomatis | 6, saran: ya, sebesar bagian yang diretur |
| Absen di luar area toko: ditolak, atau boleh dengan keterangan? Aplikasi acuan menolak, prototipe membolehkan | 6, saran: boleh dengan keterangan |
| Penyedia WhatsApp otomatis dan PPOB, beserta biayanya | 6 |
| Harga berbeda per cabang? Di prototipe semua cabang memakai harga yang sama | 6 |
| Lisensi repo publik. Tanpa berkas lisensi, orang lain tidak diberi izin memakai isinya | Sebelum promosi |

## Belum ada di prototipe

Layar ini perlu digambar sebelum dibuat:

- mode stok dipesan untuk pesanan tertahan. Gambarnya baru untuk pesanan pelanggan dan toko online
- poin per barang
- izin rinci untuk pesanan, draf pembelian, poin, omzet, dan jumlah nota

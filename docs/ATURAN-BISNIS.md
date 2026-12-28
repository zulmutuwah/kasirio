# Aturan Bisnis

Hitungan dan aturan Kasirio. Ini acuan untuk menulis `packages/inti_dart`, `packages/inti_ts`, dan contoh pengujinya. Logikanya mengikuti aplikasi acuan yang ditetapkan pemilik, kecuali di bagian yang melanggar [aturan utama](PRODUK.md#aturan-utama). Perbedaannya dengan prototipe dan hal yang belum diputuskan ada di [KEPUTUSAN.md](KEPUTUSAN.md).

Tanda **[?]** berarti menunggu jawaban pemilik. Jangan membuat bagian itu sebelum dijawab.

## Angka

- Uang selalu rupiah bulat. Tidak ada pecahan rupiah yang disimpan.
- Jumlah barang boleh pecahan sampai tiga angka di belakang koma, misalnya 22,5 kg.
- Hasil persen dibulatkan ke rupiah terdekat, sekali untuk setiap bagian total nota. Pecahan tepat setengah dibulatkan ke atas.
- Harga × jumlah pecahan, dan modalnya, juga dibulatkan ke rupiah terdekat, sekali per baris. Contoh: 0,333 kg × Rp 15.500 = 5.161,5 menjadi Rp 5.162. Kalau satu baris memakai beberapa lapisan stok, modalnya dibulatkan per lapisan.

## Jenis barang

| Jenis | Stok | Catatan |
|---|---|---|
| Barang biasa | Dihitung | |
| Jasa | Tidak dihitung | |
| Multi satuan | Dihitung dalam satuan terkecil | Pcs, lusin, dus. Setiap satuan punya isi, harga, dan kode ([aturannya](#multi-satuan)) |
| Varian | Dihitung per varian | Setiap varian punya harga beli, harga jual, stok, dan kode. Di kasir tampil sebagai satu barang |
| Paket atau resep | Tidak punya stok sendiri | Saat terjual, stok isi atau bahannya berkurang sesuai takaran |
| Tambahan (add on) | Dihitung | Menempel ke barang utama, atau dijual sendiri |

- Barang biasa bisa ditandai **stok tidak dihitung**. Barang itu selalu bisa dijual.
- **Kode** yang dikosongkan dibuatkan dari kode perangkat dan nomor urut, misalnya A1-0001, supaya dua perangkat tanpa internet tidak membuat kode yang sama. Kode barang yang sudah dihapus tidak dipakai lagi. Nama dan kode tidak boleh kembar, tanpa membedakan huruf besar dan kecil.
- **Harga jual dari persen untung** = harga beli + persennya, dibulatkan ke atas ke kelipatan Rp 100. Contoh: Rp 12.500 dengan untung 25% menjadi Rp 15.625, lalu Rp 15.700. Harga jual tetap boleh diketik sendiri.
- **Jenis barang** tidak bisa diganti setelah disimpan.
- **Menghapus barang** hanya menyembunyikannya. Nota, stok, dan riwayatnya tetap ada, dan bisa diurungkan.
- **Bahan baku** adalah sakelar di isian barang. Barangnya tidak tampil di kasir dan hanya dipakai di paket atau resep. Takarannya boleh pecahan sampai tiga angka, misalnya 0,018 Kg.
- **Catat nomor seri** juga sakelar di isian barang ([aturannya](#nomor-seri-dan-garansi)).
- Stok paket atau resep yang tampil = jumlah yang masih bisa dibuat dari isi yang paling sedikit.
- Nama dan kode tidak boleh sama dengan barang lain. Kode hanya berisi huruf, angka, dan strip, paling panjang 20. Kode bisa dibuat sendiri oleh aplikasi.
- Isi paket dan bahan baku tidak bisa dihapus sebelum dikeluarkan dari barang yang memakainya.
- Barang yang dihapus hilang dari daftar, tetapi nota dan laporan lamanya tetap ada.
- **Pilihan** (dingin atau panas) tidak punya stok dan tidak mengubah harga.

**Mengganti jenis:** kalau satuan, varian, atau isi paket akan hilang, aplikasi bertanya dulu. Barang yang sudah tersimpan hanya bisa diganti antara Barang biasa dan Multi satuan.

### Multi satuan

- **Isi satuan** boleh ditulis berantai: 1 Dus = 10 Kotak, 1 Kotak = 10 Strip. Yang disimpan adalah isinya dalam satuan terkecil, jadi 1 Dus = 100 Strip.
- **Nama, isi, dan kode** setiap satuan dalam satu barang tidak boleh sama. Kodenya juga tidak boleh sama dengan kode barang lain.
- **Harga beli** boleh diisi per satuan mana pun. Modal per satuan terkecil = harga beli ÷ isi, dibulatkan ke rupiah terdekat. Contoh: Rp 40.000 per Kotak isi 10 menjadi Rp 4.000 per Strip.
- **Harga jual satuan** diberi peringatan, tetapi tetap bisa disimpan, kalau di bawah modal atau kalau harga per satuan terkecilnya lebih mahal daripada eceran.
- **Stok awal** boleh diisi campuran: 2 Dus + 3 Kotak + 5 Strip = 235 Strip.
- **Di kasir**, menekan barang membuka pilihan satuan, dan beberapa satuan bisa dimasukkan sekaligus. Memindai kode satuan langsung memasukkan satuan itu. Stok kurang hanya diberi peringatan.
- **Di Back Office**, aturan isiannya sama. Daftar barang dan stok menampilkan stok per satuan, misalnya 2 Dus, 3 Kotak, 5 Strip. Barang bisa dicari dengan kode satuannya.
- **Diganti menjadi Barang biasa:** aplikasi bertanya dulu. Satuan besarnya dihapus, dan stoknya tidak berubah.

Peringatan harga di atas hanya untuk menyimpan barang. Saat jualan, [batas harga modal](#batas-harga-modal) tetap berlaku.

### Nomor seri dan garansi

- Nomor bisa diisi saat barang datang atau menyusul, beberapa sekaligus, paling banyak sejumlah stoknya. Satu nomor hanya untuk satu barang.
- Saat bayar, kasir memilih nomornya, atau **Isi nanti**. Nomor yang kosong tidak menghalangi jualan.
- Nomor tercetak di struk. Nomor yang terjual tidak bisa dipilih lagi.
- Nomor kembali ke toko kalau notanya dibatalkan atau barang itu diretur semuanya. Untuk retur sebagian, kasir memilih nomor yang kembali.
- **Garansi** diisi dalam bulan dan dihitung dari tanggal nota. Kalau tanggalnya tidak ada di bulan terakhir, dipakai hari terakhir bulan itu: 31 Agustus ditambah 6 bulan menjadi 28 Februari. Garansi diperiksa dengan mencari nomornya.

### Memecah satuan

Dipakai saat stok barang dihitung per Kotak, lalu mau dijual per Strip. Bisa untuk Barang biasa dan Multi satuan, dan hasilnya selalu Multi satuan. Barangnya tetap sama, tidak dibuat barang baru.

Pemilik mengisi nama satuan kecil, isinya (bilangan bulat, minimal 2), dan harga jualnya. Kode satuan kecil boleh kosong.

| Contoh: 1 Kotak = 10 Strip | Sebelum | Sesudah |
|---|---|---|
| Stok | 12 Kotak | 120 Strip |
| Modal | Rp 40.000 per Kotak | Rp 4.000 per Strip |
| Batas minimum | 2 Kotak | 20 Strip |
| Nilai stok | Rp 480.000 | Rp 480.000 |
| Harga jual Kotak | Rp 52.000 | Rp 52.000 |
| Harga jual Strip | - | Diisi pemilik |

**Yang berubah**

- **Satuan lama** menjadi satuan besar dengan harga dan kode yang sama. Isi satuan besar lain dikali isi: Dus isi 10 Kotak menjadi isi 100 Strip.
- **Semua jumlah dikali isi:** stok semua toko termasuk yang minus, batas minimum, kiriman antar toko, hitungan stok opname yang belum disimpan, isi paket, resep, dan syarat promosi.
- **Sisa kiriman per tanggal kedaluwarsa** juga dikali isi.
- **Lapisan modal** dipecah tanpa mengubah nilainya. Sisa pembagian disebar: 12 Kotak × Rp 41.005 menjadi 60 Strip × Rp 4.100 dan 60 Strip × Rp 4.101. Dengan metode harga terakhir, nilainya bisa bergeser sedikit karena pembulatan.
- **Harga beli banyak, harga tipe pelanggan, diskon rupiah, dan poin per barang** dibagi isi, lalu ditampilkan untuk diperiksa. Harga beli banyak sesudahnya hanya berlaku untuk pembelian per satuan kecil, karena satuan besar memakai harganya sendiri.

**Yang tidak berubah**

- **Nota lama.** Retur 1 Kotak dari nota lama menambah 10 Strip.
- **Retur pembelian lama, pesanan online, dan pembelian yang belum disimpan** tetap per satuan lama. Stoknya berubah sesuai isi.
- **Kiriman antar toko yang sudah diterima.** Yang masih di jalan ikut dikali isi.
- **Riwayat stok lama.** Pemecahannya dicatat sebagai "12 Kotak menjadi 120 Strip".

**Syaratnya**

- Hanya pemilik, dan masuk catatan aktivitas. Aplikasi Kasir meminta PIN pemilik sebelum menyimpan, atau konfirmasi biasa kalau PIN belum dibuat. Back Office hanya meminta konfirmasi terakhir, dan tombolnya hanya tampil untuk pemilik yang sudah masuk.
- Isian Ubah barang yang belum disimpan harus disimpan dulu.
- Tidak bisa dibatalkan, jadi hasilnya ditampilkan dulu. Kalau isinya salah, betulkan isi satuannya, lalu cocokkan stok lewat stok opname.
- Mengganti pilihan Satuan di Ubah barang hanya mengganti nama dan tidak mengubah stok. Keterangan di sana mengarahkan ke Pecah satuan.
- Perlu internet kalau toko memakai lebih dari satu perangkat. Jualan tidak terhalang: penjualan 2 Kotak dari perangkat yang belum menerima kabarnya tetap dihitung 20 Strip.

## Harga satu baris barang

1. **Tipe harga.** Kalau tipe pelanggan yang dipilih sama dengan tipe harga di barang itu, tipe itu yang dipakai. Kalau tidak ada, kasir bisa memilih sendiri. Kalau tidak dipilih, berlaku harga biasa.
2. **Harga beli banyak.** Harga biasa dan setiap tipe harga punya daftar jumlah minimum dan harga. Yang dipakai adalah tingkat tertinggi yang tercapai. Jumlah dihitung dalam satuan terkecil.
3. **Satuan besar** memakai harganya sendiri. Kalau tipe harga berlaku, harganya = harga tipe per satuan terkecil × isi.
4. **Harga sementara.** Kasir yang berizin bisa mengganti harga untuk nota itu saja.

Mengganti pelanggan menghitung ulang semua harga di keranjang, kecuali yang memakai harga sementara. Aplikasi meminta persetujuan dulu.

**Jual menurut nominal** (bisa dinyalakan): kasir mengetik Rp 10.000, lalu jumlahnya dihitung. Hanya untuk barang biasa dan tambahan yang dijual sendiri, tanpa diskon baris. Jumlahnya dibulatkan ke tiga angka di belakang koma, paling sedikit 0,001, dan yang ditagih tetap tepat sebesar yang diketik. Contoh: Rp 10.000 dari harga Rp 15.000 per kg menjadi 0,667 kg, dan ditagih Rp 10.000.

**Ketik harga saja:** kasir menjual tanpa memilih barang dari daftar. Harga wajib diisi, nama boleh kosong dan menjadi "Barang lain". Stok tidak dihitung. Penjualannya masuk omzet, tetapi untungnya tidak dihitung karena modalnya tidak diketahui. Laporan untung menyebutkan jumlah penjualan seperti ini.

### Diskon baris

- Persen atau rupiah **per satuan**, tidak boleh melebihi harga satuannya.
- Diskon bawaan barang terisi sendiri dan bisa diganti kasir.
- Promosi pada barang itu **menggantikan** diskon baris, tidak ditambahkan.

```
subtotal baris = (harga − diskon) × jumlah + tambahan
untung baris   = (harga − diskon − modal) × jumlah + untung tambahan
```

Jumlah tambahan = jumlah per barang × jumlah barang utama. Diskon baris tidak mengenai tambahan.

### Batas harga modal

Kalau pengamannya menyala (bawaan menyala untuk staf, tidak berlaku untuk pemilik), staf tidak bisa menjual di bawah modal tanpa PIN pemilik. Modal dibaca menurut metode modal toko.

Yang diperiksa adalah setiap baris setelah diskon baris, lalu seluruh barang setelah diskon nota. Menjual tepat sebesar modal tetap boleh. Barang yang modalnya tidak diketahui tidak diperiksa.

### Batas diskon staf

Potongan yang melebihi batas staf meminta PIN pemilik. Yang diperiksa adalah potongan kasir di setiap baris, lalu jumlah semua potongan kasir di nota itu, termasuk diskon nota yang dipilih kasir.

```
potongan kasir = harga normal − diskon bawaan − harga setelah diskon
batasnya       = persen batas × (harga normal − diskon bawaan)
```

Harga yang diturunkan langsung juga dihitung sebagai potongan. Diskon bawaan barang dan promosi tidak dihitung. Harga yang dinaikkan di satu baris tidak menutup potongan di baris lain.

Batas bawaannya 10%, dan tidak berlaku untuk pemilik. PIN diminta paling lambat saat Bayar. Persetujuannya berlaku untuk isi yang disetujui saja: kalau potongan atau jumlahnya berubah, atau kasirnya berganti, PIN diminta lagi. Batas harga modal memakai cara yang sama, dan mematikan pengamannya butuh PIN pemilik.

## Total nota

| Urutan | Bagian | Cara hitung |
|---|---|---|
| 1 | Subtotal | Jumlah semua baris |
| 2 | Diskon nota | Persen dari subtotal atau rupiah, paling banyak sebesar subtotal |
| 3 | Biaya layanan | Persen dari (subtotal − diskon) |
| 4 | Pajak | Persen dari (subtotal − diskon **+ biaya layanan**) |
| 5 | Biaya lain | Rupiah tetap, misalnya ongkos kirim. Tidak didiskon dan tidak dikenai pajak |
| 6 | Pembulatan | Selalu **ke atas** ke kelipatan yang dipilih, untuk semua cara bayar |
| 7 | **Total** | Jumlah semuanya |

- Satu nota hanya punya **satu diskon nota**: pilihan kasir, promosi, atau penukaran poin. Penukaran poin mengalahkan promosi.
- Kalau total sudah pas dengan kelipatan, pembulatannya nol.
- Pajak, layanan, dan pembulatan bawaan diatur per toko. Kasir berizin bisa mengganti pajak dan diskon di nota itu.

### Untung nota

```
untung nota   = jumlah untung baris − diskon nota + biaya layanan + pembulatan
untung bersih = untung nota − biaya MDR − komisi
```

Pajak dan biaya lain bukan untung. Laporan memakai untung bersih.

Kalau nota berisi [Ketik harga saja](#harga-satu-baris-barang), untung baris itu tidak dihitung. Diskon nota, layanan, dan pembulatan dibagi menurut subtotal, dan yang masuk untung hanya bagian milik barang yang modalnya diketahui. MDR tetap mengurangi untung seluruhnya.

### Contoh

Subtotal Rp 100.000, modal Rp 60.000, diskon 10%, layanan 5%, pajak 11%, biaya lain Rp 2.000, kelipatan Rp 500, dibayar dengan cara bayar ber-MDR 0,7%.

| Bagian | Nilai |
|---|---|
| Diskon | 10.000 |
| Layanan | 5% × 90.000 = 4.500 |
| Pajak | 11% × 94.500 = 10.395 |
| Biaya lain | 2.000 |
| Sebelum pembulatan | 106.895 |
| Pembulatan | 105 |
| **Total** | **107.000** |
| Untung nota | 40.000 − 10.000 + 4.500 + 105 = 34.605 |
| MDR | 0,7% × 107.000 = 749 |
| Untung bersih | 33.856 |

Contoh ini menjadi soal pertama di `packages/contoh_hitungan`.

## Modal barang

Toko memilih satu metode. Metode bisa berbeda antar toko, tetapi hanya pemilik yang bisa menggantinya.

| Metode | Modal saat terjual | Harga beli baru |
|---|---|---|
| Harga terakhir | Harga beli di data barang | Mengganti modal semua stok |
| Masuk pertama, keluar pertama (FIFO) | Harga dari stok yang paling lama | Hanya berlaku untuk stok yang baru datang |
| Masuk terakhir, keluar pertama (LIFO) | Harga dari stok yang paling baru | Hanya berlaku untuk stok yang baru datang |
| Rata-rata | Rata-rata tertimbang dari sisa stok | Mengubah rata-rata |

- Setiap stok masuk membuat satu **lapisan**: tanggal, jumlah, dan harga beli. Barang keluar mengurangi lapisan menurut metodenya. Metode rata-rata mengurangi jumlah di lapisan paling lama, tetapi modalnya selalu [rata-rata semua lapisan](#metode-rata-rata).
- Satu baris nota bisa memakai beberapa lapisan. Modal tiap lapisan disimpan di nota.
- Lapisan dicatat untuk semua metode, supaya umur stok bisa dibaca dan metode bisa diganti.
- Metode harga terakhir mengurangi lapisan paling lama. Ini hanya memengaruhi umur stok, karena modalnya selalu harga beli di data barang.
- Stok yang belum punya lapisan memakai harga beli di data barang.
- Barang tambahan dan barang tanpa hitungan stok selalu memakai harga beli di data barang.
- Mengganti metode hanya berlaku untuk nota berikutnya.
- Metode awal toko baru: **rata-rata**.

Selama ada stok, harga beli hanya berubah lewat pembelian, Manajemen Stok, atau perbaikan lapisan, bukan lewat ubah barang. Metode harga terakhir boleh lewat ubah barang.

**Memperbaiki lapisan:** pemilik bisa membetulkan harga beli untuk stok yang belum terjual. Aplikasi Kasir meminta PIN, dan perubahannya masuk catatan aktivitas. Nota lama tidak berubah. Mengganti metode modal juga meminta PIN pemilik di aplikasi Kasir. Kalau pemilik belum punya PIN, keduanya cukup dikonfirmasi.

- Metode rata-rata: selisih harganya dibagi ke semua lapisan yang tersisa, dan modalnya tidak pernah di bawah nol. Metode lain: modal lapisan itu menjadi sisa × harga yang benar.
- Kalau yang dibetulkan adalah barang yang terakhir datang, harga beli di data barang ikut dibetulkan.

### Metode rata-rata

Setiap lapisan menyimpan dua angka: **harga beli asli**, dan **modal** yang dipakai menghitung untung. Sebelum barang keluar, modal semua lapisan disamakan menjadi rata-ratanya. Jadi rata-rata hanya berubah saat barang masuk, kembali, atau harga belinya diperbaiki, dan tidak berubah karena penjualan.

| Contoh | Stok | Modal per barang | Nilai stok |
|---|---|---|---|
| Beli 10 seharga Rp 100, lalu 10 seharga Rp 200 | 20 | Rp 150 | Rp 3.000 |
| Terjual 10, modalnya Rp 1.500 | 10 | Rp 150 | Rp 1.500 |
| Terjual 10 lagi, modalnya Rp 1.500 | 0 | - | Rp 0 |

Modal yang terjual ditambah nilai sisa stok harus selalu sama dengan nilai belinya. Contoh ini masuk soal di `packages/contoh_hitungan`.

Supaya tetap sama walaupun nilainya tidak habis dibagi, setiap lapisan menyimpan **nilai sisa** dalam rupiah, dan nota menyimpan nilai modal tiap lapisan yang dipakai. Barang terakhir dari satu lapisan memakai sisa nilainya. Contoh: 3 barang bernilai Rp 100 terjual satu per satu dengan modal 33, 34, dan 33.

### Stok minus

- Barang yang datang atau kembali menutup stok minus dulu, baru sisanya masuk lapisan. Stok −3 lalu datang 10 menjadi lapisan berisi 7.
- Modal nota lama tidak berubah, walaupun harga beli barang yang menutupnya berbeda.

## Pembayaran

- Cara bayar bawaan: Tunai, QRIS, Transfer, Kartu, dan cara lain yang ditambahkan toko. Minimal satu harus menyala.
- **Tunai** boleh lebih dan menghasilkan kembalian. **Selain tunai** tidak boleh melebihi total.
- **Bagi dua cara bayar:** jumlah pertama harus kurang dari total, keduanya tidak boleh nol, dan jumlahnya minimal sebesar total. Kembalian hanya dari bagian tunai. Kedua caranya harus berbeda.
- Uang tunai yang diterima sudah terisi uang pas. Pilihan cepatnya adalah total yang dibulatkan ke atas ke Rp 5.000, 10.000, 20.000, 50.000, dan 100.000, paling banyak empat.
- Nota bertotal nol langsung bisa diselesaikan, tanpa cara bayar.
- Nama cara bayar tidak boleh kembar, dan tidak boleh "Kasbon". Cara bayar bawaan bisa dimatikan, tetapi tidak bisa dihapus atau diganti namanya. Nota lama tidak berubah saat MDR diganti.
- **MDR** adalah potongan dari penyedia pembayaran: persen dari jumlah yang dibayar lewat cara itu, ditambah rupiah tetap. Persennya dihitung dari jumlah yang benar-benar diterima, dan dibulatkan per cara bayar. MDR ditanggung toko, jadi tidak menambah total. Pembayaran ber-MDR harus tepat sebesar tagihan.
- Selesai setelah pelanggan, meja, keterangan, dan kasir pelayan diisi kalau perlu. Pelanggan bisa diwajibkan lewat hak akses.

Saat nota selesai, dalam satu kesatuan: nota tersimpan, stok berkurang, kasbon dan poin berubah, dan uang tunai masuk hitungan shift. Kalau salah satunya gagal, tidak ada yang tersimpan dan isi keranjang tetap ada. Menekan Selesaikan dua kali tetap menghasilkan satu nota.

Total, MDR, modal, serta batas potongan dan harga modal staf dihitung lagi saat nota disimpan. Nota yang disetujui dengan PIN masuk catatan aktivitas.

### Nomor nota

Selain nomor yang tidak pernah kembar ([MODEL-DATA.md](MODEL-DATA.md#aturan-umum)), struk menampilkan **nomor urut** yang pendek. Nomor urut mulai lagi dari 1 setiap hari (bawaan), minggu (mulai Senin), bulan, atau tahun, atau tidak pernah. Di aplikasi Kasir, nomornya juga bisa dimulai lagi dari 1 kapan saja. Dua perangkat bisa punya nomor urut yang sama.

Angka terakhir nomor nota (`0001`) dihitung per perangkat per hari menurut jam perangkat, dan tidak ikut dimulai lagi bersama nomor urut.

### Kasbon

- Wajib memilih pelanggan. Uang muka harus kurang dari total. Jatuh tempo boleh kosong, atau 1 sampai 999 hari lagi.
- Kasbon bisa dimatikan di pengaturan Pembayaran. Bawaannya menyala.
- Tidak bisa memakai cara bayar ber-MDR, dan tidak memberi poin.
- **Batas kasbon** per pelanggan boleh kosong. Kalau sisa kasbon ditambah kasbon baru melewati batas, aplikasi meminta PIN pemilik dan mencatatnya. Cara bayar lain tetap bisa dipakai.
- Toko bisa menyalakan PIN untuk kasbon baru selama kasbon lama pelanggan itu lewat jatuh tempo. Bawaannya mati.
- **Tempo** bawaan per pelanggan: tanpa batas, 7, 14, atau 30 hari.
- Uang yang masuk menutup biaya lain dulu, lalu barangnya.
- Pembayaran dari semua nota sekaligus melunasi yang paling dulu jatuh tempo. Satu nota juga bisa dipilih langsung.
- Pelanggan di nota tidak bisa diganti setelah ada pembayaran.

## Keranjang yang sedang diisi

- Keranjang tersimpan setiap kali berubah, dan muncul lagi dengan isi yang sama setelah aplikasi mati. Setiap perangkat punya satu.
- Isinya lengkap: barang, nominal yang diketik, diskon, pajak, layanan, biaya, pelanggan, meja, dan catatan.
- Keranjang yang berasal dari pesanan tertahan tetap terhubung ke pesanan itu.
- Keranjang tidak tampil di Pesanan Tertahan atau Arsip, dan tidak mengurangi stok.
- Setelah dibayar atau disimpan sebagai pesanan, keranjang langsung kosong.
- Mengosongkan keranjang atau menghapus barang terakhirnya hanya melepas pesanan yang sedang dibuka. Pesanannya tetap tertahan seperti terakhir disimpan.
- Pajak, layanan, dan biaya bawaan diambil saat keranjang masih kosong. Mengubah bawaannya tidak mengubah keranjang yang sudah berisi.
- Harga di keranjang tidak ikut berubah kalau harga barangnya diganti. Keranjang memberi tahu harga barunya.
- Barang yang sama menambah jumlah baris terakhirnya, kecuali baris yang dijual menurut nominal.
- Kalau keranjang gagal tersimpan, kasir diberi tahu dan tetap bisa berjualan.

## Pesanan tertahan

- Jenis: Umum, Makan di tempat (bernomor meja), Toko online, dan QR meja. Pesanan yang dihapus masuk **Arsip** dan bisa dipulihkan.
- Nama pesanan boleh kosong. Yang tampil adalah namanya, lalu nama pelanggan, lalu nomor mejanya.
- **Membuka pesanan** memindahkan isinya ke keranjang, dan pesanannya tetap tercatat sampai dibayar. Kalau keranjang sedang berisi, isinya ditahan dulu dan kasir diberi tahu.
- Harga pesanan tidak ikut berubah kalau harga barangnya diganti. Harga baru dan stok yang kurang hanya diberitahukan, tidak menghalangi pembayaran.
- Pesanan ditutup dalam satu kesatuan dengan notanya, jadi tidak bisa dibayar dua kali.
- Pesanan yang sedang dibuka di keranjang tidak bisa dihapus atau digabung.
- **Mode stok** dipilih toko:
  - **Stok fisik:** pesanan belum mengurangi stok yang tampil. Stok diperiksa lagi saat dibayar.
  - **Stok dipesan:** isi pesanan langsung mengurangi stok yang tampil. Stok sebenarnya baru berkurang saat dibayar.
- **Pisah nota:** pilih barang dan jumlah yang dibayar, sisanya tetap menjadi pesanan. Satuan besar diubah ke satuan terkecil. Diskon baris, diskon nota, layanan, dan biaya dikosongkan, dan pajak kembali ke bawaan. Ini hanya berlaku untuk nota yang dipisah. Sisa pesanannya tidak berubah.
  - Bagian yang dibayar menjadi pesanan sendiri sampai notanya selesai. Kalau pembayarannya batal, tidak ada barang yang hilang.
  - Kalau semua barang dipilih, tidak ada yang dipisah. Bayar langsung dari keranjang.
- **Gabung pesanan:** barang yang sama dijumlahkan. Diskon, layanan, pajak, biaya, harga sementara, dan catatan barang itu kembali ke bawaan. Aplikasi meminta persetujuan dulu.
  - Isinya masuk ke pesanan pertama, dan nama semua pesanan disatukan. Pelanggan dan meja memakai yang pertama ada.
  - Baris "Ketik harga saja" tidak dijumlahkan, karena barangnya belum tentu sama.
  - Pesanan lainnya ditutup dan tidak masuk Arsip, supaya barangnya tidak terjual dua kali. Gabungan tidak bisa diurungkan.
  - Kalau salah satu pesanan berubah setelah disetujui, gabungannya batal dan kasir diminta memeriksa lagi.
- Staf bisa diberi izin terpisah untuk membuat, mengubah, menghapus, dan membayar pesanan.

## Pesanan pelanggan

Untuk barang yang dipesan sekarang dan diambil nanti. Berbeda dari pesanan tertahan, pesanan ini punya tanggal ambil dan boleh memakai uang muka. Bisa dinyalakan di Fitur Toko.

- Isinya: nama pemesan, tanggal diambil, dan uang muka yang boleh kosong. Uang muka tidak boleh melebihi total.
- **Stok baru berkurang saat diambil.** Selama menunggu, barang menampilkan jumlah yang sudah dipesan dan yang bebas dijual. Menjual barang yang sudah dipesan hanya diberi peringatan.
- Toko bisa memilih angka stok di kasir langsung dikurangi pesanan. Bawaannya mati.
- **Uang muka** masuk uang tunai, laci, atau bank, tetapi belum masuk omzet dan untung.
- **Saat diambil**, nota dibuat dan uang muka menjadi salah satu cara bayarnya. Uang muka tidak dihitung masuk laci dua kali, dan tidak kena MDR lagi.
- Kalau total saat diambil lebih kecil daripada uang muka, kelebihannya dikembalikan dan dicatat.
- **Kalau batal**, uang muka dikembalikan, atau dicatat sebagai pemasukan lain. Barangnya bebas dijual lagi.

## Surat jalan dan faktur

- Surat jalan dibuat dari nota yang sudah selesai, jadi tidak mengubah stok atau uang.
- Satu nota boleh dikirim beberapa kali. Jumlah semua kiriman tidak boleh melebihi isi nota, tanpa menghitung kiriman yang batal.
- Status: Disiapkan → Di jalan → Diterima, atau Batal. Nama penerima dan catatannya disimpan.
- Faktur adalah bentuk cetak lain dari nota: ada alamat pelanggan, jatuh tempo, sisa tagihan, dan jumlah dengan huruf.

## Struk

- Struk yang gagal tidak menghalangi nota berikutnya. Notanya sudah tersimpan sebelum struk dicetak.
- Struk yang gagal masuk daftar **Struk Belum Tercetak**. Struk tidak dicetak sendiri saat printer tersambung lagi. Kasir memilih yang mau dicetak.
- Kalau struk pertama sudah terkirim ke printer, struk berikutnya diberi tulisan **CETAK ULANG**. Kalau belum pernah terkirim, tidak diberi tulisan.
- Tidak semua printer bisa melaporkan kertas habis, jadi tombol **Cetak lagi** selalu ada.
- Struk dianggap **terkirim** kalau semua isinya diterima printer. Kertas habis atau sambungan putus di tengah dianggap gagal, jadi struk berikutnya tidak diberi tulisan CETAK ULANG.
- Daftar Struk Belum Tercetak dan printer berlaku per perangkat. Isi struk berlaku untuk seluruh toko.
- Mengosongkan daftar tidak menghapus notanya, dan bisa diurungkan. Struk yang dikosongkan masuk lagi kalau gagal dicetak lagi.
- Cetak otomatis hanya berlaku di printer utama. Lembar per nota 1 sampai 5, dan cetak ulang 1 sampai 3.
- Angka di struk disalin dari notanya, tidak dihitung ulang. Jumlah pecahan selalu disertai satuannya.
- Membagikan struk mengirim gambarnya, dan tidak dihitung sebagai cetak.
- Nota batal dan retur diberi judul di struknya.

## Catat transaksi terlewat

- Untuk nota yang ditulis tangan. Tanggalnya di masa lalu, dan **stok tidak berubah**.
- Tidak memakai biaya layanan, pembulatan, promosi, atau poin.
- Jatuh tempo kasbon harus setelah tanggal nota itu.

## PIN pemilik

PIN terdiri dari 4 sampai 6 angka. Diminta saat staf:

- membatalkan nota atau meretur barang
- memberi potongan melebihi batas staf itu, termasuk kalau harga diturunkan langsung. Batasnya diatur per staf, bawaannya 10%
- menjual di bawah modal
- memberi kasbon melewati batas pelanggan
- membatalkan catatan keuangan
- memperbaiki jam absen
- menghapus semua data di perangkat

PIN pemilik dibuat saat menambah staf pertama, atau dari halaman Profil dan PIN. Tidak butuh akun dan tidak ditawarkan saat toko baru dibuat. PIN wajib ada sebelum staf pertama ditambah, dan PIN pertama hanya bisa dibuat pemilik yang sedang bertugas, supaya staf tidak membuatnya lebih dulu.

Selama PIN pemilik belum dibuat, pemilik cukup mengonfirmasi hal yang biasanya meminta PIN-nya, misalnya mengganti metode modal. Tindakannya tetap dicatat.

Salah PIN 5 kali membuat orang itu menunggu 1 menit. Staf lain tetap bisa masuk dan jualan.

### Lupa PIN pemilik

PIN belum bisa dibuat ulang. Aplikasi mengingatkan untuk mencatatnya saat PIN dibuat dan saat diulangi. Membuat ulang lewat akun menyusul di tahap 5.

Jualan tidak boleh ikut berhenti. Isi layar Lupa PIN tergantung keadaannya:

| Keadaan | Yang ditawarkan |
|---|---|
| Terkunci, ada staf yang bisa jualan | Pilih siapa yang bertugas |
| Terkunci, tidak ada staf yang bisa jualan | Jualan sebagai kasir |
| Pemilik masih bertugas | Hanya penjelasan, dan peringatan supaya jangan ganti kasir dulu |
| Staf sedang bertugas | Hanya penjelasan |

**Jualan sebagai kasir** membuat staf bernama Kasir tanpa PIN dengan peran Kasir, langsung bertugas, dan masuk catatan aktivitas. Kalau namanya sudah dipakai, menjadi Kasir 2 dan seterusnya. Admin stok dan staf yang tidak aktif tidak dihitung sebagai staf yang bisa jualan.

Pembatalan nota, retur, laporan, cadangan, staf, dan pengaturan toko tetap terkunci. Menambah staf dari layar terkunci tidak boleh tanpa PIN pemilik.

## Pembatalan dan retur

- Dicatat sebagai nota baru dengan alasan. Nota asal tidak berubah.
- Alasan: pelanggan batal, barang rusak, salah input, atau alasan lain.
- Kasir memilih barang, satuan, varian, atau nomor seri yang kembali. Tambahan ikut kembali bersama barang utamanya.
- Nilai retur satu barang adalah bagiannya dari total nota, termasuk diskon, pajak, layanan, dan pembulatan. Biaya lain hanya kembali kalau notanya dibatalkan. Retur yang menghabiskan barang memakai sisa nilai, supaya jumlah semua retur sama persis dengan total nota tanpa biaya lain.
- Untuk retur bertahap, setiap bagian dihitung dari semua barang yang sudah kembali, dibulatkan, lalu dikurangi yang sudah dikembalikan sebelumnya. Jadi pembulatannya tidak menumpuk.
- Stok kembali dengan modal yang tercatat di nota asal, ke lapisan asalnya, dengan tanggal masuk yang sama. Kalau satu baris memakai beberapa lapisan, yang terakhir keluar kembali lebih dulu. Bagian yang dulu terjual saat stok minus masuk sebagai lapisan baru.
- MDR berkurang sesuai bagian total yang dikembalikan, termasuk rupiah tetapnya. Kalau nota dibatalkan, MDR menjadi nol.
- Untung, pajak, MDR, dan komisi dihitung ulang. Kasbon berkurang dulu, baru sisanya dikembalikan sebagai uang.
- Uang tunai yang dikembalikan mengurangi isi laci. Kalau laci tidak cukup, aplikasi memberi tahu.
- Promosi yang syaratnya tidak lagi terpenuhi tidak dihitung ulang.
- Poin dari nota itu: **[?]**.
- Nota yang sudah diretur sebagian tidak bisa dibatalkan. Sisanya diretur.
- **Tukar barang** adalah retur yang dilanjutkan dengan nota baru. Uang returnya dicatat kembali penuh dan nota barunya dibayar penuh, jadi kasir hanya menyerahkan atau menerima selisihnya.
- Alasan lain wajib diberi keterangan.
- Uang kembali lewat cara bayar yang sama seperti saat dibayar, atau lewat satu cara yang dipilih kasir. Kalau notanya dibayar dengan dua cara, cara pertama dihabiskan dulu, lalu sisanya lewat cara kedua. Kasbon yang sudah dilunasi kembali sebagai tunai. Uang tunainya keluar dari shift yang sedang berjalan, bukan shift nota asalnya.
- Selain pemilik, membatalkan dan meretur nota perlu izin dan PIN pemilik.
- Laci yang kurang hanya diperingatkan, tidak menolak returnya. Peringatannya tidak tampil kalau hitungan shift disembunyikan dari kasir.
- Barang rusak tetap kembali ke stok. Yang tidak bisa dijual lagi dikurangi lewat Manajemen Stok.
- Membatalkan nota tidak membuka lagi pesanan tertahannya.
- Kasir hanya melihat nota yang dibuatnya sendiri di Daftar Nota. Pemilik dan pengelola melihat semuanya. Kalau hitungan shift disembunyikan, daftar untuk kasir tidak menampilkan total dan cara bayar nota di shift yang masih berjalan.

## Stok

- Alasan perubahan: stok awal, terjual, pembelian, retur, retur ke supplier, barang datang, rusak, kedaluwarsa, hilang, dipakai sendiri, koreksi, stok opname, dikirim, diterima.
- **Barang datang** lewat Manajemen Stok wajib mengisi harga beli, karena membuat lapisan baru. Harganya juga menjadi harga beli di data barang. Barang gratis diisi 0, dan harga beli di data barang tidak berubah.
- **Koreksi yang menambah stok** memakai harga beli di data barang sebagai modalnya.
- **Mengurangi stok** lewat Manajemen Stok wajib memakai alasan dan tidak boleh melebihi yang tercatat. Kalau hitungan di rak berbeda, pakai Samakan.
- **Barang multi satuan** bisa masuk atau keluar dalam satuan mana pun, lalu dikali isi: 2 Dus isi 100 menjadi 200 Strip. Riwayat stok mencatat satuan yang dipakai, misalnya "+2 Dus".
- **Samakan stok** menghitung tiap satuan terpisah, lalu dijumlahkan. Satuan yang dikosongkan dianggap nol. Kalau stoknya berubah selama menghitung, misalnya karena terjual, simpanannya ditolak dan stok yang baru ditampilkan.
- **Stok kurang saat jualan:** kasir melihat sisa stok dan peringatan. Penjualan tetap boleh diteruskan, dan stoknya menjadi minus. Modal untuk jumlah yang minus memakai harga beli di data barang. Barang yang diperiksa termasuk isi paket, bahan baku, dan tambahan.
- **Stok opname:** isi hitungan fisik, lihat selisih dan nilainya, lalu simpan. Hanya barang yang berbeda yang disesuaikan. Penjualan yang terjadi selama menghitung tidak boleh hilang dari hasilnya.
- **Stok hampir habis:** stok di bawah batas minimum barang, tidak termasuk yang tepat sama dengan batasnya. **Habis:** stok nol atau minus.
- **Impor Excel:** tampilkan hasilnya dulu. Kode yang sudah ada diperbarui, tetapi stoknya tidak berubah.

### Kedaluwarsa

- Dinyalakan per barang. Tanggal dan nomor batch dicatat setiap barang datang. Tanggal boleh kosong dan diisi nanti, dan cukup bulan dan tahun: 03/2027 berarti 31 Maret 2027.
- **Barang keluar** menghabiskan stok yang belum bertanggal dulu, lalu kiriman yang paling dekat tanggalnya. Kiriman yang sudah lewat dihitung paling akhir.
- Ini hanya menentukan kiriman mana yang berkurang. **Modal tetap mengikuti metode modal toko.**
- Barang yang diretur kembali ke kiriman asalnya.
- Barang yang hampir atau sudah lewat hanya diberi peringatan di kasir. Penjualan tetap boleh diteruskan.
- Dari halaman Kedaluwarsa, barang bisa dikeluarkan dari stok, diretur ke supplier, atau dibuatkan promosi.

### Daftar belanja

- Berisi barang yang stoknya menyentuh batas minimum atau hampir habis menurut penjualannya, dikelompokkan per supplier. Jumlah sarannya bisa diganti. Barang titipan tidak ikut.
- Pesanan ke supplier belum mengubah stok atau hutang. Saat barangnya datang, isinya masuk ke pembelian untuk diperiksa dulu.

### Barang titipan

- Barang milik orang lain yang dijual di toko. Harga belinya adalah bagian penitip.
- **Yang harus dibayar** = bagian penitip dari barang yang laku, dikurangi retur dan yang sudah dibayar. Barang yang tidak laku dikembalikan tanpa hutang.
- Pembayaran ke penitip tidak dicatat sebagai biaya toko, karena sudah dihitung sebagai harga beli. Pembayaran dari laci mengurangi isi laci.

### Umur stok

Dihitung dari tanggal lapisan yang masih tersisa: 0–30, 31–60, 61–90, 91–120, dan lebih dari 120 hari.

```
nilai umur = jumlah (stok × bobot) ÷ total stok
bobot      = 0,5 · 1,5 · 2,5 · 3,5 · 5
```

Makin besar nilainya, makin lama barang mengendap.

## Pembelian

| Urutan | Bagian | Cara hitung |
|---|---|---|
| 1 | Subtotal | Jumlah (harga beli − diskon) × jumlah |
| 2 | Diskon nota | Persen dari subtotal atau rupiah |
| 3 | Pajak | Persen dari (subtotal − diskon) |
| 4 | Biaya lain | Rupiah tetap |

- **Harga beli baru per barang** = harga − diskon baris − bagian diskon nota. Pajak dan biaya lain **tidak** masuk harga beli.
- Bisa per satuan terkecil atau satuan besar. Harga beli per satuan terkecil = harga beli satuan itu ÷ isi, dibulatkan ke rupiah terdekat. Varian dan nomor seri diisi satu per satu.
- Mencari dengan kode satuan langsung memilih satuan itu.
- Kalau harga jual menjadi di bawah modal yang baru, aplikasi memberi peringatan.
- Setelah disimpan, stok dan lapisan bertambah. Kalau harga beli berubah, aplikasi menawarkan penyesuaian harga jual dan mengingatkan barang yang belum disesuaikan.
- Pembayaran tunai, transfer, hutang, atau sebagian. Hutang wajib memilih supplier, dan uang mukanya harus kurang dari total.
- Bayar tunai bisa diambil dari laci. Kalau laci tidak cukup, pilih sumber uang lain atau catat kas masuk dulu.
- **Draf** belum mengubah stok atau hutang. Satu staf bisa membuat draf, dan staf lain meneruskannya.
- Nota pembelian tidak bisa diubah. Koreksinya lewat retur ke supplier, yang lebih dulu mengurangi sisa hutang nota itu. Retur tidak boleh melebihi stok yang tersisa.

## Kasbon dan hutang

- Sisa selalu sama dengan jumlah catatannya.
- Pembayaran melunasi nota yang paling dulu jatuh tempo, kecuali satu nota dipilih langsung.
- Pembayaran tunai bisa dimasukkan ke hitungan laci.
- Penagihan memakai template pesan yang bisa diubah toko.
- Halaman **Hutang Piutang** terlihat dengan izin Terima kasbon atau Bayar hutang. Isinya hanya bagian yang diizinkan.
- Di **Buat kasbon** dan **Catat hutang**, nama harus dipilih dan tidak terisi sendiri.
- Pelanggan atau supplier baru bisa ditambah di isian yang sama. Nama wajib, nomor HP boleh kosong. Orang dan catatannya tersimpan sekaligus, atau tidak sama sekali.
- Nama yang sudah ada ditolak, tanpa membedakan huruf besar dan kecil. Nomor HP yang sudah ada juga ditolak, dan awalan 62 dianggap 0. Isian lain tidak hilang.
- Menambah pelanggan butuh izin Jualan. Menambah supplier butuh izin Pembelian.

## Keuangan

- Setiap uang masuk atau keluar punya tempat: tunai, bank, atau akun lain. Laci kasir bagian dari uang tunai.
- Penjualan dan pembelian masuk sendiri, jadi tidak dicatat ulang.
- Memindahkan uang dan menyesuaikan saldo tidak mengubah laba.
- Pengeluaran **belum dibayar** masuk hutang. Pemasukan belum dibayar masuk kasbon.
- Catatan tidak bisa diubah. Kalau salah, batalkan dengan alasan dan PIN, lalu catat ulang. Catatan yang sudah punya pembayaran tidak bisa dibatalkan.
- Pajak dan tambahan modal bukan untung.
- **Modal toko** = uang + nilai stok + kasbon pelanggan − hutang ke supplier.

## Laporan

| Angka | Cara hitung |
|---|---|
| Omzet | Total nota, termasuk pajak dan layanan, dikurangi retur |
| Untung | Untung bersih semua nota, dikurangi retur |
| Pendapatan penjualan (Laba Rugi) | Omzet − pajak |
| **Untung bersih toko** | Pendapatan penjualan − modal barang terjual − biaya lain yang dititipkan pelanggan + pemasukan lain − pengeluaran lain − MDR − komisi |
| Nilai stok | Jumlah stok × modal menurut metode toko |

- Penukaran poin menjadi barang dan catatan keuangan tidak dihitung sebagai penjualan.
- Laba Rugi bisa dilihat untuk semua nota, atau hanya uang yang sudah diterima.
- Persen naik turun dibandingkan dengan masa sebelumnya yang sama panjang.
- Margin = (harga jual − harga beli) ÷ harga jual. Markup = (harga jual − harga beli) ÷ harga beli.
- Semua laporan bisa disaring menurut waktu, staf, dan cara bayar.
- Menyaring menurut cara bayar menghitung seluruh nota yang memakai cara itu, termasuk yang dibayar dengan dua cara.
- Batas hari mengikuti jam perangkat, sama seperti nomor nota. Batal dan retur mengurangi hari saat dicatat, bukan hari nota asalnya.
- Banyak transaksi dihitung dari nota jual saja, termasuk yang kemudian dibatalkan dan nota pengganti barang yang ditukar. Banyak pembatalan dan retur ditulis di sampingnya.
- Masa yang masih berjalan dibandingkan sampai jam yang sama di masa sebelumnya. Persennya tidak ditulis kalau pembandingnya nol atau minus.
- Barang yang modalnya tidak diketahui tidak menambah untung. Jumlah penjualannya ditulis terpisah. Barang berharga beli Rp 0 dihitung untung penuh, dengan peringatan.
- Laporan hanya untuk pemilik dan pengelola. Kalau hitungan laci disembunyikan, nota di shift yang masih berjalan tidak dihitung bagi yang tidak boleh melihatnya, dan laporannya memberi tahu.
- Laporan Shift memakai tanggal shiftnya dibuka, dan hanya menghitung shift yang sudah ditutup.

## Shift

- Satu laci hanya dipakai satu staf dalam satu waktu. Satu staf hanya punya satu shift berjalan.
- Seharusnya di laci = uang awal + penjualan tunai + pembayaran kasbon tunai + kas masuk − kas keluar − pengembalian tunai − pembelian tunai dari laci.
- Pembayaran selain tunai tidak menambah isi laci. Untuk nota dengan dua cara bayar, hanya bagian tunainya yang dihitung, sesudah dikurangi kembalian.
- Penjualan masuk ke shift kasirnya sendiri. Kalau ia belum membuka shift, masuk ke shift yang terbuka di perangkat itu. Kalau tidak ada, notanya tetap tersimpan tanpa shift.
- Setiap gerakan uang laci tercatat: waktu, jenis, jumlah, dan saldo setelahnya.
- Shift yang sudah ditutup tidak menerima uang lagi. Nota yang selesai sesudahnya masuk ke shift lain yang terbuka, atau tersimpan tanpa shift.
- Uang awal terisi dari uang yang ditinggal shift sebelumnya di laci yang sama. Kalau yang dihitung berbeda, kedua angkanya masuk catatan aktivitas.
- Membuka shift mengikuti izin Jualan. Yang boleh menutupnya: kasirnya sendiri, pemilik, atau pengelola.
- Kas masuk dan keluar wajib berketerangan. Yang mencatatnya: staf yang uang jualannya masuk ke shift itu, pemilik, atau pengelola. Catatannya tidak dihapus; kalau salah, catat kebalikannya.
- Staf melihat shiftnya sendiri. Pemilik dan pengelola melihat semua shift.
- Tutup shift bisa mengetik jumlah atau menghitung lembar, dengan catatan. Yang disimpan hanya jumlah uangnya, bukan rincian lembarnya. Uang yang ditinggal tidak boleh melebihi isi laci, dan kalau tidak diisi, semuanya dianggap ditinggal.
- Kalau ada uang masuk atau keluar sejak hitungannya dilihat, kasir memeriksanya lagi sebelum shift ditutup.
- Selisih masuk catatan aktivitas dan menyesuaikan saldo uang tunai. Penyesuaian saldonya menyusul bersama Kas dan Bank di tahap 4.
- Hitungan bisa disembunyikan dari kasir sampai shift ditutup. Pemilik dan pengelola tetap melihatnya. Selama tersembunyi, penjualan, saldo, dan selisih tidak tampil di mana pun, dan kas keluar yang melebihi isi laci tidak ditolak karena penolakannya membocorkan isi laci.
- Setiap toko dimulai dengan satu laci dan paling sedikit punya satu. Laci yang sedang dipakai tidak bisa dihapus.
- Rekap shift bisa dicetak dan diunduh.
- Buka dan tutup shift tidak butuh internet. Belum buka shift hanya menampilkan pengingat, yang bisa ditutup atau dimatikan.

## Absensi

- Hanya untuk staf. Absen masuk dan pulang, dengan foto dan lokasi kalau dinyalakan.
- Absen masuk paling cepat 30 menit sebelum jam kerja.
- Tidak absen pulang sampai 24 jam setelah jam masuk tercatat sebagai "Tidak absen pulang".
- Telat dihitung kalau melewati toleransi (bawaan 10 menit).
- Absen di luar area toko: **[?]**.
- Izin, sakit, cuti, dan tidak hadir dicatat terpisah. Perbaikan jam menyimpan jam lamanya.
- Belum absen tidak menghalangi jualan.

## Promosi, poin, komisi

### Promosi

- **Syarat:** belanja minimal, ditambah paling banyak dua syarat barang atau kategori dengan jumlah minimum. Dua syarat dihubungkan dengan **dan** atau **atau**. Jumlahnya dihitung dari seluruh isi nota, dalam satuan terkecil. Dengan **atau**, diskon hanya mengenai barang yang syaratnya terpenuhi.
- **Pelanggan:** semua, atau satu tipe pelanggan.
- **Waktu:** tanggal mulai dan selesai, hari tertentu, dan jam tertentu. Jam mulai ikut berlaku, jam selesai tidak: 15.00 sampai 18.00 berakhir tepat pukul 18.00. Jam boleh melewati tengah malam.
- Belanja minimal, syarat barang, pelanggan, dan waktu harus terpenuhi semua.
- **Hadiah:** barang dengan jumlah dan harga khusus (boleh Rp 0), atau diskon persen atau rupiah. Diskon mengenai barang syaratnya. Kalau syaratnya hanya belanja minimal, diskonnya menjadi diskon nota.
- Belanja minimal dihitung dari subtotal setelah diskon baris, termasuk tambahan.
- Barang bernomor seri dan varian tidak ikut promosi barang.
- Hadiah bisa berlaku sekali per nota atau setiap kelipatan syaratnya.
- Barang hadiah mengurangi stok dan tercatat sebagai baris promosi.
- Kasir melihat promosi yang memenuhi syarat dan bisa mematikannya untuk nota itu.
- Promosi diperiksa ulang setiap keranjang berubah.

### Poin

- Hanya kalau pelanggan dipilih dan notanya lunas.
- **Dari belanja:** nota yang mencapai minimal memberi sejumlah poin, sekali atau setiap kelipatan. Dasarnya subtotal − diskon nota, tanpa layanan, pajak, biaya lain, dan pembulatan.
- **Dari barang:** poin barang × jumlah. Tidak berlaku untuk barang hadiah.
- **Ditukar potongan:** sejumlah poin menjadi diskon nota persen atau rupiah. Potongan rupiah bisa beberapa kali tukar dalam satu nota, persen hanya sekali. Potongan tidak melebihi subtotal.
- **Ditukar barang:** dicatat sebagai penukaran, stok berkurang, dan tidak masuk omzet.
- Poin awal dan perbaikan poin bisa diisi manual oleh staf berizin. Semua perubahan tercatat.

### Komisi

- Satu nota diberikan ke satu staf yang melayani, dipilih kasir di layar bayar. Kalau tidak dipilih, komisinya untuk pembuat nota.
- Persen dari subtotal, sebelum atau sesudah diskon nota, atau rupiah tetap per nota.
- Mengurangi untung bersih. Mengubah isi nota sebelum dibayar mengosongkan pilihan komisi.

## Toko online

Status: Baru → Diproses → Dikirim (kalau diantar) → Selesai. Bisa Ditolak atau Dibatalkan.

- Harga dikunci saat pembeli memesan.
- Nota dibuat dan stok berkurang **saat uang diterima**. Sebelum itu, barangnya ditandai sedang dipesan.
- Stok yang kurang memberi peringatan, tetapi toko tetap boleh menerima.
- Ongkos ke kurir dicatat sebagai pengeluaran.
- QR meja: pembeli memesan dari meja, lalu dibayar di kasir. Menolak atau memisah pesanan mematikan QR itu.
- Toko bisa memilih: hanya katalog, katalog dan pesanan, atau mati.

## Cabang

- Daftar barang dan harga sama di semua toko. Stok, kasir, dan laci sendiri-sendiri.
- Saat stok dikirim, stok toko asal langsung berkurang. Stok toko tujuan bertambah setelah dihitung dan diterima.
- Jumlah diterima tidak boleh melebihi yang dikirim. Kekurangannya tercatat.
- Kiriman yang belum diterima bisa dibatalkan, dan stoknya kembali.
- Lapisan modal ikut berpindah bersama stoknya.

## Data yang perlu diperiksa

Perubahan yang ditolak server dikumpulkan di satu daftar. Nota tidak pernah ditolak. Kalau hitungannya berbeda, notanya diterima dan ditandai.

Hanya pemilik yang menyelesaikannya. Staf bisa membuka daftar ini dengan PIN pemilik, lalu terkunci lagi setelah pindah halaman.

| Masalah | Pilihan |
|---|---|
| Dua barang berkode sama | Gabungkan, isi kode baru, atau simpan tanpa kode |
| Perubahan tanpa izin | Pakai perubahan itu, atau kembalikan seperti semula |
| Barang sudah dihapus di perangkat lain | Pakai lagi, atau biarkan terhapus |
| Hitungan nota berbeda | Tandai sudah diperiksa |

**Menggabungkan barang:** stok dan lapisan modalnya dijumlahkan, dan pemilik memilih harga yang dipakai. Nota lama tidak berubah. Barang yang sudah digabung tidak bisa dipisah lagi, jadi akibatnya dijelaskan dulu.

## Hak akses

Ada 21 izin utama. Izin utama membuka halaman. Izin rinci mengatur tindakan di dalamnya.

| Kelompok | Izin utama | Izin rinci |
|---|---|---|
| Kasir | Jualan | Ganti pajak, tukar poin, komisi, tambah biaya, tambah barang di luar daftar, wajib pilih pelanggan, tipe harga terkunci ke tipe pelanggan |
| | Beri diskon, Ubah harga saat jualan, Batalkan nota, Retur barang, Terima kasbon | Batas diskon tanpa PIN, jual di bawah modal, ubah pembayaran kasbon |
| Pesanan | (ikut Jualan) | Buat, ubah, hapus, dan bayar pesanan |
| Barang | Lihat stok, Ubah stok, Stok opname, Tambah dan ubah barang, Hapus barang | |
| Pembelian | Pembelian, Bayar hutang | Ubah, hapus, dan teruskan draf; retur pembelian |
| Pelanggan | (ikut Jualan) | Lihat, tambah, dan ubah poin |
| Laporan | Lihat laporan, Lihat harga beli dan laba, Unduh laporan | Lihat omzet, lihat jumlah nota, batas laporan dalam hari ke belakang, lihat nota kasir lain, bagikan laporan |
| Keuangan | Keuangan, Batalkan catatan keuangan | |
| Pengaturan | Promosi dan poin (termasuk diskon dan komisi), Ubah pengaturan toko, Atur printer dan struk | |

- **Hanya pemilik:** staf dan hak akses, metode modal, memecah satuan, dan plugin.
- Tanpa izin **Lihat harga beli dan laba**, modal dan untung tidak tampil di mana pun, kecuali di Pembelian.
- Halaman terkunci bisa dibuka sekali dengan PIN pemilik. Pembukaannya tercatat, lalu terkunci lagi setelah pindah halaman.
- Staf yang dinonaktifkan tidak bisa masuk, tetapi catatannya tetap ada.
- Server memeriksa ulang semua izin. Menyembunyikan tombol saja tidak cukup.

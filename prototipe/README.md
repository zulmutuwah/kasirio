# Prototipe Kasirio

Salinan dari kanvas "Desain ulang Kasirio". Mulai versi 6, layar memecah satuan dan semua tambahan sesudahnya ada di kanvas kedua, "Kasirio: kelontong, grosir, dan apotek" (dulu "Kasirio: pecah satuan barang"). Ini acuan tampilan dan alur. Hitungannya mengikuti [ATURAN-BISNIS.md](../docs/ATURAN-BISNIS.md).

| Versi | Diambil | Tempat | Isi |
|---|---|---|---|
| **12, berlaku** | 28 Des 2026, setelah menu Hutang Piutang dan PIN tanpa akun disetujui | [`versi-12/`](versi-12), lalu `versi-11/`, `versi-10/`, `versi-9/`, `versi-8/`, `versi-7/`, `versi-6/`, `versi-5/`, `versi-4/`, `versi-3/`, dan `versi-2/` | 20 papan baru, 4 berkas utama yang berubah (aplikasi Kasir dan layar awal), dan `canvas-pecah-satuan.json` yang terbaru |
| 11 | 26 Des 2026, setelah pendaftaran dengan Google dan email disetujui | [`versi-11/`](versi-11) | 38 papan layar awal yang baru atau berubah, 2 berkas utama layar awal yang berubah, dan `canvas-pecah-satuan.json` |
| 10 | 26 Des 2026, setelah metode modal, promosi dua barang, dan pelengkap lain disetujui | [`versi-10/`](versi-10) | 32 papan baru, 4 berkas utama yang berubah (aplikasi Kasir dan Back Office), dan `canvas-pecah-satuan.json` |
| 9 | 26 Des 2026, setelah kebutuhan kelontong, grosir, dan apotek disetujui | [`versi-9/`](versi-9) | 90 papan baru, 4 berkas utama yang berubah (aplikasi Kasir dan Back Office), dan `canvas-pecah-satuan.json` |
| 8 | 26 Des 2026, setelah pilihan satuan di stok dan pembelian Back Office disetujui | [`versi-8/`](versi-8) | 10 papan baru, 2 berkas utama Back Office yang berubah, dan `canvas-pecah-satuan.json` |
| 7 | 26 Des 2026, setelah memecah satuan di Back Office disetujui | [`versi-7/`](versi-7) | 14 papan baru, 2 berkas utama Back Office yang berubah, 14 papan aplikasi Kasir yang contohnya dibetulkan, dan `canvas-pecah-satuan.json` |
| 6 | 26 Des 2026, setelah layar memecah satuan disetujui | [`versi-6/`](versi-6) | 14 papan baru, 2 berkas utama aplikasi Kasir yang berubah, dan `canvas-pecah-satuan.json` |
| 5 | 26 Des 2026, setelah multi satuan di Back Office disetujui | [`versi-5/`](versi-5) | 2 berkas utama Back Office dan 2 papan yang berubah, dan `canvas.json` kanvas pertama yang terbaru |
| 4 | 26 Des 2026, setelah layar tambah barang disetujui | [`versi-4/`](versi-4) | 12 papan baru, 6 berkas utama yang berubah, dan `canvas.json` |
| 3 | 26 Des 2026, setelah layar gangguan disetujui | [`versi-3/`](versi-3) | Tambahan 42 papan dan `canvas.json` |
| 2 | 26 Des 2026, setelah layar awal disetujui | [`versi-2/`](versi-2) | Seluruh kanvas saat itu: 456 papan dan `canvas.json` |
| 1 | 26 Des 2026 | folder ini | Empat berkas utama dan `canvas.json` |

Versi 3 sampai 12 hanya menyimpan berkas yang baru atau berubah. Untuk mencari sebuah berkas, mulai dari `versi-12`, lalu `versi-11`, `versi-10`, `versi-9`, `versi-8`, `versi-7`, `versi-6`, `versi-5`, `versi-4`, `versi-3`, dan `versi-2`. Yang pertama ditemukan adalah yang berlaku, termasuk untuk `canvas.json`. Kanvas kedua punya daftar papan sendiri, yaitu `versi-12/canvas-pecah-satuan.json`.

- **Baru di versi 12:** menu Hutang Piutang, dan PIN pemilik sebelum ada akun. Setiap papan ada untuk HP (`…H…`) dan komputer (`…P…`).
  - **Hutang Piutang** (`TGHHutang`, `TGPHutang`), halaman `hutpiut`: menu baru di bawah Keuangan. Isinya jumlah piutang dan hutang, yang lewat atau dekat jatuh tempo, dan tombol Buat kasbon dan Catat hutang. Terlihat kalau punya izin Terima kasbon atau Bayar hutang.
  - **Pelanggan atau supplier baru** (`TG…KasbonBaru`, `TG…HutangBaru`) bisa ditambah langsung di isian Buat kasbon dan Catat hutang. Nama harus dipilih dulu, dan nama atau nomor HP yang sudah ada ditolak.
  - **Toko Online** pindah ke kelompok Akun dan Bantuan, di atas Pengaturan.
  - **PIN sementara, tanpa akun** (`LAHS…`, `LAPS…`), dipakai sebelum akun ada di tahap 5: `SPin`, `SUlang`, `SLupaAda`, `SLupaTanpa`, `SKasir`, dan `SProfil`. PIN dibuat tanpa akun dan tanpa kode pemulihan, dan PIN yang lupa belum bisa dibuat ulang. Kalau aplikasi terkunci dan tidak ada karyawan, tombol "Jualan sebagai kasir" membuat karyawan bernama Kasir yang hanya bisa jualan.
  - **Tahap 5** (`LAHHubungPin`, `LAPHubungPin`): toko yang sudah punya PIN mengisi PIN sebelum dihubungkan ke akun.
  - Dari layar yang terkunci, "Tambah karyawan" sekarang meminta PIN pemilik.
- **Baru di versi 11:** pendaftaran dan masuk (`LAH…` untuk HP, `LAP…` untuk layar lebar).
  - Daftar dengan Google, atau dengan email, nomor HP, dan kata sandi. Tetap bisa dilewati dengan "Nanti saja".
  - Masuk dengan Google, kata sandi, atau kode 6 angka lewat email. Kode ini juga dipakai untuk mengonfirmasi email.
  - PIN pemilik tidak muncul saat mendaftar, tetapi dibuat saat menambah karyawan pertama. Toko perlu punya akun dulu. Ini berlaku mulai tahap 5; sebelum itu pakai papan PIN sementara dari versi 12.
  - Kode pemulihan dihapus. Lupa PIN memakai kode lewat email atau kata sandi akun.
  - **Tidak berlaku lagi** di `versi-2`: papan `Kode`, `KodeBaru`, `KodeSalah`, `Pastikan`, `LupaPinTanpa`, `PertamaPin`, `Lupa`, dan `Terkirim`, untuk `LAH` dan `LAP`.
- **Baru di versi 10:** 16 papan aplikasi Kasir (`TL…`) dan 16 papan Back Office (`TO…`), untuk HP dan komputer.
  - Metode modal: rata-rata, barang lama dulu (FIFO), barang baru dulu (LIFO), dan harga beli terakhir. Harga beli tiap barang masuk terlihat dan bisa diperbaiki.
  - Promosi dengan dua barang (harus beli keduanya, atau salah satu saja), ukuran tukar poin, dan nomor urut struk yang bisa kembali ke 1.
  - Izin saat membuat nota: ganti pajak, tambah biaya, tukar poin, ganti tipe harga, jual di bawah harga beli, wajib pilih pelanggan, dan batas hari laporan.
  - Aplikasi Kasir: memilih nomor seri yang kembali saat retur, dan stok yang sudah dikurangi pesanan pelanggan.
  - Back Office: membuat jasa, dan halaman promosi.
- **Baru di versi 9:** kebutuhan toko kelontong, grosir sembako, dan apotek. Setiap papan ada untuk HP (`…H…`) dan komputer (`…P…`).
  - Kelontong (`TK…`): jual timbangan, daftar belanja, titipan, dan pilihan jenis toko.
  - Grosir (`TG…`): harga bertingkat, batas kasbon, surat jalan, dan faktur.
  - Apotek (`TA…`): resep, tanggal kedaluwarsa, etiket, dan racikan.
  - Pelengkap (`TL…`): nomor seri dan garansi, pesanan dengan uang muka, bahan baku, promo hari dan jam, pilihan staf yang melayani, izin rinci, potongan bank di Laba Rugi, dan rekap obat.
  - Back Office (`TO…`): kedaluwarsa, daftar belanja, surat jalan, resep, titipan, varian, paket, rekap obat, dan izin rinci.
- **Baru di versi 8:** memilih satuan di Ubah stok dan Catat pembelian Back Office, 5 papan untuk HP (`PBHS…`) dan 5 untuk komputer (`PBPS…`). Barang juga bisa dicari dengan kode satuannya. Aplikasi Kasir tidak berubah.
- **Baru di versi 7:** memecah satuan barang dari Back Office, 7 papan untuk HP (`PBH…`) dan 7 untuk komputer (`PBP…`). Kiriman antar toko yang masih di jalan ikut dikali isi. Di 14 papan `PSH…` dan `PSP…`, barang contoh yang namanya kembar diganti supaya barangnya bisa disimpan ulang. Berkas utama aplikasi Kasir tidak berubah.
- **Baru di versi 6:** memecah satuan barang yang sudah tersimpan, misalnya Kotak menjadi Strip, 7 papan untuk HP (`PSH…`) dan 7 untuk komputer (`PSP…`). Harga tipe pelanggan yang diatur sendiri sekarang dikali isi untuk satuan besar, sesuai [ATURAN-BISNIS.md](../docs/ATURAN-BISNIS.md). Back Office tidak berubah.
- **Baru di versi 5:** multi satuan di form barang Back Office, papan `BOPForm` dan `BOHForm`. Daftar barang dan stok menampilkan rincian per satuan. Aplikasi Kasir tidak berubah.
- **Baru di versi 4:** layar tambah barang dan multi satuan, 6 untuk HP dan 6 untuk komputer. Isian dengan banyak pilihan memakai dropdown di aplikasi Kasir, layar awal, dan Back Office.
- **Baru di versi 3:** layar gangguan, 21 untuk HP dan 21 untuk layar lebar.
- **Baru di versi 2:** layar awal, 37 untuk HP dan 37 untuk layar lebar.

## Berkas utama

Delapan berkas memuat seluruh alur. Aplikasi Kasir dan layar awal ada di `versi-12`, Back Office di `versi-10`, dan layar gangguan di `versi-3`:

| Berkas | Isi |
|---|---|
| `PCKasir.dc.html`, `HPKasir.dc.html` | Aplikasi Kasir, komputer dan HP |
| `BOPDasbor.dc.html`, `BOHDasbor.dc.html` | Back Office, komputer dan HP |
| `LAPPembuka.dc.html`, `LAHPembuka.dc.html` | Layar awal, layar lebar dan HP: akun, toko, karyawan, PIN, dan cadangan |
| `LGPPrinter.dc.html`, `LGHPrinter.dc.html` | Layar gangguan, layar lebar dan HP: printer, cetak ulang, data yang ditolak server, penyimpanan, dan versi baru |

Hampir semua berkas lain hanya memanggil salah satu dari delapan itu dengan keadaan awal yang berbeda. `canvas.json` memuat judul, urutan, dan halaman setiap papan. Papan di halaman "Versi pertama" dan "Sesudah checkout" adalah rancangan lama, bukan acuan.

## Cara memakai

- **Mencoba:** buka kanvas aslinya. Kedua kanvas privat, jadi hanya pemilik yang bisa membukanya. Di kanvas pertama, Back Office sudah versi 8, tetapi aplikasi Kasir dan layar awal masih versi 4; yang terbaru ada di kanvas kedua. Papan `PSHRincian` bernama `Main` di kanvas kedua. Berkas di folder ini tidak bisa dijalankan sendiri, karena membutuhkan `support.js` milik kanvas.
- **Memeriksa layar:** cari kode halaman dari [PETA-LAYAR.md](../docs/PETA-LAYAR.md) di dalam berkas utama.

## Aturan

- Jangan mengubah berkas di folder ini. Kalau desain berubah, simpan sebagai versi baru dan catat di [KEPUTUSAN.md](../docs/KEPUTUSAN.md).
- Jangan menyalin kodenya ke aplikasi. Semua layar memakai data contoh, dan cetak, kirim, email, serta internetnya hanya simulasi.
- Kotak bergaris putus-putus "Catatan prototipe" hanya alat bantu mencoba. Jangan dibuat di aplikasi.
- Nama, nomor, harga, dan alamat di dalamnya adalah contoh.

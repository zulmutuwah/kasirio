# Prototipe Kasirio

Salinan dari kanvas "Desain ulang Kasirio". Mulai versi 6, layar memecah satuan ada di kanvas kedua, "Kasirio: pecah satuan barang". Ini acuan tampilan dan alur. Hitungannya mengikuti [ATURAN-BISNIS.md](../docs/ATURAN-BISNIS.md).

| Versi | Diambil | Tempat | Isi |
|---|---|---|---|
| **6, berlaku** | 26 Des 2026, setelah layar memecah satuan disetujui | [`versi-6/`](versi-6), lalu `versi-5/`, `versi-4/`, `versi-3/`, dan `versi-2/` | 14 papan baru, 2 berkas utama aplikasi Kasir yang berubah, dan `canvas-pecah-satuan.json` |
| 5 | 26 Des 2026, setelah multi satuan di Back Office disetujui | [`versi-5/`](versi-5) | 2 berkas utama Back Office dan 2 papan yang berubah, dan `canvas.json` kanvas pertama yang terbaru |
| 4 | 26 Des 2026, setelah layar tambah barang disetujui | [`versi-4/`](versi-4) | 12 papan baru, 6 berkas utama yang berubah, dan `canvas.json` |
| 3 | 26 Des 2026, setelah layar gangguan disetujui | [`versi-3/`](versi-3) | Tambahan 42 papan dan `canvas.json` |
| 2 | 26 Des 2026, setelah layar awal disetujui | [`versi-2/`](versi-2) | Seluruh kanvas saat itu: 456 papan dan `canvas.json` |
| 1 | 26 Des 2026 | folder ini | Empat berkas utama dan `canvas.json` |

Versi 3 sampai 6 hanya menyimpan berkas yang baru atau berubah. Untuk mencari sebuah berkas, mulai dari `versi-6`, lalu `versi-5`, `versi-4`, `versi-3`, dan `versi-2`. Yang pertama ditemukan adalah yang berlaku, termasuk untuk `canvas.json`. Kanvas kedua punya daftar papan sendiri, yaitu `versi-6/canvas-pecah-satuan.json`.

- **Baru di versi 6:** memecah satuan barang yang sudah tersimpan, misalnya Kotak menjadi Strip, 7 papan untuk HP (`PSH…`) dan 7 untuk komputer (`PSP…`). Harga tipe pelanggan yang diatur sendiri sekarang dikali isi untuk satuan besar, sesuai [ATURAN-BISNIS.md](../docs/ATURAN-BISNIS.md). Back Office tidak berubah.
- **Baru di versi 5:** multi satuan di form barang Back Office, papan `BOPForm` dan `BOHForm`. Daftar barang dan stok menampilkan rincian per satuan. Aplikasi Kasir tidak berubah.
- **Baru di versi 4:** layar tambah barang dan multi satuan, 6 untuk HP dan 6 untuk komputer. Isian dengan banyak pilihan memakai dropdown di aplikasi Kasir, layar awal, dan Back Office.
- **Baru di versi 3:** layar gangguan, 21 untuk HP dan 21 untuk layar lebar.
- **Baru di versi 2:** layar awal, 37 untuk HP dan 37 untuk layar lebar.

## Berkas utama

Delapan berkas memuat seluruh alur. Aplikasi Kasir ada di `versi-6`, Back Office di `versi-5`, layar awal di `versi-4`, dan layar gangguan di `versi-3`:

| Berkas | Isi |
|---|---|
| `PCKasir.dc.html`, `HPKasir.dc.html` | Aplikasi Kasir, komputer dan HP |
| `BOPDasbor.dc.html`, `BOHDasbor.dc.html` | Back Office, komputer dan HP |
| `LAPPembuka.dc.html`, `LAHPembuka.dc.html` | Layar awal, layar lebar dan HP: akun, toko, PIN, kode pemulihan, dan cadangan |
| `LGPPrinter.dc.html`, `LGHPrinter.dc.html` | Layar gangguan, layar lebar dan HP: printer, cetak ulang, data yang ditolak server, penyimpanan, dan versi baru |

Hampir semua berkas lain hanya memanggil salah satu dari delapan itu dengan keadaan awal yang berbeda. `canvas.json` memuat judul, urutan, dan halaman setiap papan. Papan di halaman "Versi pertama" dan "Sesudah checkout" adalah rancangan lama, bukan acuan.

## Cara memakai

- **Mencoba:** buka kanvas aslinya. Kedua kanvas privat, jadi hanya pemilik yang bisa membukanya. Aplikasi Kasir di kanvas pertama masih versi 4; yang terbaru ada di kanvas kedua. Papan `PSHRincian` bernama `Main` di kanvas kedua. Berkas di folder ini tidak bisa dijalankan sendiri, karena membutuhkan `support.js` milik kanvas.
- **Memeriksa layar:** cari kode halaman dari [PETA-LAYAR.md](../docs/PETA-LAYAR.md) di dalam berkas utama.

## Aturan

- Jangan mengubah berkas di folder ini. Kalau desain berubah, simpan sebagai versi baru dan catat di [KEPUTUSAN.md](../docs/KEPUTUSAN.md).
- Jangan menyalin kodenya ke aplikasi. Semua layar memakai data contoh, dan cetak, kirim, email, serta internetnya hanya simulasi.
- Kotak bergaris putus-putus "Catatan prototipe" hanya alat bantu mencoba. Jangan dibuat di aplikasi.
- Nama, nomor, harga, dan alamat di dalamnya adalah contoh.

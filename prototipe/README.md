# Prototipe Kasirio

Salinan dari kanvas "Desain ulang Kasirio". Ini acuan tampilan dan alur. Hitungannya mengikuti [ATURAN-BISNIS.md](../docs/ATURAN-BISNIS.md).

| Versi | Diambil | Tempat | Isi |
|---|---|---|---|
| **3, berlaku** | 26 Des 2026, setelah layar gangguan disetujui | [`versi-3/`](versi-3) dan [`versi-2/`](versi-2) | Tambahan 42 papan dan `canvas.json` terbaru |
| 2 | 26 Des 2026, setelah layar awal disetujui | [`versi-2/`](versi-2) | Seluruh kanvas saat itu: 456 papan dan `canvas.json` |
| 1 | 26 Des 2026 | folder ini | Empat berkas utama dan `canvas.json` |

Versi 3 hanya menyimpan yang baru, karena semua papan versi 2 tidak berubah. Isi lengkapnya adalah papan di `versi-2` ditambah semua berkas di `versi-3`. `canvas.json` yang dipakai adalah yang ada di `versi-3`.

- **Baru di versi 3:** layar gangguan, 21 untuk HP dan 21 untuk layar lebar.
- **Baru di versi 2:** layar awal, 37 untuk HP dan 37 untuk layar lebar.
- Berkas utama aplikasi Kasir dan Back Office belum berubah sejak versi 1.

## Berkas utama

Delapan berkas memuat seluruh alur:

| Berkas | Isi |
|---|---|
| `PCKasir.dc.html`, `HPKasir.dc.html` | Aplikasi Kasir, komputer dan HP |
| `BOPDasbor.dc.html`, `BOHDasbor.dc.html` | Back Office, komputer dan HP |
| `LAPPembuka.dc.html`, `LAHPembuka.dc.html` | Layar awal, layar lebar dan HP: akun, toko, PIN, kode pemulihan, dan cadangan |
| `LGPPrinter.dc.html`, `LGHPrinter.dc.html` (versi 3) | Layar gangguan, layar lebar dan HP: printer, cetak ulang, data yang ditolak server, penyimpanan, dan versi baru |

Hampir semua berkas lain hanya memanggil salah satu dari delapan itu dengan keadaan awal yang berbeda. `canvas.json` memuat judul, urutan, dan halaman setiap papan. Papan di halaman "Versi pertama" dan "Sesudah checkout" adalah rancangan lama, bukan acuan.

## Cara memakai

- **Mencoba:** buka kanvas aslinya. Kanvas itu privat, jadi hanya pemilik yang bisa membukanya. Berkas di folder ini tidak bisa dijalankan sendiri, karena membutuhkan `support.js` milik kanvas.
- **Memeriksa layar:** cari kode halaman dari [PETA-LAYAR.md](../docs/PETA-LAYAR.md) di dalam berkas utama.

## Aturan

- Jangan mengubah berkas di folder ini. Kalau desain berubah, simpan sebagai versi baru dan catat di [KEPUTUSAN.md](../docs/KEPUTUSAN.md).
- Jangan menyalin kodenya ke aplikasi. Semua layar memakai data contoh, dan cetak, kirim, email, serta internetnya hanya simulasi.
- Kotak bergaris putus-putus "Catatan prototipe" hanya alat bantu mencoba. Jangan dibuat di aplikasi.
- Nama, nomor, harga, dan alamat di dalamnya adalah contoh.

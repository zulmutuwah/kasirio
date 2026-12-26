# Prototipe Kasirio

Salinan dari kanvas "Desain ulang Kasirio". Ini acuan tampilan dan alur. Hitungannya mengikuti [ATURAN-BISNIS.md](../docs/ATURAN-BISNIS.md).

| Versi | Diambil | Tempat | Isi |
|---|---|---|---|
| **2, berlaku** | 26 Des 2026, setelah layar awal disetujui | [`versi-2/`](versi-2) | Seluruh kanvas: 456 papan dan `canvas.json` |
| 1 | 26 Des 2026 | folder ini | Empat berkas utama dan `canvas.json` |

Yang baru di versi 2 adalah layar awal: 37 layar untuk HP dan 37 untuk layar lebar. Berkas utama aplikasi Kasir dan Back Office sama persis dengan versi 1.

## Isi versi 2

Enam berkas memuat seluruh alur:

| Berkas | Isi |
|---|---|
| `PCKasir.dc.html`, `HPKasir.dc.html` | Aplikasi Kasir, komputer dan HP |
| `BOPDasbor.dc.html`, `BOHDasbor.dc.html` | Back Office, komputer dan HP |
| `LAPPembuka.dc.html`, `LAHPembuka.dc.html` | Layar awal, layar lebar dan HP: akun, toko, PIN, kode pemulihan, dan cadangan |

Hampir semua berkas lain hanya memanggil salah satu dari enam itu dengan keadaan awal yang berbeda. `canvas.json` memuat judul, urutan, dan halaman setiap papan. Papan di halaman "Versi pertama" dan "Sesudah checkout" adalah rancangan lama, bukan acuan.

## Cara memakai

- **Mencoba:** buka kanvas aslinya. Kanvas itu privat, jadi hanya pemilik yang bisa membukanya. Berkas di folder ini tidak bisa dijalankan sendiri, karena membutuhkan `support.js` milik kanvas.
- **Memeriksa layar:** cari kode halaman dari [PETA-LAYAR.md](../docs/PETA-LAYAR.md) di dalam berkas utama.

## Aturan

- Jangan mengubah berkas di folder ini. Kalau desain berubah, simpan sebagai versi baru dan catat di [KEPUTUSAN.md](../docs/KEPUTUSAN.md).
- Jangan menyalin kodenya ke aplikasi. Semua layar memakai data contoh, dan cetak, kirim, email, serta internetnya hanya simulasi.
- Kotak bergaris putus-putus "Catatan prototipe" hanya alat bantu mencoba. Jangan dibuat di aplikasi.
- Nama, nomor, harga, dan alamat di dalamnya adalah contoh.

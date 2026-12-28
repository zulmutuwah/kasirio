# Contoh Hitungan

Soal dan jawaban untuk menguji inti Dart dan inti TypeScript. Keduanya wajib menghasilkan jawaban yang sama persis.

| Berkas | Isi |
|---|---|
| `total_nota.json` | Total nota: diskon, layanan, pajak, biaya lain, dan pembulatan |
| `harga_baris.json` | Harga satu baris: diskon per satuan, jumlah pecahan, dan jual menurut nominal |
| `harga_jual.json` | Harga jual dari persen untung, dan persen untung dari harga jual |
| `modal.json` | Lapisan stok untuk empat metode modal: masuk, keluar, stok minus, kembali, dan harga beli yang diperbaiki |
| `pembayaran.json` | Kembalian, bagi dua cara bayar, MDR, kasbon, dan pembayaran yang ditolak |
| `uang_cepat.json` | Pilihan cepat uang yang diserahkan pembeli |
| `untung.json` | Untung baris, untung nota, dan untung bersih |
| `retur.json` | Retur bertahap dan pembatalan nota |
| `uang_retur.json` | Kasbon yang berkurang dan uang yang kembali lewat tiap cara bayar |
| `batas_staf.json` | Batas diskon staf dan batas harga modal |
| `pesanan.json` | Pisah nota dan gabung pesanan |
| `shift.json` | Isi laci, selisih, dan hitung lembar |
| `nomor_urut.json` | Nomor urut struk: harian, mingguan, bulanan, tahunan, dan tidak pernah |
| `laporan.json` | Untung dan penjualan tanpa modal di laporan, persen naik turun, dan masa pembandingnya |

## Cara menulis soal

- Uang ditulis sebagai rupiah bulat.
- Jumlah barang ditulis per seribu: 0,333 kg = `333`, 2 pcs = `2000`.
- Modal ditulis `[lapisan, jumlah, nilai]`. Nilainya untuk semua jumlah itu, bukan per satuan. Lapisan `null` berarti terjual saat stok minus.
- Persen ditulis perseratus persen: 11% = `1100`, 0,7% = `70`.
- Masukan yang tidak dipakai tidak perlu ditulis.
- Jawaban dihitung dari aturan di [ATURAN-BISNIS.md](../../docs/ATURAN-BISNIS.md), bukan disalin dari hasil kode.

Aturan hitungan baru dimulai dengan menambah soalnya di sini. Di TypeScript, perkalian rupiah besar dengan persen, jumlah, atau rupiah lain perlu `BigInt` supaya tidak kehilangan ketelitian.

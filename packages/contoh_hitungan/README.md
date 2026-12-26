# Contoh Hitungan

Soal dan jawaban untuk menguji inti Dart dan inti TypeScript. Keduanya wajib menghasilkan jawaban yang sama persis.

| Berkas | Isi |
|---|---|
| `total_nota.json` | Total nota: diskon, layanan, pajak, biaya lain, dan pembulatan |

## Cara menulis soal

- Uang ditulis sebagai rupiah bulat.
- Persen ditulis perseratus persen: 11% = `1100`, 0,7% = `70`.
- Masukan yang tidak dipakai tidak perlu ditulis.
- Jawaban dihitung dari aturan di [ATURAN-BISNIS.md](../../docs/ATURAN-BISNIS.md), bukan disalin dari hasil kode.

Aturan hitungan baru dimulai dengan menambah soalnya di sini. Di TypeScript, perkalian rupiah besar dengan persen perlu `BigInt` supaya tidak kehilangan ketelitian.

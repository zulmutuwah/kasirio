---
name: kasirio-layar
description: Pakai saat membuat atau mengubah layar, dialog, tombol, atau teks di aplikasi Kasir dan Back Office Kasirio.
---

# Layar Kasirio

1. Cari kode layarnya di `docs/PETA-LAYAR.md`, lalu buka layar itu di prototipe. Kalau tidak ada, minta persetujuan sebelum membuatnya.
2. Tampilan dan bahasa mengikuti prototipe dan `docs/DESAIN.md`. Angka dan aturannya mengikuti `docs/ATURAN-BISNIS.md`.
3. Jangan menyalin kode prototipe.
4. Di aplikasi Kasir, pakai komponen di `apps/kasir/lib/tampilan`. Warna dan gaya huruf diambil dari `Warna` dan `Huruf`, bukan ditulis langsung di layar.
5. Uang ditulis dengan `tulisRupiah` dari `inti_dart`.

## Wajib di setiap layar

- keadaan kosong, memuat, gagal, dan tanpa internet
- izin: tombol yang tidak boleh dipakai disembunyikan, dan tindakannya tetap diperiksa
- modal dan untung disembunyikan tanpa izin **Lihat harga beli dan laba**
- lebar 360 px tanpa geser ke samping, dan area sentuh minimal 44 px
- teks memakai kata di tabel Bahasa di DESAIN.md

## Layar kasir

- Tidak ada pesan yang mengunci jualan. Internet, shift, dan absensi hanya boleh memberi pengingat.
- Tindakan yang butuh persetujuan membuka PIN pemilik, bukan menolak begitu saja.
- Bayar tunai paling banyak 3 ketukan setelah barang masuk keranjang.

## Sebelum PR

Sertakan tangkapan layar di lebar 360 px dan layar lebar, dengan data karangan. Contoh cara membuatnya ada di `apps/kasir/tool/tangkapan_test.dart`.

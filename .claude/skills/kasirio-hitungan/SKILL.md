---
name: kasirio-hitungan
description: Pakai saat membuat atau mengubah hitungan uang dan stok di Kasirio, termasuk harga, diskon, pajak, layanan, pembulatan, modal, untung, MDR, kasbon, retur, pembelian, shift, promosi, poin, komisi, dan angka laporan.
---

# Hitungan Kasirio

Sumber aturan: `docs/ATURAN-BISNIS.md`. Hitungan di prototipe bukan acuan.

## Urutan kerja

1. Temukan aturannya. Kalau tidak tertulis, tanyakan pemilik dan tulis jawabannya di dokumen lebih dulu.
2. Tambah contoh soal di `packages/contoh_hitungan`: keadaan biasa, nol, batas, dan pecahan.
3. Tulis fungsi murni di `packages/inti_dart`. Sejak inti TypeScript ada, tulis juga di `packages/inti_ts` dalam PR yang sama.
4. Layar memanggil fungsi itu. Jangan menghitung uang di layar, database, atau laporan.

## Urutan total nota

subtotal → diskon nota → layanan → pajak (termasuk layanan) → biaya lain → pembulatan ke atas

## Yang sering salah

- Diskon baris dihitung per satuan, bukan per baris.
- Promosi menggantikan diskon baris, tidak ditambahkan.
- Diskon nota hanya satu: pilihan kasir, promosi, atau poin.
- Pajak dan biaya lain bukan untung. Layanan dan pembulatan termasuk untung.
- MDR dan komisi mengurangi untung, bukan total.
- Modal diambil saat nota selesai dan disimpan di nota. Laporan lama tidak dihitung ulang dari harga beli sekarang.
- Pajak dan biaya pembelian tidak masuk harga beli.
- Jumlah semua retur harus sama persis dengan total nota tanpa biaya lain.
- Poin tidak diberikan untuk kasbon.
- Bagian kembalian tidak masuk uang laci.

## Contoh soal wajib

- contoh total di ATURAN-BISNIS.md
- pembulatan saat total sudah pas
- satu baris yang memakai tiga lapisan stok, untuk keempat metode modal
- retur tiga kali sampai habis dari nota berdiskon, berpajak, dan berpembulatan
- jual 0,333 kg
- dua cara bayar dengan MDR di salah satunya
- pisah nota, lalu bandingkan jumlah barang dan stoknya dengan pesanan asal

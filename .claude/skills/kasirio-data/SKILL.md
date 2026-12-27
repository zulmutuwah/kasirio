---
name: kasirio-data
description: Pakai saat menambah atau mengubah tabel, kolom, penyimpanan di perangkat, migrasi, database server, atau pengiriman data antar perangkat di Kasirio.
---

# Data Kasirio

Sumber: `docs/MODEL-DATA.md` dan bagian Aturan offline di `docs/ARSITEKTUR.md`.

## Aturan

- ID dibuat di perangkat (UUID v7). Jangan memakai waktu, nomor urut, nama, atau email sebagai rujukan.
- Tabel bertanda **T** hanya ditambah. Koreksi ditulis sebagai baris baru.
- Stok, kasbon, hutang, saldo, poin, dan isi laci dihitung dari catatannya. Angka salinan harus bisa dihitung ulang.
- Rincian disimpan di tabel dan kolom, bukan sebagai teks JSON di satu kolom.
- Nota, stok, kasbon, poin, dan uang laci disimpan dalam satu transaksi database.
- Setiap tabel punya `usaha_id`. Data milik toko juga punya `toko_id`.
- Query memakai parameter. Jangan menyambung teks menjadi SQL.
- Token dikirim lewat header, tidak pernah lewat alamat.

## Mengubah tabel

1. Perbarui MODEL-DATA.md.
2. Tulis migrasi untuk data lama, dan uji dengan data dari versi sebelumnya.
3. Jangan menjalankan migrasi di database sungguhan tanpa persetujuan pemilik.
4. Uji butir terkait di bagian "Yang harus selalu benar".

## Tabel di aplikasi Kasir

- Tabel ada di `apps/kasir/lib/data/tabel`, dan baca tulisnya di `lib/data/simpanan`. Layar tidak membuka database langsung.
- Setiap perubahan dan catatan aktivitasnya disimpan dalam satu transaksi.
- Pilihan disimpan sebagai kode (`Berkode`). Kode yang sudah dipakai tidak boleh diganti.
- Setelah tabel berubah, jalankan `dart run build_runner build` dan `dart run drift_dev schema dump lib/data/data_kasirio.dart drift_schemas/`, lalu simpan hasilnya di commit yang sama. GitHub menolak PR yang hasilnya tidak cocok.
- Sesudah itu jalankan juga `dart run drift_dev schema steps drift_schemas/ lib/data/migrasi/versi_tabel.dart`. `test/data/migrasi_test.dart` gagal kalau langkah ini terlewat.
- Setelah aplikasi dibagikan, setiap perubahan tabel menaikkan `schemaVersion` dan membawa migrasi di `lib/data/migrasi`. `drift_schemas` versi lama tidak diubah.
- Penjaga data ada di `lib/data/tabel/aturan.drift`. Tabel **T** yang baru wajib ditambahkan ke sana.
- Nota disimpan setelah baris, modal, bayar, dan biayanya, dalam satu transaksi.
- Memantau beberapa tabel sekaligus memakai `setiapBerubah` di `simpanan/umum.dart`. Jangan menulis `customSelect` yang SQL-nya sama untuk tabel yang berbeda: Drift menganggapnya satu pantauan, dan layarnya tidak ikut berubah.
- Isi `transaction` bisa dijalankan lebih dari sekali kalau penyimpanan penuh. Jangan mencetak, mengirim, atau mengubah keadaan layar di dalamnya. Lakukan setelah transaksinya selesai.

## Pengiriman data

- Simpan di perangkat dulu, lalu masukkan ke antrean.
- Kiriman yang diulang menghasilkan keadaan yang sama.
- Uji: dua perangkat menjual barang yang sama tanpa internet, kiriman terputus di tengah, dan urutan kiriman yang tertukar.
- Data yang ditolak server tetap ada dan ditampilkan ke pemilik.

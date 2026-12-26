# Panduan Kerja Kasirio

Wajib dibaca oleh semua agen AI dan pengembang sebelum mengubah apa pun.

## Mulai di sini

1. Baca [docs/README.md](docs/README.md) dan [docs/PRODUK.md](docs/PRODUK.md).
2. Lihat tahap yang sedang berjalan di [docs/RENCANA.md](docs/RENCANA.md).
3. Lihat pekerjaan yang sedang berjalan: `git fetch origin` dan `gh pr list`.
4. Buka layar terkait di [prototipe](prototipe/README.md) dan aturannya di [docs/ATURAN-BISNIS.md](docs/ATURAN-BISNIS.md).

## Persetujuan

1. Ajukan rencana singkat sebelum mengubah kode: tujuan, yang termasuk, yang tidak termasuk, dampak ke data, dan cara mengujinya.
2. Tunggu persetujuan pemilik. Kalau ruang lingkupnya membesar, minta persetujuan lagi.
3. Akhiri permintaan review dengan: *"Apakah hasil review ini disetujui atau ditolak/ada revisi?"*
4. Jangan menggabungkan PR, menghapus data, atau menjalankan migrasi di database sungguhan tanpa persetujuan untuk tindakan itu.

## Proyek baru

- Kasirio dibangun dari nol. **Jangan menyalin atau menulis ulang kode dari proyek lama.**
- Jangan menyalin kode prototipe ke aplikasi. Prototipe adalah acuan, bukan sumber kode.

## Git

- `main` hanya berubah lewat PR.
- Nama branch: `<jenis>/<ringkasan>`, misalnya `fitur/layar-kasir` atau `perbaikan/pembulatan`.
- Pesan commit dalam Bahasa Indonesia: `<jenis>: <ringkasan>`. Jenis: fitur, perbaikan, rapikan, uji, dokumen, perawatan.
- Jangan memakai force push atau `git reset --hard` untuk pekerjaan yang belum tersimpan.

## Repo ini publik

Jangan pernah menyimpan:

- kata sandi, kunci, token, atau berkas `.env`
- data toko, pelanggan, atau staf sungguhan, termasuk ekspor dari aplikasi lain
- email atau nomor pribadi
- nama atau hasil bedah aplikasi pesaing

## Aturan kode

- Kasir memakai Flutter. Back Office dan server diusulkan memakai TypeScript.
- Hitungan uang dan stok ditulis sebagai fungsi murni di `packages/inti_dart` dan `packages/inti_ts`. Keduanya wajib lulus soal yang sama di `packages/contoh_hitungan`.
- Uang selalu rupiah bulat.
- Nota selesai, riwayat stok, dan catatan uang hanya ditambah, tidak diubah.
- Tidak ada jalur yang menghalangi kasir berjualan.
- Izin diperiksa di aplikasi dan di server.
- Printer, kamera, dan perangkat lain diakses lewat satu lapisan.
- Paket baru disebutkan di rencana beserta alasannya.
- Teks di layar mengikuti [docs/DESAIN.md](docs/DESAIN.md#bahasa).

## Selesai berarti

- Pemeriksaan tipe, test, dan build lulus. Perintahnya ditulis di sini setelah tahap 1.
- Perubahan tampilan diperiksa di lebar 360 px dan komputer, dan tangkapan layarnya ada di PR.
- Dokumen yang terpengaruh ikut diperbarui.
- Yang belum selesai atau belum diuji ditulis apa adanya.

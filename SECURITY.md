# Keamanan

## Melaporkan celah

Jangan menulis celah keamanan di Issues, Discussions, atau PR, karena semua orang bisa membacanya.

1. Buka [Laporkan celah](https://github.com/zulmutuwah/kasirio/security/advisories/new). Butuh akun GitHub.
2. Tulis versi aplikasi, jenis perangkat, langkah untuk mengulanginya, dan akibatnya.
3. Pakai toko contoh. Jangan menyertakan data toko, pelanggan, PIN, kata sandi, atau file cadangan sungguhan.

Laporannya hanya terlihat oleh Anda dan pengelola repo. Perkembangannya ditulis di laporan yang sama. Mohon jangan mengumumkannya sebelum perbaikannya tersedia.

Kalau halaman laporannya tidak terbuka, buat Issue berisi "Ingin melaporkan celah keamanan" tanpa rinciannya, lalu tunggu petunjuk.

## Versi yang diperbaiki

Kasirio belum dirilis untuk umum. Perbaikan hanya dibuat untuk versi terbaru.

## Yang perlu diketahui

- Data toko disimpan di perangkat dan tidak dikirim ke server.
- PIN dan kode pemulihan disimpan sebagai hash.
- File cadangan bisa dibaca siapa pun yang memilikinya, kecuali dikunci dengan kata sandi.
- Data di HP tidak dikunci dengan sandi tersendiri. Pakai kunci layar HP.

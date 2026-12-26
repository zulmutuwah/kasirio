# Keputusan dan Pertanyaan

## Sudah diputuskan

| Tanggal | Keputusan |
|---|---|
| 26 Des 2026 | Kasirio dibangun ulang dari nol. Tidak ada kode proyek lama yang disalin atau ditulis ulang. |
| 26 Des 2026 | Prototipe menjadi acuan utama. Semua dokumen lama diganti. |
| 26 Des 2026 | Proyek baru memakai folder dan repo baru dengan riwayat bersih. |
| 26 Des 2026 | Aplikasi Kasir dibangun dengan Flutter. Back Office dan server tetap terpisah, jadi hitungan ditulis dan diuji dua kali. |
| 26 Des 2026 | Browser hanya melayani Back Office. Untuk saat ini tidak ada Kasir versi browser. |
| 26 Des 2026 | Membuat akun ditawarkan di awal, tetapi boleh dilewati dengan "Nanti saja". |
| 26 Des 2026 | Pemilik masuk dengan email dan kata sandi. |

Isi [PRODUK.md](PRODUK.md) dan [ATURAN-BISNIS.md](ATURAN-BISNIS.md) mengikuti prototipe. Bagian yang masih usulan di [ARSITEKTUR.md](ARSITEKTUR.md) dan isi [RENCANA.md](RENCANA.md) menunggu persetujuan pemilik.

## Perlu dijawab sebelum tahap 1

| Pertanyaan | Saran |
|---|---|
| Kasir dibuat untuk perangkat apa dulu? Flutter bisa untuk Android, Windows, dan iPhone, tetapi tiap tambahan perlu diuji sendiri | Android dulu, lalu Windows |
| Bagaimana kalau pemilik lupa PIN dan belum punya akun? Di prototipe, PIN dibuat ulang dengan masuk ke akun | Beri kode pemulihan saat PIN dibuat, untuk disimpan pemilik |

## Perlu dijawab sebelum tahap 3

| Pertanyaan | Saran |
|---|---|
| Modal barang memakai harga beli terakhir atau rata-rata? Prototipe memakai harga terakhir, sehingga nilai stok lama ikut berubah saat harga naik | Rata-rata, supaya untung dan nilai stok lebih tepat |
| Tanggal kedaluwarsa dicatat per barang datang? Di prototipe baru menjadi alasan stok berkurang dan retur | Ya, kalau toko obat menjadi pemakai pertama |

## Perlu dijawab sebelum tahap 5

| Pertanyaan | Saran |
|---|---|
| Bahasa untuk server dan Back Office? | TypeScript, karena keduanya bisa memakai satu hitungan |

## Bisa dijawab belakangan

| Pertanyaan | Tahap |
|---|---|
| Ambil seluruh riwayat nota dari aplikasi lama, atau hanya barang, pelanggan, dan saldo? | 3 |
| Alamat toko online untuk pembeli | 6 |
| Penyedia WhatsApp otomatis dan PPOB, beserta biayanya | 6 |
| Harga berbeda per cabang? Di prototipe semua cabang memakai harga yang sama | 6 |
| Lisensi repo publik. Tanpa berkas lisensi, orang lain tidak diberi izin memakai isinya | Sebelum promosi |

## Belum ada di prototipe

Layar ini perlu digambar sebelum dibuat:

- daftar akun, masuk, lupa kata sandi, dan menghubungkan perangkat
- toko baru yang masih kosong dan panduan langkah pertama
- printer gagal, kertas habis, dan cetak ulang
- data yang ditolak server
- penyimpanan perangkat hampir penuh
- versi baru tersedia

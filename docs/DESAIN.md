# Desain dan Merek

Acuan tampilan adalah [prototipe](../prototipe/README.md). Dokumen ini mencatat aturan yang berlaku di semua layar.

## Warna

| Peran | Warna |
|---|---|
| Utama | Biru `#2563EB`, ditekan `#1D4ED8` |
| Tombol sekunder dan menu aktif | Latar `#DBEAFE`, tulisan `#1D4ED8` |
| Pilihan aktif (kategori, cara bayar) | Navy `#0F172A`, tulisan putih |
| Berhasil dan tersambung | Teks `#047857`, latar atau ikon `#10B981` |
| Peringatan | `#B45309` |
| Bahaya | Teks `#B91C1C`, latar `#FEE2E2` |
| Teks utama dan kedua | `#0F172A` dan `#475569` |
| Garis | `#E2E8F0`, garis kontrol `#CBD5E1` |

- Biru penuh hanya untuk tindakan utama di layar itu.
- Hijau hanya untuk status, kecuali segitiga di logo.
- Status selalu disertai kata atau ikon, tidak hanya warna.
- Kontras teks minimal 4,5 : 1.

## Huruf dan ukuran

- **Plus Jakarta Sans**, disimpan di dalam aplikasi supaya tampil tanpa internet.
- Teks paling kecil 12 px.
- Tombol dan area sentuh minimal 44 px.
- Angka uang memakai angka yang sama lebar, supaya kolomnya rata.
- Tinggi tombol 48 px dan tombol angka PIN 56 px. Sudut membulat 8 px untuk tombol dan isian, 10 px untuk kartu.
- Lebar 360 px harus bisa dipakai tanpa geser ke samping.

## Pola layar

- **Menu samping** tersembunyi dan muncul lewat ikon garis tiga. Isinya: profil, Update Data Terakhir, Transaksi (Kasir) sebagai tombol biru penuh, tiga kelompok yang bisa dibuka tutup, dan nomor versi.
- **Angka peringatan** pindah ke judul kelompok saat kelompoknya ditutup.
- **Tombol kembali** membawa pengguna ke halaman asalnya.
- **HP:** satu kolom dengan tombol utama di bawah. **Layar lebar:** daftar barang dan pesanan berdampingan.
- **Lebar isi:** sampai 760 px memakai susunan HP. Layar satu tugas seperti masuk dan PIN paling lebar 420 px.
- **Judul di HP** satu baris, dengan status tersambung di bawahnya.
- **Ikon di atas pencarian** pada layar Kasir hanya ikon. Setiap ikon tetap punya nama untuk pembaca layar.
- **Pilihan tampilan barang** (kotak bergambar atau daftar) ada di Pengaturan, bukan di layar Kasir.
- **Dialog di HP** muncul dari bawah layar. Di layar lebar muncul di tengah.
- **Pesan salah** muncul di dekat isiannya dan memberi tahu cara memperbaikinya. Isian lain tidak dikosongkan.
- **Isian dengan banyak pilihan** memakai dropdown: kalau pilihannya lebih dari 4, atau daftarnya bisa bertambah seperti kategori, pelanggan, barang, dan pemasok. Lebih dari 8 pilihan diberi kolom cari. Pilihan yang sedikit tetap berupa tombol. Aturan ini tidak berlaku untuk tombol saring di atas daftar.
- **Isian yang menentukan isian lain**, misalnya Jenis barang, diletakkan paling atas. Isian yang tidak berlaku disembunyikan. Kalau pilihannya diganti dan ada isian yang akan hilang, tanyakan dulu.
- **Isian yang jarang dipakai** disimpan di balik tombol "Isian lain".
- **Layar yang boleh dilewati** selalu punya tombol "Nanti saja" yang jelas terlihat.
- **Pita pengingat** muncul di atas layar Kasir, satu saja pada satu waktu, dengan satu tindakan dan tombol tutup. Pita tidak menutupi daftar barang atau tombol Bayar. Urutannya: penyimpanan hampir habis, struk belum tercetak, shift belum dibuka, cadangan, lalu penyimpanan hampir penuh.
- **Gangguan setelah bayar**, misalnya struk gagal tercetak, muncul di bawah tombol "Transaksi baru". Kasir tidak perlu menyelesaikannya dulu.
- **Pesan gangguan** menyebut apa yang tetap aman, misalnya "notanya sudah tersimpan", lalu langkah berikutnya.
- **Total dan kembalian** adalah angka terbesar di layar bayar dan layar selesai.
- Tindakan yang bisa dibatalkan menyediakan **Urungkan**.
- Kabar singkat tidak menutupi total atau tombol utama: di atas bilah bawah di HP, dan di kiri bawah di layar lebar.
- Tindakan yang tidak bisa dibatalkan menjelaskan akibatnya lebih dulu.
- Tidak memakai gradasi, bayangan berwarna, ikon kilau, atau emoji sebagai hiasan.

## Bahasa

| Pakai | Jangan |
|---|---|
| Barang | Produk, item, SKU |
| Kode | SKU, PLU |
| Nota | Invoice, bill |
| Untung | Profit, margin |
| Batalkan nota | Void |
| Rincian | Detail |
| Update data, kirim data | Sync, sinkron, outbox |

- Kalimat pendek yang memberi tahu langkah berikutnya: "Uangnya kurang. Centang Hutang kalau dibayar sebagian."
- Nama laporan "Laba Rugi" tetap dipakai.
- Nama aplikasi pesaing tidak pernah muncul di aplikasi, struk, dokumen, atau materi promosi.
- Data contoh memakai nama dan nomor karangan.

## Logo

Berkas ada di [`merek/logo`](../merek/logo). SVG adalah sumber utama.

| Berkas | Dipakai untuk |
|---|---|
| `logo-horizontal.svg` | Pilihan pertama |
| `logo-horizontal-tagline.svg` | Spanduk dan sampul, tinggi minimal 64 px |
| `logo-vertikal.svg` | Ruang sempit |
| `simbol.svg` | Tempat yang sudah menyebut nama Kasirio |
| `ikon-aplikasi.svg`, `ikon-maskable.svg`, `favicon.svg` | Ikon aplikasi dan browser |

Akhiran `-latar-gelap` untuk latar gelap, `-putih` untuk latar berwarna, dan `-satu-warna` untuk cetak satu tinta. Beri ruang kosong minimal ¼ tinggi simbol. Jangan ditarik, dimiringkan, diberi bayangan, atau diganti warnanya.

Penulisan nama: **Kasirio**, bukan "KASIRIO" atau "Kasir.io".

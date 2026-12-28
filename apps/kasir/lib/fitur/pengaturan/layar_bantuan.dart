import 'package:material_ui/material_ui.dart';

import '../../tampilan/tampilan.dart';

/// Hanya menjelaskan yang sudah ada di aplikasi.
const _tanyaJawab = [
  (
    'Apakah Kasirio butuh internet?',
    'Tidak. Semuanya disimpan di perangkat ini dan bisa dipakai tanpa '
        'internet.',
  ),
  (
    'Bagaimana cara ganti kasir?',
    'Ketuk nama Anda di menu, lalu Ganti kasir. Pilih orangnya dan isi '
        'PIN-nya.',
  ),
  (
    'Bagaimana kalau pemilik lupa PIN?',
    'PIN pemilik belum bisa dibuat ulang, jadi catat PIN-nya di tempat aman. '
        'Jualan tetap bisa: di layar Ganti kasir, pilih nama pemilik, lalu '
        'Lupa PIN.',
  ),
  (
    'Bagaimana kalau staf lupa PIN?',
    'Pemilik membuatkan PIN baru di Pengaturan, bagian Staf.',
  ),
  (
    'Kenapa saya diminta menunggu 1 menit?',
    'PIN salah diisi 5 kali. Orang lain tetap bisa masuk selama menunggu.',
  ),
  (
    'Bagaimana kalau staf berhenti bekerja?',
    'Pemilik membuka Pengaturan, bagian Staf, lalu menonaktifkan namanya. '
        'Catatan lamanya tetap ada.',
  ),
  (
    'Bagaimana kalau struk tidak keluar?',
    'Jualan tetap bisa jalan, karena notanya sudah tersimpan. Struknya masuk '
        'Struk Belum Tercetak di Pengaturan, bagian Printer.',
  ),
  (
    'Bagaimana kalau pembeli mengembalikan atau menukar barang?',
    'Buka Daftar Nota, pilih notanya, lalu Retur atau tukar barang. Notanya '
        'bisa dicari dengan nomor, pelanggan, atau nama barang.',
  ),
  (
    'Bagaimana membatalkan nota yang salah?',
    'Buka Daftar Nota, pilih notanya, lalu Batalkan nota. Stok, kasbon, dan '
        'uang laci ikut kembali. Yang sudah diretur sebagian tidak bisa '
        'dibatalkan, jadi retur saja sisanya.',
  ),
  (
    'Printer Bluetooth tidak ada di daftar?',
    'Pasangkan dulu di pengaturan Bluetooth perangkat ini, lalu buka '
        'Pengaturan, bagian Printer, Tambah printer.',
  ),
  (
    'Di mana data toko disimpan?',
    'Di perangkat ini. Jangan menghapus aplikasi Kasirio, karena data toko '
        'ikut terhapus. Simpan cadangan di Pengaturan, bagian Cadangan.',
  ),
  (
    'Bagaimana kalau ganti HP?',
    'Pemilik menyimpan cadangan di HP lama, lalu memindahkan filenya ke HP '
        'baru. Di HP baru, pilih Kembalikan dari cadangan di layar pertama. '
        'Setelah itu berhenti jualan di HP lama.',
  ),
];

class LayarBantuan extends StatefulWidget {
  const LayarBantuan({super.key, this.menu});

  final Widget? menu;

  @override
  State<LayarBantuan> createState() => _LayarBantuanState();
}

class _LayarBantuanState extends State<LayarBantuan> {
  String _cari = '';

  @override
  Widget build(BuildContext context) {
    final kata = _cari.trim().toLowerCase();
    final hasil = [
      for (final (tanya, jawab) in _tanyaJawab)
        if ('$tanya $jawab'.toLowerCase().contains(kata))
          Baris(tanya, keterangan: jawab),
    ];
    return Halaman(
      judul: 'Pusat Bantuan',
      menu: widget.menu,
      isi: [
        Isian(
          label: 'Cari bantuan',
          contoh: 'Contoh: lupa PIN',
          berubah: (v) => setState(() => _cari = v),
        ),
        if (hasil.isEmpty)
          Text('Tidak ditemukan. Coba kata lain.', style: Huruf.isi)
        else
          Kartu(isi: hasil),
      ],
    );
  }
}

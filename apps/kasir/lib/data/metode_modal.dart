import 'package:inti_dart/inti_dart.dart';

import 'simpanan/simpanan_pengaturan.dart';
import 'tabel/pengaturan.dart';
import 'tabel/umum.dart';

/// Pilihan metode modal toko. Hitungannya ada di `inti_dart`.
enum MetodeToko implements Berkode {
  rataRata(
    'rata_rata',
    'Rata-rata',
    'Modal semua stok dicampur, lalu dibagi rata. Cocok untuk kebanyakan toko.',
    MetodeModal.rataRata,
  ),
  lamaDulu(
    'fifo',
    'Barang lama dulu',
    'Barang yang datang lebih dulu dianggap terjual lebih dulu (FIFO). Cocok '
        'untuk obat dan makanan.',
    MetodeModal.fifo,
  ),
  baruDulu(
    'lifo',
    'Barang baru dulu',
    'Barang yang datang terakhir dianggap terjual lebih dulu (LIFO). Tidak '
        'dipakai untuk laporan pajak.',
    MetodeModal.lifo,
  ),
  hargaTerakhir(
    'harga_terakhir',
    'Harga beli terakhir',
    'Semua stok dihitung dengan harga beli yang paling baru.',
    MetodeModal.hargaTerakhir,
  );

  const MetodeToko(this.kode, this.nama, this.penjelasan, this.metode);

  @override
  final String kode;
  final String nama;
  final String penjelasan;
  final MetodeModal metode;
}

/// Diganti lewat `SimpananStok.gantiMetode`, supaya izinnya diperiksa.
final setelanMetodeModal = Setelan.pilihan(
  'metode_modal',
  Lingkup.toko,
  MetodeToko.values,
  bawaan: MetodeToko.rataRata,
);

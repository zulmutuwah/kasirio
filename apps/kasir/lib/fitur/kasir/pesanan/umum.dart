import 'package:inti_dart/inti_dart.dart' hide Diskon;

import '../../../data/simpanan/simpanan_keranjang.dart';
import '../../../data/simpanan/umum.dart';

String pesanGagalPesanan(Object e) => e is TidakBisaDisimpan
    ? e.pesan
    : 'Belum berhasil. Pesanannya tidak berubah. Coba lagi.';

/// Misalnya "2 Teh Botol, 1,5 Beras, dan 3 lagi".
String ringkasIsi(IsiKeranjang isi, {int paling = 3}) {
  final sisa = isi.baris.length - paling;
  return [
    for (final b in isi.baris.take(paling))
      '${tulisJumlah(b.jumlah)} ${b.nama}',
    if (sisa > 0) 'dan $sisa lagi',
  ].join(', ');
}

/// Minimal dua barang, atau satu barang yang jumlahnya bisa dibagi.
bool bisaDipisah(IsiKeranjang isi) =>
    isi.baris.length > 1 || isi.baris.any((b) => b.jumlah > 1000);

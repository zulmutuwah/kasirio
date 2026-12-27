import 'dart:math';

import 'bulat.dart';
import 'jumlah.dart';
import 'persen.dart';

/// Yang melewati batas staf dan perlu PIN pemilik.
class LewatBatas {
  const LewatBatas._(this.baris, this.nota);

  /// Nomor urut baris yang lewat, mulai dari 0.
  final List<int> baris;

  /// Seluruh nota lewat batas setelah semua potongannya dijumlahkan.
  final bool nota;

  bool get perluPin => nota || baris.isNotEmpty;
}

/// Harga satu baris untuk diperiksa batas diskonnya.
class HargaDiperiksa {
  const HargaDiperiksa({
    required this.hargaNormal,
    required this.hargaJual,
    required this.jumlah,
    this.diskonBawaan = 0,
  });

  /// Harga di data barang, sebelum diganti kasir.
  final int hargaNormal;

  /// Harga per satuan setelah diskon baris.
  final int hargaJual;
  final Jumlah jumlah;

  /// Diskon bawaan barang atau promosi per satuan, dalam rupiah. Tidak
  /// dihitung sebagai potongan kasir.
  final int diskonBawaan;
}

/// Memeriksa potongan kasir, termasuk harga yang diturunkan langsung.
///
/// [diskonNota] hanya diisi kalau dipilih kasir, bukan dari promosi atau poin.
LewatBatas periksaBatasDiskon({
  required Persen batas,
  required List<HargaDiperiksa> baris,
  int diskonNota = 0,
}) {
  tidakMinus(diskonNota, 'diskonNota');
  final lewat = <int>[];
  var semuaDasar = 0;
  var semuaPotongan = diskonNota;
  var semuaBatas = 0;
  for (final (i, b) in baris.indexed) {
    final dasar = max(0, b.hargaNormal - b.diskonBawaan);
    final potongan = max(0, dasar - b.hargaJual);
    final batasBaris = batas.dari(dasar);
    if (potongan > batasBaris) lewat.add(i);
    semuaDasar += b.jumlah.kali(dasar);
    semuaPotongan += b.jumlah.kali(potongan);
    semuaBatas += b.jumlah.kali(batasBaris);
  }
  // Diskon yang tepat di batas bisa membulat ke atas di baris atau di nota.
  // Diambil yang lebih besar supaya pembulatan tidak meminta PIN.
  return LewatBatas._(
    lewat,
    semuaPotongan > max(semuaBatas, batas.dari(semuaDasar)),
  );
}

/// Memeriksa penjualan di bawah modal. Tepat sebesar modal masih boleh.
///
/// [baris] berisi subtotal setelah diskon baris dan modalnya. Tambahan ditulis
/// sebagai baris sendiri. Modal kosong berarti tidak diketahui.
LewatBatas periksaBatasModal({
  required List<({int subtotal, int? modal})> baris,
  int diskonNota = 0,
}) {
  tidakMinus(diskonNota, 'diskonNota');
  final lewat = <int>[];
  var subtotal = 0;
  var bermodal = 0;
  var modal = 0;
  for (final (i, b) in baris.indexed) {
    subtotal += b.subtotal;
    if (b.modal case final m?) {
      bermodal += b.subtotal;
      modal += m;
      if (b.subtotal < m) lewat.add(i);
    }
  }
  return LewatBatas._(
    lewat,
    bermodal - bagian(diskonNota, bermodal, subtotal) < modal,
  );
}

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../fitur/kasir/kendali_keranjang.dart';

/// Tempat layar kasir disambungkan ke halaman dari fitur lain. Yang kosong
/// belum jadi, dan tombolnya tidak tampil.
class SambunganKasir {
  const SambunganKasir({
    this.tambahBarang,
    this.bayar,
    this.tahan,
    this.aturPrinter,
  });

  /// Membuka halaman Barang baru. [kode] terisi kalau berasal dari scan yang
  /// barangnya belum ada.
  final Future<void> Function(BuildContext context, {String? kode})?
  tambahBarang;

  /// Membuka pembayaran. Batas potongan dan modalnya sudah diperiksa.
  final Future<void> Function(BuildContext context, KeranjangSiap siap)? bayar;

  /// Menyimpan keranjang menjadi pesanan tertahan.
  final Future<void> Function(BuildContext context)? tahan;

  /// Membuka pengaturan printer, untuk panduan Langkah pertama.
  final Future<void> Function(BuildContext context)? aturPrinter;
}

final penyediaSambunganKasir = Provider<SambunganKasir>(
  (_) => const SambunganKasir(),
);

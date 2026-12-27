import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../fitur/barang/layar_isi_barang.dart';
import '../fitur/kasir/kendali_keranjang.dart';
import 'penyedia.dart';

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
  (ref) => SambunganKasir(
    tambahBarang: (context, {kode}) => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LayarIsiBarang(
          tempat: ref.read(penyediaTempat).requireValue!,
          petugas: ref.read(penyediaPetugas).requireValue!,
          kode: kode,
        ),
      ),
    ),
  ),
);

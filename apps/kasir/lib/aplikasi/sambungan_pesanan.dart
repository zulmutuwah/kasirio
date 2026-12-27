import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/simpanan/pembaca_nota.dart';
import '../data/simpanan/umum.dart';
import '../fitur/kasir/pesanan/isian_tahan.dart';
import 'penyedia_pesanan.dart';

/// Yang diisi fitur pesanan tertahan.
class SambunganPesanan {
  const SambunganPesanan({this.tahan, this.setelahBayar});

  /// Menyimpan keranjang menjadi pesanan. Kosong berarti tombol Tahan tidak
  /// tampil.
  final Future<void> Function(BuildContext context)? tahan;

  /// Dijalankan di transaksi yang menyimpan nota, misalnya untuk menutup
  /// pesanan di `nota.pesananId`. Kalau gagal, notanya ikut batal.
  final Future<void> Function(Tempat tempat, Pelaku pelaku, NotaLengkap nota)?
  setelahBayar;
}

final penyediaSambunganPesanan = Provider<SambunganPesanan>(
  (ref) => SambunganPesanan(
    tahan: bukaTahan,
    setelahBayar: (tempat, _, nota) =>
        ref.read(penyediaSimpananPesanan).selesaikan(tempat, nota.nota),
  ),
);

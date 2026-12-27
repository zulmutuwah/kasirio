import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/simpanan/pembaca_nota.dart';

/// Yang diisi fitur struk dan printer. Yang kosong tidak tampil.
class SambunganStruk {
  const SambunganStruk({
    this.aturPrinter,
    this.cetak,
    this.bagikan,
    this.kabar,
  });

  /// Membuka pengaturan printer, untuk panduan Langkah pertama.
  final Future<void> Function(BuildContext context)? aturPrinter;

  /// Tombol di layar selesai.
  final Future<void> Function(BuildContext context, NotaLengkap nota)? cetak;
  final Future<void> Function(BuildContext context, NotaLengkap nota)? bagikan;

  /// Keadaan struk di bawah tombol Transaksi baru, misalnya gagal tercetak.
  /// Dibuat sekali untuk setiap nota, jadi struk yang dicetak sendiri dimulai
  /// dari sini.
  final Widget Function(NotaLengkap nota)? kabar;
}

final penyediaSambunganStruk = Provider<SambunganStruk>(
  (ref) => const SambunganStruk(),
);

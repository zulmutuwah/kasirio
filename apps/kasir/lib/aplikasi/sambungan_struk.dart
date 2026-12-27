import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/simpanan/pembaca_nota.dart';
import '../fitur/struk/cetak.dart';
import '../fitur/struk/pita_struk.dart';
import '../fitur/struk/status_struk.dart';

/// Yang diisi fitur struk dan printer. Yang kosong tidak tampil.
class SambunganStruk {
  const SambunganStruk({
    this.aturPrinter,
    this.cetak,
    this.bagikan,
    this.kabar,
    this.pita,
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

  /// Pengingat struk yang belum tercetak, di atas layar kasir. Kalau tidak ada
  /// yang tertunda, menampilkan pengingat [lain].
  final Widget Function(Widget? lain)? pita;
}

final penyediaSambunganStruk = Provider<SambunganStruk>(
  (ref) => SambunganStruk(
    aturPrinter: bukaPrinter,
    cetak: (context, n) => mulaiCetak(context, n.nota.id),
    bagikan: bagikanStruk,
    kabar: (n) =>
        StatusStruk(n.nota.id, key: ValueKey(n.nota.id), otomatis: true),
    pita: (lain) => PitaStruk(lain: lain),
  ),
);

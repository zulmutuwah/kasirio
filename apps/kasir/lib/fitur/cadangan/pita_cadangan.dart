import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_cadangan.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/umum.dart';
import '../../perangkat/berkas.dart';
import '../../tampilan/tampilan.dart';
import 'simpan_cadangan.dart';

/// Pengingat menyimpan cadangan. Tampil juga saat kasir bertugas, dan
/// menekannya meminta PIN pemilik.
class PitaCadangan extends ConsumerWidget {
  const PitaCadangan({
    super.key,
    required this.tempat,
    required this.petugas,
    this.lain,
  });

  final Tempat tempat;
  final Staf petugas;

  /// Pengingat lain yang tampil kalau yang ini tidak perlu.
  final Widget? lain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perlu = ref.watch(penyediaPengingatCadangan).value ?? false;
    if (!perlu || ref.watch(penyediaJendelaBerkas) == null) {
      return lain ?? const SizedBox();
    }
    return PitaPengingat(
      'Penjualan terbaru hanya ada di perangkat ini.',
      tindakan: 'Simpan cadangan',
      ditekan: () => unawaited(
        bukaSimpanCadangan(context, ref, tempat: tempat, petugas: petugas),
      ),
      tutup: () async {
        try {
          await ref
              .read(penyediaSimpananCadangan)
              .tunda(tempat, Pelaku(petugas.id));
          if (context.mounted) {
            kabari(context, 'Diingatkan lagi minggu depan.');
          }
        } on Exception {
          if (context.mounted) {
            kabari(context, 'Pengingatnya belum bisa ditutup. Coba lagi.');
          }
        }
      },
    );
  }
}

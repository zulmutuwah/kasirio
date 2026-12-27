import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia.dart';
import '../../aplikasi/penyedia_cadangan.dart';
import '../../data/data_kasirio.dart';
import '../../data/setelan_ruang.dart';
import '../../data/simpanan/simpanan_pengaturan.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'layar_penyimpanan.dart';

/// Pengingat penyimpanan perangkat untuk satu [keadaan].
class PitaRuang extends ConsumerWidget {
  const PitaRuang({
    super.key,
    required this.keadaan,
    required this.tempat,
    required this.petugas,
    this.lain,
  });

  final KeadaanRuang keadaan;
  final Tempat tempat;
  final Staf petugas;

  /// Pengingat lain yang tampil kalau yang ini tidak perlu.
  final Widget? lain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bebas = ref.watch(penyediaRuang).value?.bebas;
    final ditunda = ref.watch(penyediaRuangDitunda(keadaan)).value;
    final data = ref.watch(penyediaData).requireValue;
    if (bebas == null ||
        keadaanRuang(bebas) != keadaan ||
        ditunda == null ||
        data
                .sekarang()
                .difference(DateTime.fromMillisecondsSinceEpoch(ditunda))
                .abs() <
            SetelanRuang.jeda) {
      return lain ?? const SizedBox();
    }
    final genting = keadaan == KeadaanRuang.genting;
    return PitaPengingat(
      genting
          ? 'Penyimpanan hampir habis. Jualan tetap jalan.'
          : 'Penyimpanan perangkat hampir penuh.',
      jenis: genting ? JenisPesan.bahaya : JenisPesan.peringatan,
      tindakan: 'Kosongkan ruang',
      ditekan: () => unawaited(
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => LayarPenyimpanan(petugas: petugas),
          ),
        ),
      ),
      tutup: () async {
        try {
          await SimpananPengaturan(data).simpan(
            tempat,
            Pelaku(petugas.id),
            setelanRuangDitunda(keadaan),
            data.sekarang().millisecondsSinceEpoch,
          );
          if (context.mounted) kabari(context, 'Diingatkan lagi besok.');
        } on Exception {
          if (context.mounted) {
            kabari(context, 'Pengingatnya belum bisa ditutup. Coba lagi.');
          }
        }
      },
    );
  }
}

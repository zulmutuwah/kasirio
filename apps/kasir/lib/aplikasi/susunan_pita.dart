import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/data_kasirio.dart';
import '../data/simpanan/umum.dart';
import '../fitur/cadangan/pita_cadangan.dart';
import '../fitur/ruang/pita_ruang.dart';
import 'penyedia_cadangan.dart';
import 'sambungan_shift.dart';
import 'sambungan_struk.dart';

/// Pengingat di atas layar kasir. Hanya satu yang tampil, menurut urutan:
/// penyimpanan hampir habis, struk belum tercetak, shift belum dibuka,
/// cadangan, lalu penyimpanan hampir penuh.
///
/// [ringkas] hanya menyisakan dua yang pertama.
Widget susunPita(
  WidgetRef ref, {
  required Tempat tempat,
  required Staf petugas,
  bool ringkas = false,
}) {
  Widget ruang(KeadaanRuang keadaan, Widget? lain) =>
      PitaRuang(keadaan: keadaan, tempat: tempat, petugas: petugas, lain: lain);

  Widget? pita;
  if (!ringkas) {
    pita = PitaCadangan(
      tempat: tempat,
      petugas: petugas,
      lain: ruang(KeadaanRuang.sedikit, null),
    );
    final shift = ref.watch(penyediaSambunganShift).pita;
    if (shift != null) pita = shift(tempat, petugas, pita);
  }
  final struk = ref.watch(penyediaSambunganStruk).pita;
  if (struk != null) pita = struk(pita);
  return ruang(KeadaanRuang.genting, pita);
}

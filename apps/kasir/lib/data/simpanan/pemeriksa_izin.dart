import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import '../tabel/staf.dart';
import 'umum.dart';

/// Menolak kalau pelaku dan yang menyetujuinya tidak punya izin itu. Tombolnya
/// sudah disembunyikan di layar, tetapi tindakannya tetap diperiksa di sini.
Future<void> pastikanIzin(
  DataKasirio data,
  Tempat tempat,
  Pelaku pelaku,
  bool Function(Peran peran) boleh, {
  required String untuk,
}) async {
  final orang =
      await (data.select(data.tabelStaf)..where(
            (t) =>
                t.usahaId.equals(tempat.usahaId) &
                t.id.isIn([pelaku.stafId, ?pelaku.disetujuiOleh]) &
                t.aktif.equals(true) &
                t.dihapusPada.isNull(),
          ))
          .get();
  if (!orang.any((s) => boleh(s.peran))) {
    throw TidakBisaDisimpan('Anda belum punya izin $untuk.');
  }
}

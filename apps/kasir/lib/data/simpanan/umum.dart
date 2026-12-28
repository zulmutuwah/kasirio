import 'package:drift/drift.dart' show ResultSetImplementation;

import '../data_kasirio.dart';

/// Simpanan ditolak karena melanggar aturan. [pesan] boleh ditampilkan.
class TidakBisaDisimpan implements Exception {
  const TidakBisaDisimpan(this.pesan);

  final String pesan;

  @override
  String toString() => 'TidakBisaDisimpan: $pesan';
}

/// Perangkat ini milik toko mana.
class Tempat {
  const Tempat({
    required this.usahaId,
    required this.tokoId,
    required this.perangkatId,
  });

  final String usahaId;
  final String tokoId;
  final String perangkatId;
}

/// Siapa yang melakukan, dan siapa yang menyetujui dengan PIN kalau perlu.
class Pelaku {
  const Pelaku(this.stafId, {this.disetujuiOleh});

  final String stafId;
  final String? disetujuiOleh;
}

String wajibDiisi(String teks, String pesan) {
  final rapi = teks.trim();
  if (rapi.isEmpty) throw TidakBisaDisimpan(pesan);
  return rapi;
}

/// Isian yang hanya berisi spasi dianggap kosong.
String? bolehKosong(String? teks) {
  final rapi = teks?.trim() ?? '';
  return rapi.isEmpty ? null : rapi;
}

extension PantauTabel on DataKasirio {
  /// Menjalankan [baca] sekarang, dan lagi setiap salah satu [tabel] berubah.
  Stream<T> setiapBerubah<T>(
    Set<ResultSetImplementation<dynamic, dynamic>> tabel,
    Future<T> Function() baca,
  ) {
    // Drift menganggap dua pantauan sama kalau SQL-nya sama, walaupun tabelnya
    // berbeda. Karena itu nama tabelnya ikut ditulis.
    final nama = [for (final t in tabel) t.entityName]..sort();
    return customSelect(
      'SELECT 1 /* ${nama.join(', ')} */',
      readsFrom: tabel,
    ).watch().asyncMap((_) => baca());
  }
}

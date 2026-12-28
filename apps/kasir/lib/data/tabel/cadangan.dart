import 'package:drift/drift.dart';

import 'staf.dart';
import 'umum.dart';
import 'usaha.dart';

enum JenisCadangan implements Berkode {
  /// Disimpan pemilik ke file. Hanya ini yang menghentikan pengingat.
  disimpan('disimpan'),

  /// Dibuat sendiri sebelum versi baru mengubah data.
  otomatis('otomatis');

  const JenisCadangan(this.kode);

  @override
  final String kode;
}

/// Cadangan yang berhasil dibuat di perangkat ini. Hanya ditambah.
@DataClassName('CadanganCatatan')
@TableIndex(name: 'cadangan_catatan_waktu', columns: {#tokoId, #dibuatPada})
class TabelCadanganCatatan extends Table with KolomCatatan, KolomToko {
  @override
  String get tableName => 'cadangan_catatan';

  late final perangkatId = text().references(TabelPerangkat, #id)();

  /// Kosong untuk cadangan otomatis.
  late final stafId = text().nullable().references(TabelStaf, #id)();
  late final jenis = text().map(
    const PengubahKode(JenisCadangan.values, cadangan: JenisCadangan.otomatis),
  )();
  late final namaFile = text()();
  late final ukuranByte = integer()();

  @override
  List<String> get customConstraints => const ['CHECK (ukuran_byte >= 0)'];
}

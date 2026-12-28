import 'package:drift/drift.dart';

import 'nota.dart';
import 'staf.dart';
import 'umum.dart';
import 'usaha.dart';

/// Tipe, batas kasbon, dan tempo bawaan menyusul.
@DataClassName('Pelanggan')
@TableIndex.sql(
  'CREATE INDEX pelanggan_nama ON pelanggan (usaha_id, nama COLLATE NOCASE) '
  'WHERE dihapus_pada IS NULL',
)
class TabelPelanggan extends Table with KolomUmum {
  @override
  String get tableName => 'pelanggan';

  late final usahaId = text().references(TabelUsaha, #id)();
  late final nama = text()();
  late final telepon = text().nullable()();
  late final alamat = text().nullable()();
}

/// Kasbon bertambah atau berkurang. Hanya ditambah, dan sisa kasbon selalu
/// jumlah catatannya. Pembayaran menyusul di tahap 4.
@DataClassName('KasbonCatatan')
@TableIndex(name: 'kasbon_catatan_pelanggan', columns: {#pelangganId})
@TableIndex.sql(
  'CREATE INDEX kasbon_catatan_nota ON kasbon_catatan (nota_id) '
  'WHERE nota_id IS NOT NULL',
)
class TabelKasbonCatatan extends Table with KolomCatatan, KolomToko {
  @override
  String get tableName => 'kasbon_catatan';

  late final perangkatId = text().references(TabelPerangkat, #id)();
  late final stafId = text().references(TabelStaf, #id)();
  late final pelangganId = text().references(TabelPelanggan, #id)();

  /// Rupiah. Plus berarti kasbon bertambah.
  late final jumlah = integer()();

  /// Nota yang dikasbonkan.
  late final notaId = text().nullable().references(TabelNota, #id)();

  /// Nota batal atau retur yang mengurangi kasbon [notaId].
  late final notaReturId = text().nullable().references(TabelNota, #id)();

  /// Tanggal saja, YYYY-MM-DD. Kosong berarti tanpa batas.
  late final jatuhTempo = text().nullable()();
  late final keterangan = text().nullable()();

  @override
  List<String> get customConstraints => const [
    'CHECK (jumlah <> 0)',
    'CHECK (jatuh_tempo IS date(jatuh_tempo))',
  ];
}

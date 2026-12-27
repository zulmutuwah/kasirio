import 'package:drift/drift.dart';

import 'nota.dart';
import 'staf.dart';
import 'umum.dart';
import 'usaha.dart';

/// Setiap toko mulai dengan satu laci.
const namaLaciPertama = 'Laci utama';

@DataClassName('Laci')
@TableIndex.sql(
  'CREATE UNIQUE INDEX laci_nama '
  'ON laci (toko_id, nama COLLATE NOCASE) WHERE dihapus_pada IS NULL',
)
class TabelLaci extends Table with KolomUmum, KolomToko {
  @override
  String get tableName => 'laci';

  late final nama = text()();
}

/// Satu laci dan satu staf hanya punya satu shift yang berjalan.
@DataClassName('Shift')
@TableIndex.sql(
  'CREATE UNIQUE INDEX shift_laci_berjalan ON shift (laci_id) '
  'WHERE ditutup_pada IS NULL AND dihapus_pada IS NULL',
)
@TableIndex.sql(
  'CREATE UNIQUE INDEX shift_staf_berjalan ON shift (staf_id) '
  'WHERE ditutup_pada IS NULL AND dihapus_pada IS NULL',
)
@TableIndex(name: 'shift_waktu', columns: {#tokoId, #dibukaPada})
class TabelShift extends Table with KolomUmum, KolomToko {
  @override
  String get tableName => 'shift';

  late final perangkatId = text().references(TabelPerangkat, #id)();
  late final laciId = text().references(TabelLaci, #id)();
  late final stafId = text().references(TabelStaf, #id)();
  late final dibukaPada = integer().map(const PengubahWaktu())();
  late final uangAwal = integer()();

  // Diisi saat shift ditutup.
  late final ditutupPada = integer().map(const PengubahWaktu()).nullable()();
  late final seharusnya = integer().nullable()();
  late final terhitung = integer().nullable()();
  late final ditinggal = integer().nullable()();
  late final catatan = text().nullable()();

  @override
  List<String> get customConstraints => const [
    'CHECK (uang_awal >= 0)',
    'CHECK (ditutup_pada IS NULL OR (seharusnya IS NOT NULL '
        'AND terhitung IS NOT NULL AND ditinggal IS NOT NULL))',
    'CHECK (ditinggal BETWEEN 0 AND terhitung)',
  ];
}

enum JenisKas implements Berkode {
  uangAwal('uang_awal', 'Uang awal'),
  penjualan('penjualan', 'Penjualan tunai'),
  kasMasuk('kas_masuk', 'Kas masuk'),
  kasKeluar('kas_keluar', 'Kas keluar'),
  pengembalian('pengembalian', 'Pengembalian tunai');

  const JenisKas(this.kode, this.nama);

  @override
  final String kode;
  final String nama;
}

/// Setiap gerakan uang laci, termasuk uang awal. Hanya ditambah.
@DataClassName('ShiftKas')
@TableIndex(name: 'shift_kas_shift', columns: {#shiftId})
class TabelShiftKas extends Table with KolomCatatan, KolomToko {
  @override
  String get tableName => 'shift_kas';

  late final shiftId = text().references(TabelShift, #id)();
  late final stafId = text().references(TabelStaf, #id)();

  /// Hanya untuk ditampilkan. Arah uangnya dibaca dari [jumlah].
  late final jenis = text().map(
    const PengubahKode(JenisKas.values, cadangan: JenisKas.kasMasuk),
  )();

  /// Rupiah. Plus berarti masuk laci.
  late final jumlah = integer()();

  /// Isi laci setelah gerakan ini. Dicocokkan di `aturan.drift`.
  late final saldo = integer()();
  late final keterangan = text().nullable()();
  late final notaId = text().nullable().references(TabelNota, #id)();
}

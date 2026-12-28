import 'package:drift/drift.dart';

import 'umum.dart';
import 'usaha.dart';

enum Peran implements Berkode {
  pemilik('pemilik', 'Pemilik'),
  pengelola('pengelola', 'Pengelola'),
  adminStok('admin_stok', 'Admin stok'),
  kasir('kasir', 'Kasir');

  const Peran(this.kode, this.nama);

  @override
  final String kode;
  final String nama;
}

@DataClassName('Staf')
@TableIndex(name: 'staf_usaha', columns: {#usahaId})
class TabelStaf extends Table with KolomUmum {
  @override
  String get tableName => 'staf';

  late final usahaId = text().references(TabelUsaha, #id)();
  late final nama = text()();

  /// Peran yang belum dikenal dibaca sebagai kasir, yang izinnya paling
  /// sedikit.
  late final peran = text().map(
    const PengubahKode(Peran.values, cadangan: Peran.kasir),
  )();
  late final aktif = boolean().withDefault(const Constant(true))();

  /// Hash, tidak pernah angka aslinya. Kosong berarti belum punya PIN.
  late final pinHash = text().nullable()();

  /// Tidak dipakai lagi. Dibiarkan supaya data dan cadangan lama tetap terbuka
  /// tanpa mengubah susunan tabel.
  late final kodePemulihanHash = text().nullable()();
  late final kodePemulihanDipastikan = boolean().withDefault(
    const Constant(false),
  )();
}

/// Berapa kali salah mengisi PIN. Disimpan, supaya menutup
/// aplikasi tidak menghapus hitungannya.
///
/// Hanya untuk perangkat ini: tidak dikirim ke server dan tidak ikut cadangan.
@DataClassName('PercobaanPin')
class TabelPercobaanPin extends Table {
  @override
  String get tableName => 'percobaan_pin';

  late final stafId = text().references(TabelStaf, #id)();
  late final salah = integer()();
  late final tungguSampai = integer().map(const PengubahWaktu()).nullable()();

  @override
  Set<Column> get primaryKey => {stafId};

  @override
  bool get isStrict => true;
}

/// Catatan siapa melakukan apa. Hanya ditambah, dijaga di `aturan.drift`.
@DataClassName('Aktivitas')
@TableIndex(name: 'aktivitas_waktu', columns: {#usahaId, #dibuatPada})
class TabelAktivitas extends Table {
  @override
  String get tableName => 'aktivitas';

  late final id = text()();
  late final usahaId = text().references(TabelUsaha, #id)();
  late final tokoId = text().references(TabelToko, #id)();
  late final perangkatId = text().references(TabelPerangkat, #id)();
  late final stafId = text().references(TabelStaf, #id)();
  late final disetujuiOleh = text().nullable().references(TabelStaf, #id)();
  late final tindakan = text()();
  late final keterangan = text().nullable()();
  late final dibuatPada = integer().map(const PengubahWaktu())();

  @override
  Set<Column> get primaryKey => {id};

  @override
  bool get isStrict => true;
}

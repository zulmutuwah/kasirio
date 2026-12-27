import 'package:drift/drift.dart';

import 'staf.dart';
import 'umum.dart';

enum JenisUsaha implements Berkode {
  kelontong('kelontong', 'Kelontong'),
  obat('obat', 'Obat dan kosmetik'),
  grosir('grosir', 'Grosir'),
  makanan('makanan', 'Makanan dan minuman'),
  jasa('jasa', 'Jasa'),
  lainnya('lainnya', 'Lainnya');

  const JenisUsaha(this.kode, this.nama);

  @override
  final String kode;
  final String nama;
}

@DataClassName('Usaha')
class TabelUsaha extends Table with KolomUmum {
  @override
  String get tableName => 'usaha';

  late final nama = text()();
  late final jenis = text()
      .map(const PengubahKode(JenisUsaha.values, cadangan: JenisUsaha.lainnya))
      .nullable()();
}

@DataClassName('Toko')
@TableIndex(name: 'toko_usaha', columns: {#usahaId})
class TabelToko extends Table with KolomUmum {
  @override
  String get tableName => 'toko';

  late final usahaId = text().references(TabelUsaha, #id)();
  late final nama = text()();
  late final telepon = text().nullable()();
  late final alamat = text().nullable()();
  late final kota = text().nullable()();
  late final motto = text().nullable()();
  late final penanggungJawab = text().nullable()();
}

@DataClassName('Perangkat')
class TabelPerangkat extends Table with KolomUmum {
  @override
  String get tableName => 'perangkat';

  late final usahaId = text().references(TabelUsaha, #id)();
  late final tokoId = text().references(TabelToko, #id)();

  /// Bagian dari nomor nota, misalnya A1.
  late final kode = text()();
  late final nama = text()();
  late final terakhirTerhubung = integer()
      .map(const PengubahWaktu())
      .nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {tokoId, kode},
  ];
}

/// Penunjuk ke [TabelPerangkat]: yang mana perangkat ini, dan siapa yang sedang
/// bertugas. Hanya satu baris.
///
/// Tidak dikirim ke server dan tidak ikut cadangan, supaya dua perangkat tidak
/// memakai kode yang sama.
@DataClassName('PerangkatIni')
class TabelPerangkatIni extends Table {
  @override
  String get tableName => 'perangkat_ini';

  late final Column<int> id = integer().check(id.equals(1))();
  late final perangkatId = text().references(TabelPerangkat, #id)();

  /// Kosong berarti terkunci dan menunggu orang berikutnya masuk.
  late final stafId = text().nullable().references(TabelStaf, #id)();

  @override
  Set<Column> get primaryKey => {id};

  @override
  bool get isStrict => true;
}

/// Pemilik data yang berlaku untuk satu toko.
mixin KolomToko on Table {
  late final usahaId = text().references(TabelUsaha, #id)();
  late final tokoId = text().references(TabelToko, #id)();
}

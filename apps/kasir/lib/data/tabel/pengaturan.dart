import 'package:drift/drift.dart';

import 'umum.dart';
import 'usaha.dart';

/// Untuk siapa sebuah pengaturan berlaku.
enum Lingkup implements Berkode {
  usaha('usaha'),
  toko('toko'),
  perangkat('perangkat');

  const Lingkup(this.kode);

  @override
  final String kode;
}

@DataClassName('Pengaturan')
class TabelPengaturan extends Table with KolomUmum {
  @override
  String get tableName => 'pengaturan';

  late final usahaId = text().references(TabelUsaha, #id)();
  late final lingkup = text().map(
    const PengubahKode(Lingkup.values, cadangan: Lingkup.usaha),
  )();

  /// ID usaha, toko, atau perangkat, sesuai [lingkup].
  late final pemilikId = text()();
  late final kunci = text()();
  late final nilai = text()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {pemilikId, kunci},
  ];
}

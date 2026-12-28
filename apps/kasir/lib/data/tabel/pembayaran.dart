import 'package:drift/drift.dart';

import 'umum.dart';
import 'usaha.dart';

enum JenisBayar implements Berkode {
  tunai('tunai', 'Tunai'),
  qris('qris', 'QRIS'),
  transfer('transfer', 'Transfer'),
  kartu('kartu', 'Kartu'),
  lainnya('lainnya', 'Lainnya'),

  /// Bagian nota yang belum dibayar. Bukan cara bayar yang bisa diatur.
  kasbon('kasbon', 'Kasbon');

  const JenisBayar(this.kode, this.nama);

  /// Cara bayar yang langsung ada di setiap toko, menurut urutannya.
  static const bawaan = [tunai, qris, transfer, kartu];

  @override
  final String kode;
  final String nama;
}

/// Akun uang tujuannya menyusul bersama Keuangan.
@DataClassName('CaraBayar')
@TableIndex.sql(
  'CREATE UNIQUE INDEX cara_bayar_nama '
  'ON cara_bayar (toko_id, nama COLLATE NOCASE) WHERE dihapus_pada IS NULL',
)
class TabelCaraBayar extends Table with KolomUmum, KolomToko {
  @override
  String get tableName => 'cara_bayar';

  late final jenis = text().map(
    const PengubahKode(JenisBayar.values, cadangan: JenisBayar.lainnya),
  )();
  late final nama = text()();
  late final aktif = boolean().withDefault(const Constant(true))();
  late final urutan = integer()();

  /// Perseratus persen: 0,7% = 70.
  late final mdrPersen = integer().withDefault(const Constant(0))();
  late final mdrRupiah = integer().withDefault(const Constant(0))();

  @override
  List<String> get customConstraints => const [
    'CHECK (mdr_persen BETWEEN 0 AND 10000 AND mdr_rupiah >= 0)',
    "CHECK (jenis <> 'kasbon')",
    "CHECK (jenis <> 'tunai' OR (mdr_persen = 0 AND mdr_rupiah = 0))",
  ];
}

/// Pilihan cepat diskon nota di kasir: persen, atau rupiah.
@DataClassName('Diskon')
@TableIndex(name: 'diskon_toko', columns: {#tokoId})
class TabelDiskon extends Table with KolomUmum, KolomToko {
  @override
  String get tableName => 'diskon';

  late final nama = text()();
  late final persen = integer().nullable()();
  late final rupiah = integer().nullable()();

  @override
  List<String> get customConstraints => const [
    'CHECK ((persen IS NULL) <> (rupiah IS NULL))',
    'CHECK (persen BETWEEN 0 AND 10000)',
    'CHECK (rupiah >= 0)',
  ];
}

@DataClassName('Pajak')
@TableIndex(name: 'pajak_toko', columns: {#tokoId})
@TableIndex.sql(
  'CREATE UNIQUE INDEX pajak_bawaan ON pajak (toko_id) '
  'WHERE bawaan = 1 AND dihapus_pada IS NULL',
)
class TabelPajak extends Table with KolomUmum, KolomToko {
  @override
  String get tableName => 'pajak';

  late final nama = text()();
  late final persen = integer()();

  /// Langsung dipakai di nota baru. Paling banyak satu per toko.
  late final bawaan = boolean().withDefault(const Constant(false))();

  @override
  List<String> get customConstraints => const [
    'CHECK (persen BETWEEN 0 AND 10000)',
  ];
}

@DataClassName('Biaya')
@TableIndex(name: 'biaya_toko', columns: {#tokoId})
class TabelBiaya extends Table with KolomUmum, KolomToko {
  @override
  String get tableName => 'biaya';

  late final nama = text()();
  late final rupiah = integer()();

  /// Masuk sendiri ke setiap nota baru.
  late final otomatis = boolean().withDefault(const Constant(false))();

  @override
  List<String> get customConstraints => const ['CHECK (rupiah >= 0)'];
}

import 'package:drift/drift.dart';

import 'umum.dart';
import 'usaha.dart';

@DataClassName('Kategori')
@TableIndex.sql(
  'CREATE UNIQUE INDEX kategori_nama '
  'ON kategori (usaha_id, nama COLLATE NOCASE) WHERE dihapus_pada IS NULL',
)
class TabelKategori extends Table with KolomUmum {
  @override
  String get tableName => 'kategori';

  late final usahaId = text().references(TabelUsaha, #id)();
  late final nama = text()();
}

/// Barang biasa. Jenis lain, satuan besar, dan foto menyusul.
///
/// Stoknya tidak disimpan di sini, tetapi di `stok_riwayat`.
@DataClassName('Barang')
@TableIndex.sql(
  'CREATE UNIQUE INDEX barang_nama '
  'ON barang (usaha_id, nama COLLATE NOCASE) WHERE dihapus_pada IS NULL',
)
@TableIndex.sql(
  'CREATE UNIQUE INDEX barang_kode '
  'ON barang (usaha_id, kode COLLATE NOCASE) WHERE dihapus_pada IS NULL',
)
@TableIndex(name: 'barang_kategori', columns: {#kategoriId})
class TabelBarang extends Table with KolomUmum {
  @override
  String get tableName => 'barang';

  late final usahaId = text().references(TabelUsaha, #id)();
  late final kategoriId = text().nullable().references(TabelKategori, #id)();
  late final nama = text()();

  /// Kode atau barcode. Dibuat aplikasi kalau tidak diisi.
  late final kode = text()();
  late final satuan = text()();

  /// Rupiah per satuan. Dipakai untuk stok yang belum punya lapisan.
  late final hargaBeli = integer().withDefault(const Constant(0))();
  late final hargaJual = integer()();

  /// Kalau tidak, barang selalu bisa dijual dan tidak punya riwayat stok.
  late final stokDihitung = boolean().withDefault(const Constant(true))();

  /// Per seribu. Kosong berarti tidak perlu diingatkan.
  late final stokMinimum = integer().nullable()();

  /// Diskon tetap: perseratus persen, atau rupiah per satuan.
  late final diskonPersen = integer().nullable()();
  late final diskonRupiah = integer().nullable()();
  late final rak = text().nullable()();
  late final beratGram = integer().nullable()();
  late final keterangan = text().nullable()();
  late final tampilDiKasir = boolean().withDefault(const Constant(true))();

  @override
  List<String> get customConstraints => const [
    "CHECK (length(kode) BETWEEN 1 AND 20 AND kode NOT GLOB '*[^A-Za-z0-9-]*')",
    'CHECK (harga_beli >= 0 AND harga_jual >= 0)',
    'CHECK (stok_minimum >= 0)',
    'CHECK (diskon_persen BETWEEN 0 AND 10000)',
    'CHECK (diskon_rupiah BETWEEN 0 AND harga_jual)',
    'CHECK (diskon_persen IS NULL OR diskon_rupiah IS NULL)',
    'CHECK (berat_gram >= 0)',
  ];
}

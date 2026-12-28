import 'package:drift/drift.dart';

import 'barang.dart';
import 'nota.dart';
import 'staf.dart';
import 'umum.dart';
import 'usaha.dart';

enum AlasanStok implements Berkode {
  stokAwal('stok_awal', 'Stok awal'),
  terjual('terjual', 'Terjual'),
  retur('retur', 'Retur'),
  barangDatang('barang_datang', 'Barang datang'),
  rusak('rusak', 'Rusak'),
  kedaluwarsa('kedaluwarsa', 'Kedaluwarsa'),
  hilang('hilang', 'Hilang'),
  dipakaiSendiri('dipakai_sendiri', 'Dipakai sendiri'),
  koreksi('koreksi', 'Koreksi');

  const AlasanStok(this.kode, this.nama);

  @override
  final String kode;
  final String nama;
}

/// Setiap barang masuk dan keluar. Hanya ditambah.
@DataClassName('StokRiwayat')
@TableIndex(
  name: 'stok_riwayat_barang',
  columns: {#barangId, #tokoId, #dibuatPada},
)
@TableIndex.sql(
  'CREATE INDEX stok_riwayat_nota ON stok_riwayat (nota_baris_id) '
  'WHERE nota_baris_id IS NOT NULL',
)
class TabelStokRiwayat extends Table with KolomCatatan, KolomToko {
  @override
  String get tableName => 'stok_riwayat';

  late final perangkatId = text().references(TabelPerangkat, #id)();
  late final stafId = text().references(TabelStaf, #id)();
  late final barangId = text().references(TabelBarang, #id)();

  /// Per seribu satuan terkecil. Plus berarti masuk, minus berarti keluar.
  late final jumlah = integer()();

  /// Satuan yang dipakai saat dicatat, dan isinya dalam satuan terkecil.
  late final satuan = text()();
  late final isi = integer().withDefault(const Constant(1))();
  late final alasan = text().map(
    const PengubahKode(AlasanStok.values, cadangan: AlasanStok.koreksi),
  )();
  late final catatan = text().nullable()();

  /// Terisi kalau stoknya berubah karena nota.
  late final notaBarisId = text().nullable().references(TabelNotaBaris, #id)();

  @override
  List<String> get customConstraints => const [
    'CHECK (jumlah <> 0)',
    'CHECK (isi >= 1)',
  ];
}

/// Salinan jumlah [TabelStokRiwayat], supaya daftar barang cepat dibuka.
///
/// Diisi sendiri oleh `aturan.drift` setiap riwayat bertambah. Jangan ditulis
/// dari kode lain.
@DataClassName('Stok')
class TabelStok extends Table with KolomToko {
  @override
  String get tableName => 'stok';

  late final barangId = text().references(TabelBarang, #id)();

  /// Per seribu satuan terkecil. Boleh minus.
  late final jumlah = integer()();
  late final diubahPada = integer().map(const PengubahWaktu())();

  @override
  Set<Column> get primaryKey => {barangId, tokoId};

  @override
  bool get isStrict => true;
}

/// Stok yang masuk bersama harga belinya, dipakai menghitung modal.
///
/// Barang keluar mengurangi [sisa] dan [nilaiSisa] menurut metode modal toko.
@DataClassName('StokLapisan')
@TableIndex.sql(
  'CREATE INDEX stok_lapisan_sisa '
  'ON stok_lapisan (barang_id, toko_id, masuk_pada) WHERE sisa > 0',
)
class TabelStokLapisan extends Table with KolomUmum, KolomToko {
  @override
  String get tableName => 'stok_lapisan';

  late final barangId = text().references(TabelBarang, #id)();

  /// Catatan stok masuk yang membuat lapisan ini.
  late final riwayatId = text().references(TabelStokRiwayat, #id)();
  late final masukPada = integer().map(const PengubahWaktu())();

  /// Jumlah yang datang, per seribu satuan terkecil. Kalau stoknya sedang
  /// minus, sebagian langsung menutupnya dan tidak masuk [sisa].
  late final jumlahAwal = integer()();
  late final sisa = integer()();

  /// Harga beli asli, rupiah per satuan terkecil.
  late final hargaBeli = integer()();

  /// Modal seluruh [sisa], dalam rupiah. Disimpan sebagai jumlah, bukan per
  /// barang, supaya modal terjual ditambah sisanya selalu sama dengan nilai
  /// belinya walaupun rata-ratanya tidak bulat.
  late final nilaiSisa = integer()();

  @override
  List<String> get customConstraints => const [
    'CHECK (jumlah_awal > 0 AND sisa BETWEEN 0 AND jumlah_awal)',
    'CHECK (harga_beli >= 0 AND nilai_sisa >= 0)',
    'CHECK (sisa > 0 OR nilai_sisa = 0)',
  ];
}

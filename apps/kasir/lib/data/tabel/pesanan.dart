import 'package:drift/drift.dart';

import 'barang.dart';
import 'pelanggan.dart';
import 'staf.dart';
import 'umum.dart';
import 'usaha.dart';

enum JenisPesanan implements Berkode {
  umum('umum', 'Umum'),
  meja('meja', 'Makan di tempat'),
  online('online', 'Toko online'),
  qrMeja('qr_meja', 'QR meja');

  const JenisPesanan(this.kode, this.nama);

  @override
  final String kode;
  final String nama;
}

/// Pilihan untuk seluruh nota yang belum dibayar. Dipakai pesanan tertahan dan
/// keranjang, supaya isinya selalu sama lengkap.
mixin KolomPesanan on Table {
  late final jenis = text().map(
    const PengubahKode(JenisPesanan.values, cadangan: JenisPesanan.umum),
  )();
  late final nama = text().nullable()();
  late final meja = text().nullable()();
  late final catatan = text().nullable()();
  late final pelangganId = text().nullable().references(TabelPelanggan, #id)();

  // Pilihan untuk seluruh nota. Totalnya dihitung ulang saat dibuka.
  late final namaDiskon = text().nullable()();
  late final diskonPersen = integer().nullable()();
  late final diskonRupiah = integer().nullable()();
  late final layananPersen = integer().withDefault(const Constant(0))();
  late final namaPajak = text().nullable()();
  late final pajakPersen = integer().withDefault(const Constant(0))();

  @override
  List<String> get customConstraints => const [
    'CHECK (diskon_persen IS NULL OR diskon_rupiah IS NULL)',
    'CHECK (diskon_persen BETWEEN 0 AND 10000 AND diskon_rupiah >= 0)',
    'CHECK (layanan_persen BETWEEN 0 AND 10000)',
    'CHECK (pajak_persen BETWEEN 0 AND 10000)',
  ];
}

mixin KolomIsiPesanan on Table {
  late final urutan = integer()();

  /// Kosong untuk "Ketik harga saja".
  late final barangId = text().nullable().references(TabelBarang, #id)();
  late final nama = text()();
  late final satuan = text().nullable()();
  late final isi = integer().withDefault(const Constant(1))();

  /// Per seribu, dalam [satuan].
  late final jumlah = integer()();

  /// Rupiah per [satuan].
  late final harga = integer()();

  /// Harga sebelum diganti kasir. Kosong berarti bukan harga sementara.
  late final hargaAsal = integer().nullable()();

  /// Rupiah yang diketik di "Jual menurut nominal". Yang ditagih tepat sebesar
  /// ini, karena [jumlah] sudah dibulatkan.
  late final nominal = integer().nullable()();
  late final diskonPersen = integer().nullable()();
  late final diskonRupiah = integer().nullable()();
  late final catatan = text().nullable()();

  @override
  List<String> get customConstraints => const [
    'CHECK (jumlah > 0 AND isi >= 1 AND harga >= 0)',
    'CHECK (diskon_persen IS NULL OR diskon_rupiah IS NULL)',
    'CHECK (diskon_persen BETWEEN 0 AND 10000)',
    'CHECK (diskon_rupiah BETWEEN 0 AND harga)',
    'CHECK (nominal > 0)',
    'CHECK (nominal IS NULL OR '
        '(diskon_persen IS NULL AND diskon_rupiah IS NULL))',
  ];
}

mixin KolomBiayaPesanan on Table {
  late final urutan = integer()();
  late final nama = text()();
  late final jumlah = integer()();

  @override
  List<String> get customConstraints => const ['CHECK (jumlah >= 0)'];
}

/// Keranjang yang disimpan untuk dibayar nanti. Belum mengurangi stok.
@DataClassName('PesananTertahan')
@TableIndex.sql(
  'CREATE INDEX pesanan_tertahan_toko '
  'ON pesanan_tertahan (toko_id, dibuat_pada) WHERE dihapus_pada IS NULL',
)
class TabelPesananTertahan extends Table
    with KolomUmum, KolomToko, KolomPesanan {
  @override
  String get tableName => 'pesanan_tertahan';

  late final perangkatId = text().references(TabelPerangkat, #id)();
  late final stafId = text().references(TabelStaf, #id)();

  /// Semua isinya sudah menjadi nota.
  late final selesaiPada = integer().map(const PengubahWaktu()).nullable()();

  /// Dihapus kasir, dan masih bisa dilihat di Arsip.
  late final diarsipkanPada = integer().map(const PengubahWaktu()).nullable()();
}

@DataClassName('PesananBaris')
@TableIndex(name: 'pesanan_baris_pesanan', columns: {#pesananId})
class TabelPesananBaris extends Table
    with KolomUmum, KolomToko, KolomIsiPesanan {
  @override
  String get tableName => 'pesanan_baris';

  late final pesananId = text().references(TabelPesananTertahan, #id)();
}

@DataClassName('PesananBiaya')
@TableIndex(name: 'pesanan_biaya_pesanan', columns: {#pesananId})
class TabelPesananBiaya extends Table
    with KolomUmum, KolomToko, KolomBiayaPesanan {
  @override
  String get tableName => 'pesanan_biaya';

  late final pesananId = text().references(TabelPesananTertahan, #id)();
}

/// Keranjang yang sedang diisi, supaya muncul lagi setelah aplikasi mati.
/// Paling banyak satu per perangkat.
///
/// Terpisah dari [TabelPesananTertahan] supaya tidak bisa ikut tampil di
/// daftarnya. Isinya diganti dan dibuang langsung, tidak dikirim ke server, dan
/// tidak ikut cadangan.
@DataClassName('Keranjang')
class TabelKeranjang extends Table with KolomPesanan {
  @override
  String get tableName => 'keranjang';

  late final perangkatId = text().references(TabelPerangkat, #id)();

  /// Pesanan tertahan yang sedang dibuka. Kosong berarti jualan baru.
  late final pesananId = text().nullable().references(
    TabelPesananTertahan,
    #id,
  )();

  @override
  Set<Column> get primaryKey => {perangkatId};

  @override
  bool get isStrict => true;
}

@DataClassName('KeranjangBaris')
class TabelKeranjangBaris extends Table with KolomIsiPesanan {
  @override
  String get tableName => 'keranjang_baris';

  late final perangkatId = text().references(
    TabelKeranjang,
    #perangkatId,
    onDelete: KeyAction.cascade,
  )();

  @override
  Set<Column> get primaryKey => {perangkatId, urutan};

  @override
  bool get isStrict => true;
}

@DataClassName('KeranjangBiaya')
class TabelKeranjangBiaya extends Table with KolomBiayaPesanan {
  @override
  String get tableName => 'keranjang_biaya';

  late final perangkatId = text().references(
    TabelKeranjang,
    #perangkatId,
    onDelete: KeyAction.cascade,
  )();

  @override
  Set<Column> get primaryKey => {perangkatId, urutan};

  @override
  bool get isStrict => true;
}

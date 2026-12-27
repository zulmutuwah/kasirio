import 'package:drift/drift.dart';

import 'barang.dart';
import 'pelanggan.dart';
import 'pembayaran.dart';
import 'pesanan.dart';
import 'shift.dart';
import 'staf.dart';
import 'stok.dart';
import 'umum.dart';
import 'usaha.dart';

enum JenisNota implements Berkode {
  jual('jual'),
  batal('batal'),
  retur('retur'),

  /// Nota tulis tangan yang dicatat belakangan. Stok tidak berubah.
  terlewat('terlewat');

  const JenisNota(this.kode);

  @override
  final String kode;
}

enum AlasanRetur implements Berkode {
  pelangganBatal('pelanggan_batal', 'Pelanggan batal'),
  barangRusak('barang_rusak', 'Barang rusak'),
  salahInput('salah_input', 'Salah input'),
  lain('lain', 'Alasan lain');

  const AlasanRetur(this.kode, this.nama);

  @override
  final String kode;
  final String nama;
}

/// Nota yang sudah selesai. Hanya ditambah.
///
/// Disimpan **setelah** baris, modal, bayar, dan biayanya, dalam satu
/// transaksi. Saat nota masuk, `aturan.drift` mencocokkan semuanya, lalu
/// rinciannya tidak bisa ditambah lagi.
///
/// Pada nota batal dan retur, semua jumlah dan rupiahnya minus. Jadi omzet,
/// untung, dan pajak cukup dijumlahkan.
@DataClassName('Nota')
@TableIndex(name: 'nota_waktu', columns: {#tokoId, #waktu})
@TableIndex.sql(
  'CREATE INDEX nota_asal ON nota (nota_asal_id) '
  'WHERE nota_asal_id IS NOT NULL',
)
@TableIndex.sql(
  'CREATE INDEX nota_pelanggan ON nota (pelanggan_id, waktu) '
  'WHERE pelanggan_id IS NOT NULL',
)
@TableIndex.sql(
  'CREATE INDEX nota_shift ON nota (shift_id) WHERE shift_id IS NOT NULL',
)
class TabelNota extends Table with KolomCatatan, KolomToko {
  @override
  String get tableName => 'nota';

  late final perangkatId = text().references(TabelPerangkat, #id)();

  /// Tidak pernah kembar, misalnya TRX-20261225-A1-0004.
  late final nomor = text()();

  /// Nomor pendek di struk. Boleh sama dengan nota dari perangkat lain.
  late final nomorUrut = integer()();
  late final jenis = text().map(
    const PengubahKode(JenisNota.values, cadangan: JenisNota.jual),
  )();

  /// Nota yang dibatalkan atau diretur. Pada nota jual hasil tukar barang,
  /// ini nota returnya.
  late final notaAsalId = text().nullable().references(TabelNota, #id)();
  late final alasan = text()
      .map(const PengubahKode(AlasanRetur.values, cadangan: AlasanRetur.lain))
      .nullable()();
  late final keteranganAlasan = text().nullable()();

  /// Waktu jualan. Bisa lebih awal dari `dibuat_pada` pada nota terlewat.
  late final waktu = integer().map(const PengubahWaktu())();
  late final stafId = text().references(TabelStaf, #id)();
  late final disetujuiOleh = text().nullable().references(TabelStaf, #id)();

  /// Kosong berarti shift belum dibuka. Jualan tetap bisa.
  late final shiftId = text().nullable().references(TabelShift, #id)();
  late final pelangganId = text().nullable().references(TabelPelanggan, #id)();
  late final namaPelanggan = text().nullable()();
  late final pesananId = text().nullable().references(
    TabelPesananTertahan,
    #id,
  )();
  late final meja = text().nullable()();
  late final keterangan = text().nullable()();

  // Bagian total, rupiah. Persen disimpan perseratus: 11% = 1100.
  late final subtotal = integer()();
  late final namaDiskon = text().nullable()();
  late final diskonPersen = integer().nullable()();
  late final diskon = integer().withDefault(const Constant(0))();
  late final layananPersen = integer().withDefault(const Constant(0))();
  late final layanan = integer().withDefault(const Constant(0))();
  late final namaPajak = text().nullable()();
  late final pajakPersen = integer().withDefault(const Constant(0))();
  late final pajak = integer().withDefault(const Constant(0))();
  late final biayaLain = integer().withDefault(const Constant(0))();
  late final pembulatan = integer().withDefault(const Constant(0))();
  late final total = integer()();

  /// Untung nota sebelum dikurangi [mdr]. Baris yang modalnya tidak diketahui
  /// tidak ikut.
  late final untung = integer()();
  late final mdr = integer().withDefault(const Constant(0))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {tokoId, nomor},
  ];

  @override
  List<String> get customConstraints => const [
    'CHECK (total = subtotal - diskon + layanan + pajak + biaya_lain '
        '+ pembulatan)',
    "CHECK (jenis NOT IN ('jual', 'terlewat') OR total >= 0)",
    "CHECK (jenis NOT IN ('batal', 'retur') OR "
        '(total <= 0 AND nota_asal_id IS NOT NULL AND alasan IS NOT NULL))',
  ];
}

@DataClassName('NotaBaris')
@TableIndex(name: 'nota_baris_nota', columns: {#notaId})
@TableIndex.sql(
  'CREATE INDEX nota_baris_barang ON nota_baris (barang_id) '
  'WHERE barang_id IS NOT NULL',
)
@TableIndex.sql(
  'CREATE INDEX nota_baris_asal ON nota_baris (baris_asal_id) '
  'WHERE baris_asal_id IS NOT NULL',
)
class TabelNotaBaris extends Table with KolomCatatan, KolomToko {
  @override
  String get tableName => 'nota_baris';

  late final notaId = text().references(
    TabelNota,
    #id,
    initiallyDeferred: true,
  )();
  late final urutan = integer()();

  /// Baris yang dikembalikan, pada nota batal dan retur.
  late final barisAsalId = text().nullable().references(TabelNotaBaris, #id)();

  /// Kosong untuk "Ketik harga saja".
  late final barangId = text().nullable().references(TabelBarang, #id)();

  // Disalin, supaya nota lama tidak ikut berubah saat barangnya diubah.
  late final nama = text()();
  late final kode = text().nullable()();
  late final satuan = text().nullable()();

  /// Isi satuan itu dalam satuan terkecil.
  late final isi = integer().withDefault(const Constant(1))();
  late final stokDihitung = boolean()();

  /// Per seribu, dalam [satuan].
  late final jumlah = integer()();

  /// Rupiah per [satuan].
  late final harga = integer()();

  /// Harga sebelum diganti kasir. Kosong berarti bukan harga sementara.
  late final hargaAsal = integer().nullable()();

  /// Diskon baris. [diskon] adalah rupiah per [satuan].
  late final diskonPersen = integer().nullable()();
  late final diskon = integer().withDefault(const Constant(0))();
  late final subtotal = integer()();

  /// Modal seluruh baris, rupiah. Kosong berarti tidak diketahui, jadi
  /// untungnya tidak dihitung.
  late final modal = integer().nullable()();
  late final catatan = text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {notaId, urutan},
  ];

  @override
  List<String> get customConstraints => const [
    'CHECK (jumlah <> 0 AND isi >= 1)',
    'CHECK (harga >= 0 AND diskon BETWEEN 0 AND harga)',
    'CHECK (barang_id IS NOT NULL OR stok_dihitung = 0)',
  ];
}

/// Modal satu baris nota, per lapisan stok yang dipakai.
@DataClassName('NotaModal')
class TabelNotaModal extends Table with KolomCatatan, KolomToko {
  @override
  String get tableName => 'nota_modal';

  late final notaBarisId = text().references(TabelNotaBaris, #id)();

  /// Urutan keluarnya. Saat retur, yang terakhir keluar kembali lebih dulu.
  late final urutan = integer()();

  /// Kosong berarti memakai harga beli di data barang, misalnya saat stok
  /// minus.
  late final lapisanId = text().nullable().references(TabelStokLapisan, #id)();

  /// Per seribu satuan terkecil.
  late final jumlah = integer()();

  /// Harga beli asli, rupiah per satuan terkecil.
  late final hargaBeli = integer()();

  /// Modal seluruh [jumlah], rupiah.
  late final nilai = integer()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {notaBarisId, urutan},
  ];

  @override
  List<String> get customConstraints => const [
    'CHECK (jumlah <> 0 AND harga_beli >= 0)',
  ];
}

@DataClassName('NotaBayar')
class TabelNotaBayar extends Table with KolomCatatan, KolomToko {
  @override
  String get tableName => 'nota_bayar';

  late final notaId = text().references(
    TabelNota,
    #id,
    initiallyDeferred: true,
  )();
  late final urutan = integer()();
  late final jenis = text().map(
    const PengubahKode(JenisBayar.values, cadangan: JenisBayar.lainnya),
  )();

  /// Kosong untuk bagian yang dikasbonkan.
  late final caraBayarId = text().nullable().references(TabelCaraBayar, #id)();
  late final nama = text()();

  /// Bagian total yang dibayar lewat cara ini, tanpa kembalian.
  late final jumlah = integer()();

  /// Uang tunai yang diserahkan. Kembalian = diterima − jumlah.
  late final diterima = integer().nullable()();

  /// Potongan penyedia pembayaran, ditanggung toko. Pada nota batal dan retur,
  /// MDR yang berkurang hanya dicatat di notanya, karena uangnya bisa kembali
  /// lewat cara bayar lain.
  late final mdr = integer().withDefault(const Constant(0))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {notaId, urutan},
  ];

  @override
  List<String> get customConstraints => const [
    'CHECK (jumlah <> 0)',
    'CHECK (diterima >= jumlah)',
    "CHECK (jenis <> 'kasbon' OR cara_bayar_id IS NULL)",
    "CHECK (jenis NOT IN ('tunai', 'kasbon') OR mdr = 0)",
  ];
}

/// Biaya lain di nota, misalnya ongkos kirim.
@DataClassName('NotaBiaya')
class TabelNotaBiaya extends Table with KolomCatatan, KolomToko {
  @override
  String get tableName => 'nota_biaya';

  late final notaId = text().references(
    TabelNota,
    #id,
    initiallyDeferred: true,
  )();
  late final urutan = integer()();
  late final nama = text()();
  late final jumlah = integer()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {notaId, urutan},
  ];
}

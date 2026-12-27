import 'package:drift/drift.dart';
import 'package:inti_dart/inti_dart.dart';

import '../data_kasirio.dart';
import '../metode_modal.dart';
import 'simpanan_barang.dart';
import 'simpanan_pengaturan.dart';
import 'umum.dart';

enum SaringStok {
  semua('Semua'),

  /// Di bawah batas yang diisi di data barang.
  menipis('Menipis'),

  /// Nol atau minus.
  habis('Habis');

  const SaringStok(this.nama);

  final String nama;
}

enum UrutBarang {
  abjad('Nama'),
  stokSedikit('Stok paling sedikit'),
  hargaTinggi('Harga tertinggi'),
  terbaru('Terbaru');

  const UrutBarang(this.nama);

  final String nama;
}

/// Yang diminta layar daftar. Berupa record, supaya permintaan yang sama
/// dikenali sama.
typedef PermintaanBarang = ({
  String teks,
  String? kategoriId,
  SaringStok saring,
  UrutBarang urut,

  /// Tanpa jasa dan barang yang stoknya tidak dihitung.
  bool hanyaBerstok,
  int paling,
});

/// Banyak barang dan modalnya, untuk satu toko.
class RingkasanStok {
  const RingkasanStok({
    required this.semua,
    required this.berstok,
    required this.menipis,
    required this.habis,
    required this.menipisAtauHabis,
    required this.modalPerKategori,
  });

  /// Termasuk jasa.
  final int semua;
  final int berstok;
  final int menipis;
  final int habis;
  final int menipisAtauHabis;

  /// Modal stok menurut metode toko. Kunci kosong berarti tanpa kategori.
  final Map<String?, int> modalPerKategori;

  int get modal => modalPerKategori.values.fold(0, (a, b) => a + b);
}

/// Semua angka di Rincian Barang.
class RincianBarang {
  RincianBarang({
    required this.barang,
    required this.kategori,
    required this.stok,
    required this.lapisan,
    required this.metode,
    required this.terjual,
    required this.penjualan,
  });

  final Barang barang;
  final Kategori? kategori;

  /// Per seribu satuan. Boleh minus.
  final int stok;

  /// Yang masih tersisa, dari yang paling lama masuk.
  final List<StokLapisan> lapisan;
  final MetodeToko metode;

  /// Dari semua nota, dikurangi retur. Per seribu satuan.
  final int terjual;
  final int penjualan;

  late final _stok = StokBarang(
    lapisan: [
      for (final l in lapisan)
        Lapisan(id: l.id, sisa: Jumlah(l.sisa), nilai: l.nilaiSisa),
    ],
  );

  late final modalSatu = modalSatuan(
    _stok,
    metode: metode.metode,
    hargaBeli: barang.hargaBeli,
  );
  late final nilai = nilaiStok(
    _stok,
    metode: metode.metode,
    hargaBeli: barang.hargaBeli,
  );

  /// Setelah diskon tetap.
  late final hargaBersih = hitungBaris(
    harga: barang.hargaJual,
    jumlah: Jumlah.utuh(1),
    diskon: switch (barang) {
      Barang(:final diskonPersen?) => DiskonPersen(Persen(diskonPersen)),
      Barang(:final diskonRupiah?) => DiskonRupiah(diskonRupiah),
      _ => null,
    },
  ).subtotal;
  late final untungSatu = hargaBersih - modalSatu;
  late final nilaiJual = Jumlah(stok < 0 ? 0 : stok).kali(hargaBersih);
  int get untungKalauHabis => nilaiJual - nilai;

  bool get habis => barang.stokDihitung && stok <= 0;
  bool get menipis => barang.stokDihitung && stok < (barang.stokMinimum ?? 0);

  /// Selama ada stok, harga beli hanya berubah saat barang datang atau
  /// lapisannya diperbaiki.
  bool get hargaBeliTerkunci => hargaBeliDikunci(barang, stok, metode);
}

bool hargaBeliDikunci(Barang barang, int stok, MetodeToko metode) =>
    barang.stokDihitung && stok > 0 && metode != MetodeToko.hargaTerakhir;

/// Membaca daftar dan rincian barang untuk halaman pengelolaan.
class DaftarBarang {
  DaftarBarang(this._data) : _pengaturan = SimpananPengaturan(_data);

  final DataKasirio _data;
  final SimpananPengaturan _pengaturan;

  Stream<List<BarangStok>> pantau(Tempat tempat, PermintaanBarang minta) {
    final b = _data.tabelBarang;
    final s = _data.tabelStok;
    final stok = coalesce([s.jumlah, const Constant(0)]);
    final kata = minta.teks
        .trim()
        .split(RegExp(r'\s+'))
        .where((k) => k.isNotEmpty);
    // Bukan LIKE, supaya `%` dan `_` dicari apa adanya.
    Expression<bool> memuat(Expression<String> kolom, String k) =>
        FunctionCallExpression<int>('instr', [
          kolom.lower(),
          Variable(k).lower(),
        ]).isBiggerThanValue(0);

    return (_data.select(b).join([
            leftOuterJoin(
              s,
              s.barangId.equalsExp(b.id) & s.tokoId.equals(tempat.tokoId),
            ),
          ])
          ..where(
            Expression.and([
              b.usahaId.equals(tempat.usahaId),
              b.dihapusPada.isNull(),
              if (minta.kategoriId case final id?) b.kategoriId.equals(id),
              if (minta.hanyaBerstok || minta.saring != SaringStok.semua)
                b.stokDihitung.equals(true),
              if (minta.saring == SaringStok.menipis)
                stok.isSmallerThan(b.stokMinimum),
              if (minta.saring == SaringStok.habis)
                stok.isSmallerOrEqualValue(0),
              for (final k in kata) memuat(b.nama, k) | memuat(b.kode, k),
            ]),
          )
          ..orderBy([
            ...switch (minta.urut) {
              UrutBarang.abjad => const [],
              // Yang tidak punya stok paling akhir.
              UrutBarang.stokSedikit => [
                OrderingTerm.desc(b.stokDihitung),
                OrderingTerm.asc(stok),
              ],
              UrutBarang.hargaTinggi => [OrderingTerm.desc(b.hargaJual)],
              UrutBarang.terbaru => [OrderingTerm.desc(b.dibuatPada)],
            },
            OrderingTerm.asc(b.nama.collate(Collate.noCase)),
          ])
          ..limit(minta.paling))
        .watch()
        .map(
          (baris) => [
            for (final r in baris)
              BarangStok(r.readTable(b), r.readTableOrNull(s)?.jumlah ?? 0),
          ],
        );
  }

  Stream<RingkasanStok> pantauRingkasan(Tempat tempat) => _setiapBerubah({
    _data.tabelBarang,
    _data.tabelStok,
    _data.tabelStokLapisan,
    _data.tabelPengaturan,
  }, () => _ringkasan(tempat));

  /// Kosong kalau barangnya tidak ada atau sudah dihapus.
  Stream<RincianBarang?> pantauRincian(Tempat tempat, String barangId) =>
      _setiapBerubah({
        _data.tabelBarang,
        _data.tabelKategori,
        _data.tabelStok,
        _data.tabelStokLapisan,
        _data.tabelPengaturan,
        _data.tabelNotaBaris,
      }, () => _rincian(tempat, barangId));

  Stream<T> _setiapBerubah<T>(
    Set<ResultSetImplementation<HasResultSet, dynamic>> tabel,
    Future<T> Function() baca,
  ) => _data
      .customSelect('SELECT 1', readsFrom: tabel)
      .watch()
      .asyncMap((_) => _data.transaction(baca));

  Future<RingkasanStok> _ringkasan(Tempat tempat) async {
    final metode = await _pengaturan.ambil(tempat, setelanMetodeModal);
    final semua = await _data
        .customSelect(
          'SELECT b.kategori_id, b.harga_beli, b.stok_dihitung, '
          'b.stok_minimum, coalesce(s.jumlah, 0) AS stok, '
          '(SELECT coalesce(sum(l.nilai_sisa), 0) FROM stok_lapisan l '
          'WHERE l.barang_id = b.id AND l.toko_id = ?1 AND l.sisa > 0) '
          'AS nilai '
          'FROM barang b LEFT JOIN stok s '
          'ON s.barang_id = b.id AND s.toko_id = ?1 '
          'WHERE b.usaha_id = ?2 AND b.dihapus_pada IS NULL',
          variables: [Variable(tempat.tokoId), Variable(tempat.usahaId)],
        )
        .get();
    var berstok = 0;
    var menipis = 0;
    var habis = 0;
    var keduanya = 0;
    final modal = <String?, int>{};
    for (final b in semua) {
      if (!b.read<bool>('stok_dihitung')) continue;
      final stok = b.read<int>('stok');
      final sedikit = stok < (b.readNullable<int>('stok_minimum') ?? 0);
      berstok++;
      if (sedikit) menipis++;
      if (stok <= 0) habis++;
      if (sedikit || stok <= 0) keduanya++;
      if (stok <= 0) continue;
      final nilai = nilaiStok(
        StokBarang(
          lapisan: [
            Lapisan(id: '', sisa: Jumlah(stok), nilai: b.read<int>('nilai')),
          ],
        ),
        metode: metode.metode,
        hargaBeli: b.read<int>('harga_beli'),
      );
      modal.update(
        b.readNullable<String>('kategori_id'),
        (lama) => lama + nilai,
        ifAbsent: () => nilai,
      );
    }
    return RingkasanStok(
      semua: semua.length,
      berstok: berstok,
      menipis: menipis,
      habis: habis,
      menipisAtauHabis: keduanya,
      modalPerKategori: modal,
    );
  }

  Future<RincianBarang?> _rincian(Tempat tempat, String barangId) async {
    final b = _data.tabelBarang;
    final k = _data.tabelKategori;
    final s = _data.tabelStok;
    final baris =
        await (_data.select(b).join([
              leftOuterJoin(k, k.id.equalsExp(b.kategoriId)),
              leftOuterJoin(
                s,
                s.barangId.equalsExp(b.id) & s.tokoId.equals(tempat.tokoId),
              ),
            ])..where(
              b.id.equals(barangId) &
                  b.usahaId.equals(tempat.usahaId) &
                  b.dihapusPada.isNull(),
            ))
            .getSingleOrNull();
    if (baris == null) return null;
    final jual = await _data
        .customSelect(
          'SELECT coalesce(sum(jumlah * isi), 0) AS terjual, '
          'coalesce(sum(subtotal), 0) AS penjualan FROM nota_baris '
          'WHERE barang_id = ?1 AND toko_id = ?2',
          variables: [Variable(barangId), Variable(tempat.tokoId)],
        )
        .getSingle();
    return RincianBarang(
      barang: baris.readTable(b),
      kategori: baris.readTableOrNull(k),
      stok: baris.readTableOrNull(s)?.jumlah ?? 0,
      lapisan:
          await (_data.select(_data.tabelStokLapisan)
                ..where(
                  (t) =>
                      t.barangId.equals(barangId) &
                      t.tokoId.equals(tempat.tokoId) &
                      t.sisa.isBiggerThanValue(0),
                )
                ..orderBy([
                  (t) => OrderingTerm.asc(t.masukPada),
                  (t) => OrderingTerm.asc(t.id),
                ]))
              .get(),
      metode: await _pengaturan.ambil(tempat, setelanMetodeModal),
      terjual: jual.read('terjual'),
      penjualan: jual.read('penjualan'),
    );
  }
}

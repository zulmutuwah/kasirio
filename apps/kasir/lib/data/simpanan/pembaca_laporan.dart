import 'package:drift/drift.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;

import '../data_kasirio.dart';
import '../izin.dart';
import '../setelan_shift.dart';
import '../tabel/staf.dart';
import '../tabel/umum.dart';
import 'isi_laporan.dart';
import 'rincian_shift.dart';
import 'simpanan_pengaturan.dart';
import 'umum.dart';

export 'isi_laporan.dart';

/// Yang boleh dilihat seseorang di laporan.
typedef HakLaporan = ({
  bool lihat,
  bool modal,

  /// Tanpa ini, hanya nota dan shiftnya sendiri.
  bool semuaNota,

  /// Tanpa ini, hitungan laci yang disembunyikan juga tidak tampil di sini.
  bool kelolaShift,
});

HakLaporan hakLaporan(Peran peran) => (
  lihat: peran.bolehLihatLaporan,
  modal: peran.bolehLihatModal,
  semuaNota: peran.bolehLihatSemuaNota,
  kelolaShift: peran.bolehKelolaShift,
);

/// Membaca laporan. Semua angkanya dijumlahkan dari nota yang tersimpan, tidak
/// dihitung ulang dari harga sekarang.
class PembacaLaporan {
  PembacaLaporan(this._data, {HakLaporan Function(Peran peran)? hak})
    : _hak = hak ?? hakLaporan,
      _pengaturan = SimpananPengaturan(_data);

  final DataKasirio _data;
  final HakLaporan Function(Peran peran) _hak;
  final SimpananPengaturan _pengaturan;

  /// Rincian nota tidak ikut dipantau, karena selalu tersimpan bersama notanya.
  Stream<LaporanPenjualan> pantauPenjualan(
    Tempat tempat,
    String stafId,
    MintaLaporan minta,
  ) => _data.setiapBerubah({
    _data.tabelNota,
    _data.tabelShift,
    _data.tabelStaf,
    _data.tabelPengaturan,
    _data.tabelCaraBayar,
    _data.tabelBarang,
  }, () => _data.transaction(() => _penjualan(tempat, stafId, minta)));

  Future<LaporanPenjualan> _penjualan(
    Tempat tempat,
    String stafId,
    MintaLaporan minta,
  ) async {
    final hak = await _periksa(stafId);
    final sembunyi =
        !hak.kelolaShift &&
        await _pengaturan.ambil(tempat, SetelanShift.sembunyikan);
    final dasar = _Syarat(
      tempat.tokoId,
      stafId: hak.semuaNota ? minta.stafId : stafId,
      cara: minta.cara,
      sembunyi: sembunyi,
    );
    final masa = minta.masa ?? await _semuaMasa(dasar);
    final syarat = dasar.di(masa);
    final masaLalu = minta.banding && minta.masa != null
        ? minta.masa!.sebelumnya(_data.sekarang().toLocal())
        : null;
    return LaporanPenjualan(
      masa: masa,
      angka: await _angka(syarat, hak),
      lalu: masaLalu == null
          ? null
          : (masa: masaLalu, angka: await _angka(dasar.di(masaLalu), hak)),
      perCara: await _perCara(syarat),
      barang: minta.barang == 0
          ? const []
          : await _barang(syarat, minta.barang, hak),
      perMasa: masa == null || minta.pecah == null
          ? const []
          : await _perMasa(dasar, masa.pecah(minta.pecah!), hak),
      adaTersembunyi: sembunyi && await _adaTersembunyi(syarat),
    );
  }

  Future<HakLaporan> _periksa(String stafId) async {
    final staf =
        await (_data.select(_data.tabelStaf)..where(
              (t) =>
                  t.id.equals(stafId) &
                  t.aktif.equals(true) &
                  t.dihapusPada.isNull(),
            ))
            .getSingleOrNull();
    final hak = staf == null ? null : _hak(staf.peran);
    if (hak == null || !hak.lihat) {
      throw const TidakBisaDisimpan('Anda belum punya izin melihat laporan.');
    }
    return hak;
  }

  Future<QueryRow> _satu(String sql, _Syarat s) =>
      _data.customSelect(sql, variables: s.isi).getSingle();

  /// Dari hari nota pertama sampai hari nota terakhir.
  Future<Masa?> _semuaMasa(_Syarat s) async {
    final b = await _satu(
      'SELECT min(n.waktu) AS awal, max(n.waktu) AS akhir '
      'FROM nota n WHERE $s',
      s,
    );
    final awal = b.readNullable<int>('awal');
    if (awal == null) return null;
    DateTime lokal(int ms) => const PengubahWaktu().fromSql(ms).toLocal();
    return Masa.antara(lokal(awal), lokal(b.read<int>('akhir')));
  }

  Future<AngkaLaporan> _angka(_Syarat s, HakLaporan hak) async {
    final n = await _satu(
      'SELECT coalesce(sum($_penjualanSaja), 0) AS transaksi, '
      "coalesce(sum(n.jenis = 'batal'), 0) AS dibatalkan, "
      "coalesce(sum(n.jenis = 'retur'), 0) AS diretur, "
      'coalesce(sum(n.total), 0) AS omzet, '
      'coalesce(sum(n.pajak), 0) AS pajak, '
      'coalesce(sum(n.biaya_lain), 0) AS biaya_lain, '
      'coalesce(sum(n.untung), 0) AS untung, '
      'coalesce(sum(n.mdr), 0) AS mdr '
      'FROM nota n WHERE $s',
      s,
    );
    final m = !hak.modal
        ? null
        : await _satu(
            'SELECT coalesce(sum(b.modal), 0) AS modal, '
            'coalesce(sum(CASE WHEN b.modal = 0 THEN b.subtotal END), 0) '
            'AS nol FROM nota n CROSS JOIN nota_baris b ON b.nota_id = n.id '
            'WHERE $s',
            s,
          );
    return AngkaLaporan(
      AngkaPenjualan(
        transaksi: n.read('transaksi'),
        omzet: n.read('omzet'),
        pajak: n.read('pajak'),
        biayaLain: n.read('biaya_lain'),
        modal: m?.read('modal') ?? 0,
        untungNota: n.read('untung'),
        mdr: n.read('mdr'),
      ),
      dibatalkan: n.read('dibatalkan'),
      diretur: n.read('diretur'),
      bermodalNol: m?.read('nol') ?? 0,
      lihatModal: hak.modal,
    );
  }

  Future<List<CaraLaporan>> _perCara(_Syarat s) async {
    final baris = await _data
        .customSelect(
          "SELECT coalesce(y.cara_bayar_id, '$caraKasbon') AS cara, "
          'coalesce(c.nama, y.nama) AS nama, sum(y.jumlah) AS jumlah, '
          'sum($_penjualanSaja) AS banyak '
          'FROM nota n CROSS JOIN nota_bayar y ON y.nota_id = n.id '
          'LEFT JOIN cara_bayar c ON c.id = y.cara_bayar_id '
          'WHERE $s GROUP BY 1 ORDER BY c.id IS NULL, c.urutan, 2',
          variables: s.isi,
        )
        .get();
    return [
      for (final b in baris)
        (
          id: b.read('cara'),
          nama: b.read('nama'),
          jumlah: b.read('jumlah'),
          banyak: b.read('banyak'),
        ),
    ];
  }

  /// Yang semuanya sudah diretur tidak ikut.
  Future<List<BarangTerjual>> _barang(
    _Syarat s,
    int paling,
    HakLaporan hak,
  ) async {
    final baris = await _data
        .customSelect(
          'SELECT coalesce(g.nama, t.nama) AS nama, g.satuan, t.jumlah, '
          't.omzet, t.tanpa_modal FROM (SELECT b.barang_id, b.nama, '
          'sum(b.jumlah * b.isi) AS jumlah, sum(b.subtotal) AS omzet, '
          'max(b.modal IS NULL) AS tanpa_modal '
          'FROM nota n CROSS JOIN nota_baris b ON b.nota_id = n.id '
          "WHERE $s GROUP BY coalesce(b.barang_id, 'nama:' || lower(b.nama)) "
          'HAVING sum(b.jumlah * b.isi) > 0 '
          'ORDER BY 3 DESC, 4 DESC, 2 LIMIT $paling) t '
          'LEFT JOIN barang g ON g.id = t.barang_id '
          'ORDER BY t.jumlah DESC, t.omzet DESC, t.nama',
          variables: s.isi,
        )
        .get();
    return [
      for (final b in baris)
        (
          nama: b.read('nama'),
          satuan: b.readNullable('satuan'),
          jumlah: b.read('jumlah'),
          omzet: b.read('omzet'),
          tanpaModal: hak.modal && b.read<bool>('tanpa_modal'),
        ),
    ];
  }

  /// Batas tiap potongan dihitung di Dart, supaya pergantian harinya sama
  /// dengan bagian laporan yang lain.
  Future<List<AngkaMasa>> _perMasa(
    _Syarat s,
    List<Masa> potongan,
    HakLaporan hak,
  ) async {
    final baris = await _data
        .customSelect(
          'WITH masa(i, mulai, sampai) AS (VALUES '
          '${[for (final (i, m) in potongan.indexed) '($i, ${_ms(m.mulai)}, ${_ms(m.sampai)})'].join(', ')}) '
          'SELECT m.i, count(*) AS nota, sum($_penjualanSaja) AS transaksi, '
          'sum(n.total) AS omzet, sum(n.untung - n.mdr) AS untung '
          'FROM masa m CROSS JOIN nota n ON n.waktu >= m.mulai '
          'AND n.waktu < m.sampai WHERE $s GROUP BY m.i',
          variables: s.isi,
        )
        .get();
    final isi = {for (final b in baris) b.read<int>('i'): b};
    return [
      for (final (i, m) in potongan.indexed)
        (
          masa: m,
          nota: isi[i]?.read('nota') ?? 0,
          transaksi: isi[i]?.read('transaksi') ?? 0,
          omzet: isi[i]?.read('omzet') ?? 0,
          untung: hak.modal ? isi[i]?.read<int>('untung') ?? 0 : null,
        ),
    ];
  }

  Future<bool> _adaTersembunyi(_Syarat s) async {
    final semua = s.termasukTersembunyi;
    return (await _satu(
      'SELECT EXISTS (SELECT 1 FROM nota n WHERE $semua '
      'AND $_shiftBerjalan) AS ada',
      semua,
    )).read<bool>('ada');
  }

  /// Kasbon yang belum lunas sekarang, dari jatuh tempo paling awal. Yang
  /// tanpa batas waktu paling akhir.
  Stream<List<KasbonDekat>> pantauKasbon(
    Tempat tempat,
    String stafId, {
    int paling = 3,
  }) => _data.setiapBerubah(
    {_data.tabelKasbonCatatan, _data.tabelPelanggan, _data.tabelStaf},
    () async {
      await _periksa(stafId);
      final baris = await _data
          .customSelect(
            'SELECT k.nota_id, p.nama, '
            'min(k.sisa, sum(k.sisa) OVER (PARTITION BY k.pelanggan_id)) '
            'AS sisa, k.tempo FROM (SELECT nota_id, pelanggan_id, '
            'sum(jumlah) AS sisa, max(jatuh_tempo) AS tempo, '
            'min(dibuat_pada) AS sejak FROM kasbon_catatan '
            'WHERE toko_id = ?1 GROUP BY nota_id, pelanggan_id) k '
            'INNER JOIN pelanggan p ON p.id = k.pelanggan_id '
            'WHERE k.nota_id IS NOT NULL AND k.sisa > 0 '
            'ORDER BY k.tempo IS NULL, k.tempo, k.sejak LIMIT ?2',
            variables: [Variable(tempat.tokoId), Variable(paling)],
          )
          .get();
      return [
        for (final b in baris)
          (
            notaId: b.read('nota_id'),
            pelanggan: b.read('nama'),
            sisa: b.read('sisa'),
            jatuhTempo: switch (b.readNullable<String>('tempo')) {
              null => null,
              final t => DateTime.parse(t),
            },
          ),
      ];
    },
  );

  /// Termasuk yang sudah dihapus, karena nota lamanya tetap ada.
  Stream<PilihanSaring> pantauPilihan(Tempat tempat, String stafId) =>
      _data.setiapBerubah({_data.tabelStaf, _data.tabelCaraBayar}, () async {
        final hak = await _periksa(stafId);
        String nama(String nama, DateTime? dihapus) =>
            dihapus == null ? nama : '$nama (dihapus)';
        final staf =
            await (_data.select(_data.tabelStaf)
                  ..where((t) => t.usahaId.equals(tempat.usahaId))
                  ..orderBy([
                    (t) => OrderingTerm.asc(t.dihapusPada.isNotNull()),
                    (t) => OrderingTerm.asc(t.nama.collate(Collate.noCase)),
                  ]))
                .get();
        final cara =
            await (_data.select(_data.tabelCaraBayar)
                  ..where((t) => t.tokoId.equals(tempat.tokoId))
                  ..orderBy([
                    (t) => OrderingTerm.asc(t.dihapusPada.isNotNull()),
                    (t) => OrderingTerm.asc(t.urutan),
                  ]))
                .get();
        return (
          staf: {
            if (hak.semuaNota)
              for (final s in staf) s.id: nama(s.nama, s.dihapusPada),
          },
          cara: {
            for (final c in cara) c.id: nama(c.nama, c.dihapusPada),
            caraKasbon: 'Kasbon',
          },
        );
      });

  /// Shift yang sudah ditutup, menurut waktu dibukanya. [masa] kosong berarti
  /// semuanya.
  Stream<LaporanShift> pantauShift(
    Tempat tempat,
    String stafId, {
    Masa? masa,
    String? kasirId,
    int paling = 50,
  }) => _data.setiapBerubah(
    {_data.tabelShift, _data.tabelShiftKas, _data.tabelLaci, _data.tabelStaf},
    () => _data.transaction(() async {
      final hak = await _periksa(stafId);
      final kasir = hak.kelolaShift ? kasirId : stafId;
      final isi = <Variable>[
        Variable(tempat.tokoId),
        if (kasir != null) Variable(kasir),
      ];
      final syarat = [
        'h.toko_id = ?1 AND h.dihapus_pada IS NULL '
            'AND h.ditutup_pada IS NOT NULL',
        if (kasir != null) 'h.staf_id = ?2',
        if (masa != null)
          'h.dibuka_pada >= ${_ms(masa.mulai)} '
              'AND h.dibuka_pada < ${_ms(masa.sampai)}',
      ].join(' AND ');
      final jumlah = await _data
          .customSelect(
            'SELECT count(*) AS banyak, '
            'coalesce(sum(max(h.seharusnya - h.terhitung, 0)), 0) AS kurang, '
            'coalesce(sum(max(h.terhitung - h.seharusnya, 0)), 0) AS lebih, '
            'coalesce(sum((SELECT sum(k.jumlah) FROM shift_kas k '
            "WHERE k.shift_id = h.id AND k.jenis = 'penjualan')), 0) AS tunai "
            'FROM shift h WHERE $syarat',
            variables: isi,
          )
          .getSingle();
      final baris = await _data
          .customSelect(
            'SELECT h.*, l.nama AS nama_laci, s.nama AS nama_kasir '
            'FROM shift h INNER JOIN laci l ON l.id = h.laci_id '
            'INNER JOIN staf s ON s.id = h.staf_id WHERE $syarat '
            'ORDER BY h.dibuka_pada DESC, h.id DESC LIMIT $paling',
            variables: isi,
          )
          .get();
      return LaporanShift(
        banyak: jumlah.read('banyak'),
        kurang: jumlah.read('kurang'),
        lebih: jumlah.read('lebih'),
        penjualanTunai: jumlah.read('tunai'),
        daftar: [
          for (final b in baris)
            RingkasShift(
              _data.tabelShift.map(b.data),
              laci: b.read('nama_laci'),
              kasir: b.read('nama_kasir'),
            ),
        ],
      );
    }),
  );
}

int _ms(DateTime waktu) => const PengubahWaktu().toSql(waktu);

const _penjualanSaja = "n.jenis IN ('jual', 'terlewat')";

const _shiftBerjalan =
    'EXISTS (SELECT 1 FROM shift h WHERE h.id = n.shift_id '
    'AND h.ditutup_pada IS NULL)';

/// Nota `n` yang dibayar lewat cara bernilai [nilai], seluruh atau sebagian.
String syaratCara(String nilai) =>
    'EXISTS (SELECT 1 FROM nota_bayar yc WHERE yc.nota_id = n.id '
    "AND coalesce(yc.cara_bayar_id, '$caraKasbon') = $nilai)";

/// Nota `n` mana yang dijumlahkan. Dipakai sama oleh semua bagian laporan,
/// supaya angkanya saling cocok.
class _Syarat {
  const _Syarat(
    this.tokoId, {
    required this.stafId,
    required this.cara,
    required this.sembunyi,
    this.masa,
  });

  final String tokoId;
  final String? stafId;
  final String? cara;
  final bool sembunyi;
  final Masa? masa;

  _Syarat di(Masa? masa) => _Syarat(
    tokoId,
    stafId: stafId,
    cara: cara,
    sembunyi: sembunyi,
    masa: masa,
  );

  _Syarat get termasukTersembunyi =>
      _Syarat(tokoId, stafId: stafId, cara: cara, sembunyi: false, masa: masa);

  List<Variable> get isi => [
    Variable(tokoId),
    if (stafId case final s?) Variable(s),
    if (cara case final c?) Variable(c),
  ];

  @override
  String toString() => [
    'n.toko_id = ?1',
    if (masa case final m?)
      'n.waktu >= ${_ms(m.mulai)} AND n.waktu < ${_ms(m.sampai)}',
    if (stafId != null) 'n.staf_id = ?2',
    if (cara != null) syaratCara(stafId == null ? '?2' : '?3'),
    if (sembunyi) 'NOT $_shiftBerjalan',
  ].join(' AND ');
}

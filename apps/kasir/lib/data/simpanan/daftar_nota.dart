import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import '../izin.dart';
import '../setelan_shift.dart';
import '../tabel/nota.dart';
import '../tabel/umum.dart';
import 'pembaca_laporan.dart';
import 'pembaca_nota.dart';
import 'simpanan_pengaturan.dart';
import 'umum.dart';

enum SaringNota {
  semua('Semua'),
  penjualan('Penjualan'),
  kasbon('Kasbon'),
  retur('Retur'),
  batal('Dibatalkan');

  const SaringNota(this.nama);

  final String nama;
}

/// [sampai] tidak termasuk. Kosong berarti tanpa batas. [cara] adalah ID cara
/// bayar atau `caraKasbon`.
typedef PermintaanDaftarNota = ({
  String teks,
  String? stafId,
  String? cara,
  SaringNota saring,
  DateTime? mulai,
  DateTime? sampai,
  int paling,
});

/// Satu nota di Daftar Nota. Hanya berisi yang boleh dilihat pembacanya.
class RingkasNota {
  const RingkasNota({
    required this.id,
    required this.jenis,
    required this.nomor,
    required this.nomorUrut,
    required this.waktu,
    required this.kasir,
    required this.status,
    required this.barang,
    required this.banyakBarang,
    this.pelanggan,
    this.total,
    this.caraBayar,
  });

  final String id;
  final JenisNota jenis;
  final String nomor;
  final int nomorUrut;
  final DateTime waktu;
  final String kasir;
  final StatusNota status;

  /// Nama barang pertama di nota itu.
  final String? barang;
  final int banyakBarang;
  final String? pelanggan;

  /// Kosong kalau hitungan lacinya disembunyikan dari pembacanya.
  final int? total;
  final String? caraBayar;
}

/// Membaca riwayat nota untuk Daftar Nota.
class DaftarNota {
  DaftarNota(this._data) : _pengaturan = SimpananPengaturan(_data);

  final DataKasirio _data;
  final SimpananPengaturan _pengaturan;

  /// Dari yang terbaru. Tanpa izin melihat semua nota, hanya notanya sendiri.
  Stream<List<RingkasNota>> pantau(
    Tempat tempat,
    String stafId,
    PermintaanDaftarNota minta,
  ) => _data.setiapBerubah({
    _data.tabelNota,
    _data.tabelShift,
    _data.tabelStaf,
    _data.tabelPengaturan,
  }, () => _baca(tempat, stafId, minta));

  Future<List<RingkasNota>> _baca(
    Tempat tempat,
    String stafId,
    PermintaanDaftarNota minta,
  ) => _data.transaction(() async {
    final staf = await (_data.select(
      _data.tabelStaf,
    )..where((t) => t.id.equals(stafId))).getSingle();
    // Selama shiftnya berjalan, jumlah notanya bisa dijumlahkan menjadi isi
    // laci.
    final sembunyi =
        !staf.peran.bolehKelolaShift &&
        await _pengaturan.ambil(tempat, SetelanShift.sembunyikan);

    final isi = <Variable>[Variable(tempat.tokoId)];
    String v(Object nilai) {
      isi.add(Variable(nilai));
      return '?${isi.length}';
    }

    int ms(DateTime waktu) => const PengubahWaktu().toSql(waktu);
    final syarat = [
      'n.toko_id = ?1',
      if (!staf.peran.bolehLihatSemuaNota) 'n.staf_id = ${v(stafId)}',
      if (minta.stafId case final s?) 'n.staf_id = ${v(s)}',
      if (minta.cara case final c?) ...[
        syaratCara(v(c)),
        // Yang cara bayarnya disembunyikan tidak boleh ketahuan dari
        // saringannya.
        if (sembunyi)
          'NOT EXISTS (SELECT 1 FROM shift h WHERE h.id = n.shift_id '
              'AND h.ditutup_pada IS NULL)',
      ],
      if (minta.mulai case final m?) 'n.waktu >= ${v(ms(m))}',
      if (minta.sampai case final s?) 'n.waktu < ${v(ms(s))}',
      ...switch (minta.saring) {
        SaringNota.semua => const <String>[],
        SaringNota.penjualan => const ["n.jenis IN ('jual', 'terlewat')"],
        SaringNota.kasbon => const [
          "n.jenis = 'jual' AND EXISTS (SELECT 1 FROM nota_bayar y "
              "WHERE y.nota_id = n.id AND y.jenis = 'kasbon')",
        ],
        SaringNota.retur => const ["n.jenis = 'retur'"],
        SaringNota.batal => const ["n.jenis = 'batal'"],
      },
      // Bukan LIKE, supaya `%` dan `_` dicari apa adanya.
      for (final k
          in minta.teks
              .trim()
              .toLowerCase()
              .split(RegExp(r'\s+'))
              .where((k) => k.isNotEmpty))
        _memuat(v(k)),
    ];
    final paling = v(minta.paling);

    final baris = await _data
        .customSelect(
          'SELECT n.*, s.nama AS kasir, '
          'h.id IS NOT NULL AND h.ditutup_pada IS NULL AS berjalan, '
          'EXISTS (SELECT 1 FROM nota k WHERE k.nota_asal_id = n.id '
          "AND k.jenis = 'batal') AS dibatalkan, "
          'EXISTS (SELECT 1 FROM nota k WHERE k.nota_asal_id = n.id '
          "AND k.jenis = 'retur') AS diretur, "
          '(SELECT sum(b.jumlah) FROM nota_baris b WHERE b.nota_id = n.id '
          'OR b.nota_id IN (SELECT k.id FROM nota k WHERE '
          "k.nota_asal_id = n.id AND k.jenis = 'retur')) AS sisa, "
          '(SELECT b.nama FROM nota_baris b WHERE b.nota_id = n.id '
          'ORDER BY b.urutan LIMIT 1) AS barang, '
          '(SELECT count(*) FROM nota_baris b WHERE b.nota_id = n.id) '
          'AS banyak_barang, '
          "(SELECT group_concat(y.nama, ' dan ') FROM (SELECT nama "
          'FROM nota_bayar WHERE nota_id = n.id ORDER BY urutan) y) AS cara '
          'FROM (SELECT n.*, n.rowid AS urut FROM nota n '
          'WHERE ${syarat.join(' AND ')} '
          'ORDER BY n.waktu DESC, n.rowid DESC LIMIT $paling) n '
          'INNER JOIN staf s ON s.id = n.staf_id '
          'LEFT JOIN shift h ON h.id = n.shift_id '
          'ORDER BY n.waktu DESC, n.urut DESC',
          variables: isi,
        )
        .get();
    return [
      for (final b in baris)
        _ringkas(b, sembunyi: sembunyi && b.read<bool>('berjalan')),
    ];
  });

  static String _memuat(String kata) =>
      '(instr(lower(n.nomor), $kata) > 0 '
      'OR CAST(n.nomor_urut AS TEXT) = $kata '
      "OR instr(lower(coalesce(n.nama_pelanggan, '')), $kata) > 0 "
      'OR EXISTS (SELECT 1 FROM nota_baris b WHERE b.nota_id = n.id '
      'AND instr(lower(b.nama), $kata) > 0))';

  RingkasNota _ringkas(QueryRow b, {required bool sembunyi}) {
    final nota = _data.tabelNota.map(b.data);
    return RingkasNota(
      id: nota.id,
      jenis: nota.jenis,
      nomor: nota.nomor,
      nomorUrut: nota.nomorUrut,
      waktu: nota.waktu,
      kasir: b.read<String>('kasir'),
      status: b.read<bool>('dibatalkan')
          ? StatusNota.dibatalkan
          : !b.read<bool>('diretur')
          ? StatusNota.selesai
          : b.read<int>('sisa') > 0
          ? StatusNota.direturSebagian
          : StatusNota.diretur,
      barang: b.readNullable<String>('barang'),
      banyakBarang: b.read<int>('banyak_barang'),
      pelanggan: nota.namaPelanggan,
      total: sembunyi ? null : nota.total,
      caraBayar: sembunyi ? null : b.readNullable<String>('cara'),
    );
  }
}

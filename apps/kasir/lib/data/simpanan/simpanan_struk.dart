import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import '../izin.dart';
import '../setelan_shift.dart';
import '../setelan_struk.dart';
import '../tabel/printer.dart';
import '../tabel/umum.dart';
import 'pemeriksa_izin.dart';
import 'simpanan_pengaturan.dart';
import 'umum.dart';

/// Yang terjadi pada struk satu nota.
class RiwayatCetak {
  const RiwayatCetak(this.terkirim);

  /// Yang sampai ke printer, dari yang paling lama.
  final List<CetakStruk> terkirim;

  /// Struk berikutnya bertulisan CETAK ULANG.
  bool get pernah => terkirim.isNotEmpty;
}

/// Satu baris di Struk Belum Tercetak.
typedef StrukBelum = ({
  String notaId,
  String nomor,
  int nomorUrut,
  DateTime waktu,

  /// Kosong kalau hitungan lacinya disembunyikan dari pembacanya.
  int? total,
});

/// Isi struk dan catatan pencetakannya.
class SimpananStruk {
  SimpananStruk(this._data) : _pengaturan = SimpananPengaturan(_data);

  final DataKasirio _data;
  final SimpananPengaturan _pengaturan;

  Future<SetelanStruk> setelan(Tempat tempat) async {
    Future<T> baca<T>(Setelan<T> s) => _pengaturan.ambil(tempat, s);
    return SetelanStruk(
      atas: await baca(SetelanStruk.kunciAtas),
      bawah: await baca(SetelanStruk.kunciBawah),
      alamat: await baca(SetelanStruk.kunciAlamat),
      kasir: await baca(SetelanStruk.kunciKasir),
      alamatPelanggan: await baca(SetelanStruk.kunciAlamatPelanggan),
      nomorBarang: await baca(SetelanStruk.kunciNomorBarang),
      satuan: await baca(SetelanStruk.kunciSatuan),
      jumlahBarang: await baca(SetelanStruk.kunciJumlahBarang),
      persenPajak: await baca(SetelanStruk.kunciPersenPajak),
      tandaTangan: await baca(SetelanStruk.kunciTandaTangan),
    );
  }

  Stream<SetelanStruk> pantauSetelan(Tempat tempat) =>
      _data.setiapBerubah({_data.tabelPengaturan}, () => setelan(tempat));

  /// Yang tidak berubah tidak ditulis.
  Future<void> simpanSetelan(Tempat tempat, Pelaku pelaku, SetelanStruk baru) =>
      _data.transaction(() async {
        await pastikanIzin(
          _data,
          tempat,
          pelaku,
          (p) => p.bolehAturPrinter,
          untuk: 'mengatur struk',
        );
        Future<void> tulis<T>(Setelan<T> s, T nilai) =>
            _pengaturan.simpan(tempat, pelaku, s, nilai);
        await tulis(SetelanStruk.kunciAtas, baru.atas.trim());
        await tulis(SetelanStruk.kunciBawah, baru.bawah.trim());
        await tulis(SetelanStruk.kunciAlamat, baru.alamat);
        await tulis(SetelanStruk.kunciKasir, baru.kasir);
        await tulis(SetelanStruk.kunciAlamatPelanggan, baru.alamatPelanggan);
        await tulis(SetelanStruk.kunciNomorBarang, baru.nomorBarang);
        await tulis(SetelanStruk.kunciSatuan, baru.satuan);
        await tulis(SetelanStruk.kunciJumlahBarang, baru.jumlahBarang);
        await tulis(SetelanStruk.kunciPersenPajak, baru.persenPajak);
        await tulis(SetelanStruk.kunciTandaTangan, baru.tandaTangan);
      });

  Future<void> pastikanBolehCetak(Tempat tempat, Pelaku pelaku) => pastikanIzin(
    _data,
    tempat,
    pelaku,
    (p) => p.bolehCetakStruk,
    untuk: 'mencetak struk',
  );

  /// Mencatat satu percobaan. [sebab] kosong berarti terkirim.
  Future<void> catat(
    Tempat tempat,
    Pelaku pelaku,
    String notaId, {
    required String? printerId,
    required int lembar,
    SebabGagalCetak? sebab,
  }) => _tulis(
    tempat,
    pelaku,
    notaId,
    sebab == null ? HasilCetak.terkirim : HasilCetak.gagal,
    printerId: printerId,
    sebab: sebab,
    lembar: lembar,
  );

  Future<RiwayatCetak> riwayat(Tempat tempat, String notaId) async =>
      RiwayatCetak(
        await (_data.select(_data.tabelCetakStruk)
              ..where(
                (t) =>
                    t.notaId.equals(notaId) &
                    t.tokoId.equals(tempat.tokoId) &
                    t.hasil.equalsValue(HasilCetak.terkirim),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.rowId)]))
            .get(),
      );

  Stream<RiwayatCetak> pantauRiwayat(Tempat tempat, String notaId) => _data
      .setiapBerubah({_data.tabelCetakStruk}, () => riwayat(tempat, notaId));

  /// Nota yang struknya pernah gagal di perangkat ini, belum pernah terkirim,
  /// dan belum dikeluarkan dari daftar. Yang terbaru lebih dulu.
  ///
  /// Totalnya mengikuti Daftar Nota: selama shiftnya berjalan, jumlah notanya
  /// bisa dijumlahkan menjadi isi laci. [stafId] kosong diperlakukan seperti
  /// kasir.
  Stream<List<StrukBelum>> pantauBelum(Tempat tempat, String? stafId) =>
      _data.setiapBerubah({
        _data.tabelNota,
        _data.tabelCetakStruk,
        _data.tabelShift,
        _data.tabelStaf,
        _data.tabelPengaturan,
      }, () => _data.transaction(() => _belum(tempat, stafId)));

  Future<List<StrukBelum>> _belum(Tempat tempat, String? stafId) async {
    final staf = stafId == null
        ? null
        : await (_data.select(
            _data.tabelStaf,
          )..where((t) => t.id.equals(stafId))).getSingleOrNull();
    final sembunyi =
        !(staf?.peran.bolehKelolaShift ?? false) &&
        await _pengaturan.ambil(tempat, SetelanShift.sembunyikan);
    final baris = await _data
        .customSelect(
          'SELECT n.id, n.nomor, n.nomor_urut, n.waktu, n.total, '
          'EXISTS (SELECT 1 FROM shift h WHERE h.id = n.shift_id '
          'AND h.ditutup_pada IS NULL) AS berjalan FROM nota n '
          'WHERE n.toko_id = ?1 AND n.id IN ('
          'SELECT c.nota_id FROM cetak_struk c '
          "WHERE c.perangkat_id = ?2 AND c.hasil = 'gagal' "
          'AND NOT EXISTS (SELECT 1 FROM cetak_struk d '
          "WHERE d.nota_id = c.nota_id AND (d.hasil = 'terkirim' "
          "OR (d.hasil = 'dilewati' AND d.rowid > c.rowid)))) "
          'ORDER BY n.waktu DESC, n.rowid DESC',
          variables: [Variable(tempat.tokoId), Variable(tempat.perangkatId)],
        )
        .get();
    return [
      for (final b in baris)
        (
          notaId: b.read<String>('id'),
          nomor: b.read<String>('nomor'),
          nomorUrut: b.read<int>('nomor_urut'),
          waktu: const PengubahWaktu().fromSql(b.read<int>('waktu')),
          total: sembunyi && b.read<bool>('berjalan')
              ? null
              : b.read<int>('total'),
        ),
    ];
  }

  /// Mengeluarkan nota dari daftar Struk Belum Tercetak. Notanya tetap ada.
  Future<void> lewati(Tempat tempat, Pelaku pelaku, List<String> notaId) =>
      _data.transaction(() async {
        await pastikanBolehCetak(tempat, pelaku);
        for (final id in notaId) {
          await _tulis(tempat, pelaku, id, HasilCetak.dilewati);
        }
      });

  /// Kebalikan [lewati]. Catatannya hanya bisa ditambah, jadi kegagalan
  /// terakhirnya dicatat sekali lagi.
  Future<void> kembalikan(Tempat tempat, Pelaku pelaku, List<String> notaId) =>
      _data.transaction(() async {
        await pastikanBolehCetak(tempat, pelaku);
        for (final id in notaId) {
          final gagal =
              await (_data.select(_data.tabelCetakStruk)
                    ..where(
                      (t) =>
                          t.notaId.equals(id) &
                          t.perangkatId.equals(tempat.perangkatId) &
                          t.hasil.equalsValue(HasilCetak.gagal),
                    )
                    ..orderBy([(t) => OrderingTerm.desc(t.rowId)])
                    ..limit(1))
                  .getSingle();
          await _tulis(
            tempat,
            pelaku,
            id,
            HasilCetak.gagal,
            printerId: gagal.printerId,
            sebab: gagal.sebab,
            lembar: gagal.lembar,
          );
        }
      });

  Future<void> _tulis(
    Tempat tempat,
    Pelaku pelaku,
    String notaId,
    HasilCetak hasil, {
    String? printerId,
    SebabGagalCetak? sebab,
    int lembar = 1,
  }) => _data
      .into(_data.tabelCetakStruk)
      .insert(
        TabelCetakStrukCompanion.insert(
          id: idBaru(),
          usahaId: tempat.usahaId,
          tokoId: tempat.tokoId,
          perangkatId: tempat.perangkatId,
          stafId: pelaku.stafId,
          notaId: notaId,
          printerId: Value(printerId),
          hasil: hasil,
          sebab: Value(sebab),
          lembar: Value(lembar),
          dibuatPada: _data.sekarang(),
        ),
      );
}

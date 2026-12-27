import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import '../izin.dart';
import '../tabel/umum.dart';
import 'pemeriksa_izin.dart';
import 'simpanan_aktivitas.dart';
import 'umum.dart';

class SimpananPelanggan {
  SimpananPelanggan(this._data) : _aktivitas = SimpananAktivitas(_data);

  final DataKasirio _data;
  final SimpananAktivitas _aktivitas;

  /// Yang nama atau nomor HP-nya memuat [teks], urut nama.
  Stream<List<Pelanggan>> pantau(
    Tempat tempat, {
    String teks = '',
    int paling = 100,
  }) {
    final cari = teks.trim();
    // Nomor dicari angkanya saja, karena bisa ditulis dengan strip atau spasi.
    final angka = cari.replaceAll(RegExp('[^0-9]'), '');
    return (_data.select(_data.tabelPelanggan)
          ..where(
            (t) =>
                t.usahaId.equals(tempat.usahaId) &
                t.dihapusPada.isNull() &
                (cari.isEmpty
                    ? const Constant(true)
                    : _memuat(t.nama.lower(), Variable(cari).lower()) |
                          (angka.isEmpty
                              ? const Constant(false)
                              : _memuat(
                                  _angkaSaja(t.telepon),
                                  Variable(angka),
                                ))),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.nama.collate(Collate.noCase))])
          ..limit(paling))
        .watch();
  }

  Stream<Pelanggan?> pantauSatu(Tempat tempat, String id) =>
      _satu(tempat, id).watchSingleOrNull();

  Future<Pelanggan?> ambil(Tempat tempat, String id) =>
      _satu(tempat, id).getSingleOrNull();

  SimpleSelectStatement<$TabelPelangganTable, Pelanggan> _satu(
    Tempat tempat,
    String id,
  ) => _data.select(_data.tabelPelanggan)
    ..where(
      (t) =>
          t.id.equals(id) &
          t.usahaId.equals(tempat.usahaId) &
          t.dihapusPada.isNull(),
    );

  Future<Pelanggan> tambah(
    Tempat tempat,
    Pelaku pelaku, {
    required String nama,
    String? telepon,
    String? alamat,
  }) {
    final rapi = _nama(nama);
    return _data.transaction(() async {
      await _pastikanBoleh(tempat, pelaku);
      await _pastikanNamaBelumDipakai(tempat, rapi);
      final waktu = _data.sekarang();
      final baru = await _data
          .into(_data.tabelPelanggan)
          .insertReturning(
            TabelPelangganCompanion.insert(
              id: idBaru(),
              usahaId: tempat.usahaId,
              nama: rapi,
              telepon: Value(bolehKosong(telepon)),
              alamat: Value(bolehKosong(alamat)),
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
      await _aktivitas.catat(
        tempat,
        pelaku,
        Tindakan.pelangganDitambah,
        keterangan: rapi,
      );
      return baru;
    });
  }

  Future<Pelanggan> ubah(
    Tempat tempat,
    Pelaku pelaku,
    String id, {
    required String nama,
    String? telepon,
    String? alamat,
  }) {
    final rapi = _nama(nama);
    return _data.transaction(() async {
      await _pastikanBoleh(tempat, pelaku);
      final lama = await ambil(tempat, id);
      if (lama == null) {
        throw const TidakBisaDisimpan('Pelanggan tidak ditemukan.');
      }
      await _pastikanNamaBelumDipakai(tempat, rapi, kecuali: id);
      final baru = lama.copyWith(
        nama: rapi,
        telepon: Value(bolehKosong(telepon)),
        alamat: Value(bolehKosong(alamat)),
      );
      if (baru == lama) return lama;
      final tersimpan = baru.copyWith(diubahPada: _data.sekarang());
      await _data.update(_data.tabelPelanggan).replace(tersimpan);
      await _aktivitas.catat(
        tempat,
        pelaku,
        Tindakan.pelangganDiubah,
        keterangan: lama.nama == rapi ? rapi : '${lama.nama} menjadi $rapi',
      );
      return tersimpan;
    });
  }

  String _nama(String nama) => wajibDiisi(nama, 'Isi nama pelanggan dulu.');

  Future<void> _pastikanBoleh(Tempat tempat, Pelaku pelaku) => pastikanIzin(
    _data,
    tempat,
    pelaku,
    (p) => p.bolehJualan,
    untuk: 'mengubah pelanggan',
  );

  Future<void> _pastikanNamaBelumDipakai(
    Tempat tempat,
    String nama, {
    String? kecuali,
  }) async {
    final kembar =
        await (_data.select(_data.tabelPelanggan)..where(
              (t) =>
                  t.usahaId.equals(tempat.usahaId) &
                  t.dihapusPada.isNull() &
                  t.nama.collate(Collate.noCase).equals(nama),
            ))
            .get();
    if (kembar.any((p) => p.id != kecuali)) {
      throw const TidakBisaDisimpan(
        'Nama ini sudah ada. Tambahkan pembeda, misalnya nama jalannya.',
      );
    }
  }

  Expression<bool> _memuat(Expression<String> kolom, Expression<String> kata) =>
      FunctionCallExpression<int>('instr', [
        coalesce([kolom, const Constant('')]),
        kata,
      ]).isBiggerThanValue(0);

  Expression<String> _angkaSaja(Expression<String> kolom) =>
      ['-', ' ', '+'].fold(
        kolom,
        (isi, buang) => FunctionCallExpression('replace', [
          isi,
          Constant(buang),
          const Constant(''),
        ]),
      );
}

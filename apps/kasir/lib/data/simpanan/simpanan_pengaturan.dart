import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import '../tabel/pengaturan.dart';
import '../tabel/umum.dart';
import 'simpanan_aktivitas.dart';
import 'umum.dart';

/// Satu pengaturan: kuncinya, untuk siapa berlaku, dan nilai bawaannya.
class Setelan<T> {
  const Setelan._(
    this.kunci,
    this.lingkup,
    this.bawaan,
    this._baca,
    this._tulis,
  );

  static Setelan<bool> nyala(
    String kunci,
    Lingkup lingkup, {
    required bool bawaan,
  }) => Setelan._(
    kunci,
    lingkup,
    bawaan,
    bool.tryParse,
    (nilai) => nilai.toString(),
  );

  static Setelan<int> angka(
    String kunci,
    Lingkup lingkup, {
    required int bawaan,
  }) => Setelan._(
    kunci,
    lingkup,
    bawaan,
    int.tryParse,
    (nilai) => nilai.toString(),
  );

  static Setelan<String> teks(
    String kunci,
    Lingkup lingkup, {
    String bawaan = '',
  }) => Setelan._(kunci, lingkup, bawaan, (teks) => teks, (nilai) => nilai);

  static Setelan<T> pilihan<T extends Berkode>(
    String kunci,
    Lingkup lingkup,
    List<T> semua, {
    required T bawaan,
  }) => Setelan._(
    kunci,
    lingkup,
    bawaan,
    (teks) => semua.where((v) => v.kode == teks).firstOrNull,
    (nilai) => nilai.kode,
  );

  final String kunci;
  final Lingkup lingkup;
  final T bawaan;
  final T? Function(String teks) _baca;
  final String Function(T nilai) _tulis;

  /// Nilai yang belum diisi atau tidak dikenal memakai [bawaan].
  T baca(String? teks) => teks == null ? bawaan : _baca(teks) ?? bawaan;

  String tulis(T nilai) => _tulis(nilai);
}

class SimpananPengaturan {
  SimpananPengaturan(this._data) : _aktivitas = SimpananAktivitas(_data);

  final DataKasirio _data;
  final SimpananAktivitas _aktivitas;

  Future<T> ambil<T>(Tempat tempat, Setelan<T> setelan) async =>
      setelan.baca((await _baris(tempat, setelan).getSingleOrNull())?.nilai);

  Stream<T> pantau<T>(Tempat tempat, Setelan<T> setelan) => _baris(
    tempat,
    setelan,
  ).watchSingleOrNull().map((baris) => setelan.baca(baris?.nilai)).distinct();

  Future<void> simpan<T>(
    Tempat tempat,
    Pelaku pelaku,
    Setelan<T> setelan,
    T nilai,
  ) => _data.transaction(() async {
    final lama = await _baris(tempat, setelan).getSingleOrNull();
    final teks = setelan.tulis(nilai);
    if (teks == (lama?.nilai ?? setelan.tulis(setelan.bawaan))) return;

    final waktu = _data.sekarang();
    if (lama == null) {
      await _data
          .into(_data.tabelPengaturan)
          .insert(
            TabelPengaturanCompanion.insert(
              id: idBaru(),
              usahaId: tempat.usahaId,
              lingkup: setelan.lingkup,
              pemilikId: _pemilik(tempat, setelan.lingkup),
              kunci: setelan.kunci,
              nilai: teks,
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
    } else {
      await _data
          .update(_data.tabelPengaturan)
          .replace(lama.copyWith(nilai: teks, diubahPada: waktu));
    }
    await _aktivitas.catat(
      tempat,
      pelaku,
      Tindakan.pengaturanDiubah,
      keterangan: '${setelan.kunci}: $teks',
    );
  });

  SimpleSelectStatement<$TabelPengaturanTable, Pengaturan> _baris(
    Tempat tempat,
    Setelan<Object?> setelan,
  ) => _data.select(_data.tabelPengaturan)
    ..where(
      (t) =>
          t.pemilikId.equals(_pemilik(tempat, setelan.lingkup)) &
          t.kunci.equals(setelan.kunci),
    );

  static String _pemilik(Tempat tempat, Lingkup lingkup) => switch (lingkup) {
    Lingkup.usaha => tempat.usahaId,
    Lingkup.toko => tempat.tokoId,
    Lingkup.perangkat => tempat.perangkatId,
  };
}

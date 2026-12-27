import 'package:drift/drift.dart';
import 'package:inti_dart/inti_dart.dart';

import '../data_kasirio.dart';
import '../izin.dart';
import '../tabel/pengaturan.dart';
import '../tabel/umum.dart';
import 'pemeriksa_izin.dart';
import 'simpanan_pengaturan.dart';
import 'umum.dart';

/// Kapan nomor urut struk mulai lagi dari 1.
enum UlangUrut implements Berkode {
  harian('harian', 'Setiap hari', UlangNomor.harian),
  mingguan('mingguan', 'Setiap Senin', UlangNomor.mingguan),
  bulanan('bulanan', 'Setiap bulan', UlangNomor.bulanan),
  tahunan('tahunan', 'Setiap tahun', UlangNomor.tahunan),
  tidakPernah('tidak_pernah', 'Tidak pernah', UlangNomor.tidakPernah);

  const UlangUrut(this.kode, this.nama, this.ulang);

  @override
  final String kode;
  final String nama;
  final UlangNomor ulang;
}

/// Nomor nota yang tidak pernah kembar, dan nomor urut pendek di struk.
/// Keduanya dihitung dari nota di perangkat ini, jadi tidak butuh internet.
class NomorNota {
  NomorNota(this._data) : _pengaturan = SimpananPengaturan(_data);

  final DataKasirio _data;
  final SimpananPengaturan _pengaturan;

  static final setelanUlang = Setelan.pilihan(
    'nomor_urut_ulang',
    Lingkup.toko,
    UlangUrut.values,
    bawaan: UlangUrut.harian,
  );

  /// Nomor nota terakhir saat kasir menekan "Mulai dari 1". Memakai nomornya,
  /// bukan jamnya, supaya tetap benar walaupun jam perangkat diubah.
  static final _mulaiSetelah = Setelan.teks(
    'nomor_urut_mulai_setelah',
    Lingkup.perangkat,
  );

  /// Dipanggil di transaksi yang menyimpan notanya, untuk semua jenis nota.
  Future<({String nomor, int urut})> berikutnya(Tempat tempat) async {
    final perangkat = await (_data.select(
      _data.tabelPerangkat,
    )..where((t) => t.id.equals(tempat.perangkatId))).getSingle();
    final hari = _data.sekarang().toLocal();
    String dua(int angka) => '$angka'.padLeft(2, '0');
    final awalan =
        'TRX-${'${hari.year}'.padLeft(4, '0')}${dua(hari.month)}'
        '${dua(hari.day)}-${perangkat.kode}-';
    // Batas atasnya ':', huruf tepat setelah '9'.
    final terakhir = await _data
        .customSelect(
          'SELECT max(CAST(substr(nomor, ?1) AS INTEGER)) AS urut FROM nota '
          'WHERE toko_id = ?2 AND nomor >= ?3 AND nomor < ?4',
          variables: [
            Variable(awalan.length + 1),
            Variable(tempat.tokoId),
            Variable(awalan),
            Variable('$awalan:'),
          ],
          readsFrom: {_data.tabelNota},
        )
        .map((b) => b.readNullable<int>('urut'))
        .getSingle();
    return (
      nomor: '$awalan${'${(terakhir ?? 0) + 1}'.padLeft(4, '0')}',
      urut: await _urut(tempat),
    );
  }

  /// Nomor urut nota berikutnya, untuk halaman pengaturan.
  Stream<int> pantau(Tempat tempat) => _data.setiapBerubah({
    _data.tabelNota,
    _data.tabelPengaturan,
  }, () => _urut(tempat));

  /// Nota berikutnya di perangkat ini memakai nomor urut 1.
  Future<void> mulaiLagi(Tempat tempat, Pelaku pelaku) =>
      _data.transaction(() async {
        await pastikanIzin(
          _data,
          tempat,
          pelaku,
          (p) => p.bolehUbahToko,
          untuk: 'mengubah pengaturan toko',
        );
        final terakhir = await _terakhir(tempat);
        if (terakhir == null) return;
        await _pengaturan.simpan(tempat, pelaku, _mulaiSetelah, terakhir.nomor);
      });

  Future<int> _urut(Tempat tempat) async {
    final terakhir = await _terakhir(tempat);
    final mulaiLagi =
        terakhir != null &&
        terakhir.nomor == await _pengaturan.ambil(tempat, _mulaiSetelah);
    return nomorUrutBerikutnya(
      ulang: (await _pengaturan.ambil(tempat, setelanUlang)).ulang,
      sekarang: _data.sekarang().toLocal(),
      terakhir: mulaiLagi ? null : terakhir?.nomorUrut,
      waktuTerakhir: mulaiLagi ? null : terakhir?.dibuatPada.toLocal(),
    );
  }

  /// Menurut urutan masuknya, bukan jamnya.
  Future<Nota?> _terakhir(Tempat tempat) =>
      (_data.select(_data.tabelNota)
            ..where(
              (t) =>
                  t.perangkatId.equals(tempat.perangkatId) &
                  t.tokoId.equals(tempat.tokoId),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.rowId)])
            ..limit(1))
          .getSingleOrNull();
}

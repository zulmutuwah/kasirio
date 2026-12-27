import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import '../tabel/umum.dart';
import 'umum.dart';

/// Kasbon pelanggan. Sisanya selalu jumlah semua catatannya. Pembayaran dan
/// batas kasbon menyusul di tahap 4.
class SimpananKasbon {
  SimpananKasbon(this._data);

  final DataKasirio _data;

  /// Kasbon pelanggan itu sekarang.
  Stream<int> pantauSisa(Tempat tempat, String pelangganId) {
    final k = _data.tabelKasbonCatatan;
    final jumlah = k.jumlah.sum();
    return (_data.selectOnly(k)
          ..addColumns([jumlah])
          ..where(
            k.usahaId.equals(tempat.usahaId) &
                k.pelangganId.equals(pelangganId),
          ))
        .map((b) => b.read(jumlah) ?? 0)
        .watchSingle();
  }

  /// Dipanggil di transaksi yang menyimpan notanya, setelah nota itu.
  Future<void> tambah(
    Tempat tempat,
    Pelaku pelaku, {
    required String pelangganId,
    required String notaId,
    required int jumlah,
    DateTime? jatuhTempo,
  }) => _data
      .into(_data.tabelKasbonCatatan)
      .insert(
        TabelKasbonCatatanCompanion.insert(
          id: idBaru(),
          usahaId: tempat.usahaId,
          tokoId: tempat.tokoId,
          perangkatId: tempat.perangkatId,
          stafId: pelaku.stafId,
          pelangganId: pelangganId,
          jumlah: jumlah,
          notaId: Value(notaId),
          jatuhTempo: Value(jatuhTempo == null ? null : _tanggal(jatuhTempo)),
          dibuatPada: _data.sekarang(),
        ),
      );
}

/// Tanggal saja, YYYY-MM-DD.
String _tanggal(DateTime hari) {
  String angka(int nilai, int panjang) => '$nilai'.padLeft(panjang, '0');
  return '${angka(hari.year, 4)}-${angka(hari.month, 2)}-${angka(hari.day, 2)}';
}

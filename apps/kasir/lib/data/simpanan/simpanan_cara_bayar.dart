import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import '../tabel/pembayaran.dart';
import '../tabel/umum.dart';
import 'umum.dart';

class SimpananCaraBayar {
  SimpananCaraBayar(this._data);

  final DataKasirio _data;

  /// Dipanggil sekali, di dalam transaksi yang membuat tokonya.
  Future<void> isiBawaan(Tempat tempat) async {
    final waktu = _data.sekarang();
    for (final (urutan, jenis) in JenisBayar.bawaan.indexed) {
      await _data
          .into(_data.tabelCaraBayar)
          .insert(
            TabelCaraBayarCompanion.insert(
              id: idBaru(),
              usahaId: tempat.usahaId,
              tokoId: tempat.tokoId,
              jenis: jenis,
              nama: jenis.nama,
              urutan: urutan,
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
    }
  }

  /// Cara bayar toko menurut urutannya, termasuk yang dimatikan.
  Stream<List<CaraBayar>> pantau(Tempat tempat) =>
      (_data.select(_data.tabelCaraBayar)
            ..where(
              (t) => t.tokoId.equals(tempat.tokoId) & t.dihapusPada.isNull(),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.urutan)]))
          .watch();
}

import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import '../tabel/shift.dart';
import '../tabel/umum.dart';
import 'umum.dart';

/// Shiftnya ditutup di antara halaman dibuka dan simpanan ditulis.
class ShiftSudahDitutup extends TidakBisaDisimpan {
  const ShiftSudahDitutup() : super('Shift ini sudah ditutup.');
}

/// Satu-satunya jalan menulis `shift_kas`. Dipakai nota, retur, dan halaman
/// Shift.
class UangLaci {
  UangLaci(this._data);

  final DataKasirio _data;

  /// Shift yang menerima uang dari staf itu: shiftnya sendiri, atau shift yang
  /// terbuka di perangkat ini kalau ia belum membukanya. Kosong kalau tidak
  /// ada. Jualan tetap jalan.
  Future<Shift?> shiftUntuk(Tempat tempat, String stafId) async {
    final berjalan =
        await (_data.select(_data.tabelShift)
              ..where(
                (t) =>
                    t.tokoId.equals(tempat.tokoId) &
                    t.ditutupPada.isNull() &
                    t.dihapusPada.isNull() &
                    (t.stafId.equals(stafId) |
                        t.perangkatId.equals(tempat.perangkatId)),
              )
              ..orderBy([
                (t) => OrderingTerm.desc(t.dibukaPada),
                (t) => OrderingTerm.desc(t.id),
              ]))
            .get();
    return berjalan.where((s) => s.stafId == stafId).firstOrNull ??
        berjalan.firstOrNull;
  }

  /// Uang yang seharusnya ada di laci shift itu.
  Future<int> isi(String shiftId) async {
    final jumlah = _data.tabelShiftKas.jumlah.sum();
    final baris =
        await (_data.selectOnly(_data.tabelShiftKas)
              ..addColumns([jumlah])
              ..where(_data.tabelShiftKas.shiftId.equals(shiftId)))
            .getSingle();
    return baris.read(jumlah) ?? 0;
  }

  /// Mencatat satu gerakan uang. [jumlah] plus berarti masuk laci, minus
  /// berarti keluar.
  ///
  /// Panggil di transaksi yang sama dengan penyebabnya. Kosong kalau tidak ada
  /// [shift] atau tidak ada uang yang bergerak. Ditolak kalau shiftnya sudah
  /// ditutup, karena hitungannya sudah selesai.
  Future<ShiftKas?> catat(
    Tempat tempat,
    Pelaku pelaku, {
    required Shift? shift,
    required JenisKas jenis,
    required int jumlah,
    String? notaId,
    String? keterangan,
  }) => _data.transaction(() async {
    // Uang awal tetap dicatat walaupun nol.
    if (shift == null || (jumlah == 0 && jenis != JenisKas.uangAwal)) {
      return null;
    }
    final kini = await (_data.select(
      _data.tabelShift,
    )..where((t) => t.id.equals(shift.id))).getSingle();
    if (kini.ditutupPada != null) throw const ShiftSudahDitutup();
    return _data
        .into(_data.tabelShiftKas)
        .insertReturning(
          TabelShiftKasCompanion.insert(
            id: idBaru(),
            usahaId: tempat.usahaId,
            tokoId: tempat.tokoId,
            shiftId: shift.id,
            stafId: pelaku.stafId,
            jenis: jenis,
            jumlah: jumlah,
            saldo: await isi(shift.id) + jumlah,
            notaId: Value(notaId),
            keterangan: Value(bolehKosong(keterangan)),
            dibuatPada: _data.sekarang(),
          ),
        );
  });
}

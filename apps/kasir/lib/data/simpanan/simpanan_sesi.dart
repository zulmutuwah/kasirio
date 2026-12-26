import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import '../hash_pin.dart';
import 'pemeriksa_pin.dart';
import 'simpanan_aktivitas.dart';
import 'umum.dart';

/// Siapa yang sedang bertugas di perangkat ini.
///
/// Disimpan, supaya menutup aplikasi tidak menjadi jalan untuk masuk sebagai
/// orang lain.
class SimpananSesi {
  SimpananSesi(this._data, {HashPin hash = const HashArgon2()})
    : _aktivitas = SimpananAktivitas(_data),
      _pemeriksa = PemeriksaPin(_data, hash);

  final DataKasirio _data;
  final SimpananAktivitas _aktivitas;
  final PemeriksaPin _pemeriksa;

  /// Kosong kalau terkunci, atau stafnya sudah tidak aktif.
  Stream<Staf?> pantau() {
    final s = _data.tabelStaf;
    final ini = _data.tabelPerangkatIni;
    return (_data.select(s).join([
          innerJoin(ini, ini.stafId.equalsExp(s.id), useColumns: false),
        ])..where(s.aktif.equals(true) & s.dihapusPada.isNull()))
        .watchSingleOrNull()
        .map((baris) => baris?.readTable(s))
        .distinct();
  }

  /// Mengunci. Setelah ini harus memilih orang lagi.
  Future<void> kunci() => _tulis(null);

  /// Masuk tanpa [pin] hanya bisa untuk orang yang belum punya PIN.
  Future<HasilPeriksa<Staf>> masuk(
    Tempat tempat,
    String stafId, {
    String? pin,
  }) async {
    final HasilPeriksa<Staf> hasil;
    if (pin == null) {
      final staf = await _staf(tempat, stafId);
      if (staf.pinHash != null) {
        throw const TidakBisaDisimpan('Isi PIN dulu.');
      }
      hasil = Cocok(staf);
    } else {
      hasil = await _pemeriksa.periksa(
        pin,
        baca: () => _staf(tempat, stafId),
        hash: (staf) => staf.pinHash,
        cocok: (staf) => staf,
      );
    }
    if (hasil case Cocok(bukti: final diperiksa)) {
      await _data.transaction(() async {
        // PIN bisa saja diganti atau stafnya dinonaktifkan sesaat tadi.
        final staf = await _staf(tempat, stafId);
        if (staf.pinHash != diperiksa.pinHash) {
          throw const TidakBisaDisimpan('PIN baru diganti. Coba lagi.');
        }
        await _tulis(stafId);
        await _aktivitas.catat(tempat, Pelaku(stafId), Tindakan.kasirMasuk);
      });
    }
    return hasil;
  }

  Future<Duration> sisaTunggu(String stafId) => _pemeriksa.sisaTunggu(stafId);

  Future<Staf> _staf(Tempat tempat, String stafId) async {
    final staf =
        await (_data.select(_data.tabelStaf)..where(
              (t) =>
                  t.id.equals(stafId) &
                  t.usahaId.equals(tempat.usahaId) &
                  t.aktif.equals(true) &
                  t.dihapusPada.isNull(),
            ))
            .getSingleOrNull();
    if (staf == null) {
      throw const TidakBisaDisimpan('Staf ini sudah tidak aktif.');
    }
    return staf;
  }

  Future<void> _tulis(String? stafId) => _data
      .update(_data.tabelPerangkatIni)
      .write(TabelPerangkatIniCompanion(stafId: Value(stafId)));
}

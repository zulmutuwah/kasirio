import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import '../hash_pin.dart';
import '../izin.dart';
import '../tabel/staf.dart';
import '../tabel/umum.dart';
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

  /// Jalan keluar saat PIN pemilik lupa dan tidak ada yang bisa jualan: membuat
  /// staf "Kasir" tanpa PIN, lalu langsung bertugas. Mengembalikan namanya.
  ///
  /// Ditolak selama perangkat tidak terkunci atau masih ada staf lain yang bisa
  /// jualan, supaya nota tetap tercatat atas nama orangnya.
  Future<String> jualanSebagaiKasir(Tempat tempat) =>
      _data.transaction(() async {
        final semua =
            await (_data.select(_data.tabelStaf)..where(
                  (t) =>
                      t.usahaId.equals(tempat.usahaId) & t.dihapusPada.isNull(),
                ))
                .get();
        final pemilik = semua.firstWhere((s) => s.peran == Peran.pemilik);
        if (pemilik.pinHash == null) {
          throw const TidakBisaDisimpan('Pemilik bisa masuk tanpa PIN.');
        }
        final ini = await _data.select(_data.tabelPerangkatIni).getSingle();
        if (semua.any((s) => s.aktif && s.id == ini.stafId)) {
          throw const TidakBisaDisimpan('Masih ada yang bertugas.');
        }
        if (semua.any((s) => s.bisaGantikanJualan)) {
          throw const TidakBisaDisimpan(
            'Masih ada staf yang bisa jualan. Pilih namanya.',
          );
        }
        final terpakai = {for (final s in semua) s.nama.toLowerCase()};
        var nama = 'Kasir';
        for (var i = 2; terpakai.contains(nama.toLowerCase()); i++) {
          nama = 'Kasir $i';
        }
        final id = idBaru();
        final waktu = _data.sekarang();
        await _data
            .into(_data.tabelStaf)
            .insert(
              TabelStafCompanion.insert(
                id: id,
                usahaId: tempat.usahaId,
                nama: nama,
                peran: Peran.kasir,
                dibuatPada: waktu,
                diubahPada: waktu,
              ),
            );
        await _aktivitas.catat(
          tempat,
          Pelaku(id),
          Tindakan.jualanSebagaiKasir,
          keterangan: nama,
        );
        await _tulis(id);
        return nama;
      });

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

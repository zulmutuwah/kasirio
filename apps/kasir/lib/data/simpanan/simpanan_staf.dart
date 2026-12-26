import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import '../hash_pin.dart';
import '../tabel/staf.dart';
import '../tabel/umum.dart';
import 'pemeriksa_pin.dart';
import 'simpanan_aktivitas.dart';
import 'umum.dart';

/// Hanya pemilik, atau staf yang disetujui pemilik, yang bisa mengubah staf.
class SimpananStaf {
  SimpananStaf(this._data, {this._hash = const HashArgon2()})
    : _aktivitas = SimpananAktivitas(_data),
      _pemeriksa = PemeriksaPin(_data, _hash);

  final DataKasirio _data;
  final HashPin _hash;
  final SimpananAktivitas _aktivitas;
  final PemeriksaPin _pemeriksa;

  /// Staf yang belum dihapus: pemilik lebih dulu, lalu menurut nama.
  Stream<List<Staf>> pantau(String usahaId) =>
      (_data.select(_data.tabelStaf)
            ..where((t) => t.usahaId.equals(usahaId) & t.dihapusPada.isNull())
            ..orderBy([
              (t) => OrderingTerm.desc(t.peran.equalsValue(Peran.pemilik)),
              (t) => OrderingTerm.asc(t.nama.lower()),
              (t) => OrderingTerm.asc(t.id),
            ]))
          .watch();

  /// Tanpa [pin], staf masuk tanpa ditanya PIN.
  Future<String> tambah(
    Tempat tempat,
    Pelaku pelaku, {
    required String nama,
    required Peran peran,
    String? pin,
  }) async {
    final namaStaf = wajibDiisi(nama, 'Isi nama staf dulu.');
    final pinHash = await _hashPin(pin);
    return _data.transaction(() async {
      final pemilik = await _pastikanPemilik(tempat, pelaku);
      if (peran == Peran.pemilik) throw _pemilikHanyaSatu;
      if (pemilik.pinHash == null) {
        throw const TidakBisaDisimpan(
          'Buat PIN pemilik dulu sebelum menambah staf.',
        );
      }
      await _pastikanNamaBelumDipakai(tempat, namaStaf);
      final waktu = _data.sekarang();
      final id = idBaru();
      await _data
          .into(_data.tabelStaf)
          .insert(
            TabelStafCompanion.insert(
              id: id,
              usahaId: tempat.usahaId,
              nama: namaStaf,
              peran: peran,
              pinHash: Value(pinHash),
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
      await _aktivitas.catat(
        tempat,
        pelaku,
        Tindakan.stafDitambah,
        keterangan: '$namaStaf, ${peran.nama}',
      );
      return id;
    });
  }

  /// Tanpa [pin], PIN lamanya tetap. PIN pemilik diganti lewat `SimpananPin`.
  Future<void> ubah(
    Tempat tempat,
    Pelaku pelaku,
    String stafId, {
    required String nama,
    required Peran peran,
    String? pin,
  }) async {
    final namaStaf = wajibDiisi(nama, 'Isi nama staf dulu.');
    final pinHash = await _hashPin(pin);
    return _data.transaction(() async {
      await _pastikanPemilik(tempat, pelaku);
      final lama = await _staf(tempat, stafId);
      if ((lama.peran == Peran.pemilik) != (peran == Peran.pemilik)) {
        throw _pemilikHanyaSatu;
      }
      if (pinHash != null) {
        if (lama.peran == Peran.pemilik) throw _pinPemilikTerpisah;
        await _tulis(stafId, TabelStafCompanion(pinHash: Value(pinHash)));
        await _pemeriksa.hapusHitungan(stafId);
        await _aktivitas.catat(
          tempat,
          pelaku,
          Tindakan.pinStafDibuat,
          keterangan: lama.nama,
        );
      }
      if (lama.nama == namaStaf && lama.peran == peran) return;
      await _pastikanNamaBelumDipakai(tempat, namaStaf, kecuali: stafId);

      await _tulis(
        stafId,
        TabelStafCompanion(nama: Value(namaStaf), peran: Value(peran)),
      );
      await _aktivitas.catat(
        tempat,
        pelaku,
        Tindakan.stafDiubah,
        keterangan:
            '${lama.nama}, ${lama.peran.nama} menjadi '
            '$namaStaf, ${peran.nama}',
      );
    });
  }

  /// Staf yang tidak aktif tidak bisa masuk, tetapi catatannya tetap ada.
  Future<void> aturAktif(
    Tempat tempat,
    Pelaku pelaku,
    String stafId, {
    required bool aktif,
  }) => _data.transaction(() async {
    await _pastikanPemilik(tempat, pelaku);
    final lama = await _staf(tempat, stafId);
    if (lama.aktif == aktif) return;
    if (lama.peran == Peran.pemilik) throw _pemilikTetapAda;

    await _tulis(stafId, TabelStafCompanion(aktif: Value(aktif)));
    await _aktivitas.catat(
      tempat,
      pelaku,
      aktif ? Tindakan.stafDiaktifkan : Tindakan.stafDinonaktifkan,
      keterangan: lama.nama,
    );
  });

  Future<void> hapus(Tempat tempat, Pelaku pelaku, String stafId) =>
      _data.transaction(() async {
        await _pastikanPemilik(tempat, pelaku);
        final lama = await _staf(tempat, stafId);
        if (lama.peran == Peran.pemilik) throw _pemilikTetapAda;

        await _tulis(
          stafId,
          TabelStafCompanion(
            aktif: const Value(false),
            dihapusPada: Value(_data.sekarang()),
          ),
        );
        await _aktivitas.catat(
          tempat,
          pelaku,
          Tindakan.stafDihapus,
          keterangan: lama.nama,
        );
      });

  static const _pemilikHanyaSatu = TidakBisaDisimpan(
    'Peran Pemilik tidak bisa diberikan atau diganti.',
  );
  static const _pinPemilikTerpisah = TidakBisaDisimpan(
    'PIN pemilik diganti di halaman Profil dan PIN.',
  );
  static const _pemilikTetapAda = TidakBisaDisimpan(
    'Pemilik tidak bisa dinonaktifkan atau dihapus.',
  );

  Future<String?> _hashPin(String? pin) async {
    if (pin == null) return null;
    pastikanPinSah(pin);
    return _hash.buat(pin);
  }

  /// Staf yang tidak aktif ikut diperiksa, karena bisa diaktifkan lagi.
  Future<void> _pastikanNamaBelumDipakai(
    Tempat tempat,
    String nama, {
    String? kecuali,
  }) async {
    final semua =
        await (_data.select(_data.tabelStaf)..where(
              (t) => t.usahaId.equals(tempat.usahaId) & t.dihapusPada.isNull(),
            ))
            .get();
    if (semua.any(
      (s) => s.id != kecuali && s.nama.toLowerCase() == nama.toLowerCase(),
    )) {
      throw const TidakBisaDisimpan('Nama ini sudah dipakai.');
    }
  }

  /// Mengembalikan pemilik yang melakukan atau menyetujui.
  Future<Staf> _pastikanPemilik(Tempat tempat, Pelaku pelaku) async {
    final pemilik =
        await (_data.select(_data.tabelStaf)..where(
              (t) =>
                  t.usahaId.equals(tempat.usahaId) &
                  t.id.isIn([pelaku.stafId, ?pelaku.disetujuiOleh]) &
                  t.peran.equalsValue(Peran.pemilik) &
                  t.aktif.equals(true) &
                  t.dihapusPada.isNull(),
            ))
            .get();
    if (pemilik.isEmpty) {
      throw const TidakBisaDisimpan('Hanya pemilik yang bisa mengubah staf.');
    }
    return pemilik.first;
  }

  Future<Staf> _staf(Tempat tempat, String stafId) async {
    final staf =
        await (_data.select(_data.tabelStaf)..where(
              (t) =>
                  t.id.equals(stafId) &
                  t.usahaId.equals(tempat.usahaId) &
                  t.dihapusPada.isNull(),
            ))
            .getSingleOrNull();
    if (staf == null) throw const TidakBisaDisimpan('Staf tidak ditemukan.');
    return staf;
  }

  Future<void> _tulis(String stafId, TabelStafCompanion isi) =>
      (_data.update(_data.tabelStaf)..where((t) => t.id.equals(stafId))).write(
        isi.copyWith(diubahPada: Value(_data.sekarang())),
      );
}

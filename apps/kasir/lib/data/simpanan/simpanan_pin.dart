import 'dart:math';

import 'package:drift/drift.dart';
import 'package:inti_dart/inti_dart.dart';

import '../data_kasirio.dart';
import '../hash_pin.dart';
import '../tabel/staf.dart';
import 'simpanan_aktivitas.dart';
import 'umum.dart';

const batasSalahPin = 5;
const lamaTungguPin = Duration(minutes: 1);

/// Bukti bahwa PIN atau kode pemulihan pemilik baru saja diisi dengan benar.
///
/// Tidak berlaku lagi setelah PIN atau kodenya diganti.
class BuktiPemilik {
  const BuktiPemilik._(this._pemilik, {required this.lewatKode});

  final Staf _pemilik;
  final bool lewatKode;

  String get stafId => _pemilik.id;
}

/// Hasil membuat PIN atau kode pemulihan. [kode] tidak bisa dibaca lagi.
class PinBaru {
  const PinBaru._(this.kode, this.bukti);

  final String kode;
  final BuktiPemilik bukti;
}

sealed class HasilPeriksa {
  const HasilPeriksa();
}

class Cocok extends HasilPeriksa {
  const Cocok(this.bukti);

  final BuktiPemilik bukti;
}

class TidakCocok extends HasilPeriksa {
  const TidakCocok(this.sisaCoba);

  final int sisaCoba;
}

/// Terlalu banyak salah.
class HarusMenunggu extends HasilPeriksa {
  const HarusMenunggu(this.sisa);

  final Duration sisa;
}

class SimpananPin {
  SimpananPin(this._data, {this._hash = const HashArgon2(), Random? acak})
    : _acak = acak ?? Random.secure(),
      _aktivitas = SimpananAktivitas(_data);

  final DataKasirio _data;
  final HashPin _hash;
  final Random _acak;
  final SimpananAktivitas _aktivitas;

  Future<Staf> pemilik(Tempat tempat) => _pemilik(tempat).getSingle();

  Stream<Staf> pantauPemilik(Tempat tempat) => _pemilik(tempat).watchSingle();

  /// Membuat PIN pemilik yang pertama, beserta kode pemulihannya.
  Future<PinBaru> buatPertama(Tempat tempat, String pin) =>
      _simpanPin(tempat, pin, Tindakan.pinDibuat, (pemilik) {
        if (pemilik.pinHash != null) {
          throw const TidakBisaDisimpan('PIN pemilik sudah dibuat.');
        }
      });

  /// Mengganti PIN dan kode pemulihan sekaligus.
  Future<PinBaru> ganti(Tempat tempat, BuktiPemilik bukti, String pin) =>
      _simpanPin(
        tempat,
        pin,
        bukti.lewatKode ? Tindakan.pinDibuatUlang : Tindakan.pinDiganti,
        (pemilik) => _pastikanBerlaku(bukti, pemilik),
      );

  /// Mengganti kode pemulihan saja. PIN-nya tetap.
  Future<PinBaru> buatKodeBaru(Tempat tempat, BuktiPemilik bukti) async {
    final kode = kodePemulihanBaru(_acak);
    final hash = await _hash.buat(kode);
    return _data.transaction(() async {
      final pemilik = await _pemilik(tempat).getSingle();
      _pastikanBerlaku(bukti, pemilik);
      await _tulis(
        pemilik.id,
        TabelStafCompanion(
          kodePemulihanHash: Value(hash),
          kodePemulihanDipastikan: const Value(false),
        ),
      );
      await _aktivitas.catat(
        tempat,
        Pelaku(pemilik.id),
        Tindakan.kodePemulihanDibuat,
      );
      return _baru(tempat, kode);
    });
  }

  /// Pemilik sudah membuktikan kodenya tersimpan.
  Future<void> pastikanKode(Tempat tempat) => _data.transaction(() async {
    final pemilik = await _pemilik(tempat).getSingle();
    await _tulis(
      pemilik.id,
      const TabelStafCompanion(kodePemulihanDipastikan: Value(true)),
    );
  });

  Future<HasilPeriksa> periksaPin(Tempat tempat, String pin) =>
      _periksa(tempat, pin, lewatKode: false);

  Future<HasilPeriksa> periksaKode(Tempat tempat, String kode) =>
      _periksa(tempat, rapikanKode(kode), lewatKode: true);

  /// Sisa waktu menunggu pemilik. Nol kalau boleh mencoba.
  Future<Duration> sisaTunggu(Tempat tempat) => _data.transaction(
    () async => _tunggu((await _pemilik(tempat).getSingle()).id),
  );

  Future<HasilPeriksa> _periksa(
    Tempat tempat,
    String isian, {
    required bool lewatKode,
  }) async {
    // Dihitung salah dulu sebelum diperiksa, supaya menutup aplikasi di tengah
    // pemeriksaan tidak memberi kesempatan tambahan.
    final (pemilik, tunggu, sisaCoba) = await _data.transaction(() async {
      final pemilik = await _pemilik(tempat).getSingle();
      final tunggu = await _tunggu(pemilik.id);
      if (tunggu > Duration.zero) return (pemilik, tunggu, 0);
      return (pemilik, tunggu, await _hitungSalah(pemilik.id));
    });
    if (tunggu > Duration.zero) return HarusMenunggu(tunggu);

    final hash = lewatKode ? pemilik.kodePemulihanHash : pemilik.pinHash;
    if (hash != null && await _hash.cocok(isian, hash)) {
      await _hapusHitungan(pemilik.id);
      return Cocok(BuktiPemilik._(pemilik, lewatKode: lewatKode));
    }
    return sisaCoba == 0
        ? const HarusMenunggu(lamaTungguPin)
        : TidakCocok(sisaCoba);
  }

  Future<Duration> _tunggu(String stafId) async {
    final sampai = (await _percobaan(stafId).getSingleOrNull())?.tungguSampai;
    if (sampai == null) return Duration.zero;
    final sekarang = _data.sekarang();
    final sisa = sampai.difference(sekarang);
    if (sisa <= Duration.zero) return Duration.zero;
    if (sisa <= lamaTungguPin) return sisa;

    // Jam perangkat dimundurkan. Mulai menunggu lagi dari sekarang, supaya
    // pemilik tidak terkunci lebih dari satu menit.
    await _percobaanTulis(stafId, 0, sekarang.add(lamaTungguPin));
    return lamaTungguPin;
  }

  /// Mengembalikan sisa kesempatan kalau isian ini ternyata salah.
  Future<int> _hitungSalah(String stafId) async {
    final salah =
        ((await _percobaan(stafId).getSingleOrNull())?.salah ?? 0) + 1;
    if (salah >= batasSalahPin) {
      await _percobaanTulis(stafId, 0, _data.sekarang().add(lamaTungguPin));
      return 0;
    }
    await _percobaanTulis(stafId, salah, null);
    return batasSalahPin - salah;
  }

  Future<PinBaru> _simpanPin(
    Tempat tempat,
    String pin,
    Tindakan tindakan,
    void Function(Staf pemilik) periksa,
  ) async {
    if (!pinSah(pin)) {
      throw const TidakBisaDisimpan('PIN harus 4 sampai 6 angka.');
    }
    final kode = kodePemulihanBaru(_acak);
    final pinHash = await _hash.buat(pin);
    final kodeHash = await _hash.buat(kode);
    return _data.transaction(() async {
      final pemilik = await _pemilik(tempat).getSingle();
      periksa(pemilik);
      await _tulis(
        pemilik.id,
        TabelStafCompanion(
          pinHash: Value(pinHash),
          kodePemulihanHash: Value(kodeHash),
          kodePemulihanDipastikan: const Value(false),
        ),
      );
      await _hapusHitungan(pemilik.id);
      await _aktivitas.catat(tempat, Pelaku(pemilik.id), tindakan);
      return _baru(tempat, kode);
    });
  }

  Future<PinBaru> _baru(Tempat tempat, String kode) async => PinBaru._(
    kode,
    BuktiPemilik._(await _pemilik(tempat).getSingle(), lewatKode: false),
  );

  static void _pastikanBerlaku(BuktiPemilik bukti, Staf pemilik) {
    final lama = bukti._pemilik;
    if (lama.id != pemilik.id ||
        lama.pinHash != pemilik.pinHash ||
        lama.kodePemulihanHash != pemilik.kodePemulihanHash) {
      throw const TidakBisaDisimpan('PIN sudah diganti. Ulangi dari awal.');
    }
  }

  SimpleSelectStatement<$TabelStafTable, Staf> _pemilik(Tempat tempat) =>
      _data.select(_data.tabelStaf)..where(
        (t) =>
            t.usahaId.equals(tempat.usahaId) &
            t.peran.equalsValue(Peran.pemilik) &
            t.dihapusPada.isNull(),
      );

  SimpleSelectStatement<$TabelPercobaanPinTable, PercobaanPin> _percobaan(
    String stafId,
  ) =>
      _data.select(_data.tabelPercobaanPin)
        ..where((t) => t.stafId.equals(stafId));

  Future<void> _percobaanTulis(
    String stafId,
    int salah,
    DateTime? tungguSampai,
  ) => _data
      .into(_data.tabelPercobaanPin)
      .insertOnConflictUpdate(
        PercobaanPin(stafId: stafId, salah: salah, tungguSampai: tungguSampai),
      );

  Future<void> _hapusHitungan(String stafId) => (_data.delete(
    _data.tabelPercobaanPin,
  )..where((t) => t.stafId.equals(stafId))).go();

  Future<void> _tulis(String stafId, TabelStafCompanion isi) =>
      (_data.update(_data.tabelStaf)..where((t) => t.id.equals(stafId))).write(
        isi.copyWith(diubahPada: Value(_data.sekarang())),
      );
}

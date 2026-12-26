import 'dart:math';

import 'package:drift/drift.dart';
import 'package:inti_dart/inti_dart.dart';

import '../data_kasirio.dart';
import '../hash_pin.dart';
import '../tabel/staf.dart';
import 'pemeriksa_pin.dart';
import 'simpanan_aktivitas.dart';
import 'umum.dart';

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

class SimpananPin {
  SimpananPin(this._data, {this._hash = const HashArgon2(), Random? acak})
    : _acak = acak ?? Random.secure(),
      _aktivitas = SimpananAktivitas(_data),
      _pemeriksa = PemeriksaPin(_data, _hash);

  final DataKasirio _data;
  final HashPin _hash;
  final Random _acak;
  final SimpananAktivitas _aktivitas;
  final PemeriksaPin _pemeriksa;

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

  Future<HasilPeriksa<BuktiPemilik>> periksaPin(Tempat tempat, String pin) =>
      _pemeriksa.periksa(
        pin,
        baca: () => _pemilik(tempat).getSingle(),
        hash: (pemilik) => pemilik.pinHash,
        cocok: (pemilik) => BuktiPemilik._(pemilik, lewatKode: false),
      );

  Future<HasilPeriksa<BuktiPemilik>> periksaKode(Tempat tempat, String kode) =>
      _pemeriksa.periksa(
        rapikanKode(kode),
        baca: () => _pemilik(tempat).getSingle(),
        hash: (pemilik) => pemilik.kodePemulihanHash,
        cocok: (pemilik) => BuktiPemilik._(pemilik, lewatKode: true),
      );

  /// Sisa waktu menunggu pemilik. Nol kalau boleh mencoba.
  Future<Duration> sisaTunggu(Tempat tempat) async =>
      _pemeriksa.sisaTunggu((await pemilik(tempat)).id);

  Future<PinBaru> _simpanPin(
    Tempat tempat,
    String pin,
    Tindakan tindakan,
    void Function(Staf pemilik) periksa,
  ) async {
    pastikanPinSah(pin);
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
      await _pemeriksa.hapusHitungan(pemilik.id);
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

  Future<void> _tulis(String stafId, TabelStafCompanion isi) =>
      (_data.update(_data.tabelStaf)..where((t) => t.id.equals(stafId))).write(
        isi.copyWith(diubahPada: Value(_data.sekarang())),
      );
}

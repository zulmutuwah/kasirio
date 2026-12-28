import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import '../hash_pin.dart';
import '../tabel/staf.dart';
import 'pemeriksa_pin.dart';
import 'simpanan_aktivitas.dart';
import 'umum.dart';

/// Bukti bahwa PIN pemilik baru saja diisi atau dibuat dengan benar.
///
/// Tidak berlaku lagi setelah PIN-nya diganti.
class BuktiPemilik {
  const BuktiPemilik._(this._pemilik);

  final Staf _pemilik;

  String get stafId => _pemilik.id;
}

class SimpananPin {
  SimpananPin(this._data, {this._hash = const HashArgon2()})
    : _aktivitas = SimpananAktivitas(_data),
      _pemeriksa = PemeriksaPin(_data, _hash);

  final DataKasirio _data;
  final HashPin _hash;
  final SimpananAktivitas _aktivitas;
  final PemeriksaPin _pemeriksa;

  Future<Staf> pemilik(Tempat tempat) => _pemilik(tempat).getSingle();

  Stream<Staf> pantauPemilik(Tempat tempat) => _pemilik(tempat).watchSingle();

  /// Membuat PIN pemilik yang pertama. Hanya pemilik sendiri yang bisa, supaya
  /// staf tidak membuatnya lebih dulu.
  Future<BuktiPemilik> buatPertama(Tempat tempat, Pelaku pelaku, String pin) =>
      _simpanPin(tempat, pin, Tindakan.pinDibuat, (pemilik) {
        if (pelaku.stafId != pemilik.id) {
          throw const TidakBisaDisimpan(
            'Hanya pemilik yang bisa membuat PIN ini.',
          );
        }
        if (pemilik.pinHash != null) {
          throw const TidakBisaDisimpan('PIN pemilik sudah dibuat.');
        }
      });

  Future<BuktiPemilik> ganti(Tempat tempat, BuktiPemilik bukti, String pin) =>
      _simpanPin(
        tempat,
        pin,
        Tindakan.pinDiganti,
        (pemilik) => _pastikanBerlaku(bukti, pemilik),
      );

  Future<HasilPeriksa<BuktiPemilik>> periksaPin(Tempat tempat, String pin) =>
      _pemeriksa.periksa(
        pin,
        baca: () => _pemilik(tempat).getSingle(),
        hash: (pemilik) => pemilik.pinHash,
        cocok: BuktiPemilik._,
      );

  /// Menolak kalau PIN pemilik sudah dibuat tetapi [bukti] kosong atau sudah
  /// tidak berlaku. Tanpa PIN, tidak ada yang perlu dibuktikan.
  Future<void> pastikanBukti(Tempat tempat, BuktiPemilik? bukti) async {
    final pemilik = await _pemilik(tempat).getSingle();
    if (pemilik.pinHash == null) return;
    if (bukti == null) throw const TidakBisaDisimpan('Perlu PIN pemilik.');
    _pastikanBerlaku(bukti, pemilik);
  }

  /// Sisa waktu menunggu pemilik. Nol kalau boleh mencoba.
  Future<Duration> sisaTunggu(Tempat tempat) async =>
      _pemeriksa.sisaTunggu((await pemilik(tempat)).id);

  Future<BuktiPemilik> _simpanPin(
    Tempat tempat,
    String pin,
    Tindakan tindakan,
    void Function(Staf pemilik) periksa,
  ) async {
    pastikanPinSah(pin);
    final pinHash = await _hash.buat(pin);
    return _data.transaction(() async {
      final pemilik = await _pemilik(tempat).getSingle();
      periksa(pemilik);
      await (_data.update(
        _data.tabelStaf,
      )..where((t) => t.id.equals(pemilik.id))).write(
        TabelStafCompanion(
          pinHash: Value(pinHash),
          // Sisa kode pemulihan dari versi lama ikut dibuang.
          kodePemulihanHash: const Value(null),
          kodePemulihanDipastikan: const Value(false),
          diubahPada: Value(_data.sekarang()),
        ),
      );
      await _pemeriksa.hapusHitungan(pemilik.id);
      await _aktivitas.catat(tempat, Pelaku(pemilik.id), tindakan);
      return BuktiPemilik._(await _pemilik(tempat).getSingle());
    });
  }

  static void _pastikanBerlaku(BuktiPemilik bukti, Staf pemilik) {
    final lama = bukti._pemilik;
    if (lama.id != pemilik.id || lama.pinHash != pemilik.pinHash) {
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
}

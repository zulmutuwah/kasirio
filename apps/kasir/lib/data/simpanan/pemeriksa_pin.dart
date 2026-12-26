import 'package:drift/drift.dart';
import 'package:inti_dart/inti_dart.dart';

import '../data_kasirio.dart';
import '../hash_pin.dart';
import 'umum.dart';

const batasSalahPin = 5;
const lamaTungguPin = Duration(minutes: 1);

/// Hasil memeriksa PIN atau kode. [T] adalah yang didapat kalau cocok.
sealed class HasilPeriksa<T> {
  const HasilPeriksa();
}

class Cocok<T> extends HasilPeriksa<T> {
  const Cocok(this.bukti);

  final T bukti;
}

class TidakCocok extends HasilPeriksa<Never> {
  const TidakCocok(this.sisaCoba);

  final int sisaCoba;
}

/// Terlalu banyak salah.
class HarusMenunggu extends HasilPeriksa<Never> {
  const HarusMenunggu(this.sisa);

  final Duration sisa;
}

void pastikanPinSah(String pin) {
  if (!pinSah(pin)) {
    throw const TidakBisaDisimpan('PIN harus 4 sampai 6 angka.');
  }
}

/// Mencocokkan PIN dan menghitung salahnya, terpisah untuk setiap orang.
class PemeriksaPin {
  PemeriksaPin(this._data, this._hash);

  final DataKasirio _data;
  final HashPin _hash;

  /// [baca] mengambil orangnya, lalu [hash] memilih yang dicocokkan.
  Future<HasilPeriksa<T>> periksa<T>(
    String isian, {
    required Future<Staf> Function() baca,
    required String? Function(Staf staf) hash,
    required T Function(Staf staf) cocok,
  }) async {
    // Dihitung salah dulu sebelum diperiksa, supaya menutup aplikasi di tengah
    // pemeriksaan tidak memberi kesempatan tambahan.
    final (staf, tunggu, sisaCoba) = await _data.transaction(() async {
      final staf = await baca();
      final tunggu = await sisaTunggu(staf.id);
      if (tunggu > Duration.zero) return (staf, tunggu, 0);
      return (staf, tunggu, await _hitungSalah(staf.id));
    });
    if (tunggu > Duration.zero) return HarusMenunggu(tunggu);

    final tersimpan = hash(staf);
    if (tersimpan != null && await _hash.cocok(isian, tersimpan)) {
      await hapusHitungan(staf.id);
      return Cocok(cocok(staf));
    }
    return sisaCoba == 0
        ? const HarusMenunggu(lamaTungguPin)
        : TidakCocok(sisaCoba);
  }

  /// Nol kalau boleh mencoba.
  Future<Duration> sisaTunggu(String stafId) => _data.transaction(() async {
    final sampai = (await _percobaan(stafId).getSingleOrNull())?.tungguSampai;
    if (sampai == null) return Duration.zero;
    final sekarang = _data.sekarang();
    final sisa = sampai.difference(sekarang);
    if (sisa <= Duration.zero) return Duration.zero;
    if (sisa <= lamaTungguPin) return sisa;

    // Jam perangkat dimundurkan. Mulai menunggu lagi dari sekarang, supaya
    // tidak ada yang terkunci lebih dari satu menit.
    await _tulis(stafId, 0, sekarang.add(lamaTungguPin));
    return lamaTungguPin;
  });

  Future<void> hapusHitungan(String stafId) => (_data.delete(
    _data.tabelPercobaanPin,
  )..where((t) => t.stafId.equals(stafId))).go();

  /// Mengembalikan sisa kesempatan kalau isian ini ternyata salah.
  Future<int> _hitungSalah(String stafId) async {
    final salah =
        ((await _percobaan(stafId).getSingleOrNull())?.salah ?? 0) + 1;
    if (salah >= batasSalahPin) {
      await _tulis(stafId, 0, _data.sekarang().add(lamaTungguPin));
      return 0;
    }
    await _tulis(stafId, salah, null);
    return batasSalahPin - salah;
  }

  SimpleSelectStatement<$TabelPercobaanPinTable, PercobaanPin> _percobaan(
    String stafId,
  ) =>
      _data.select(_data.tabelPercobaanPin)
        ..where((t) => t.stafId.equals(stafId));

  Future<void> _tulis(String stafId, int salah, DateTime? tungguSampai) => _data
      .into(_data.tabelPercobaanPin)
      .insertOnConflictUpdate(
        PercobaanPin(stafId: stafId, salah: salah, tungguSampai: tungguSampai),
      );
}

import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/dart.dart';
import 'package:cryptography/helpers.dart';

/// Mengubah PIN dan kode pemulihan menjadi hash, supaya angka aslinya tidak
/// pernah tersimpan.
abstract interface class HashPin {
  Future<String> buat(String rahasia);

  /// Hash yang bentuknya tidak dikenal dianggap tidak cocok.
  Future<bool> cocok(String rahasia, String hash);
}

/// Argon2id, sengaja lambat supaya PIN sulit dicoba satu per satu.
///
/// Ukurannya ikut ditulis di hash, jadi bisa dinaikkan nanti tanpa membuat PIN
/// lama tidak berlaku.
class HashArgon2 implements HashPin {
  const HashArgon2({this.memori = 19456, this.putaran = 2});

  /// Dalam KiB.
  final int memori;
  final int putaran;

  @override
  Future<String> buat(String rahasia) async {
    final acak = Random.secure();
    final garam = [for (var i = 0; i < 16; i++) acak.nextInt(256)];
    final hasil = await _hitung(rahasia, garam, memori, putaran);
    return [
      'argon2id',
      memori,
      putaran,
      base64Encode(garam),
      base64Encode(hasil),
    ].join(r'$');
  }

  @override
  Future<bool> cocok(String rahasia, String hash) async {
    if (hash.split(r'$') case [
      'argon2id',
      final memori,
      final putaran,
      final garam,
      final isi,
    ]) {
      final hasil = await _hitung(
        rahasia,
        base64Decode(garam),
        int.parse(memori),
        int.parse(putaran),
      );
      return constantTimeBytesEquality.equals(hasil, base64Decode(isi));
    }
    return false;
  }

  /// Dihitung di luar jalur layar, supaya layar tidak tersendat.
  static Future<List<int>> _hitung(
    String rahasia,
    List<int> garam,
    int memori,
    int putaran,
  ) => Isolate.run(() async {
    final kunci = await DartArgon2id(
      parallelism: 1,
      memory: memori,
      iterations: putaran,
      hashLength: 32,
      maxIsolates: 0,
    ).deriveKeyFromPassword(password: rahasia, nonce: garam);
    return kunci.extractBytes();
  });
}

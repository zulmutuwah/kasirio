import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/hash_pin.dart';
import 'package:kasir/data/simpanan/simpanan_toko.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/staf.dart';

/// Toko karangan di memori. Jamnya maju satu detik setiap dibaca.
class TokoUji {
  TokoUji.dari(this.data, this.tempat, this.pemilik);

  final DataKasirio data;
  final Tempat tempat;
  final Pelaku pemilik;

  static Future<TokoUji> buat([DateTime Function()? jam]) async {
    final data = dataUji(null, jam);
    final tempat = await SimpananToko(data).buat(nama: 'Toko Kenanga');
    final pemilik = await data.select(data.tabelStaf).getSingle();
    return TokoUji.dari(data, tempat, Pelaku(pemilik.id));
  }

  /// Toko yang sudah dibuat lewat layar.
  static Future<TokoUji> dariData(DataKasirio data) async {
    final tempat = await SimpananToko(data).tempat();
    final pemilik = await (data.select(
      data.tabelStaf,
    )..where((t) => t.peran.equalsValue(Peran.pemilik))).getSingle();
    return TokoUji.dari(data, tempat!, Pelaku(pemilik.id));
  }

  /// Berpura-pura PIN pemilik sudah dibuat.
  Future<void> isiPinPemilik() =>
      (data.update(data.tabelStaf)
            ..where((t) => t.peran.equalsValue(Peran.pemilik)))
          .write(const TabelStafCompanion(pinHash: Value('hash karangan')));

  /// Kode tindakan yang tercatat, dari yang paling lama.
  Future<List<String>> tindakan() async {
    final semua = await (data.select(
      data.tabelAktivitas,
    )..orderBy([(t) => OrderingTerm.asc(t.dibuatPada)])).get();
    return [for (final a in semua) a.tindakan];
  }
}

/// Bukan hash sungguhan, supaya test cepat dan isinya mudah diperiksa.
class HashUji implements HashPin {
  const HashUji();

  @override
  Future<String> buat(String rahasia) async => 'uji:$rahasia';

  @override
  Future<bool> cocok(String rahasia, String hash) async =>
      hash == 'uji:$rahasia';
}

DataKasirio dataUji([QueryExecutor? tempat, DateTime Function()? jamUji]) {
  var jam = DateTime.utc(2026, 12, 26, 8);
  final data = DataKasirio(
    tempat ?? NativeDatabase.memory(),
    jam: jamUji ?? () => jam = jam.add(const Duration(seconds: 1)),
  );
  // Test layar yang gagal di tengah jalan masih memegang datanya. Tanpa batas
  // waktu, semua test sesudahnya ikut macet.
  addTearDown(
    () => data.close().timeout(const Duration(seconds: 2), onTimeout: () {}),
  );
  return data;
}

Matcher ditolak(String pesan) =>
    throwsA(isA<TidakBisaDisimpan>().having((e) => e.pesan, 'pesan', pesan));

/// Windows kadang masih memegang file sesaat setelah database ditutup.
Future<void> hapusFolder(Directory folder) async {
  for (var coba = 1; ; coba++) {
    try {
      await folder.delete(recursive: true);
      return;
    } on FileSystemException {
      if (coba == 20) rethrow;
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }
}

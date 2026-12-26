import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../perangkat/penyimpanan.dart';
import 'tabel/pengaturan.dart';
import 'tabel/staf.dart';
import 'tabel/umum.dart';
import 'tabel/usaha.dart';

part 'data_kasirio.g.dart';

/// Data yang disimpan di perangkat.
@DriftDatabase(
  tables: [
    TabelUsaha,
    TabelToko,
    TabelPerangkat,
    TabelPerangkatIni,
    TabelStaf,
    TabelPercobaanPin,
    TabelAktivitas,
    TabelPengaturan,
  ],
  include: {'tabel/aturan.drift'},
)
class DataKasirio extends _$DataKasirio {
  DataKasirio(super.e, {DateTime Function()? jam}) : _jam = jam ?? DateTime.now;

  final DateTime Function() _jam;

  /// Waktu sekarang dalam UTC. Test bisa menggantinya.
  DateTime sekarang() => _jam().toUtc();

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, dari, ke) async {
      if (dari > ke) throw DataLebihBaru(dari, ke);
      throw StateError('Belum ada perubahan tabel dari versi $dari ke $ke.');
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

/// Data pernah dibuka dengan aplikasi yang lebih baru. Datanya tidak disentuh.
class DataLebihBaru implements Exception {
  const DataLebihBaru(this.versiData, this.versiAplikasi);

  final int versiData;
  final int versiAplikasi;

  @override
  String toString() =>
      'DataLebihBaru: data versi $versiData, aplikasi versi $versiAplikasi';
}

/// Penyimpanan aman saat listrik atau baterai mati: setiap simpanan ditulis
/// sampai ke disk sebelum dianggap selesai.
QueryExecutor bukaFile(File file) => NativeDatabase.createInBackground(
  file,
  setup: (db) => db
    ..execute('PRAGMA journal_mode = WAL')
    ..execute('PRAGMA synchronous = FULL')
    ..execute('PRAGMA busy_timeout = 5000'),
);

Future<DataKasirio> bukaDataKasirio() async {
  final folder = await folderData();
  return DataKasirio(bukaFile(File('$folder/kasirio.db')));
}

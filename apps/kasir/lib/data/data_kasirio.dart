import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'cadangan/ruang_nota.dart';
import 'cadangan/tempat_cadangan.dart';
import 'migrasi/migrasi.dart';
import 'simpanan/simpanan_cadangan.dart';
import 'tabel/barang.dart';
import 'tabel/cadangan.dart';
import 'tabel/nota.dart';
import 'tabel/pelanggan.dart';
import 'tabel/pembayaran.dart';
import 'tabel/pengaturan.dart';
import 'tabel/pesanan.dart';
import 'tabel/printer.dart';
import 'tabel/shift.dart';
import 'tabel/staf.dart';
import 'tabel/stok.dart';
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
    TabelKategori,
    TabelBarang,
    TabelStokRiwayat,
    TabelStok,
    TabelStokLapisan,
    TabelPelanggan,
    TabelKasbonCatatan,
    TabelCaraBayar,
    TabelDiskon,
    TabelPajak,
    TabelBiaya,
    TabelPesananTertahan,
    TabelPesananBaris,
    TabelPesananBiaya,
    TabelKeranjang,
    TabelKeranjangBaris,
    TabelKeranjangBiaya,
    TabelLaci,
    TabelShift,
    TabelShiftKas,
    TabelNota,
    TabelNotaBaris,
    TabelNotaModal,
    TabelNotaBayar,
    TabelNotaBiaya,
    TabelPrinter,
    TabelPrinterKategori,
    TabelCetakStruk,
    TabelCadanganCatatan,
  ],
  include: {'tabel/aturan.drift'},
)
class DataKasirio extends _$DataKasirio {
  DataKasirio(super.e, {DateTime Function()? jam, this.bebaskanRuang})
    : _jam = jam ?? DateTime.now;

  /// Versi tabel terbaru.
  static const versiTabel = 2;

  final DateTime Function() _jam;

  /// Melepas ruang khusus nota saat penyimpanan penuh.
  final Future<bool> Function()? bebaskanRuang;

  /// Waktu sekarang dalam UTC. Test bisa menggantinya.
  DateTime sekarang() => _jam().toUtc();

  @override
  int get schemaVersion => versiTabel;

  /// Transaksi yang gagal karena penyimpanan penuh sudah dibatalkan
  /// seluruhnya. Ruang khusus nota dilepas, lalu transaksinya diulang dari
  /// awal.
  @override
  Future<T> transaction<T>(
    Future<T> Function() action, {
    bool requireNew = false,
  }) {
    final bebaskan = bebaskanRuang;
    // Transaksi di dalam transaksi ikut diulang oleh yang paling luar.
    if (bebaskan == null || Zone.current[_diTransaksi] == this) {
      return super.transaction(action, requireNew: requireNew);
    }
    return ulangSaatPenuh(
      () => runZoned(
        () => super.transaction(action, requireNew: requireNew),
        zoneValues: {_diTransaksi: this},
      ),
      bebaskan,
    );
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, dari, ke) async {
      if (dari > ke) throw DataLebihBaru(dari, ke);
      await perbaruiTabel(this, m, dari, ke);
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // Tanpa ini, INSERT OR REPLACE bisa menghapus catatan yang seharusnya
      // hanya ditambah.
      await customStatement('PRAGMA recursive_triggers = ON');
    },
  );
}

final _diTransaksi = Object();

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

/// Membuka data toko di [folder]. Kalau versi tabelnya lama, datanya
/// dicadangkan dulu. Kalau cadangannya gagal dibuat, datanya tidak diubah.
Future<DataKasirio> bukaDataKasirio(String folder, {RuangNota? ruang}) async {
  final tempat = TempatCadangan(folder);
  await tempat.bersihkan();
  final khusus = ruang ?? RuangNota(folder);
  final waktu = DateTime.now().toUtc();
  final otomatis = await ulangSaatPenuh(
    () =>
        tempat.sebelumDiubah(versiTabel: DataKasirio.versiTabel, waktu: waktu),
    khusus.bebaskan,
  );
  final data = DataKasirio(
    bukaFile(tempat.database).interceptWith(PenjagaRuang(khusus.bebaskan)),
    bebaskanRuang: khusus.bebaskan,
  );
  try {
    // Membaca sesuatu, supaya data yang rusak atau terlalu baru ketahuan di
    // sini, bukan di tengah jualan.
    await data.customSelect('SELECT 1').get();
  } on Object {
    await data.close();
    rethrow;
  }
  if (otomatis != null) {
    try {
      await SimpananCadangan(data).catatOtomatis(otomatis);
    } on Exception {
      // Cadangannya sudah ada. Catatannya tidak boleh menahan jualan.
    }
  }
  return data;
}

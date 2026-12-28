import 'dart:io';

import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/simpanan/simpanan_barang.dart';
import 'package:kasir/data/simpanan/simpanan_cara_bayar.dart';
import 'package:kasir/data/simpanan/simpanan_pengaturan.dart';
import 'package:kasir/data/simpanan/simpanan_shift.dart';
import 'package:kasir/data/simpanan/simpanan_toko.dart';
import 'package:kasir/data/tabel/pengaturan.dart';
import 'package:kasir/data/tabel/shift.dart';
import 'package:kasir/data/tabel/staf.dart';
import 'package:sqlite3/sqlite3.dart';

import 'alat_data.dart';

void main() {
  late File file;

  setUp(() async {
    final folder = await Directory.systemTemp.createTemp('kasirio_uji_');
    addTearDown(() => hapusFolder(folder));
    file = File('${folder.path}/kasirio.db');
    sqlite3.open(file.path)
      ..execute(File('test/data/contoh_versi_1.sql').readAsStringSync())
      ..close();
  });

  Future<DataKasirio> perbarui() async {
    final data = DataKasirio(bukaFile(file));
    addTearDown(data.close);
    await data.customSelect('SELECT 1').get();
    return data;
  }

  test('data versi 1 tetap utuh', () async {
    final sebelum = _isi(file);
    expect(sebelum.keys, hasLength(8));
    expect(sebelum.values, everyElement(isNotEmpty));

    await (await perbarui()).close();

    final sesudah = _isi(file);
    for (final tabel in sebelum.keys) {
      expect(sesudah[tabel], sebelum[tabel], reason: tabel);
    }
    final db = sqlite3.open(file.path);
    expect(db.userVersion, 2);
    expect(db.select('PRAGMA foreign_key_check'), isEmpty);
    expect(db.select('PRAGMA integrity_check').single.values, ['ok']);
    db.close();
  });

  test('toko, staf, PIN, dan pengaturan lama terbaca aplikasi', () async {
    final data = await perbarui();
    final tempat = (await SimpananToko(data).tempat())!;
    final toko = await SimpananToko(data).toko(tempat);
    final staf = await data.select(data.tabelStaf).get();
    final pemilik = staf.singleWhere((s) => s.peran == Peran.pemilik);

    expect(toko.nama, 'Toko Kenanga');
    expect(toko.alamat, "Jl. Contoh No. 1, dekat 'pasar'");
    expect(staf.map((s) => s.nama), unorderedEquals(['Kasir Utama', 'Sari']));
    expect(staf.map((s) => s.pinHash), everyElement(startsWith('argon2id')));
    // Kode pemulihan lama tetap terbaca, tetapi hilang begitu PIN diganti.
    expect(pemilik.kodePemulihanHash, isNotNull);
    expect(
      await SimpananPengaturan(data)
          .ambil(tempat, Setelan.nyala('contoh', Lingkup.toko, bawaan: false)),
      isTrue,
    );
    expect(await SimpananBarang(data).cari(tempat), isEmpty);
  });

  test('cara bayar bawaan sama untuk toko lama dan toko baru', () async {
    final lama = await perbarui();
    final baru = await TokoUji.buat();

    Future<List<Object>> isi(DataKasirio data) async {
      final tempat = (await SimpananToko(data).tempat())!;
      final semua = await SimpananCaraBayar(data).pantau(tempat).first;
      return [
        for (final c in semua)
          (c.nama, c.jenis, c.aktif, c.mdrPersen, c.urutan),
      ];
    }

    final hasil = await isi(lama);
    expect(hasil.map((c) => (c as (String, Object, bool, int, int)).$1), [
      'Tunai',
      'QRIS',
      'Transfer',
      'Kartu',
    ]);
    expect(await isi(baru.data), hasil);
  });

  test('toko lama dan toko baru sama-sama punya satu laci', () async {
    for (final data in [await perbarui(), (await TokoUji.buat()).data]) {
      final tempat = (await SimpananToko(data).tempat())!;
      final laci = await SimpananShift(data).pantauLaci(tempat).first;
      expect([for (final l in laci) l.laci.nama], [namaLaciPertama]);
    }
  });

  test('tabel hasil pembaruan sama dengan pemasangan baru', () async {
    final lama = await perbarui();
    await lama.validateDatabaseSchema();
    final baru = dataUji();
    expect(await _skema(lama), await _skema(baru));
  });

  test('pembaruan yang gagal di tengah tidak mengubah data', () async {
    // Tabel karangan ini membuat pengisian cara bayar gagal.
    sqlite3.open(file.path)
      ..execute('CREATE TABLE cara_bayar (toko_id TEXT)')
      ..close();
    final sebelum = _isi(file);

    final data = DataKasirio(bukaFile(file));
    await expectLater(data.select(data.tabelToko).get(), throwsA(anything));
    await data.close();

    expect(_isi(file), sebelum);
    final db = sqlite3.open(file.path);
    expect(db.userVersion, 1);
    db.close();
  });

  test('pembaruan yang terputus sebelum nomor versi tersimpan diulang '
      'tanpa menggandakan', () async {
    await (await perbarui()).close();
    final sebelum = _isi(file);
    sqlite3.open(file.path)
      ..execute('PRAGMA user_version = 1')
      ..close();

    await (await perbarui()).close();
    expect(_isi(file), sebelum);
  });
}

/// Semua baris setiap tabel.
Map<String, List<List<Object?>>> _isi(File file) {
  final db = sqlite3.open(file.path);
  try {
    return {
      for (final t in db.select(
        "SELECT name FROM sqlite_schema WHERE type = 'table'",
      ))
        t['name'] as String: [
          for (final baris in db.select('SELECT * FROM "${t['name']}"'))
            baris.values,
        ],
    };
  } finally {
    db.close();
  }
}

/// Tabel, indeks, dan penjaganya, tanpa memedulikan spasi dan tanda kutip.
Future<Map<String, String>> _skema(DataKasirio data) async => {
  for (final baris
      in await data
          .customSelect(
            'SELECT name, sql FROM sqlite_schema WHERE sql IS NOT NULL',
          )
          .get())
    baris.read<String>('name'): baris
        .read<String>('sql')
        .replaceAll(RegExp(r'[\s"]+'), '')
        .toLowerCase(),
};

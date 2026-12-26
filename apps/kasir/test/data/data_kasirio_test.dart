import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/simpanan/simpanan_toko.dart';
import 'package:kasir/data/tabel/staf.dart';
import 'package:kasir/data/tabel/umum.dart';
import 'package:sqlite3/sqlite3.dart';

import 'alat_data.dart';

void main() {
  test('ID adalah UUID v7 dan urut menurut waktu', () async {
    final pertama = idBaru();
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final kedua = idBaru();
    expect(
      pertama,
      matches(r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-'),
    );
    expect(pertama.compareTo(kedua), lessThan(0));
  });

  test('catatan aktivitas tidak bisa diubah atau dihapus', () async {
    final toko = await TokoUji.buat();
    final data = toko.data;
    final gagal = throwsA(
      predicate((e) => '$e'.contains('aktivitas tidak boleh')),
    );
    await expectLater(
      data
          .update(data.tabelAktivitas)
          .write(const TabelAktivitasCompanion(keterangan: Value('lain'))),
      gagal,
    );
    await expectLater(data.delete(data.tabelAktivitas).go(), gagal);
    expect(await toko.tindakan(), ['toko_dibuat']);
  });

  test('rujukan ke data yang tidak ada ditolak', () async {
    final data = dataUji();
    final waktu = data.sekarang();
    await expectLater(
      data
          .into(data.tabelStaf)
          .insert(
            TabelStafCompanion.insert(
              id: idBaru(),
              usahaId: 'tidak-ada',
              nama: 'Sari',
              peran: Peran.kasir,
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          ),
      throwsA(predicate((e) => '$e'.contains('FOREIGN KEY'))),
    );
  });

  test('peran dari versi lebih baru dibaca sebagai kasir', () async {
    final toko = await TokoUji.buat();
    await toko.data.customStatement("UPDATE staf SET peran = 'peran_baru'");
    final staf = await toko.data.select(toko.data.tabelStaf).getSingle();
    expect(staf.peran, Peran.kasir);
  });

  group('di file', () {
    late File file;

    setUp(() async {
      final folder = await Directory.systemTemp.createTemp('kasirio_uji_');
      addTearDown(() => _hapus(folder));
      file = File('${folder.path}/kasirio.db');
    });

    test('data tetap ada setelah aplikasi ditutup', () async {
      final pertama = DataKasirio(bukaFile(file));
      final tempat = await SimpananToko(pertama).buat(nama: 'Toko Kenanga');
      await pertama.close();

      final kedua = DataKasirio(bukaFile(file));
      final lagi = await SimpananToko(kedua).tempat();
      final mode = await kedua.customSelect('PRAGMA journal_mode').getSingle();
      final tulis = await kedua.customSelect('PRAGMA synchronous').getSingle();
      final toko = await kedua.select(kedua.tabelToko).getSingle();
      await kedua.close();

      expect(lagi?.tokoId, tempat.tokoId);
      expect(toko.nama, 'Toko Kenanga');
      expect(toko.dibuatPada.isUtc, isTrue);
      expect(mode.data.values.single, 'wal');
      expect(tulis.data.values.single, 2, reason: '2 = FULL');
    });

    test('data dari aplikasi yang lebih baru tidak disentuh', () async {
      final pertama = DataKasirio(bukaFile(file));
      await SimpananToko(pertama).buat(nama: 'Toko Kenanga');
      await pertama.close();
      sqlite3.open(file.path)
        ..execute('PRAGMA user_version = 99')
        ..close();

      final lama = DataKasirio(bukaFile(file));
      await expectLater(
        lama.select(lama.tabelToko).get(),
        throwsA(predicate((e) => '$e'.contains('DataLebihBaru'))),
      );
      await lama.close();

      final isi = sqlite3.open(file.path);
      expect(isi.userVersion, 99);
      expect(isi.select('SELECT nama FROM toko').single['nama'], isNotNull);
      isi.close();
    });
  });
}

/// Windows kadang masih memegang file sesaat setelah database ditutup.
Future<void> _hapus(Directory folder) async {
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

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/simpanan/simpanan_barang.dart';
import 'package:kasir/data/tabel/umum.dart';

import '../alat_data.dart';
import '../alat_jualan.dart';

void main() {
  late TokoUji toko;
  late SimpananBarang barang;

  setUp(() async {
    toko = await TokoUji.buat();
    barang = SimpananBarang(toko.data);
  });

  Future<List<String>> cari(String teks) async => [
    for (final b in await barang.cari(toko.tempat, teks: teks)) b.barang.nama,
  ];

  test('mencari potongan nama dan kode, urut nama', () async {
    await toko.barang('teh celup', kode: 'MN-2');
    await toko.barang('Kopi Susu Gula Aren', kode: 'MN-1');
    await toko.barang('Diskon 50% gula', kode: 'X-9');

    expect(await cari(''), [
      'Diskon 50% gula',
      'Kopi Susu Gula Aren',
      'teh celup',
    ]);
    expect(await cari('GULA'), ['Diskon 50% gula', 'Kopi Susu Gula Aren']);
    expect(await cari(' aren  kopi '), ['Kopi Susu Gula Aren']);
    expect(await cari('mn-'), ['Kopi Susu Gula Aren', 'teh celup']);
    // Tanda ini berarti "apa saja" di database, tetapi tidak untuk kasir.
    expect(await cari('%'), ['Diskon 50% gula']);
    expect(await cari('_'), isEmpty);
    expect(await cari("'"), isEmpty);
  });

  test('nama dan kode tidak boleh sama, kecuali barangnya sudah '
      'dihapus', () async {
    final id = await toko.barang('Gula', kode: 'GL-1');
    await expectLater(
      toko.barang('GULA', kode: 'GL-2'),
      ditolakTabel('UNIQUE'),
    );
    await expectLater(
      toko.barang('Gula Merah', kode: 'gl-1'),
      ditolakTabel('UNIQUE'),
    );
    final data = toko.data;
    await (data.update(data.tabelBarang)..where((t) => t.id.equals(id))).write(
      TabelBarangCompanion(dihapusPada: Value(data.sekarang())),
    );
    expect(await barang.denganKode(toko.tempat, 'GL-1'), isNull);
    await toko.barang('Gula', kode: 'GL-1');
    expect(await cari('gula'), ['Gula']);
  });

  test('kode hanya huruf, angka, dan strip, paling panjang 20', () async {
    await toko.barang('A', kode: '8991234567890');
    await toko.barang('B', kode: 'A' * 20);
    for (final salah in ['', 'A 1', 'A_1', 'É', 'A' * 21]) {
      await expectLater(
        toko.barang('C', kode: salah),
        ditolakTabel('CHECK'),
        reason: '"$salah"',
      );
    }
  });

  test('tetap cepat dengan 5.000 barang', () async {
    final data = toko.data;
    final waktu = data.sekarang();
    await data.batch((b) {
      b.insertAll(data.tabelBarang, [
        for (var i = 0; i < 5000; i++)
          TabelBarangCompanion.insert(
            id: idBaru(),
            usahaId: toko.tempat.usahaId,
            nama: 'Barang contoh nomor $i ukuran ${i % 7}',
            kode: '899${'$i'.padLeft(10, '0')}',
            satuan: 'Pcs',
            hargaJual: 1000 + i,
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
      ]);
    });
    final semua = await data.select(data.tabelBarang).get();
    await data.transaction(() async {
      for (final b in semua) {
        await toko.stok(b.id, 1000);
      }
    });

    Future<int> lama(Future<void> Function() kerja) async {
      await kerja();
      final jam = Stopwatch()..start();
      for (var i = 0; i < 10; i++) {
        await kerja();
      }
      return jam.elapsedMicroseconds ~/ 10;
    }

    final hasil = {
      'semua': await lama(() => cari('')),
      'satu kata': await lama(() => cari('4999')),
      'tidak ada': await lama(() => cari('zzz contoh')),
      'scan': await lama(() => barang.denganKode(toko.tempat, '8990000004999')),
    };
    printOnFailure('$hasil mikrodetik');
    expect(await cari('nomor 4999'), hasLength(1));
    // Longgar, supaya tidak gagal di komputer yang sibuk.
    expect(hasil.values, everyElement(lessThan(100000)), reason: '$hasil');

    // Scan dan daftar memakai indeks, bukan membaca semua barang.
    Future<String> rencana(String sql) async => [
      for (final b in await data.customSelect('EXPLAIN QUERY PLAN $sql').get())
        b.read<String>('detail'),
    ].join('; ');
    expect(
      await rencana(
        "SELECT * FROM barang WHERE usaha_id = 'x' AND dihapus_pada IS NULL "
        "AND kode COLLATE NOCASE = 'y'",
      ),
      contains('barang_kode'),
    );
    final daftar = await rencana(
      "SELECT * FROM barang WHERE usaha_id = 'x' AND dihapus_pada IS NULL "
      'ORDER BY nama COLLATE NOCASE LIMIT 100',
    );
    expect(daftar, contains('barang_nama'));
    expect(daftar, isNot(contains('TEMP B-TREE')));
    final riwayat = await rencana(
      "SELECT * FROM nota WHERE toko_id = 'x' AND waktu >= 1 AND waktu < 2 "
      'ORDER BY waktu DESC',
    );
    expect(riwayat, contains('nota_waktu'));
    expect(riwayat, isNot(contains('TEMP B-TREE')));
  });
}

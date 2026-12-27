// Mengukur kecepatan laporan dengan 50.000 nota dalam setahun:
//   flutter test tool/ukur_laporan_test.dart
import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:kasir/data/simpanan/daftar_nota.dart';
import 'package:kasir/data/simpanan/pembaca_laporan.dart';
import 'package:kasir/data/simpanan/simpanan_toko.dart';
import 'package:kasir/data/simpanan/umum.dart';

import '../test/data/alat_barang.dart';
import '../test/data/alat_data.dart';

const _nota = 50000;

void main() {
  test('laporan dengan $_nota nota', () async {
    final folder = await Directory.systemTemp.createTemp('ukur_laporan');
    final data = dataUji(NativeDatabase(File('${folder.path}/kasirio.sqlite')));
    final tempat = await SimpananToko(data).buat(nama: 'Toko Kenanga');
    final pemilik = await data.select(data.tabelStaf).getSingle();
    final toko = TokoUji.dari(data, tempat, Pelaku(pemilik.id));
    for (var i = 0; i < 200; i++) {
      await toko.barangBaru('Barang $i', hargaBeli: 700);
    }

    // Diisi langsung lewat SQL. Pemeriksa notanya dilepas sebentar, hanya di
    // database sementara ini.
    final akhir = DateTime(2026, 12, 27, 20).millisecondsSinceEpoch;
    final jarak = const Duration(days: 365).inMilliseconds ~/ _nota;
    await data.customStatement('DROP TRIGGER nota_cocok');
    await data.transaction(() async {
      final umum = [
        Variable(tempat.usahaId),
        Variable(tempat.tokoId),
        Variable(tempat.perangkatId),
        Variable(pemilik.id),
      ];
      const angka =
          'WITH RECURSIVE a(i) AS (SELECT 0 UNION ALL '
          'SELECT i + 1 FROM a WHERE i < ${_nota - 1}) ';
      final waktu = '($akhir - i * $jarak)';
      await data.customUpdate(
        '$angka INSERT INTO nota_baris (id, dibuat_pada, usaha_id, toko_id, '
        'nota_id, urutan, barang_id, nama, stok_dihitung, jumlah, harga, '
        "subtotal, modal) SELECT 'b' || i || '-' || u.n, $waktu, ?1, ?2, "
        "'n' || i, u.n, g.id, g.nama, 1, 1000, 1000, 1000, 700 "
        'FROM a CROSS JOIN (SELECT 0 AS n UNION ALL SELECT 1 '
        'UNION ALL SELECT 2) u CROSS JOIN (SELECT id, nama, '
        'row_number() OVER (ORDER BY id) - 1 AS k FROM barang) g '
        'ON g.k = (i * 7 + u.n * 13) % 200',
        variables: umum.take(2).toList(),
      );
      await data.customUpdate(
        '$angka INSERT INTO nota_bayar (id, dibuat_pada, usaha_id, toko_id, '
        "nota_id, urutan, jenis, cara_bayar_id, nama, jumlah) SELECT 'y' || i, "
        "$waktu, ?1, ?2, 'n' || i, 0, c.jenis, c.id, c.nama, 3000 FROM a "
        'INNER JOIN cara_bayar c ON c.urutan = '
        '(SELECT min(urutan) FROM cara_bayar) + i % 4',
        variables: umum.take(2).toList(),
      );
      await data.customUpdate(
        '$angka INSERT INTO nota (id, dibuat_pada, usaha_id, toko_id, '
        'perangkat_id, staf_id, nomor, nomor_urut, jenis, waktu, subtotal, '
        "total, untung) SELECT 'n' || i, $waktu, ?1, ?2, ?3, ?4, "
        "'TRX-' || i, i, 'jual', $waktu, 3000, 3000, 900 FROM a",
        variables: umum,
      );
    });

    final laporan = PembacaLaporan(data);
    final kini = DateTime(2026, 12, 27);
    Future<void> ukur(String nama, Future<Object?> Function() baca) async {
      final lama = <int>[];
      for (var i = 0; i < 5; i++) {
        final jam = Stopwatch()..start();
        await baca();
        lama.add(jam.elapsedMilliseconds);
      }
      lama.sort();
      // ignore: avoid_print
      print('$nama: tengah ${lama[2]} ms, paling lama ${lama.last} ms');
    }

    Future<LaporanPenjualan> baca(Masa? masa, PecahanMasa pecah, int barang) =>
        laporan.pantauPenjualan(tempat, pemilik.id, (
          masa: masa,
          stafId: null,
          cara: null,
          pecah: pecah,
          barang: barang,
          banding: masa != null,
        )).first;

    expect((await baca(null, PecahanMasa.bulan, 5)).angka.omzet, _nota * 3000);
    await ukur(
      'Ringkasan satu hari',
      () => baca(Masa.hari(kini), PecahanMasa.jam, 3),
    );
    await ukur(
      '30 hari',
      () =>
          baca(Masa.antara(DateTime(2026, 11, 28), kini), PecahanMasa.hari, 5),
    );
    await ukur(
      'Satu tahun, per bulan',
      () => baca(Masa.tahun(2026), PecahanMasa.bulan, 5),
    );
    await ukur('Semua nota', () => baca(null, PecahanMasa.tahun, 0));
    await ukur(
      '50 nota terbaru',
      () => DaftarNota(data).pantau(tempat, pemilik.id, (
        teks: '',
        stafId: null,
        cara: null,
        saring: SaringNota.semua,
        mulai: null,
        sampai: null,
        paling: 50,
      )).first,
    );
    await data.close();
    await hapusFolder(folder);
  }, timeout: const Timeout(Duration(minutes: 3)));
}

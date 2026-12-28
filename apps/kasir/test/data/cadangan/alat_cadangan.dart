import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/cadangan/tempat_cadangan.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/simpanan/simpanan_toko.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:sqlite3/sqlite3.dart';

import '../alat_data.dart';
import '../alat_jualan.dart';
import '../alat_nota.dart';

Future<TempatCadangan> folderUji() async {
  final folder = await Directory.systemTemp.createTemp('kasirio_uji_');
  addTearDown(() => hapusFolder(folder));
  return TempatCadangan(folder.path.replaceAll(r'\', '/'));
}

/// Toko karangan di file, dengan [nota] penjualan, pelanggan, kasbon, dan
/// keranjang yang sedang diisi.
Future<TokoUji> tokoDiFile(TempatCadangan tempat, {int nota = 2}) async {
  final data = dataUji(bukaFile(tempat.database));
  final toko = TokoUji.dari(
    data,
    await SimpananToko(data).buat(nama: 'Toko Kenanga'),
    Pelaku((await data.select(data.tabelStaf).getSingle()).id),
  );
  await toko.isiPinPemilik();
  final gula = await toko.barang('Gula Pasir 1 Kg');
  await toko.barang('Teh Celup');
  await toko.stok(gula, 50000);
  final sari = await toko.pelanggan('Sari Rahmawati');
  for (var i = 0; i < nota; i++) {
    await toko.jualNota(
      toko.isiKeranjang([toko.baris(gula, harga: 10000)], pelangganId: sari),
    );
  }
  return toko;
}

/// Semua baris setiap tabel, selain yang disebut di [tanpa].
Map<String, List<List<Object?>>> isiTabel(
  File file, {
  Set<String> tanpa = const {},
}) {
  final db = sqlite3.open(file.path);
  try {
    return {
      for (final t in db.select(
        "SELECT name FROM sqlite_schema WHERE type = 'table' ORDER BY name",
      ))
        if (!tanpa.contains(t['name']))
          t['name'] as String: [
            for (final b in db.select(
              'SELECT * FROM "${t['name']}" ORDER BY 1, 2',
            ))
              b.values,
          ],
    };
  } finally {
    db.close();
  }
}

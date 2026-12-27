import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/umum.dart';

import '../alat_data.dart';

void main() {
  test('dua pantauan dengan tabel berbeda tidak tertukar', () async {
    final toko = await TokoUji.buat();
    final data = toko.data;
    var pengaturan = 0;
    var kategori = 0;
    final pantau = [
      data
          .setiapBerubah({data.tabelPengaturan}, () async => pengaturan++)
          .listen((_) {}),
      data
          .setiapBerubah({data.tabelKategori}, () async => kategori++)
          .listen((_) {}),
    ];
    await pumpEventQueue();
    expect((pengaturan, kategori), (1, 1));

    final waktu = data.sekarang();
    await data
        .into(data.tabelKategori)
        .insert(
          TabelKategoriCompanion.insert(
            id: idBaru(),
            usahaId: toko.tempat.usahaId,
            nama: 'Minuman',
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
        );
    await pumpEventQueue();
    expect((pengaturan, kategori), (1, 2));
    for (final p in pantau) {
      await p.cancel();
    }
  });
}

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/simpanan/simpanan_toko.dart';
import 'package:kasir/data/tabel/staf.dart';
import 'package:kasir/data/tabel/usaha.dart';

import '../alat_data.dart';

void main() {
  test('perangkat baru belum punya toko', () async {
    expect(await SimpananToko(dataUji()).tempat(), isNull);
  });

  test('toko baru membuat usaha, toko, perangkat, dan pemilik', () async {
    final data = dataUji();
    final tempat = await SimpananToko(data)
        .buat(nama: '  Toko Kenanga ', jenis: JenisUsaha.obat);

    final usaha = await data.select(data.tabelUsaha).getSingle();
    final toko = await data.select(data.tabelToko).getSingle();
    final perangkat = await data.select(data.tabelPerangkat).getSingle();
    final staf = await data.select(data.tabelStaf).getSingle();
    final aktivitas = await data.select(data.tabelAktivitas).getSingle();

    expect((usaha.nama, usaha.jenis), ('Toko Kenanga', JenisUsaha.obat));
    expect((toko.nama, toko.usahaId), ('Toko Kenanga', usaha.id));
    expect((perangkat.kode, perangkat.tokoId), ('A1', toko.id));
    expect((staf.nama, staf.peran), ('Kasir Utama', Peran.pemilik));
    expect(staf.pinHash, isNull);
    expect((aktivitas.tindakan, aktivitas.stafId), ('toko_dibuat', staf.id));

    final lagi = await SimpananToko(data).tempat();
    expect(lagi?.usahaId, tempat.usahaId);
    expect(lagi?.tokoId, tempat.tokoId);
    expect(lagi?.perangkatId, tempat.perangkatId);
  });

  test('nama toko wajib diisi', () async {
    final data = dataUji();
    expect(
      () => SimpananToko(data).buat(nama: '   '),
      ditolak('Isi nama toko dulu.'),
    );
    expect(await data.select(data.tabelUsaha).get(), isEmpty);
  });

  test('tombol yang ditekan dua kali tidak membuat dua toko', () async {
    final data = dataUji();
    final simpanan = SimpananToko(data);
    final hasil = await Future.wait([
      for (var i = 0; i < 2; i++)
        simpanan
            .buat(nama: 'Toko Kenanga')
            .then((_) => true, onError: (_) => false),
    ]);
    expect(hasil, unorderedEquals([true, false]));
    expect(await data.select(data.tabelToko).get(), hasLength(1));
  });

  test('kalau gagal di tengah, tidak ada yang tersimpan', () async {
    final data = dataUji();
    await data.customStatement(
      'CREATE TRIGGER gagal BEFORE INSERT ON aktivitas '
      "BEGIN SELECT RAISE(ABORT, 'sengaja gagal'); END",
    );
    await expectLater(
      SimpananToko(data).buat(nama: 'Toko Kenanga'),
      throwsA(anything),
    );
    for (final TableInfo<Table, Object?> tabel in [
      data.tabelUsaha,
      data.tabelToko,
      data.tabelPerangkat,
      data.tabelPerangkatIni,
      data.tabelStaf,
    ]) {
      expect(await data.select(tabel).get(), isEmpty, reason: '$tabel');
    }
  });

  test('mengubah toko mencatat bagian yang berubah saja', () async {
    final uji = await TokoUji.buat();
    final simpanan = SimpananToko(uji.data);
    const isi = IsiToko(
      nama: 'Toko Kenanga',
      telepon: ' 0812 ',
      kota: 'Bandung',
      motto: '  ',
    );
    await simpanan.ubah(uji.tempat, uji.pemilik, isi);

    final toko = await simpanan.pantau(uji.tempat.tokoId).first;
    expect((toko?.telepon, toko?.kota, toko?.motto), ('0812', 'Bandung', null));
    expect(toko!.diubahPada.isAfter(toko.dibuatPada), isTrue);

    await simpanan.ubah(uji.tempat, uji.pemilik, isi);
    final catatan = await uji.data.select(uji.data.tabelAktivitas).get();
    expect(
      [for (final c in catatan) (c.tindakan, c.keterangan)],
      [('toko_dibuat', 'Toko Kenanga'), ('toko_diubah', 'nomor HP, kota')],
    );
  });
}

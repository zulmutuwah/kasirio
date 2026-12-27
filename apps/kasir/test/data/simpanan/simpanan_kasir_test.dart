import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/setelan_kasir.dart';
import 'package:kasir/data/simpanan/simpanan_kasir.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/staf.dart';
import 'package:kasir/data/tabel/umum.dart';

import '../alat_data.dart';
import '../alat_jualan.dart';

void main() {
  late TokoUji toko;
  late DataKasirio data;
  late SimpananKasir simpanan;

  setUp(() async {
    toko = await TokoUji.buat();
    data = toko.data;
    simpanan = SimpananKasir(data);
  });

  Future<List<String>> cari({
    String teks = '',
    String? kategoriId,
    bool tersedia = false,
    int paling = 60,
  }) async => [
    for (final b in await simpanan.pantau(toko.tempat, (
      teks: teks,
      kategoriId: kategoriId,
      tersedia: tersedia,
      paling: paling,
    )).first)
      b.barang.nama,
  ];

  Future<void> ubah(String id, TabelBarangCompanion isi) =>
      (data.update(data.tabelBarang)..where((t) => t.id.equals(id))).write(isi);

  test('mencari nama dan kode, tanpa peduli urutan kata', () async {
    await toko.barang('Kopi Susu 100% Asli', kode: 'KPS-01');
    await toko.barang('Kopi Hitam', kode: '8990001');
    await toko.barang('Teh Manis', kode: '8990002');

    expect(await cari(), ['Kopi Hitam', 'Kopi Susu 100% Asli', 'Teh Manis']);
    expect(await cari(teks: 'susu kopi'), ['Kopi Susu 100% Asli']);
    expect(await cari(teks: '899'), ['Kopi Hitam', 'Teh Manis']);
    expect(await cari(teks: '%'), ['Kopi Susu 100% Asli']);
    expect(await cari(teks: '_'), isEmpty);
    expect(await cari(paling: 2), hasLength(2));
  });

  test('yang disembunyikan, dihapus, atau habis', () async {
    final ada = await toko.barang('Ada', kode: 'A-1');
    await toko.stok(ada, 2000);
    await toko.barang('Habis');
    final jasa = await toko.barang('Jasa');
    await ubah(jasa, const TabelBarangCompanion(stokDihitung: Value(false)));
    final sembunyi = await toko.barang('Sembunyi', kode: 'S-1');
    await ubah(
      sembunyi,
      const TabelBarangCompanion(tampilDiKasir: Value(false)),
    );
    final hapus = await toko.barang('Dihapus', kode: 'H-1');
    await ubah(
      hapus,
      TabelBarangCompanion(dihapusPada: Value(data.sekarang())),
    );

    expect(await cari(), ['Ada', 'Habis', 'Jasa']);
    expect(await cari(tersedia: true), ['Ada', 'Jasa']);
    expect((await simpanan.denganKode(toko.tempat, ' a-1 '))?.stok, 2000);
    expect(await simpanan.denganKode(toko.tempat, 'S-1'), isNull);
    expect(await simpanan.denganKode(toko.tempat, 'H-1'), isNull);

    // Yang sudah ada di keranjang tetap terbaca walau barangnya dihapus.
    final isi = await simpanan.ambilIsi(toko.tempat, {ada, hapus});
    expect(isi.keys, {ada, hapus});
  });

  test('kategori yang tampil hanya yang punya barang', () async {
    final waktu = data.sekarang();
    final id = [idBaru(), idBaru()];
    for (final (i, nama) in ['Minuman', 'Kosong'].indexed) {
      await data
          .into(data.tabelKategori)
          .insert(
            TabelKategoriCompanion.insert(
              id: id[i],
              usahaId: toko.tempat.usahaId,
              nama: nama,
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
    }
    await toko.barang('Teh', kategoriId: id[0]);
    await toko.barang('Sapu');
    final kategori = await simpanan.pantauKategori(toko.tempat).first;
    expect([for (final k in kategori) k.nama], ['Minuman']);
    expect(await cari(kategoriId: id[0]), ['Teh']);
  });

  test('mencari di 5.000 barang tetap cepat', () async {
    final waktu = data.sekarang();
    await data.batch((b) {
      b.insertAll(data.tabelBarang, [
        for (var i = 0; i < 5000; i++)
          TabelBarangCompanion.insert(
            id: idBaru(),
            usahaId: toko.tempat.usahaId,
            nama: 'Barang nomor $i',
            kode: '899${100000 + i}',
            satuan: 'Pcs',
            hargaJual: 1000,
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
      ]);
    });
    await cari();
    final jam = Stopwatch()..start();
    expect(await cari(teks: 'nomor 4999'), ['Barang nomor 4999']);
    expect(await cari(teks: 'barang'), hasLength(60));
    expect(
      (await simpanan.denganKode(toko.tempat, '899104321'))?.barang.nama,
      'Barang nomor 4321',
    );
    // Longgar untuk komputer yang sibuk. Biasanya di bawah 50 ms.
    expect(jam.elapsedMilliseconds, lessThan(600));
  });

  test('pengaman harga hanya bisa dimatikan pemilik', () async {
    final waktu = data.sekarang();
    final staf = <Peran, Pelaku>{Peran.pemilik: toko.pemilik};
    for (final p in [Peran.pengelola, Peran.kasir]) {
      final id = idBaru();
      await data
          .into(data.tabelStaf)
          .insert(
            TabelStafCompanion.insert(
              id: id,
              usahaId: toko.tempat.usahaId,
              nama: p.nama,
              peran: p,
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
      staf[p] = Pelaku(id);
    }
    Future<void> atur(Pelaku p) =>
        simpanan.aturPilihan(toko.tempat, p, SetelanKasir.pinBawahModal, false);
    final tolak = ditolak('Anda belum punya izin mengubah pengaturan toko.');
    await expectLater(atur(staf[Peran.pengelola]!), tolak);
    await expectLater(
      simpanan.aturPilihan(
        toko.tempat,
        staf[Peran.kasir]!,
        SetelanKasir.jualNominal,
        true,
      ),
      tolak,
    );
    await atur(
      Pelaku(staf[Peran.pengelola]!.stafId, disetujuiOleh: toko.pemilik.stafId),
    );
    await simpanan.aturPilihan(
      toko.tempat,
      staf[Peran.pengelola]!,
      SetelanKasir.jualNominal,
      true,
    );
    final pilihan = await simpanan.ambilPilihan(toko.tempat);
    expect((pilihan.pinBawahModal, pilihan.jualNominal), (false, true));
  });
}

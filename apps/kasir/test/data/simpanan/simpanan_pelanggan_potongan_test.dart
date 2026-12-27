import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/simpanan/simpanan_pelanggan.dart';
import 'package:kasir/data/simpanan/simpanan_potongan.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/staf.dart';
import 'package:kasir/data/tabel/umum.dart';

import '../alat_data.dart';

void main() {
  late TokoUji toko;
  late DataKasirio data;
  setUp(() async {
    toko = await TokoUji.buat();
    data = toko.data;
  });

  Future<Pelaku> staf(Peran peran) async {
    final id = idBaru();
    final waktu = data.sekarang();
    await data
        .into(data.tabelStaf)
        .insert(
          TabelStafCompanion.insert(
            id: id,
            usahaId: toko.tempat.usahaId,
            nama: peran.nama,
            peran: peran,
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
        );
    return Pelaku(id);
  }

  group('pelanggan', () {
    late SimpananPelanggan simpanan;
    setUp(() => simpanan = SimpananPelanggan(data));

    test('ditambah kasir, lalu dicari dari nama atau nomor', () async {
      final kasir = await staf(Peran.kasir);
      final rina = await simpanan.tambah(
        toko.tempat,
        kasir,
        nama: ' Bu Rina ',
        telepon: '0812-0000-0001',
      );
      await simpanan.tambah(toko.tempat, kasir, nama: 'Pak Budi');
      Future<List<String>> cari(String teks) async => [
        for (final p in await simpanan.pantau(toko.tempat, teks: teks).first)
          p.nama,
      ];
      expect(await cari(''), ['Bu Rina', 'Pak Budi']);
      expect(await cari('rina'), ['Bu Rina']);
      expect(await cari('08120000'), ['Bu Rina']);
      expect(await cari('%'), isEmpty);

      await expectLater(
        simpanan.tambah(toko.tempat, kasir, nama: 'bu rina'),
        ditolak(
          'Nama ini sudah ada. Tambahkan pembeda, misalnya nama jalannya.',
        ),
      );
      await simpanan.ubah(toko.tempat, kasir, rina.id, nama: 'Bu Rina Melati');
      expect((await simpanan.ambil(toko.tempat, rina.id))?.telepon, isNull);
      expect(await toko.tindakan(), contains('pelanggan_diubah'));
    });

    test('admin stok tidak bisa menambah', () async {
      await expectLater(
        simpanan.tambah(
          toko.tempat,
          await staf(Peran.adminStok),
          nama: 'Bu Rina',
        ),
        ditolak('Anda belum punya izin mengubah pelanggan.'),
      );
    });
  });

  group('diskon, pajak, biaya', () {
    late SimpananPotongan simpanan;
    setUp(() => simpanan = SimpananPotongan(data));

    test('pajak bawaan paling banyak satu, biaya otomatis ikut', () async {
      Future<void> pajak(String nama, int persen) => simpanan.simpanPajak(
        toko.tempat,
        toko.pemilik,
        nama: nama,
        persen: persen,
        bawaan: true,
      );
      await pajak('PPN', 1100);
      await pajak('Pajak resto', 1000);
      await simpanan.simpanBiaya(
        toko.tempat,
        toko.pemilik,
        nama: 'Bungkus',
        rupiah: 1000,
        otomatis: true,
      );
      final bawaan = await simpanan.ambilBawaan(toko.tempat);
      expect(bawaan.pajak?.nama, 'Pajak resto');
      expect(bawaan.biaya.single.nama, 'Bungkus');

      await simpanan.hapusPajak(toko.tempat, toko.pemilik, bawaan.pajak!);
      expect((await simpanan.ambilBawaan(toko.tempat)).pajak, isNull);
      await simpanan.hapusPajak(
        toko.tempat,
        toko.pemilik,
        bawaan.pajak!,
        urungkan: true,
      );
      expect((await simpanan.ambilBawaan(toko.tempat)).pajak?.persen, 1000);
    });

    test('diskon diubah tanpa mengganti waktu dibuatnya', () async {
      await simpanan.simpanDiskon(
        toko.tempat,
        toko.pemilik,
        nama: 'Langganan',
        persen: 500,
      );
      final lama = (await simpanan.pantauDiskon(toko.tempat).first).single;
      await simpanan.simpanDiskon(
        toko.tempat,
        toko.pemilik,
        id: lama.id,
        nama: 'Langganan',
        rupiah: 2000,
      );
      final baru = (await simpanan.pantauDiskon(toko.tempat).first).single;
      expect(
        (baru.id, baru.dibuatPada, baru.persen, baru.rupiah),
        (lama.id, lama.dibuatPada, null, 2000),
      );
    });

    test('kasir dan admin stok ditolak', () async {
      for (final p in [Peran.kasir, Peran.adminStok]) {
        await expectLater(
          simpanan.simpanDiskon(
            toko.tempat,
            await staf(p),
            nama: 'Gratis',
            persen: 10000,
          ),
          ditolak('Anda belum punya izin mengubah diskon, pajak, dan biaya.'),
        );
      }
      expect(await simpanan.pantauDiskon(toko.tempat).first, isEmpty);
    });
  });
}

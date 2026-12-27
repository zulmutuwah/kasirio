import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/simpanan/simpanan_cara_bayar.dart';
import 'package:kasir/data/tabel/pembayaran.dart';
import 'package:kasir/data/tabel/staf.dart';

import '../alat_barang.dart';
import '../alat_data.dart';
import '../alat_jualan.dart';
import '../alat_nota.dart';

void main() {
  late TokoUji toko;
  late SimpananCaraBayar cara;

  setUp(() async {
    toko = await TokoUji.buat();
    cara = SimpananCaraBayar(toko.data);
  });

  Future<List<CaraBayar>> semua() => cara.pantau(toko.tempat).first;
  Future<void> tambah(String nama, {int persen = 0}) =>
      cara.tambah(toko.tempat, toko.pemilik, nama: nama, mdrPersen: persen);

  test('menambah, mengubah, menghapus, dan mengurungkan', () async {
    await tambah(' Dompet Digital ', persen: 100);
    var baru = (await semua()).last;
    expect(
      (baru.nama, baru.jenis, baru.urutan, baru.mdrPersen),
      ('Dompet Digital', JenisBayar.lainnya, 4, 100),
    );
    await cara.ubah(
      toko.tempat,
      toko.pemilik,
      baru.id,
      nama: 'Dompet',
      aktif: true,
      mdrRupiah: 500,
    );
    baru = (await semua()).last;
    expect((baru.nama, baru.mdrPersen, baru.mdrRupiah), ('Dompet', 0, 500));
    await cara.hapus(toko.tempat, toko.pemilik, baru.id);
    expect(await semua(), hasLength(4));
    await cara.hapus(toko.tempat, toko.pemilik, baru.id, urungkan: true);
    expect((await semua()).last.nama, 'Dompet');
    expect((await toko.tindakan()).skip(1), [
      'cara_bayar_ditambah',
      'cara_bayar_diubah',
      'cara_bayar_dihapus',
      'cara_bayar_ditambah',
    ]);
  });

  test('nama kembar, kosong, dan Kasbon ditolak', () async {
    await expectLater(tambah('qris'), ditolak('Nama ini sudah dipakai.'));
    await expectLater(tambah('KASBON'), ditolak('Nama ini sudah dipakai.'));
    await expectLater(tambah(' '), ditolak('Isi namanya dulu.'));
    await expectLater(
      tambah('Dompet', persen: 10001),
      ditolak('Potongannya paling banyak 100%.'),
    );
  });

  test('yang terakhir menyala tidak bisa dimatikan', () async {
    final [tunai, ...lain] = await semua();
    for (final c in lain) {
      await cara.ubah(toko.tempat, toko.pemilik, c.id, aktif: false);
    }
    await expectLater(
      cara.ubah(toko.tempat, toko.pemilik, tunai.id, aktif: false),
      ditolak('Paling sedikit satu cara bayar harus menyala.'),
    );
  });

  test('bawaan tidak bisa dihapus atau diganti namanya', () async {
    final [tunai, qris, ...] = await semua();
    await expectLater(
      cara.hapus(toko.tempat, toko.pemilik, qris.id),
      ditolak('Cara bayar bawaan tidak bisa dihapus, tetapi bisa dimatikan.'),
    );
    await cara.ubah(
      toko.tempat,
      toko.pemilik,
      qris.id,
      nama: 'Lain',
      aktif: true,
    );
    await cara.ubah(
      toko.tempat,
      toko.pemilik,
      tunai.id,
      aktif: true,
      mdrPersen: 70,
    );
    expect(
      [for (final c in (await semua()).take(2)) (c.nama, c.mdrPersen)],
      [('Tunai', 0), ('QRIS', 0)],
    );
  });

  test('nota lama tidak berubah saat MDR diganti', () async {
    final qris = await toko.caraBayar(JenisBayar.qris);
    Future<void> mdr(int persen) => cara.ubah(
      toko.tempat,
      toko.pemilik,
      qris.id,
      aktif: true,
      mdrPersen: persen,
    );
    await mdr(100);
    final isi = toko.isiKeranjang([toko.baris(null, harga: 10000)]);
    final n = await toko.jualNota(isi, bayar: [(JenisBayar.qris, 10000)]);
    await mdr(300);
    final lagi = await toko.data.select(toko.data.tabelNota).getSingle();
    expect((n.nota.mdr, lagi.mdr), (100, 100));
  });

  for (final peran in [Peran.kasir, Peran.adminStok]) {
    test('${peran.nama} tidak bisa mengatur', () async {
      final staf = await toko.staf(peran);
      final qris = await toko.caraBayar(JenisBayar.qris);
      for (final coba in [
        () => cara.tambah(toko.tempat, staf, nama: 'Dompet'),
        () => cara.ubah(toko.tempat, staf, qris.id, aktif: false),
        () => cara.hapus(toko.tempat, staf, qris.id),
      ]) {
        await expectLater(
          coba(),
          ditolak('Anda belum punya izin mengubah pengaturan toko.'),
        );
      }
    });
  }
}

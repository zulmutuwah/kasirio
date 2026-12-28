import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/metode_modal.dart';
import 'package:kasir/data/simpanan/daftar_barang.dart';
import 'package:kasir/data/simpanan/simpanan_data_barang.dart';
import 'package:kasir/data/simpanan/simpanan_kategori.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/staf.dart';
import 'package:kasir/data/tabel/stok.dart';
import 'package:kasir/data/tabel/umum.dart';

import '../alat_barang.dart';
import '../alat_data.dart';

void main() {
  late TokoUji toko;
  setUp(() async => toko = await TokoUji.buat());

  Future<String> tambah(IsiBarang isi, {int stok = 0, Pelaku? oleh}) => toko
      .dataBarang
      .tambah(toko.tempat, oleh ?? toko.pemilik, isi, stokAwal: Jumlah(stok));
  Future<void> ubah(String id, IsiBarang isi, {Pelaku? oleh}) =>
      toko.dataBarang.ubah(toko.tempat, oleh ?? toko.pemilik, id, isi);
  IsiBarang isi(
    String nama, {
    String kode = '',
    int? hargaBeli = 100,
    int hargaJual = 1000,
  }) => IsiBarang(
    nama: nama,
    kode: kode,
    satuan: 'Pcs',
    hargaBeli: hargaBeli,
    hargaJual: hargaJual,
  );
  Future<List<String>> nama(PermintaanBarang permintaan) async => [
    for (final b in await toko.daftar.pantau(toko.tempat, permintaan).first)
      b.barang.nama,
  ];

  test('barang baru membawa stok awal dan kode buatan', () async {
    final id = await tambah(isi('  Gula Pasir '), stok: 2500);
    final rincian = await toko.rincian(id);
    expect(
      (rincian.barang.nama, rincian.barang.kode, rincian.stok, rincian.nilai),
      ('Gula Pasir', 'A1-0001', 2500, 250),
    );
    await tambah(isi('Kopi', kode: 'a1-0041'));
    await tambah(isi('Teh', kode: 'A1-99X'));
    final keempat = await tambah(isi('Susu'));
    await toko.dataBarang.hapus(toko.tempat, toko.pemilik, keempat);
    final kelima = await tambah(isi('Keju'));
    expect((await toko.rincian(kelima)).barang.kode, 'A1-0043');
    expect(await toko.stokCocok(), isTrue);
  });

  test('isian yang salah ditolak', () async {
    await tambah(isi('Gula', kode: 'GL-1'));
    for (final (masukan, pesan) in [
      (isi(' '), 'Isi nama barang dulu.'),
      (isi('Kopi', hargaJual: 0), 'Isi harga jual dulu.'),
      (isi('GULA'), 'Barang dengan nama ini sudah ada.'),
      (isi('Kopi', kode: 'gl-1'), 'Kode ini sudah dipakai Gula.'),
      (
        isi('Kopi', kode: 'A 1'),
        'Kode hanya huruf, angka, dan strip, paling panjang 20.',
      ),
    ]) {
      await expectLater(tambah(masukan), ditolak(pesan));
    }
    await expectLater(
      tambah(isi('Kopi', hargaBeli: null), stok: 1000),
      ditolak('Isi harga beli untuk stok yang ada.'),
    );
    expect(await nama(minta()), ['Gula']);
  });

  test('harga beli terkunci selama ada stok', () async {
    final id = await tambah(isi('Gula'), stok: 1000);
    const pesan =
        'Selama ada stok, harga beli berubah saat barang datang atau '
        'diperbaiki di Rincian Barang.';
    await expectLater(ubah(id, isi('Gula', hargaBeli: 90)), ditolak(pesan));
    await ubah(id, isi('Gula Jawa', hargaBeli: null, hargaJual: 1500));
    var barang = (await toko.rincian(id)).barang;
    expect(
      (barang.nama, barang.hargaBeli, barang.hargaJual, barang.kode),
      ('Gula Jawa', 100, 1500, 'A1-0001'),
    );
    await toko.jual(id, 1000);
    await ubah(id, isi('Gula Jawa', hargaBeli: 90));
    expect((await toko.rincian(id)).barang.hargaBeli, 90);

    // Metode harga terakhir boleh lewat ubah barang.
    await toko.datang(id, 1000, 95);
    await toko.pakaiMetode(MetodeToko.hargaTerakhir);
    await ubah(id, isi('Gula Jawa', hargaBeli: 80));
    barang = (await toko.rincian(id)).barang;
    expect(barang.hargaBeli, 80);
    expect((await toko.rincian(id)).nilai, 80);
  });

  test('hapus dan pulihkan', () async {
    final id = await tambah(isi('Gula'), stok: 1000);
    await toko.dataBarang.hapus(toko.tempat, toko.pemilik, id);
    expect(await nama(minta()), isEmpty);
    expect(await toko.daftar.pantauRincian(toko.tempat, id).first, isNull);
    await toko.dataBarang.pulihkan(toko.tempat, toko.pemilik, id);
    expect((await toko.rincian(id)).stok, 1000);

    await toko.dataBarang.hapus(toko.tempat, toko.pemilik, id);
    await tambah(isi('Gula'));
    await expectLater(
      toko.dataBarang.pulihkan(toko.tempat, toko.pemilik, id),
      ditolak('Barang dengan nama ini sudah ada.'),
    );
    expect(
      await toko.tindakan(),
      containsAllInOrder([
        'barang_ditambah',
        'barang_dihapus',
        'barang_dipulihkan',
      ]),
    );
  });

  test('izin tiap peran', () async {
    final id = await tambah(isi('Gula'));
    for (final (peran, ubahBarang, modal, hapus) in [
      (Peran.pengelola, true, true, true),
      (Peran.adminStok, true, false, false),
      (Peran.kasir, false, false, false),
    ]) {
      final staf = await toko.staf(peran);
      Matcher boleh(bool ya, String untuk) =>
          ya ? completes : ditolak('Anda belum punya izin $untuk.');
      await expectLater(
        tambah(isi('Barang ${peran.nama}'), oleh: staf),
        boleh(ubahBarang, 'mengubah barang'),
      );
      await expectLater(
        ubah(id, isi('Gula ${peran.nama}', hargaBeli: null), oleh: staf),
        boleh(ubahBarang, 'mengubah barang'),
      );
      await expectLater(
        ubah(id, isi('Gula', hargaBeli: 50 + peran.index), oleh: staf),
        ubahBarang
            ? boleh(modal, 'mengubah harga beli')
            : boleh(false, 'mengubah barang'),
      );
      await expectLater(
        SimpananKategori(toko.data)
            .tambah(toko.tempat, staf, 'Kategori ${peran.nama}'),
        boleh(ubahBarang, 'mengubah kategori'),
      );
      final sampah = await tambah(isi('Sampah ${peran.nama}'));
      await expectLater(
        toko.dataBarang.hapus(toko.tempat, staf, sampah),
        boleh(hapus, 'menghapus barang'),
      );
    }
  });

  test('saring, urutkan, dan ringkasan stok', () async {
    final kategori = SimpananKategori(toko.data);
    final sembako = await kategori.tambah(toko.tempat, toko.pemilik, 'Sembako');
    await toko.barangBaru('Gula', stok: 9000, minimum: 10000, hargaJual: 3000);
    await toko.barangBaru(
      'Beras',
      stok: 10000,
      minimum: 10000,
      hargaJual: 9000,
      kategoriId: sembako,
    );
    await toko.barangBaru('Kopi', hargaJual: 2000);
    await toko.barangBaru('Potong rambut', dihitung: false, hargaJual: 5000);

    expect(await nama(minta(saring: SaringStok.menipis)), ['Gula']);
    expect(await nama(minta(saring: SaringStok.habis)), ['Kopi']);
    expect(await nama(minta(hanyaBerstok: true)), ['Beras', 'Gula', 'Kopi']);
    expect(await nama(minta(kategoriId: sembako)), ['Beras']);
    expect(await nama(minta(urut: UrutBarang.stokSedikit)), [
      'Kopi',
      'Gula',
      'Beras',
      'Potong rambut',
    ]);
    expect((await nama(minta(urut: UrutBarang.hargaTinggi))).first, 'Beras');
    expect(
      (await nama(minta(urut: UrutBarang.terbaru))).first,
      'Potong rambut',
    );
    expect(await nama(minta(teks: 'a1-0003')), ['Kopi']);
    expect(await nama(minta(teks: '%')), isEmpty);

    final ringkasan = await toko.daftar.pantauRingkasan(toko.tempat).first;
    expect(
      (
        ringkasan.semua,
        ringkasan.berstok,
        ringkasan.menipis,
        ringkasan.habis,
        ringkasan.menipisAtauHabis,
        ringkasan.modal,
      ),
      (4, 3, 1, 1, 2, 1900),
    );
    expect(ringkasan.modalPerKategori, {null: 900, sembako: 1000});
  });

  test('angka di rincian barang', () async {
    final id = await tambah(
      const IsiBarang(
        nama: 'Gula',
        satuan: 'Kg',
        hargaBeli: 10000,
        hargaJual: 15000,
        diskonPersen: 1000,
      ),
      stok: 2000,
    );
    final r = await toko.rincian(id);
    expect(
      (r.hargaBersih, r.modalSatu, r.untungSatu, r.nilaiJual),
      (13500, 10000, 3500, 27000),
    );
    expect(r.untungKalauHabis, 7000);
  });

  test('kategori: nama sama ditolak, dan hapus memindahkan barang', () async {
    final simpanan = SimpananKategori(toko.data);
    Future<String> baru(String nama) =>
        simpanan.tambah(toko.tempat, toko.pemilik, nama);
    final a = await baru('Minuman');
    final b = await baru('Makanan');
    await expectLater(baru('MINUMAN'), ditolak('Kategori ini sudah ada.'));
    await expectLater(baru(' '), ditolak('Isi nama kategori dulu.'));
    await simpanan.gantiNama(toko.tempat, toko.pemilik, a, 'minuman');
    await expectLater(
      simpanan.gantiNama(toko.tempat, toko.pemilik, a, 'makanan'),
      ditolak('Kategori ini sudah ada.'),
    );
    final id = await toko.barangBaru('Teh', kategoriId: a);
    Future<Map<String, int>> semua() async => {
      for (final k in await simpanan.pantau(toko.tempat).first)
        k.kategori.nama: k.banyakBarang,
    };
    expect(await semua(), {'Makanan': 0, 'minuman': 1});
    await simpanan.hapus(toko.tempat, toko.pemilik, a, pindahKe: b);
    expect(await semua(), {'Makanan': 1});
    await simpanan.hapus(toko.tempat, toko.pemilik, b);
    expect((await toko.rincian(id)).kategori, isNull);
    expect((await toko.rincian(id)).barang.kategoriId, isNull);
  });

  test('daftar dan ringkasan 5.000 barang tetap cepat', () async {
    final data = toko.data;
    final tempat = toko.tempat;
    final waktu = data.sekarang();
    final id = [for (var i = 0; i < 5000; i++) idBaru()];
    await data.batch((b) {
      b.insertAll(data.tabelBarang, [
        for (final (i, barangId) in id.indexed)
          TabelBarangCompanion.insert(
            id: barangId,
            usahaId: tempat.usahaId,
            nama: 'Barang contoh $i',
            kode: 'C-$i',
            satuan: 'Pcs',
            hargaBeli: const Value(700),
            hargaJual: 1000 + i,
            stokMinimum: const Value(5000),
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
      ]);
    });
    await toko.stokToko.ubah(tempat, toko.pemilik, (stok) async {
      for (final barangId in id) {
        await stok.masuk(
          barangId,
          Jumlah.utuh(3),
          hargaBeli: 700,
          alasan: AlasanStok.stokAwal,
        );
      }
    });
    Future<int> lama(Future<Object?> Function() kerja) async {
      await kerja();
      final jam = Stopwatch()..start();
      for (var i = 0; i < 5; i++) {
        await kerja();
      }
      return jam.elapsedMicroseconds ~/ 5;
    }

    final hasil = {
      for (final urut in UrutBarang.values)
        urut.name: await lama(() => nama(minta(urut: urut))),
      'cari': await lama(() => nama(minta(teks: '4999'))),
      'menipis': await lama(() => nama(minta(saring: SaringStok.menipis))),
      'ringkasan': await lama(() => toko.daftar.pantauRingkasan(tempat).first),
      'rincian': await lama(() => toko.rincian(id.last)),
      'jual': await lama(() => toko.jual(id.last, 1000)),
    };
    // ignore: avoid_print
    print('$hasil mikrodetik');
    // Longgar, supaya tidak gagal di komputer yang sibuk.
    expect(hasil.values, everyElement(lessThan(250000)), reason: '$hasil');
  });
}

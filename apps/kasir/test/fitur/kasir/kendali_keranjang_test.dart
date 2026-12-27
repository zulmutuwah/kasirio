import 'dart:async';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:kasir/aplikasi/penyedia.dart';
import 'package:kasir/aplikasi/penyedia_kasir.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/setelan_kasir.dart';
import 'package:kasir/data/simpanan/pemeriksa_pin.dart';
import 'package:kasir/data/simpanan/simpanan_barang.dart';
import 'package:kasir/data/simpanan/simpanan_keranjang.dart';
import 'package:kasir/data/simpanan/simpanan_pengaturan.dart';
import 'package:kasir/data/simpanan/simpanan_pin.dart';
import 'package:kasir/data/simpanan/simpanan_potongan.dart';
import 'package:kasir/data/tabel/staf.dart';
import 'package:kasir/data/tabel/umum.dart';
import 'package:kasir/fitur/kasir/hitungan_keranjang.dart';
import 'package:kasir/fitur/kasir/kendali_keranjang.dart';

import '../../data/alat_data.dart';
import '../../data/alat_jualan.dart';

/// Penyimpanan yang bisa ditahan atau digagalkan.
class _SimpananUji extends SimpananKeranjang {
  _SimpananUji(super.data);

  Completer<void>? tahan;
  bool gagal = false;
  final ditulis = <int>[];

  @override
  Future<void> simpan(IsiKeranjang isi) async {
    await tahan?.future;
    if (gagal) throw Exception('penuh');
    ditulis.add(isi.baris.first.jumlah);
    await super.simpan(isi);
  }
}

void main() {
  late TokoUji toko;
  late DataKasirio data;
  late _SimpananUji simpanan;
  late ProviderContainer wadah;

  setUp(() async {
    toko = await TokoUji.buat();
    data = toko.data;
    simpanan = _SimpananUji(data);
    await (data.update(data.tabelStaf))
        .write(const TabelStafCompanion(pinHash: Value('uji:2580')));
  });

  KendaliKeranjang kendali() => wadah.read(penyediaKeranjang.notifier);
  KeadaanKeranjang keadaan() => wadah.read(penyediaKeranjang).requireValue;
  IsiKeranjang isi() => keadaan().isi;

  Future<void> buka([Peran peran = Peran.pemilik]) async {
    final pemilik = await (data.select(
      data.tabelStaf,
    )..where((t) => t.peran.equalsValue(Peran.pemilik))).getSingle();
    wadah = ProviderContainer.test(
      overrides: [
        penyediaData.overrideWith((_) async => data),
        penyediaHash.overrideWithValue(const HashUji()),
        penyediaPetugas.overrideWith(
          (_) => Stream.value(pemilik.copyWith(peran: peran)),
        ),
        penyediaSimpananKeranjang.overrideWithValue(simpanan),
      ],
    );
    await wadah.read(penyediaData.future);
    await wadah.read(penyediaTempat.future);
    wadah.listen(penyediaPetugas, (_, _) {});
    await wadah.read(penyediaPetugas.future);
    wadah.listen(penyediaKeranjang, (_, _) {});
    await wadah.read(penyediaKeranjang.future);
  }

  Future<BarangStok> barang(
    String nama, {
    int harga = 10000,
    int beli = 6000,
    int stok = 10000,
    int? diskonPersen,
  }) async {
    final id = await toko.barang(nama, hargaJual: harga);
    await (data.update(data.tabelBarang)..where((t) => t.id.equals(id))).write(
      TabelBarangCompanion(
        hargaBeli: Value(beli),
        diskonPersen: Value(diskonPersen),
      ),
    );
    if (stok > 0) await toko.stok(id, stok);
    final semua = await wadah.read(penyediaSimpananKasir).ambilIsi(
      toko.tempat,
      {id},
    );
    return semua[id]!;
  }

  Future<T> atur<T>(Setelan<T> setelan, T nilai) async {
    await SimpananPengaturan(data)
        .simpan(toko.tempat, toko.pemilik, setelan, nilai);
    return nilai;
  }

  test('total sama dengan contoh di ATURAN-BISNIS.md', () async {
    final potongan = SimpananPotongan(data);
    await potongan.simpanPajak(
      toko.tempat,
      toko.pemilik,
      nama: 'PPN',
      persen: 1100,
      bawaan: true,
    );
    await potongan.simpanBiaya(
      toko.tempat,
      toko.pemilik,
      nama: 'Bungkus',
      rupiah: 2000,
      otomatis: true,
    );
    await atur(SetelanKasir.layanan, 500);
    await atur(SetelanKasir.pembulatan, 500);
    await buka();
    kendali()
      ..tambah(await barang('Beras', harga: 50000, beli: 30000), jumlah: 2000)
      ..aturDiskon(persen: 1000);

    final siap = (await kendali().siapkan())!;
    final t = siap.total;
    expect(
      (t.subtotal, t.diskon, t.layanan, t.pajak, t.biayaLain, t.pembulatan),
      (100000, 10000, 4500, 10395, 2000, 105),
    );
    expect(t.total, 107000);
    expect(siap.disetujuiOleh, isNull);
    expect((await kendali().periksa()).untung, 34605);
  });

  test('pajak dan biaya bawaan tidak mengubah keranjang yang berisi', () async {
    await buka();
    final teh = await barang('Teh');
    final potongan = SimpananPotongan(data);
    Future<void> biaya(String nama) async {
      await potongan.simpanBiaya(
        toko.tempat,
        toko.pemilik,
        nama: nama,
        rupiah: 1000,
        otomatis: true,
      );
      await pumpEventQueue();
    }

    await biaya('Bungkus');
    expect(isi().biaya, hasLength(1));
    kendali().tambah(teh);
    await biaya('Ongkos kirim');
    expect(isi().biaya, hasLength(1));
    kendali().kosongkan();
    expect(isi().biaya, hasLength(2));
  });

  test('barang yang sama menambah jumlah, nominal tetap terpisah', () async {
    await buka();
    final beras = await barang('Beras', harga: 15000, diskonPersen: 1000);
    kendali()
      ..tambah(beras)
      ..tambah(beras, jumlah: 500)
      ..tambahNominal(beras, 10000)
      ..tambah(beras)
      ..tambah(beras, barisBaru: true);

    expect([for (final b in isi().baris) b.jumlah], [2500, 667, 1000]);
    expect(
      [for (final b in isi().baris) b.hitungan.subtotal],
      [33750, 10000, 13500],
    );
    expect(isi().baris[1].diskon, isNull);
  });

  test('pulih utuh setelah aplikasi mati, termasuk nominal', () async {
    await buka();
    final beras = await barang('Beras', harga: 15000);
    final k = kendali()
      ..tambahNominal(beras, 10000)
      ..tambahKetikHarga(harga: 2500, nama: ' ')
      ..tambah(beras);
    k
      ..ubah(
        2,
        isi().baris[2].copyWith(
          harga: 14000,
          hargaAsal: const Value(15000),
          diskonRupiah: const Value(500),
          catatan: const Value('dua plastik'),
        ),
      )
      ..aturDiskon(nama: 'Langganan', persen: 500)
      ..aturPajak(nama: 'PPN', persen: 1100)
      ..aturBiaya([(nama: 'Ongkos kirim', jumlah: 5000)])
      ..aturMeja('7')
      ..aturCatatan('diambil sore');
    final sebelum = isi();
    await k.tungguTersimpan();

    await buka();
    expect(keadaan().dipulihkan, isTrue);
    expect(isi().keranjang, sebelum.keranjang);
    expect(isi().baris, sebelum.baris);
    expect(isi().biaya, sebelum.biaya);
    expect(isi().baris[1].nama, 'Barang lain');
    expect(isi().total(kelipatan: 0).total, sebelum.total(kelipatan: 0).total);
    // 10.000 tepat sebesar yang diketik, bukan 0,667 x 15.000.
    expect(isi().baris[0].hitungan.subtotal, 10000);
  });

  test('perubahan cepat ditulis berurutan, yang terakhir menang', () async {
    await buka();
    final teh = await barang('Teh');
    simpanan.tahan = Completer();
    for (var i = 0; i < 20; i++) {
      kendali().tambah(teh);
    }
    simpanan.tahan!.complete();
    simpanan.tahan = null;
    await kendali().tungguTersimpan();
    // Yang di tengah dilewati, karena sudah tidak berlaku.
    expect(simpanan.ditulis, [1000, 20000]);
    final tersimpan = await simpanan.ambil(toko.tempat);
    expect(tersimpan!.baris.single.jumlah, 20000);
  });

  test('gagal menyimpan tidak menghentikan jualan', () async {
    await buka();
    final teh = await barang('Teh');
    simpanan.gagal = true;
    kendali().tambah(teh);
    await kendali().tungguTersimpan();
    expect((keadaan().gagalSimpan, isi().baris.length), (true, 1));

    simpanan.gagal = false;
    kendali().cobaSimpanLagi();
    await kendali().tungguTersimpan();
    expect(keadaan().gagalSimpan, isFalse);
    expect((await simpanan.ambil(toko.tempat))!.baris, hasLength(1));
  });

  test('ditutup: kosong kalau berhasil, tetap kalau gagal', () async {
    await buka();
    kendali().tambah(await barang('Teh'));
    await expectLater(
      kendali().tutupDengan((_) async => throw Exception('gagal')),
      throwsException,
    );
    expect(isi().baris, hasLength(1));

    final jumlah = await kendali().tutupDengan((isi) async {
      // Ketukan terlambat tidak boleh masuk ke nota yang sedang disimpan.
      kendali().kosongkan();
      await simpanan.kosongkan(toko.tempat);
      return isi.baris.length;
    });
    expect(jumlah, 1);
    expect(isi().kosong, isTrue);
    await buka();
    expect(isi().kosong, isTrue);
  });

  test('hapus dan kosongkan bisa diurungkan', () async {
    await buka();
    final [teh, kopi, gula] = [
      for (final n in ['Teh', 'Kopi', 'Gula']) await barang(n),
    ];
    List<String> nama() => [for (final b in isi().baris) b.nama];
    kendali()
      ..tambah(teh)
      ..tambah(kopi);
    final dihapus = kendali().hapus(0);
    kendali()
      ..tambah(gula)
      ..kembalikan(dihapus, urutan: 0);
    expect(nama(), ['Teh', 'Kopi', 'Gula']);

    kendali().aturCatatan('penting');
    final semua = kendali().kosongkan();
    kendali()
      ..tambah(gula)
      ..kembalikan(semua);
    expect(nama(), ['Teh', 'Kopi', 'Gula', 'Gula']);
    expect(isi().keranjang.catatan, 'penting');
    expect([for (final b in isi().baris) b.urutan], [0, 1, 2, 3]);
  });

  test('stok kurang hanya peringatan', () async {
    await buka(Peran.kasir);
    final teh = await barang('Teh', stok: 1500);
    kendali()
      ..tambah(teh)
      ..tambah(teh, barisBaru: true);
    expect((await kendali().periksa()).stokKurang.single.barang.nama, 'Teh');
    expect(await kendali().siapkan(), isNotNull);
  });

  test('kasir tidak bisa mengganti harga atau memberi diskon', () async {
    await buka(Peran.kasir);
    kendali()
      ..tambah(await barang('Teh', diskonPersen: 5000))
      ..tambahKetikHarga(harga: 1000);
    final teh = isi().baris.first;
    expect(
      () => kendali().ubah(0, teh.copyWith(harga: 1)),
      ditolak('Anda belum punya izin mengubah harga.'),
    );
    expect(
      () => kendali().ubah(0, teh.copyWith(diskonPersen: const Value(9000))),
      ditolak('Anda belum punya izin memberi diskon.'),
    );
    expect(
      () => kendali().aturDiskon(rupiah: 1),
      ditolak('Anda belum punya izin memberi diskon.'),
    );
    // Harga yang diketik sendiri boleh dibetulkan.
    kendali().ubah(1, isi().baris[1].copyWith(harga: 2000));
    expect(isi().baris[1].harga, 2000);
    // Diskon bawaan barang bukan potongan kasir.
    expect((await kendali().periksa()).lewatDiskon, isEmpty);
  });

  test('potongan lebih dari batas butuh PIN, lagi kalau diubah', () async {
    await buka(Peran.pengelola);
    kendali()
      ..tambah(await barang('Teh', beli: 1000), jumlah: 2000)
      ..aturDiskon(persen: 1000);
    expect(await kendali().siapkan(), isNotNull);

    kendali().aturDiskon(persen: 1100);
    expect(await kendali().siapkan(), isNull);
    final jawaban = await wadah
        .read(penyediaSimpananPin)
        .periksaPin(toko.tempat, '2580');
    final bukti = (jawaban as Cocok<BuktiPemilik>).bukti;
    kendali().setujui(await kendali().periksa(), bukti);
    expect((await kendali().siapkan())?.disetujuiOleh, toko.pemilik.stafId);

    kendali().aturDiskon(persen: 2000);
    expect(await kendali().siapkan(), isNull);
  });

  test('jual di bawah modal: staf butuh PIN, pemilik tidak', () async {
    for (final (peran, bawah) in [
      (Peran.kasir, true),
      (Peran.pengelola, true),
      (Peran.pemilik, false),
    ]) {
      await buka(peran);
      if (!isi().kosong) kendali().kosongkan();
      kendali().tambah(
        await barang('Rugi ${idBaru()}', harga: 5000, beli: 6000),
      );
      final hasil = await kendali().periksa();
      expect(hasil.lewatModal.isNotEmpty, bawah, reason: peran.nama);
      expect(await kendali().siapkan() == null, bawah, reason: peran.nama);
      await kendali().tungguTersimpan();
    }
    await buka(Peran.kasir);
    await atur(SetelanKasir.pinBawahModal, false);
    expect(await kendali().siapkan(), isNotNull);
  });

  test('ketik harga saja tidak ikut untung dan tidak minta PIN', () async {
    await buka(Peran.kasir);
    kendali().tambahKetikHarga(harga: 7000);
    final hasil = await kendali().periksa();
    expect(
      (hasil.untung, hasil.adaTanpaModal, hasil.perluPin.isEmpty),
      (0, true, true),
    );
    expect(
      isi().total(kelipatan: 0).total,
      hitungBaris(harga: 7000, jumlah: Jumlah.utuh(1)).subtotal,
    );
  });
}

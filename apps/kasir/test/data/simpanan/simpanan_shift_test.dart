import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/setelan_shift.dart';
import 'package:kasir/data/simpanan/simpanan_shift.dart';
import 'package:kasir/data/simpanan/simpanan_toko.dart';
import 'package:kasir/data/simpanan/uang_laci.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/pembayaran.dart';
import 'package:kasir/data/tabel/shift.dart';
import 'package:kasir/data/tabel/staf.dart';

import '../alat_barang.dart';
import '../alat_data.dart';
import '../alat_nota.dart';

void main() {
  late TokoUji toko;
  late DataKasirio data;
  late SimpananShift shiftToko;

  setUp(() async {
    toko = await TokoUji.buat();
    data = toko.data;
    shiftToko = SimpananShift(data);
  });

  Future<List<KeadaanLaci>> semuaLaci() =>
      shiftToko.pantauLaci(toko.tempat).first;

  Future<Shift> buka(Pelaku pelaku, {int uang = 0, String? laci}) async =>
      shiftToko.buka(
        toko.tempat,
        pelaku,
        laciId: (await semuaLaci())
            .firstWhere((l) => laci == null || l.laci.nama == laci)
            .laci
            .id,
        uangAwal: uang,
      );

  Future<void> tambahLaci(String nama) =>
      shiftToko.simpanLaci(toko.tempat, toko.pemilik, nama: nama);

  Future<Nota> jual(
    Pelaku pelaku,
    int harga, {
    List<(JenisBayar, int)>? bayar,
    bool kasbon = false,
    String? pelangganId,
  }) async => (await toko.jualNota(
    toko.isiKeranjang([
      toko.baris(null, harga: harga),
    ], pelangganId: pelangganId),
    pelaku: pelaku,
    bayar: bayar,
    kasbon: kasbon,
  )).nota;

  Future<void> kas(Pelaku pelaku, Shift shift, int jumlah, [String? ket]) =>
      shiftToko.catatKas(
        toko.tempat,
        pelaku,
        shift.id,
        masuk: jumlah > 0,
        jumlah: jumlah.abs(),
        keterangan: ket ?? 'Contoh',
      );

  Future<RincianShift> rincian(Pelaku pelaku, Shift shift) async =>
      (await shiftToko.ambil(toko.tempat, pelaku.stafId, shift.id))!;

  Future<void> sembunyikan() =>
      shiftToko.atur(toko.tempat, toko.pemilik, SetelanShift.sembunyikan, true);

  Future<List<String?>> aktivitas(String tindakan) async => [
    for (final a in await (data.select(
      data.tabelAktivitas,
    )..where((t) => t.tindakan.equals(tindakan))).get())
      a.keterangan,
  ];

  test('seharusnya di laci sama dengan jumlah semua gerakannya', () async {
    final sari = await toko.staf(Peran.kasir);
    final rina = await toko.pelanggan('Bu Rina');
    final shift = await buka(sari, uang: 200000);
    // Tunai dengan kembalian, QRIS, bagi dua, dan kasbon dengan uang muka.
    await jual(sari, 14000, bayar: [(JenisBayar.tunai, 50000)]);
    await jual(sari, 25000, bayar: [(JenisBayar.qris, 25000)]);
    await jual(
      sari,
      30000,
      bayar: [(JenisBayar.qris, 12000), (JenisBayar.tunai, 20000)],
    );
    await jual(
      sari,
      80000,
      bayar: [(JenisBayar.tunai, 30000)],
      kasbon: true,
      pelangganId: rina,
    );
    await jual(sari, 9000, bayar: [], kasbon: true, pelangganId: rina);
    await kas(sari, shift, 50000, 'Uang receh');
    await kas(sari, shift, -21000, 'Beli galon');

    const seharusnya = 200000 + 14000 + 18000 + 30000 + 50000 - 21000;
    final r = await rincian(sari, shift);
    expect(r.hitungan!.isi, seharusnya);
    expect(r.gerakan.fold(0, (a, g) => a + g.jumlah), seharusnya);
    expect(r.gerakan.last.saldo, seharusnya);
    expect(await UangLaci(data).isi(shift.id), seharusnya);
    expect(r.hitungan!.perJenis, {
      JenisGerakan.uangAwal: 200000,
      JenisGerakan.penjualan: 62000,
      JenisGerakan.kasMasuk: 50000,
      JenisGerakan.kasKeluar: 21000,
    });
    expect(r.hitungan!.selainTunai, [
      (nama: 'Kasbon', jumlah: 59000),
      (nama: 'QRIS', jumlah: 37000),
    ]);
    expect(r.banyakNota, 5);

    final tutup = await shiftToko.tutup(
      toko.tempat,
      sari,
      shift.id,
      terhitung: seharusnya,
      ditinggal: 100000,
      dilihat: seharusnya,
    );
    expect(tutup.seharusnya, seharusnya);
    expect((tutup.selisih, tutup.diambil), (0, seharusnya - 100000));
    expect(await aktivitas('shift_selisih'), isEmpty);
  });

  for (final (nama, terhitung, selisih, tulisan) in [
    ('kurang', 95000, -5000, 'kurang'),
    ('lebih', 101500, 1500, 'lebih'),
  ]) {
    test('uang $nama tercatat di aktivitas', () async {
      final sari = await toko.staf(Peran.kasir);
      final shift = await buka(sari, uang: 100000);
      final tutup = await shiftToko.tutup(
        toko.tempat,
        sari,
        shift.id,
        terhitung: terhitung,
        catatan: ' Salah kembalian ',
      );
      expect(tutup.selisih, selisih);
      expect(tutup.ditinggal, terhitung);
      expect(await aktivitas('shift_selisih'), [
        'Kasir, Laci utama, $tulisan ${tulisRupiah(selisih.abs())}, '
            'Salah kembalian',
      ]);
    });
  }

  test('uang awal berikutnya dari yang ditinggal di laci itu', () async {
    final sari = await toko.staf(Peran.kasir);
    await tambahLaci('Laci 2');
    Future<int?> ditinggal(String nama) async =>
        (await semuaLaci()).firstWhere((l) => l.laci.nama == nama).ditinggal;
    expect(await ditinggal('Laci utama'), isNull);

    for (final (laci, uang) in [('Laci utama', 75000), ('Laci 2', 20000)]) {
      final s = await buka(sari, uang: 100000, laci: laci);
      await shiftToko.tutup(
        toko.tempat,
        sari,
        s.id,
        terhitung: 100000,
        ditinggal: uang,
      );
    }
    expect(await ditinggal('Laci utama'), 75000);
    expect(await ditinggal('Laci 2'), 20000);

    // Uang yang ternyata berbeda ikut tercatat.
    await buka(sari, uang: 70000, laci: 'Laci utama');
    expect(
      (await aktivitas('shift_dibuka')).last,
      'Laci utama, uang awal ${tulisRupiah(70000)}, '
      'yang ditinggal ${tulisRupiah(75000)}',
    );
  });

  test('ganti kasir di tengah shift', () async {
    final sari = await toko.staf(Peran.kasir);
    final budi = await toko.staf(Peran.kasir);
    await tambahLaci('Laci 2');
    final milikSari = await buka(sari, uang: 10000, laci: 'Laci utama');
    await jual(sari, 5000);
    expect((await jual(budi, 7000)).shiftId, milikSari.id);
    await kas(budi, milikSari, -2000);

    final dilihatBudi = await rincian(budi, milikSari);
    expect((dilihatBudi.milikSendiri, dilihatBudi.bolehTutup), (false, false));
    expect(dilihatBudi.hitungan!.isi, 20000);
    await expectLater(
      shiftToko.tutup(toko.tempat, budi, milikSari.id, terhitung: 20000),
      ditolak(
        'Shift ini hanya bisa ditutup kasirnya, pemilik, atau pengelola.',
      ),
    );

    // Setelah Budi membuka shift sendiri, uangnya masuk ke lacinya.
    final milikBudi = await buka(budi, laci: 'Laci 2');
    expect((await jual(budi, 9000)).shiftId, milikBudi.id);
    expect((await jual(sari, 1000)).shiftId, milikSari.id);
    expect((await rincian(sari, milikSari)).hitungan!.isi, 21000);
    expect((await rincian(budi, milikBudi)).hitungan!.isi, 9000);
    await expectLater(
      kas(budi, milikSari, 1000),
      ditolak('Anda belum punya izin mencatat uang di shift ini.'),
    );
  });

  test('satu laci satu staf, dan satu staf satu shift', () async {
    final sari = await toko.staf(Peran.kasir);
    final budi = await toko.staf(Peran.pengelola);
    await buka(sari);
    await expectLater(buka(budi), ditolak('Laci utama sedang dipakai Kasir.'));
    await tambahLaci('Laci 2');
    await expectLater(
      buka(sari, laci: 'Laci 2'),
      ditolak('Shift Anda masih berjalan.'),
    );
    // Menekan tombolnya dua kali.
    final hasil = await Future.wait([
      for (var i = 0; i < 2; i++)
        buka(budi, laci: 'Laci 2').then((_) => true, onError: (_) => false),
    ]);
    expect(hasil.where((h) => h), hasLength(1));
    expect(await toko.banyak('shift'), 2);
  });

  test('jual, kas, dan tutup yang berdekatan tidak mengubah shift yang sudah '
      'ditutup', () async {
    final sari = await toko.staf(Peran.kasir);
    final budi = await toko.staf(Peran.kasir);
    final shift = await buka(sari, uang: 10000);
    await Future.wait([
      for (var i = 0; i < 4; i++) jual(i.isEven ? sari : budi, 1000),
      shiftToko.tutup(toko.tempat, sari, shift.id, terhitung: 14000),
      for (var i = 0; i < 4; i++) jual(i.isEven ? sari : budi, 1000),
      kas(sari, shift, 5000).then((_) {}, onError: (_) {}),
    ]);

    final semua = await data.select(data.tabelNota).get();
    expect(semua, hasLength(8));
    final tutup = (await rincian(sari, shift)).shift;
    final didalam = semua.where((n) => n.shiftId == shift.id).length;
    expect(tutup.seharusnya, 10000 + didalam * 1000);
    expect(await UangLaci(data).isi(shift.id), tutup.seharusnya);
    final kasTerakhir = (await data.select(data.tabelShiftKas).get())
        .map((k) => k.dibuatPada)
        .reduce((a, b) => a.isAfter(b) ? a : b);
    expect(kasTerakhir.isAfter(tutup.ditutupPada!), isFalse);

    // Jualan setelahnya tetap jalan, tanpa shift.
    expect((await jual(sari, 1000)).shiftId, isNull);
    expect(await UangLaci(data).isi(shift.id), tutup.seharusnya);
    // Pemanggil lain yang masih memegang shift lama ikut ditolak.
    await expectLater(
      UangLaci(data).catat(
        toko.tempat,
        sari,
        shift: shift,
        jenis: JenisKas.pengembalian,
        jumlah: -1000,
      ),
      throwsA(isA<ShiftSudahDitutup>()),
    );
    await expectLater(
      shiftToko.tutup(toko.tempat, sari, shift.id, terhitung: 0),
      throwsA(isA<ShiftSudahDitutup>()),
    );
  });

  test('jualan di antara melihat dan menutup diperiksa lagi', () async {
    final sari = await toko.staf(Peran.kasir);
    final shift = await buka(sari, uang: 10000);
    final dilihat = (await rincian(sari, shift)).hitungan!.isi;
    await jual(sari, 5000);
    await expectLater(
      shiftToko.tutup(
        toko.tempat,
        sari,
        shift.id,
        terhitung: 10000,
        dilihat: dilihat,
      ),
      ditolak(
        'Ada uang masuk atau keluar barusan. Seharusnya di laci sekarang '
        '${tulisRupiah(15000)}. Periksa lagi, lalu tutup.',
      ),
    );
    expect((await rincian(sari, shift)).shift.berjalan, isTrue);
  });

  test('aplikasi mati selagi shift berjalan', () async {
    final folder = await Directory.systemTemp.createTemp('shift');
    addTearDown(() => hapusFolder(folder));
    DataKasirio sambung() => dataUji(bukaFile(File('${folder.path}/k.db')));

    var d = sambung();
    final tempat = await SimpananToko(d).buat(nama: 'Toko Kenanga');
    var t = await TokoUji.dariData(d);
    final laci = (await SimpananShift(d).pantauLaci(tempat).first).single;
    final shift = await SimpananShift(d)
        .buka(tempat, t.pemilik, laciId: laci.laci.id, uangAwal: 50000);
    await t.jualNota(t.isiKeranjang([t.baris(null, harga: 8000)]));
    await d.close();

    d = sambung();
    t = await TokoUji.dariData(d);
    final r = (await SimpananShift(d)
        .pantauBerjalan(tempat, t.pemilik.stafId)
        .first)!;
    expect((r.shift.id, r.hitungan!.isi), (shift.id, 58000));
    await t.jualNota(t.isiKeranjang([t.baris(null, harga: 2000)]));
    final tutup = await SimpananShift(d)
        .tutup(tempat, t.pemilik, shift.id, terhitung: 60000);
    expect(tutup.selisih, 0);
    await d.close();
  });

  group('hitungan tersembunyi', () {
    test('tidak ikut dibaca kasir sampai shift ditutup', () async {
      final sari = await toko.staf(Peran.kasir);
      final shift = await buka(sari, uang: 10000);
      await jual(sari, 7000);
      await kas(sari, shift, 1000);
      await sembunyikan();

      for (final r in [
        await rincian(sari, shift),
        (await shiftToko.pantauBerjalan(toko.tempat, sari.stafId).first)!,
      ]) {
        expect(r.hitungan, isNull);
        expect(
          [for (final g in r.gerakan) (g.jenis, g.saldo)],
          [(JenisKas.uangAwal, null), (JenisKas.kasMasuk, null)],
        );
        expect(r.shift.seharusnya, isNull);
      }
      // Pemilik dan pengelola tetap melihatnya.
      final budi = await toko.staf(Peran.pengelola);
      for (final p in [toko.pemilik, budi]) {
        expect((await rincian(p, shift)).hitungan!.isi, 18000);
      }

      await shiftToko.tutup(toko.tempat, sari, shift.id, terhitung: 18000);
      final sesudah = await rincian(sari, shift);
      expect(sesudah.hitungan!.isi, 18000);
      expect(sesudah.shift.selisih, 0);
    });

    test('kas keluar dan tutup shift tidak menyebut isi laci', () async {
      final sari = await toko.staf(Peran.kasir);
      final shift = await buka(sari, uang: 10000);
      await expectLater(
        kas(sari, shift, -10001),
        ditolak(
          'Isi laci tinggal ${tulisRupiah(10000)}. Periksa jumlahnya, atau '
          'catat kas masuk dulu.',
        ),
      );
      await sembunyikan();
      // Diterima, karena penolakannya bisa dipakai menebak isi laci.
      await kas(sari, shift, -10001);
      final tutup = await shiftToko.tutup(
        toko.tempat,
        sari,
        shift.id,
        terhitung: 0,
        dilihat: 10000,
      );
      expect((tutup.seharusnya, tutup.selisih), (-1, 1));
    });
  });

  group('izin', () {
    test('membuka shift mengikuti izin jualan', () async {
      for (final peran in Peran.values) {
        final p = await toko.staf(peran);
        if (peran == Peran.adminStok) {
          await expectLater(
            buka(p),
            ditolak('Anda belum punya izin membuka shift.'),
          );
          continue;
        }
        final s = await buka(p);
        await shiftToko.tutup(toko.tempat, p, s.id, terhitung: 0);
      }
    });

    test('shift orang lain hanya untuk pemilik dan pengelola', () async {
      final sari = await toko.staf(Peran.kasir);
      for (final peran in Peran.values) {
        final p = await toko.staf(peran);
        final s = await buka(sari);
        final boleh = peran == Peran.pemilik || peran == Peran.pengelola;
        final tutup = shiftToko.tutup(toko.tempat, p, s.id, terhitung: 0);
        if (boleh) {
          await tutup;
        } else {
          await expectLater(tutup, throwsA(isA<TidakBisaDisimpan>()));
          await shiftToko.tutup(toko.tempat, sari, s.id, terhitung: 0);
        }
        final r = await shiftToko.ambil(toko.tempat, p.stafId, s.id);
        expect(r == null, !boleh, reason: peran.nama);
        final riwayat = await shiftToko
            .pantauRiwayat(toko.tempat, p.stafId)
            .first;
        expect(riwayat.isEmpty, !boleh, reason: peran.nama);
      }
    });

    test('admin stok tidak bisa mencatat kas', () async {
      final sari = await toko.staf(Peran.kasir);
      final s = await buka(sari);
      await expectLater(
        kas(await toko.staf(Peran.adminStok), s, 1000),
        ditolak('Anda belum punya izin mencatat uang di shift ini.'),
      );
    });

    test('pengaturan dan laci hanya untuk yang mengatur toko', () async {
      for (final peran in Peran.values) {
        final p = await toko.staf(peran);
        final boleh = peran == Peran.pemilik || peran == Peran.pengelola;
        for (final tindakan in <Future<void> Function()>[
          () => shiftToko.atur(toko.tempat, p, SetelanShift.ingatkan, false),
          () => shiftToko.simpanLaci(toko.tempat, p, nama: 'L ${peran.nama}'),
          () async => shiftToko.hapusLaci(
            toko.tempat,
            p,
            (await semuaLaci()).last.laci.id,
          ),
        ]) {
          await expectLater(
            tindakan(),
            boleh
                ? completes
                : ditolak('Anda belum punya izin mengubah pengaturan toko.'),
          );
        }
      }
    });
  });

  test('laci yang dipakai atau tinggal satu tidak bisa dihapus', () async {
    final utama = (await semuaLaci()).single.laci;
    Future<void> hapus(String id) =>
        shiftToko.hapusLaci(toko.tempat, toko.pemilik, id);
    await expectLater(
      hapus(utama.id),
      ditolak('Toko perlu paling sedikit satu laci.'),
    );
    await expectLater(
      tambahLaci(' laci UTAMA '),
      ditolak('Nama laci ini sudah dipakai.'),
    );
    await tambahLaci('Laci 2');
    final s = await buka(toko.pemilik, laci: 'Laci utama');
    await expectLater(hapus(utama.id), throwsA(isA<TidakBisaDisimpan>()));
    await shiftToko.tutup(toko.tempat, toko.pemilik, s.id, terhitung: 0);
    await hapus(utama.id);
    expect([for (final l in await semuaLaci()) l.laci.nama], ['Laci 2']);
    // Riwayatnya tetap menyebut nama lacinya.
    expect((await rincian(toko.pemilik, s)).laci, 'Laci utama');
  });

  test('yang ditinggal tidak melebihi uang di laci', () async {
    final s = await buka(toko.pemilik);
    await expectLater(
      shiftToko.tutup(
        toko.tempat,
        toko.pemilik,
        s.id,
        terhitung: 1000,
        ditinggal: 1001,
      ),
      ditolak('Uang yang ditinggal melebihi uang di laci.'),
    );
  });

  test('pengingat mengikuti pengaturan, izin, dan shiftnya', () async {
    Future<bool> perlu(Pelaku p) =>
        shiftToko.pantauPerluBuka(toko.tempat, p.stafId).first;
    final sari = await toko.staf(Peran.kasir);
    expect(await perlu(sari), isTrue);
    expect(await perlu(await toko.staf(Peran.adminStok)), isFalse);
    final s = await buka(toko.pemilik);
    // Uangnya masuk ke shift yang terbuka di perangkat ini.
    expect(await perlu(sari), isFalse);
    await shiftToko.tutup(toko.tempat, toko.pemilik, s.id, terhitung: 0);
    expect(await perlu(sari), isTrue);
    await shiftToko.atur(
      toko.tempat,
      toko.pemilik,
      SetelanShift.ingatkan,
      false,
    );
    expect(await perlu(sari), isFalse);
  });
}

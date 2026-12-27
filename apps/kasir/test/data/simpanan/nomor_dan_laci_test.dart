import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/simpanan/nomor_nota.dart';
import 'package:kasir/data/simpanan/simpanan_pengaturan.dart';
import 'package:kasir/data/simpanan/uang_laci.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/pembayaran.dart';
import 'package:kasir/data/tabel/shift.dart';
import 'package:kasir/data/tabel/staf.dart';
import 'package:kasir/data/tabel/umum.dart';

import '../alat_barang.dart';
import '../alat_data.dart';
import '../alat_nota.dart';

void main() {
  late TokoUji toko;
  late DataKasirio data;
  // Jam setempat, karena nomor mengikuti tanggal di toko. 26 Des 2026: Sabtu.
  late DateTime jam;

  setUp(() async {
    jam = DateTime(2026, 12, 26, 9);
    toko = await TokoUji.buat(() => jam = jam.add(const Duration(seconds: 1)));
    data = toko.data;
  });

  Future<Nota> jual([Tempat? tempat]) async {
    final t = tempat == null ? toko : TokoUji.dari(data, tempat, toko.pemilik);
    return (await t.jualNota(t.isiKeranjang([t.baris(null)]))).nota;
  }

  group('nomor nota', () {
    test('berisi tanggal, kode perangkat, dan urutannya hari itu', () async {
      expect((await jual()).nomor, 'TRX-20261226-A1-0001');
      expect((await jual()).nomor, 'TRX-20261226-A1-0002');
      jam = DateTime(2026, 12, 27, 0, 1);
      expect((await jual()).nomor, 'TRX-20261227-A1-0001');
      // Jam perangkat dimundurkan: nomor lama tidak terpakai lagi.
      jam = DateTime(2026, 12, 26, 8);
      expect((await jual()).nomor, 'TRX-20261226-A1-0003');
    });

    test('tidak kembar setelah lewat 9999', () async {
      final awal = await jual();
      final salin = awal.toJson()
        ..['id'] = idBaru()
        ..['nomor'] = 'TRX-20261226-A1-9999';
      // Tanpa rincian, jadi totalnya nol.
      await data
          .into(data.tabelNota)
          .insert(Nota.fromJson(salin).copyWith(subtotal: 0, total: 0));
      expect((await jual()).nomor, 'TRX-20261226-A1-10000');
      expect((await jual()).nomor, 'TRX-20261226-A1-10001');
    });

    test('dua perangkat tidak pernah kembar', () async {
      final asal = await data.select(data.tabelPerangkat).getSingle();
      final kedua = asal.copyWith(id: idBaru(), kode: 'A10');
      await data.into(data.tabelPerangkat).insert(kedua);
      final tempat = Tempat(
        usahaId: toko.tempat.usahaId,
        tokoId: toko.tempat.tokoId,
        perangkatId: kedua.id,
      );
      final semua = [
        for (var i = 0; i < 3; i++) ...[await jual(), await jual(tempat)],
      ];
      expect({for (final n in semua) n.nomor}, hasLength(6));
      expect([for (final n in semua) n.nomorUrut], [1, 1, 2, 2, 3, 3]);
    });

    test('sepuluh nota sekaligus tidak kembar', () async {
      final semua = await Future.wait([for (var i = 0; i < 10; i++) jual()]);
      expect({for (final n in semua) n.nomor}, hasLength(10));
      expect({for (final n in semua) n.nomorUrut}, hasLength(10));
    });
  });

  group('nomor urut', () {
    late NomorNota nomor;
    setUp(() => nomor = NomorNota(data));

    Future<void> pilih(UlangUrut ulang) =>
        SimpananPengaturan(data)
            .simpan(toko.tempat, toko.pemilik, NomorNota.setelanUlang, ulang);

    for (final (ulang, besok, senin, januari) in [
      (UlangUrut.harian, 1, 1, 1),
      (UlangUrut.mingguan, 2, 1, 2),
      (UlangUrut.bulanan, 2, 3, 1),
      (UlangUrut.tahunan, 2, 3, 1),
      (UlangUrut.tidakPernah, 2, 3, 4),
    ]) {
      test(ulang.nama, () async {
        await pilih(ulang);
        expect((await jual()).nomorUrut, 1);
        jam = DateTime(2026, 12, 27, 9);
        expect((await jual()).nomorUrut, besok);
        jam = DateTime(2026, 12, 28, 9);
        expect((await jual()).nomorUrut, senin);
        jam = DateTime(2027, 1, 1, 9);
        expect((await jual()).nomorUrut, januari);
      });
    }

    test('dimulai lagi kapan saja, tanpa mengganti nomor nota', () async {
      await nomor.mulaiLagi(toko.tempat, toko.pemilik);
      await jual();
      await jual();
      expect(await nomor.pantau(toko.tempat).first, 3);
      await nomor.mulaiLagi(toko.tempat, toko.pemilik);
      expect(await nomor.pantau(toko.tempat).first, 1);
      final n = await jual();
      expect((n.nomorUrut, n.nomor), (1, 'TRX-20261226-A1-0003'));
      expect((await jual()).nomorUrut, 2);
    });

    test('kasir tidak bisa memulai lagi', () async {
      await jual();
      await expectLater(
        nomor.mulaiLagi(toko.tempat, await toko.staf(Peran.kasir)),
        ditolak('Anda belum punya izin mengubah pengaturan toko.'),
      );
    });
  });

  group('uang laci', () {
    late UangLaci laci;
    setUp(() => laci = UangLaci(data));

    Future<int> bayar(Pelaku pelaku, List<(JenisBayar, int)> bayar) async =>
        (await toko.jualNota(
          toko.isiKeranjang([toko.baris(null, harga: 10000)]),
          pelaku: pelaku,
          bayar: bayar,
        )).nota.total;

    test('tanpa shift tetap bisa jualan', () async {
      await bayar(toko.pemilik, [(JenisBayar.tunai, 10000)]);
      expect(await toko.banyak('shift_kas'), 0);
      expect((await data.select(data.tabelNota).getSingle()).shiftId, isNull);
    });

    test('hanya bagian tunai tanpa kembalian yang masuk', () async {
      final shift = await toko.bukaShift(toko.pemilik.stafId);
      await bayar(toko.pemilik, [(JenisBayar.tunai, 50000)]);
      expect(await laci.isi(shift.id), 10000);
      await bayar(toko.pemilik, [
        (JenisBayar.qris, 6000),
        (JenisBayar.tunai, 5000),
      ]);
      expect(await laci.isi(shift.id), 14000);
      await bayar(toko.pemilik, [(JenisBayar.qris, 10000)]);
      expect(await laci.isi(shift.id), 14000);
      final semua = await data.select(data.tabelNota).get();
      expect({for (final n in semua) n.shiftId}, {shift.id});
    });

    test('masuk ke shift sendiri, atau yang terbuka di perangkat', () async {
      final sari = await toko.staf(Peran.kasir);
      final budi = await toko.staf(Peran.pengelola);
      Future<String?> untuk(Pelaku p) async =>
          (await laci.shiftUntuk(toko.tempat, p.stafId))?.id;

      final milikSari = await toko.bukaShift(sari.stafId);
      expect(await untuk(sari), milikSari.id);
      expect(await untuk(budi), milikSari.id);
      final milikBudi = await toko.bukaShift(budi.stafId, laci: 'Laci 2');
      expect(await untuk(sari), milikSari.id);
      expect(await untuk(budi), milikBudi.id);

      await (data.update(data.tabelShift)).write(
        TabelShiftCompanion(
          ditutupPada: Value(data.sekarang()),
          seharusnya: const Value(0),
          terhitung: const Value(0),
          ditinggal: const Value(0),
        ),
      );
      expect(await untuk(sari), isNull);
    });

    test('saldo mengikuti setiap gerakan', () async {
      final shift = await toko.bukaShift(toko.pemilik.stafId);
      final saldo = <int?>[];
      for (final (jenis, jumlah) in [
        (JenisKas.uangAwal, 0),
        (JenisKas.kasMasuk, 50000),
        (JenisKas.kasKeluar, 0),
        (JenisKas.kasKeluar, -20000),
        (JenisKas.pengembalian, -5000),
      ]) {
        final catatan = await laci.catat(
          toko.tempat,
          toko.pemilik,
          shift: shift,
          jenis: jenis,
          jumlah: jumlah,
        );
        saldo.add(catatan?.saldo);
      }
      expect(saldo, [0, 50000, null, 30000, 25000]);
    });
  });
}

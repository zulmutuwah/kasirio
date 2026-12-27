import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart' show tulisRupiah;
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/metode_modal.dart';
import 'package:kasir/data/simpanan/pembaca_nota.dart';
import 'package:kasir/data/simpanan/simpanan_keranjang.dart';
import 'package:kasir/data/simpanan/simpanan_retur.dart';
import 'package:kasir/data/tabel/nota.dart';
import 'package:kasir/data/tabel/pembayaran.dart';
import 'package:kasir/data/tabel/shift.dart';
import 'package:kasir/data/tabel/staf.dart';
import 'package:kasir/data/tabel/umum.dart';

import '../alat_barang.dart';
import '../alat_data.dart';
import '../alat_jualan.dart';
import '../alat_nota.dart';
import '../alat_retur.dart';

void main() {
  late TokoUji toko;
  setUp(() async => toko = await TokoUji.buat());

  group('batal nota', () {
    test('stok, modal, uang laci, dan nilainya kembali semua', () async {
      final kopi = await toko.barangBaru('Kopi', hargaBeli: 600, stok: 5000);
      await toko.bukaShift(toko.pemilik.stafId);
      final sebelum = await toko.lapisan(kopi);
      final nota = await toko.jualNota(
        toko.isiKeranjang(
          [toko.baris(kopi, jumlah: 3000), toko.baris(null, harga: 700)],
          diskonPersen: 1000,
          layanan: 500,
          pajak: 1100,
          biaya: [('Bungkus', 500)],
        ),
      );
      final tersimpan = (await toko.potretData())['nota'];
      final batal = await toko.batalkan(nota);

      final n = batal.nota;
      expect((n.jenis, n.notaAsalId), (JenisNota.batal, nota.nota.id));
      expect(
        (n.alasan, batal.nomorAsal),
        (AlasanRetur.salahInput, nota.nota.nomor),
      );
      expect(
        [n.total, n.subtotal, n.diskon, n.layanan, n.pajak, n.biayaLain],
        [
          for (final x in [
            nota.nota.total,
            nota.nota.subtotal,
            nota.nota.diskon,
            nota.nota.layanan,
            nota.nota.pajak,
            nota.nota.biayaLain,
          ])
            -x,
        ],
      );
      expect(
        (n.untung, n.pembulatan),
        (-nota.nota.untung, -nota.nota.pembulatan),
      );
      expect(await toko.lapisan(kopi), sebelum);
      expect(await toko.stokCocok(), isTrue);
      expect(await toko.gerakanLaci(), [nota.nota.total, -nota.nota.total]);
      expect(
        (await toko.potretData())['nota']!.first,
        tersimpan!.first,
        reason: 'nota asal tidak disentuh',
      );
      expect((await toko.keadaan(nota)).status, StatusNota.dibatalkan);
      expect(await toko.tindakan(), contains('nota_dibatalkan'));
    });

    test('tidak bisa dua kali, dan tidak bisa sesudah retur', () async {
      final a = await toko.jualNota(toko.isiKeranjang([toko.baris(null)]));
      final minta = await toko.mintaRetur(a, null);
      await toko.simpanRetur(minta);
      final lagi = await toko.simpanRetur(minta);
      expect(lagi.nota.id, minta.id);
      expect(await toko.banyak('nota'), 2);
      await expectLater(
        toko.batalkan(a),
        ditolak('Nota ini sudah dibatalkan.'),
      );
      await expectLater(
        toko.simpanRetur(
          PermintaanRetur(
            id: idBaru(),
            notaId: a.nota.id,
            kembali: const [1000],
            alasan: AlasanRetur.salahInput,
            nilai: 1000,
            uangKembali: 1000,
          ),
        ),
        ditolak('Nota ini sudah dibatalkan.'),
      );

      final b = await toko.jualNota(
        toko.isiKeranjang([toko.baris(null, jumlah: 2000)]),
      );
      await toko.retur(b, [1000]);
      await expectLater(
        toko.batalkan(b),
        ditolak('Nota ini sudah diretur sebagian. Retur saja sisanya.'),
      );
    });

    test('nota batal dan retur tidak bisa dibatalkan lagi', () async {
      final a = await toko.jualNota(toko.isiKeranjang([toko.baris(null)]));
      final batal = await toko.batalkan(a);
      await expectLater(
        toko.simpanRetur(
          PermintaanRetur.batal(
            id: idBaru(),
            notaId: batal.nota.id,
            alasan: AlasanRetur.salahInput,
            nilai: 0,
            uangKembali: 0,
          ),
        ),
        ditolak('Nota ini tidak bisa dikembalikan.'),
      );
    });

    test('MDR dan dua cara bayar kembali seperti saat dibayar', () async {
      final qris = await toko.caraBayar(JenisBayar.qris);
      await (toko.data.update(toko.data.tabelCaraBayar)
            ..where((t) => t.id.equals(qris.id)))
          .write(const TabelCaraBayarCompanion(mdrPersen: Value(70)));
      await toko.bukaShift(toko.pemilik.stafId);
      final nota = await toko.jualNota(
        toko.isiKeranjang([toko.baris(null, harga: 100000)]),
        bayar: [(JenisBayar.tunai, 60000), (JenisBayar.qris, 40000)],
      );
      expect(nota.nota.mdr, 280);
      final batal = await toko.batalkan(nota);
      expect(uangNota(batal), [
        (JenisBayar.tunai, -60000),
        (JenisBayar.qris, -40000),
      ]);
      expect(batal.nota.mdr, -280);
      expect(await toko.gerakanLaci(), [60000, -60000]);
    });

    test('nota gratis bisa dibatalkan', () async {
      final kopi = await toko.barangBaru('Kopi', stok: 2000);
      final nota = await toko.jualNota(
        toko.isiKeranjang([toko.baris(kopi)], diskonPersen: 10000),
        bayar: const [],
      );
      final batal = await toko.batalkan(nota);
      expect(batal.nota.total, 0);
      expect(batal.bayar, isEmpty);
      expect(await toko.stokCocok(), isTrue);
    });
  });

  group('retur', () {
    test('bertahap sampai habis, jumlahnya sama dengan total nota', () async {
      final kopi = await toko.barangBaru('Kopi', hargaBeli: 733, stok: 9000);
      final teh = await toko.barangBaru('Teh', hargaBeli: 451, stok: 9000);
      final awal = [await toko.lapisan(kopi), await toko.lapisan(teh)];
      final nota = await toko.jualNota(
        toko.isiKeranjang(
          [
            toko.baris(kopi, jumlah: 3000, harga: 3333),
            toko.baris(teh, jumlah: 1500, harga: 1777),
            toko.baris(null, jumlah: 2000, harga: 999),
          ],
          diskonPersen: 733,
          layanan: 500,
          pajak: 1100,
          biaya: [('Ongkos', 1250)],
        ),
      );
      for (final kembali in [
        [1000, 0, 0],
        [0, 700, 1000],
        [1000, 0, 0],
        [1000, 800, 1000],
      ]) {
        expect((await toko.keadaan(nota)).bisaDiretur, isTrue);
        await toko.retur(nota, kembali);
      }
      final n = nota.nota;
      expect(await toko.jumlahKembali(nota, (r) => r.total), -(n.total - 1250));
      expect(await toko.jumlahKembali(nota, (r) => r.diskon), -n.diskon);
      expect(await toko.jumlahKembali(nota, (r) => r.pajak), -n.pajak);
      expect(await toko.jumlahKembali(nota, (r) => r.untung), -n.untung);
      expect([await toko.lapisan(kopi), await toko.lapisan(teh)], awal);
      expect(await toko.stokCocok(), isTrue);

      final keadaan = await toko.keadaan(nota);
      expect(
        (keadaan.status, keadaan.bisaDiretur),
        (StatusNota.diretur, false),
      );
      expect(keadaan.retur, hasLength(4));
      await expectLater(
        toko.simpanRetur(
          PermintaanRetur(
            id: idBaru(),
            notaId: n.id,
            kembali: const [1000, 0, 0],
            alasan: AlasanRetur.salahInput,
            nilai: 0,
            uangKembali: 0,
          ),
        ),
        ditolak('Jumlahnya melebihi yang belum dikembalikan. Periksa lagi.'),
      );
    });

    for (final metode in MetodeToko.values) {
      test('modal kembali benar dengan metode ${metode.name}', () async {
        await toko.pakaiMetode(metode);
        final kopi = await toko.barangBaru('Kopi', hargaBeli: 100, stok: 1000);
        await toko.datang(kopi, 2000, 250);
        final awal = await toko.lapisan(kopi);
        final nota = await toko.jualNota(
          toko.isiKeranjang([toko.baris(kopi, jumlah: 2000)]),
        );
        final modal = nota.baris.single.baris.modal!;
        final r1 = await toko.retur(nota, [1000]);
        final r2 = await toko.retur(nota, [1000]);
        expect(
          r1.baris.single.baris.modal! + r2.baris.single.baris.modal!,
          -modal,
        );
        final akhir = await toko.lapisan(kopi);
        expect([for (final l in akhir) l.$2], [for (final l in awal) l.$2]);
        // Dengan harga beli terakhir, nilai stok tidak dibaca dari lapisan.
        if (metode != MetodeToko.hargaTerakhir) {
          expect(
            akhir.fold(0, (a, l) => a + l.$4),
            awal.fold(0, (a, l) => a + l.$4),
          );
        }
        expect(await toko.stokCocok(), isTrue);
      });
    }

    test('yang terjual saat stok minus masuk sebagai lapisan baru', () async {
      final kopi = await toko.barangBaru('Kopi', hargaBeli: 100, stok: 1000);
      final nota = await toko.jualNota(
        toko.isiKeranjang([toko.baris(kopi, jumlah: 3000)]),
      );
      await toko.datang(kopi, 5000, 120);
      await toko.retur(nota, [2000]);
      expect(await toko.stokCocok(), isTrue);
      expect((await toko.rincian(kopi)).stok, 5000);
    });

    test('isi satuan lebih dari satu kembali utuh', () async {
      final kopi = await toko.barangBaru('Kopi', hargaBeli: 100, stok: 30000);
      final awal = await toko.lapisan(kopi);
      final nota = await toko.jualNota(
        toko.isiKeranjang([toko.baris(kopi, jumlah: 2000, isi: 12)]),
      );
      await toko.retur(nota, [500]);
      await toko.retur(nota, [1500]);
      expect(await toko.lapisan(kopi), awal);
    });

    test('barang yang dihapus tetap bisa kembali', () async {
      final kopi = await toko.barangBaru('Kopi', stok: 2000);
      final nota = await toko.jualNota(
        toko.isiKeranjang([toko.baris(kopi, jumlah: 2000)]),
      );
      await toko.dataBarang.hapus(toko.tempat, toko.pemilik, kopi);
      await toko.retur(nota, [2000]);
      expect(await toko.stokCocok(), isTrue);
    });

    test('kasbon sebagian terbayar berkurang dulu, sisanya uang', () async {
      final siti = await toko.pelanggan('Bu Siti');
      await toko.bukaShift(toko.pemilik.stafId);
      final nota = await toko.jualNota(
        toko.isiKeranjang([
          toko.baris(null, jumlah: 4000, harga: 10000),
        ], pelangganId: siti),
        bayar: [(JenisBayar.tunai, 25000)],
        kasbon: true,
      );
      expect(await toko.kasbon(), [15000]);

      final r1 = await toko.retur(nota, [1000]);
      expect(uangNota(r1), [(JenisBayar.kasbon, -10000)]);
      final r2 = await toko.retur(nota, [1000]);
      expect(uangNota(r2), [
        (JenisBayar.kasbon, -5000),
        (JenisBayar.tunai, -5000),
      ]);
      await toko.retur(nota, [2000]);
      expect(await toko.kasbon(), [15000, -10000, -5000]);
      expect(await toko.gerakanLaci(), [25000, -5000, -20000]);
      expect((await toko.keadaan(nota)).sisaKasbon, 0);
    });

    test('kasbon yang dilunasi belakangan kembali sebagai tunai', () async {
      final siti = await toko.pelanggan('Bu Siti');
      final nota = await toko.jualNota(
        toko.isiKeranjang([toko.baris(null, harga: 40000)], pelangganId: siti),
        bayar: [(JenisBayar.transfer, 10000)],
        kasbon: true,
      );
      await toko.data
          .into(toko.data.tabelKasbonCatatan)
          .insert(
            TabelKasbonCatatanCompanion.insert(
              id: idBaru(),
              usahaId: toko.tempat.usahaId,
              tokoId: toko.tempat.tokoId,
              perangkatId: toko.tempat.perangkatId,
              stafId: toko.pemilik.stafId,
              pelangganId: siti,
              jumlah: -25000,
              dibuatPada: toko.data.sekarang(),
            ),
          );
      final batal = await toko.batalkan(nota);
      expect(uangNota(batal), [
        (JenisBayar.kasbon, -5000),
        (JenisBayar.transfer, -10000),
        (JenisBayar.tunai, -25000),
      ]);
    });

    test('lewat cara lain, dan MDR-nya berkurang sesuai bagian', () async {
      final qris = await toko.caraBayar(JenisBayar.qris);
      await (toko.data.update(toko.data.tabelCaraBayar)
            ..where((t) => t.id.equals(qris.id)))
          .write(const TabelCaraBayarCompanion(mdrPersen: Value(100)));
      await toko.bukaShift(toko.pemilik.stafId);
      final nota = await toko.jualNota(
        toko.isiKeranjang([toko.baris(null, jumlah: 4000, harga: 10000)]),
        bayar: [(JenisBayar.qris, 40000)],
      );
      final r = await toko.retur(nota, [1000], lewat: JenisBayar.tunai);
      expect(uangNota(r), [(JenisBayar.tunai, -10000)]);
      expect(r.nota.mdr, -100);
      expect(await toko.gerakanLaci(), [-10000]);
      await toko.retur(nota, [3000]);
      expect(await toko.jumlahKembali(nota, (n) => n.mdr), -nota.nota.mdr);
    });

    test('uangnya keluar dari shift yang berjalan sekarang', () async {
      final lama = await toko.bukaShift(toko.pemilik.stafId);
      final nota = await toko.jualNota(
        toko.isiKeranjang([toko.baris(null, harga: 5000)]),
      );
      await (toko.data.update(
        toko.data.tabelShift,
      )..where((t) => t.id.equals(lama.id))).write(
        TabelShiftCompanion(
          ditutupPada: Value(toko.data.sekarang()),
          seharusnya: const Value(5000),
          terhitung: const Value(5000),
          ditinggal: const Value(0),
        ),
      );
      final baru = await toko.bukaShift(toko.pemilik.stafId, laci: 'Laci 2');
      final r = await toko.retur(nota, [1000]);
      expect(r.nota.shiftId, baru.id);
      final kas = await toko.data.select(toko.data.tabelShiftKas).get();
      expect(
        (kas.last.shiftId, kas.last.jenis, kas.last.jumlah, kas.last.notaId),
        (baru.id, JenisKas.pengembalian, -5000, r.nota.id),
      );
    });

    test('tekan ganda tidak meretur dua kali', () async {
      final kopi = await toko.barangBaru('Kopi', stok: 5000);
      final nota = await toko.jualNota(
        toko.isiKeranjang([toko.baris(kopi, jumlah: 3000)]),
      );
      final minta = await toko.mintaRetur(nota, [1000]);
      final hasil = await Future.wait([
        toko.simpanRetur(minta),
        toko.simpanRetur(minta),
      ]);
      expect({for (final h in hasil) h.nota.id}, {minta.id});
      expect(await toko.banyak('nota'), 2);
      expect((await toko.rincian(kopi)).stok, 3000);
    });

    test('hitungan yang berubah ditolak', () async {
      final nota = await toko.jualNota(
        toko.isiKeranjang([toko.baris(null, jumlah: 3000)]),
      );
      final siap = await toko.mintaRetur(nota, [1000]);
      await expectLater(
        toko.simpanRetur(
          PermintaanRetur(
            id: idBaru(),
            notaId: nota.nota.id,
            kembali: const [1000],
            alasan: AlasanRetur.salahInput,
            nilai: siap.nilai,
            uangKembali: siap.uangKembali + 1,
          ),
        ),
        ditolak(
          'Hitungannya berubah. Uang yang dikembalikan sekarang '
          '${tulisRupiah(1000)}. '
          'Periksa lagi.',
        ),
      );
    });

    test('isian yang tidak lengkap ditolak', () async {
      final nota = await toko.jualNota(toko.isiKeranjang([toko.baris(null)]));
      await expectLater(
        toko.retur(nota, [0]),
        ditolak('Pilih barang yang kembali dulu.'),
      );
      final minta = await toko.mintaRetur(
        nota,
        [1000],
        alasan: AlasanRetur.lain,
        keterangan: ' ',
      );
      await expectLater(
        toko.simpanRetur(minta),
        ditolak('Tulis alasannya dulu.'),
      );
    });

    test('kalau gagal di tengah, tidak ada yang tersimpan', () async {
      final kopi = await toko.barangBaru('Kopi', stok: 5000);
      final siti = await toko.pelanggan('Bu Siti');
      await toko.bukaShift(toko.pemilik.stafId);
      final nota = await toko.jualNota(
        toko.isiKeranjang([
          toko.baris(kopi, jumlah: 2000, harga: 10000),
        ], pelangganId: siti),
        bayar: [(JenisBayar.tunai, 5000)],
        kasbon: true,
      );
      final sebelum = await toko.potretData();
      // Catatan aktivitas ditulis paling akhir.
      await toko.data.customStatement(
        'CREATE TRIGGER gagal_uji BEFORE INSERT ON aktivitas '
        "BEGIN SELECT RAISE(ABORT, 'gagal uji'); END",
      );
      await expectLater(toko.retur(nota, [2000]), throwsException);
      expect(await toko.potretData(), sebelum);
    });
  });

  group('izin', () {
    test('kasir ditolak walaupun ada PIN pemilik', () async {
      final kasir = await toko.staf(Peran.kasir);
      final bukti = await toko.bukti();
      final nota = await toko.jualNota(toko.isiKeranjang([toko.baris(null)]));
      await expectLater(
        toko.simpanRetur(
          await toko.mintaRetur(nota, null),
          pelaku: kasir,
          bukti: bukti,
        ),
        ditolak('Anda belum punya izin membatalkan nota.'),
      );
      await expectLater(
        toko.simpanRetur(
          await toko.mintaRetur(nota, [1000]),
          pelaku: kasir,
          bukti: bukti,
        ),
        ditolak('Anda belum punya izin meretur barang.'),
      );
    });

    test('pengelola perlu PIN pemilik, dan pemiliknya tercatat', () async {
      final pengelola = await toko.staf(Peran.pengelola);
      final nota = await toko.jualNota(toko.isiKeranjang([toko.baris(null)]));
      final minta = await toko.mintaRetur(nota, null);
      await expectLater(
        toko.simpanRetur(minta, pelaku: pengelola),
        ditolak('Perlu PIN pemilik.'),
      );
      final batal = await toko.simpanRetur(
        minta,
        pelaku: pengelola,
        bukti: await toko.bukti(),
      );
      expect(
        (batal.nota.stafId, batal.nota.disetujuiOleh),
        (pengelola.stafId, toko.pemilik.stafId),
      );
    });
  });

  test('tukar barang menautkan nota baru ke returnya', () async {
    final nota = await toko.jualNota(toko.isiKeranjang([toko.baris(null)]));
    final retur = await toko.retur(nota, [1000]);
    IsiKeranjang tukar(String id) {
      final isi = toko.isiKeranjang([toko.baris(null, harga: 3000)]);
      return IsiKeranjang(
        isi.keranjang,
        baris: isi.baris,
        tukar: TukarBarang(notaReturId: id, nomor: 'x', uangKembali: 1000),
      );
    }

    final baru = await toko.jualNota(tukar(retur.nota.id));
    expect(
      (baru.nota.notaAsalId, baru.nomorAsal),
      (retur.nota.id, retur.nota.nomor),
    );
    expect((await toko.keadaan(retur)).tukar?.id, baru.nota.id);
    expect((await toko.keadaan(baru)).asal?.id, retur.nota.id);
    expect((await toko.keadaan(baru)).bisaDibatalkan, isTrue);

    // Tautan yang salah tidak pernah menghalangi jualan.
    final lain = await toko.jualNota(tukar(nota.nota.id));
    expect(lain.nota.notaAsalId, isNull);
  });
}

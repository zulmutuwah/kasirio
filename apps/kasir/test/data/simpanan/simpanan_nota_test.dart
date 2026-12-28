import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/metode_modal.dart';
import 'package:kasir/data/setelan_kasir.dart';
import 'package:kasir/data/simpanan/pembaca_nota.dart';
import 'package:kasir/data/simpanan/simpanan_cara_bayar.dart';
import 'package:kasir/data/simpanan/simpanan_kasbon.dart';
import 'package:kasir/data/simpanan/simpanan_keranjang.dart';
import 'package:kasir/data/simpanan/simpanan_nota.dart';
import 'package:kasir/data/simpanan/simpanan_pengaturan.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/nota.dart';
import 'package:kasir/data/tabel/pembayaran.dart';
import 'package:kasir/data/tabel/shift.dart';
import 'package:kasir/data/tabel/staf.dart';
import 'package:kasir/data/tabel/umum.dart';

import '../alat_barang.dart';
import '../alat_data.dart';
import '../alat_jualan.dart';
import '../alat_nota.dart';

void main() {
  late TokoUji toko;
  late DataKasirio data;

  setUp(() async {
    toko = await TokoUji.buat();
    data = toko.data;
  });

  /// Yang harus benar untuk setiap nota jual.
  Future<void> periksaNota(NotaLengkap n) async {
    final dibayar = n.bayar.fold(0, (a, b) => a + b.jumlah);
    expect(dibayar, n.nota.total, reason: 'jumlah semua cara bayar');
    final diserahkan = n.bayar.fold(0, (a, b) => a + (b.diterima ?? b.jumlah));
    expect(diserahkan, n.nota.total + n.kembalian);
    expect(n.total.total, n.nota.total);
    expect(
      n.nota.untung,
      untungNota(n.total, [for (final b in n.baris) b.terjual]),
    );
    expect(n.nota.mdr, n.bayar.fold(0, (a, b) => a + b.mdr));
    for (final b in n.baris) {
      expect(
        b.baris.modal ?? 0,
        b.modal.fold(0, (a, m) => a + m.nilai),
        reason: 'modal ${b.baris.nama}',
      );
    }
    expect(await toko.stokCocok(), isTrue, reason: 'stok dan lapisan');
  }

  Future<int> stok(String id) async => (await toko.rincian(id)).stok;

  test('contoh di ATURAN-BISNIS.md, dibayar QRIS ber-MDR', () async {
    final id = await toko.barangBaru(
      'Beras',
      hargaBeli: 60000,
      hargaJual: 100000,
      stok: 5000,
    );
    final qris = await toko.caraBayar(JenisBayar.qris);
    await SimpananCaraBayar(data)
        .ubah(toko.tempat, toko.pemilik, qris.id, aktif: true, mdrPersen: 70);
    await SimpananPengaturan(data)
        .simpan(toko.tempat, toko.pemilik, SetelanKasir.pembulatan, 500);
    final n = await toko.jualNota(
      toko.isiKeranjang(
        [toko.baris(id, harga: 100000)],
        diskonPersen: 1000,
        layanan: 500,
        pajak: 1100,
        biaya: [('Ongkos kirim', 2000)],
        meja: '5',
        catatan: 'Diambil sore',
      ),
      kelipatan: 500,
      bayar: [(JenisBayar.qris, 107000)],
    );
    expect(n.nota.total, 107000);
    expect(n.nota.pembulatan, 105);
    expect(n.nota.untung, 34605);
    expect(n.nota.mdr, 749);
    expect(untungBersih(untungNota: n.nota.untung, mdr: n.nota.mdr), 33856);
    expect(n.nota.jenis, JenisNota.jual);
    expect((n.nota.meja, n.nota.keterangan), ('5', 'Diambil sore'));
    expect(n.biaya.single.nama, 'Ongkos kirim');
    expect(n.baris.single.baris.kode, isNotNull);
    expect(await stok(id), 4000);
    await periksaNota(n);
  });

  group('pembayaran', () {
    late String id;
    setUp(() async {
      id = await toko.barangBaru('Gula', hargaBeli: 700, stok: 200000);
    });
    IsiKeranjang seratusRibu({String? pelangganId}) => toko.isiKeranjang([
      toko.baris(id, jumlah: 100000),
    ], pelangganId: pelangganId);

    test('tunai lebih menghasilkan kembalian', () async {
      final n = await toko.jualNota(
        seratusRibu(),
        bayar: [(JenisBayar.tunai, 150000)],
      );
      expect(n.kembalian, 50000);
      expect(
        (n.bayar.single.jumlah, n.bayar.single.diterima),
        (100000, 150000),
      );
      await periksaNota(n);
    });

    test('dua cara, kembalian hanya dari tunai dan MDR per bagian', () async {
      final kartu = await toko.caraBayar(JenisBayar.kartu);
      await SimpananCaraBayar(data).ubah(
        toko.tempat,
        toko.pemilik,
        kartu.id,
        aktif: true,
        mdrPersen: 100,
        mdrRupiah: 500,
      );
      final n = await toko.jualNota(
        seratusRibu(),
        bayar: [(JenisBayar.kartu, 60000), (JenisBayar.tunai, 50000)],
      );
      expect([for (final b in n.bayar) b.jumlah], [60000, 40000]);
      expect([for (final b in n.bayar) b.mdr], [1100, 0]);
      expect(n.kembalian, 10000);
      await periksaNota(n);
    });

    test('kasbon dengan uang muka dan jatuh tempo', () async {
      final rina = await toko.pelanggan('Bu Rina');
      final n = await toko.jualNota(
        seratusRibu(pelangganId: rina),
        bayar: [(JenisBayar.tunai, 30000)],
        kasbon: true,
        tempoHari: 7,
      );
      expect(n.kasbon, 70000);
      expect(n.jatuhTempo, DateTime(2027, 1, 2));
      expect((n.nota.namaPelanggan, n.pelanggan?.id), ('Bu Rina', rina));
      expect(n.bayar.last.caraBayarId, isNull);
      await periksaNota(n);

      final kedua = await toko.jualNota(
        seratusRibu(pelangganId: rina),
        bayar: [],
        kasbon: true,
      );
      expect((kedua.bayar.length, kedua.jatuhTempo), (1, null));
      await periksaNota(kedua);
      expect(
        await SimpananKasbon(data).pantauSisa(toko.tempat, rina).first,
        170000,
      );
    });

    test('kasbon yang dimatikan ditolak, cara lain tetap bisa', () async {
      final rina = await toko.pelanggan('Bu Rina');
      await SimpananPengaturan(data)
          .simpan(toko.tempat, toko.pemilik, SetelanKasir.kasbon, false);
      await expectLater(
        toko.jualNota(seratusRibu(pelangganId: rina), bayar: [], kasbon: true),
        ditolak('Kasbon sedang dimatikan. Pilih cara bayar lain.'),
      );
      expect(await toko.banyak('nota'), 0);
      await toko.jualNota(seratusRibu(pelangganId: rina));
      expect(await toko.banyak('nota'), 1);
    });

    test('yang tidak benar ditolak tanpa menyimpan apa pun', () async {
      final rina = await toko.pelanggan('Bu Rina');
      final qris = await toko.caraBayar(JenisBayar.qris);
      await SimpananCaraBayar(data)
          .ubah(toko.tempat, toko.pemilik, qris.id, aktif: true, mdrPersen: 70);
      final awal = await toko.potretData();
      for (final (bayar, kasbon, pelanggan, pesan) in [
        ([(JenisBayar.tunai, 99999)], false, null, MasalahBayar.kurang.pesan),
        (
          [(JenisBayar.transfer, 100001)],
          false,
          null,
          MasalahBayar.melebihiTotal.pesan,
        ),
        (
          [(JenisBayar.tunai, 50000), (JenisBayar.tunai, 50000)],
          false,
          null,
          'Pilih dua cara bayar yang berbeda.',
        ),
        (
          <(JenisBayar, int)>[],
          true,
          null,
          'Pilih pelanggan yang berhutang dulu.',
        ),
        (
          [(JenisBayar.tunai, 100000)],
          true,
          rina,
          MasalahBayar.uangMukaHarusKurang.pesan,
        ),
        (
          [(JenisBayar.qris, 1000)],
          true,
          rina,
          MasalahBayar.kasbonTanpaMdr.pesan,
        ),
      ]) {
        await expectLater(
          toko.jualNota(
            seratusRibu(pelangganId: pelanggan),
            bayar: bayar,
            kasbon: kasbon,
          ),
          ditolak(pesan),
        );
      }
      for (final hari in [0, 1000]) {
        await expectLater(
          toko.jualNota(
            seratusRibu(pelangganId: rina),
            bayar: [],
            kasbon: true,
            tempoHari: hari,
          ),
          ditolak('Jatuh temponya antara 1 dan 999 hari.'),
        );
      }
      await expectLater(
        toko.jualNota(toko.isiKeranjang([])),
        ditolak('Keranjangnya masih kosong.'),
      );
      await expectLater(
        toko.jualNota(seratusRibu(), total: 90000),
        throwsA(isA<TidakBisaDisimpan>()),
      );
      expect(await toko.potretData(), awal);
    });

    test('nota bertotal nol tidak punya baris bayar', () async {
      final shift = await toko.bukaShift(toko.pemilik.stafId);
      final n = await toko.jualNota(
        toko.isiKeranjang([toko.baris(id)], diskonPersen: 10000),
      );
      expect((n.nota.total, n.bayar.length, n.kembalian), (0, 0, 0));
      expect((n.nota.untung, n.nota.shiftId), (-700, shift.id));
      expect(await toko.banyak('shift_kas'), 0);
      expect(await stok(id), 199000);
      await periksaNota(n);
    });
  });

  group('stok dan modal', () {
    for (final (metode, modal) in [
      (MetodeToko.rataRata, 2250),
      (MetodeToko.lamaDulu, 2000),
      (MetodeToko.baruDulu, 2500),
      (MetodeToko.hargaTerakhir, 3000),
    ]) {
      test('metode ${metode.nama}', () async {
        final id = await toko.barangBaru('Teh', hargaBeli: 100, stok: 10000);
        await toko.datang(id, 10000, 200);
        await toko.pakaiMetode(metode);
        final n = await toko.jualNota(
          toko.isiKeranjang([
            toko.baris(id, jumlah: 5000),
            toko.baris(id, jumlah: 10000),
          ]),
        );
        expect(
          n.baris.fold(0, (a, b) => a + b.baris.modal!),
          modal,
          reason: 'modal 15 barang',
        );
        expect(n.nota.untung, 15000 - modal);
        expect(await stok(id), 5000);
        await periksaNota(n);
      });
    }

    test('stok minus tetap terjual dengan harga beli barang', () async {
      final id = await toko.barangBaru('Kopi', hargaBeli: 500, stok: 2000);
      final n = await toko.jualNota(
        toko.isiKeranjang([toko.baris(id, jumlah: 5000)]),
      );
      expect(await stok(id), -3000);
      final modal = n.baris.single.modal;
      expect(modal.last.lapisanId, isNull);
      expect(modal.last.jumlah, 3000);
      expect(n.baris.single.baris.modal, 2500);
      await periksaNota(n);
      await toko.datang(id, 10000, 600);
      expect(await stok(id), 7000);
      expect(await toko.stokCocok(), isTrue);
    });

    test('nominal, ketik harga saja, jasa, dan satuan berisi', () async {
      final gula = await toko.barangBaru(
        'Gula',
        hargaBeli: 12000,
        hargaJual: 15000,
        stok: 5000,
      );
      final jasa = await toko.barangBaru(
        'Fotokopi',
        hargaBeli: 150,
        hargaJual: 500,
        dihitung: false,
      );
      final teh = await toko.barangBaru('Teh', hargaBeli: 100, stok: 50000);
      final n = await toko.jualNota(
        toko.isiKeranjang([
          toko.baris(gula, harga: 15000, jumlah: 667, nominal: 10000),
          toko.baris(null, harga: 7000, nama: 'Barang lain'),
          toko.baris(jasa, harga: 500, jumlah: 4000),
          toko.baris(teh, harga: 9000, jumlah: 2000, isi: 10),
        ], diskonRupiah: 3700),
      );
      final [b1, b2, b3, b4] = n.baris;
      expect((b1.baris.jumlah, b1.baris.subtotal), (667, 10000));
      expect(b1.baris.modal, 8004);
      expect(await stok(gula), 4333);
      expect(
        (b2.baris.modal, b2.modal.length, b2.baris.stokDihitung),
        (null, 0, false),
      );
      expect((b3.baris.modal, b3.baris.stokDihitung), (600, false));
      expect(b4.baris.modal, 2000);
      expect(await stok(teh), 30000);
      // Diskon 3.700 dari 37.000: hanya 3.000 milik barang bermodal.
      expect(n.nota.untung, 1996 + 1400 + 16000 - 3000);
      await periksaNota(n);
    });

    test('barang yang sudah dihapus tetap bisa dijual', () async {
      final id = await toko.barangBaru('Sabun', stok: 3000);
      await toko.dataBarang.hapus(toko.tempat, toko.pemilik, id);
      await periksaNota(
        await toko.jualNota(toko.isiKeranjang([toko.baris(id)])),
      );
    });
  });

  group('satu transaksi', () {
    late Pelaku kasir;
    late IsiKeranjang isi;

    /// Menyentuh semua tabel, termasuk kasbon, laci, dan persetujuan.
    setUp(() async {
      final id = await toko.barangBaru('Gula', hargaBeli: 700, stok: 5000);
      kasir = Pelaku(
        (await toko.staf(Peran.kasir)).stafId,
        disetujuiOleh: toko.pemilik.stafId,
      );
      await toko.bukaShift(kasir.stafId);
      isi = toko.isiKeranjang(
        [toko.baris(id, jumlah: 2000)],
        diskonPersen: 5000,
        pelangganId: await toko.pelanggan('Bu Rina'),
        biaya: [('Bungkus', 500)],
      );
      await SimpananKeranjang(data).simpan(isi);
    });

    Future<NotaLengkap> jual({String? id, SekalianNota? sekalian}) =>
        toko.jualNota(
          isi,
          id: id,
          pelaku: kasir,
          bayar: [(JenisBayar.tunai, 500)],
          kasbon: true,
          sekalian: sekalian,
        );

    test('berhasil menulis semuanya dan mengosongkan keranjang', () async {
      final n = await jual();
      expect(await SimpananKeranjang(data).ambil(toko.tempat), isNull);
      expect(n.penyetuju, isNotNull);
      final kas = await data.select(data.tabelShiftKas).getSingle();
      expect(
        (kas.jenis, kas.jumlah, kas.saldo, kas.notaId),
        (JenisKas.penjualan, 500, 500, n.nota.id),
      );
      expect((await toko.tindakan()).last, 'nota_disetujui');
      await periksaNota(n);
    });

    for (final (tabel, kejadian) in [
      ('nota_baris', 'INSERT'),
      ('nota_modal', 'INSERT'),
      ('nota_bayar', 'INSERT'),
      ('nota_biaya', 'INSERT'),
      ('nota', 'INSERT'),
      ('stok_riwayat', 'INSERT'),
      ('stok', 'UPDATE'),
      ('stok_lapisan', 'UPDATE'),
      ('kasbon_catatan', 'INSERT'),
      ('shift_kas', 'INSERT'),
      ('aktivitas', 'INSERT'),
      ('keranjang', 'DELETE'),
    ]) {
      test('gagal di $tabel membatalkan semuanya, lalu bisa diulang', () async {
        final awal = await toko.potretData();
        await data.customStatement(
          'CREATE TRIGGER gagal_uji BEFORE $kejadian ON $tabel '
          "BEGIN SELECT RAISE(ABORT, 'gagal uji'); END",
        );
        final id = idBaru();
        await expectLater(jual(id: id), ditolakTabel('gagal uji'));
        expect(await toko.potretData(), awal);

        await data.customStatement('DROP TRIGGER gagal_uji');
        await periksaNota(await jual(id: id));
        expect(await toko.banyak('nota'), 1);
      });
    }

    test('gagal di pekerjaan yang ikut membatalkan semuanya', () async {
      final awal = await toko.potretData();
      await expectLater(
        jual(sekalian: (_) => throw const TidakBisaDisimpan('Pesanan hilang.')),
        ditolak('Pesanan hilang.'),
      );
      expect(await toko.potretData(), awal);
    });

    test('ID yang sama hanya membuat satu nota', () async {
      final id = idBaru();
      final hasil = await Future.wait([jual(id: id), jual(id: id)]);
      expect(hasil.first.nota, hasil.last.nota);
      expect(await toko.banyak('nota'), 1);
      expect(await toko.banyak('shift_kas'), 1);
      expect(await toko.banyak('kasbon_catatan'), 1);
      expect(await toko.stokCocok(), isTrue);
    });

    test('aplikasi mati sebelum selesai: keranjang utuh, tanpa nota', () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final folder = await Directory.systemTemp.createTemp('kasirio_uji_');
      addTearDown(() => hapusFolder(folder));
      final file = File('${folder.path}/kasirio.db');
      await data.customStatement("VACUUM INTO '${file.path}'");

      // Koneksi pertama menulis notanya, tetapi belum sempat selesai saat
      // datanya disalin seperti perangkat yang tiba-tiba mati.
      final salinan = File('${folder.path}/mati.db');
      final hidup = dataUji(bukaFile(file));
      final tokoHidup = await TokoUji.dariData(hidup);
      await tokoHidup.jualNota(
        isi,
        pelaku: kasir,
        bayar: [(JenisBayar.tunai, 500)],
        kasbon: true,
        sekalian: (_) async {
          expect(await tokoHidup.banyak('nota'), 1);
          for (final akhiran in ['', '-wal']) {
            final asal = File('${file.path}$akhiran');
            if (asal.existsSync()) await asal.copy('${salinan.path}$akhiran');
          }
        },
      );
      final lagi = dataUji(bukaFile(salinan));
      final tokoLagi = await TokoUji.dariData(lagi);
      expect(await tokoLagi.banyak('nota'), 0);
      expect(await tokoLagi.banyak('nota_baris'), 0);
      expect(await tokoLagi.stokCocok(), isTrue);
      final keranjang = await SimpananKeranjang(lagi).ambil(toko.tempat);
      expect(keranjang?.baris, isi.baris);
      await lagi.close();
      await hidup.close();
    });
  });

  group('izin', () {
    late IsiKeranjang biasa;
    late IsiKeranjang diskonBesar;
    late IsiKeranjang rugi;
    setUp(() async {
      final id = await toko.barangBaru('Gula', hargaBeli: 950, stok: 90000);
      biasa = toko.isiKeranjang([toko.baris(id)]);
      diskonBesar = toko.isiKeranjang([
        toko.baris(null, harga: 10000),
      ], diskonPersen: 1100);
      rugi = toko.isiKeranjang([toko.baris(id)], diskonPersen: 600);
    });

    for (final peran in Peran.values.where((p) => p != Peran.pemilik)) {
      test('${peran.nama} berjualan', () async {
        final staf = await toko.staf(peran);
        final jual = toko.jualNota(biasa, pelaku: staf);
        if (peran == Peran.adminStok) {
          await expectLater(jual, ditolak('Anda belum punya izin berjualan.'));
          expect(await toko.banyak('nota'), 0);
          return;
        }
        expect((await jual).nota.stafId, staf.stafId);
        for (final isi in [diskonBesar, rugi]) {
          await expectLater(
            toko.jualNota(isi, pelaku: staf),
            throwsA(
              isA<TidakBisaDisimpan>().having(
                (e) => e.pesan,
                'pesan',
                contains('PIN pemilik'),
              ),
            ),
          );
          final n = await toko.jualNota(
            isi,
            pelaku: Pelaku(staf.stafId, disetujuiOleh: toko.pemilik.stafId),
          );
          expect(n.nota.disetujuiOleh, toko.pemilik.stafId);
        }
        final lain = await toko.staf(Peran.pengelola);
        await expectLater(
          toko.jualNota(
            rugi,
            pelaku: Pelaku(staf.stafId, disetujuiOleh: lain.stafId),
          ),
          throwsA(isA<TidakBisaDisimpan>()),
        );
      });
    }

    test('pemilik tidak butuh persetujuan', () async {
      for (final isi in [biasa, diskonBesar, rugi]) {
        await periksaNota(await toko.jualNota(isi));
      }
      expect(await toko.tindakan(), isNot(contains('nota_disetujui')));
    });
  });

  test('pembaca tidak menemukan nota yang tidak ada', () async {
    expect(await PembacaNota(data).ambil(toko.tempat, idBaru()), isNull);
  });
}

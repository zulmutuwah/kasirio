import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/simpanan/simpanan_barang.dart';
import 'package:kasir/data/tabel/cadangan.dart';
import 'package:kasir/data/tabel/nota.dart';
import 'package:kasir/data/tabel/pembayaran.dart';
import 'package:kasir/data/tabel/pesanan.dart';
import 'package:kasir/data/tabel/printer.dart';
import 'package:kasir/data/tabel/shift.dart';
import 'package:kasir/data/tabel/stok.dart';
import 'package:kasir/data/tabel/umum.dart';

import 'alat_data.dart';
import 'alat_jualan.dart';

void main() {
  late TokoUji toko;
  late DataKasirio data;

  setUp(() async {
    toko = await TokoUji.buat();
    data = toko.data;
  });

  Future<int> jumlahBaris(String tabel) async =>
      (await data.customSelect('SELECT count(*) n FROM $tabel').getSingle())
          .read<int>('n');

  Future<String> pelanggan() async {
    final id = idBaru();
    final waktu = data.sekarang();
    await data
        .into(data.tabelPelanggan)
        .insert(
          TabelPelangganCompanion.insert(
            id: id,
            usahaId: toko.tempat.usahaId,
            nama: 'Pelanggan uji',
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
        );
    return id;
  }

  Future<void> kasbon(
    String pelangganId,
    int jumlah, {
    String? notaId,
    String? jatuhTempo,
  }) => data
      .into(data.tabelKasbonCatatan)
      .insert(
        TabelKasbonCatatanCompanion.insert(
          id: idBaru(),
          usahaId: toko.tempat.usahaId,
          tokoId: toko.tempat.tokoId,
          perangkatId: toko.tempat.perangkatId,
          stafId: toko.pemilik.stafId,
          pelangganId: pelangganId,
          jumlah: jumlah,
          notaId: Value(notaId),
          jatuhTempo: Value(jatuhTempo),
          dibuatPada: data.sekarang(),
        ),
      );

  Future<String> laci(String nama) async {
    final id = idBaru();
    final waktu = data.sekarang();
    await data
        .into(data.tabelLaci)
        .insert(
          TabelLaciCompanion.insert(
            id: id,
            usahaId: toko.tempat.usahaId,
            tokoId: toko.tempat.tokoId,
            nama: nama,
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
        );
    return id;
  }

  Future<String> shift(String laciId, [String? stafId]) async {
    final id = idBaru();
    final waktu = data.sekarang();
    await data
        .into(data.tabelShift)
        .insert(
          TabelShiftCompanion.insert(
            id: id,
            usahaId: toko.tempat.usahaId,
            tokoId: toko.tempat.tokoId,
            perangkatId: toko.tempat.perangkatId,
            laciId: laciId,
            stafId: stafId ?? toko.pemilik.stafId,
            dibukaPada: waktu,
            uangAwal: 200000,
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
        );
    return id;
  }

  Future<void> kas(String shiftId, JenisKas jenis, int jumlah, int saldo) =>
      data
          .into(data.tabelShiftKas)
          .insert(
            TabelShiftKasCompanion.insert(
              id: idBaru(),
              usahaId: toko.tempat.usahaId,
              tokoId: toko.tempat.tokoId,
              shiftId: shiftId,
              stafId: toko.pemilik.stafId,
              jenis: jenis,
              jumlah: jumlah,
              saldo: saldo,
              dibuatPada: data.sekarang(),
            ),
          );

  Future<void> cetak(String notaId, HasilCetak hasil, [SebabGagalCetak? s]) =>
      data
          .into(data.tabelCetakStruk)
          .insert(
            TabelCetakStrukCompanion.insert(
              id: idBaru(),
              usahaId: toko.tempat.usahaId,
              tokoId: toko.tempat.tokoId,
              perangkatId: toko.tempat.perangkatId,
              stafId: toko.pemilik.stafId,
              notaId: notaId,
              hasil: hasil,
              sebab: Value(s),
              dibuatPada: data.sekarang(),
            ),
          );

  test('semua catatan menolak diubah, dihapus, dan ditimpa', () async {
    final barang = await toko.barang('Gula');
    await toko.stok(barang, 5000);
    final nota = await toko.nota(baris: [BarisUji(barangId: barang)], biaya: 1);
    await kasbon(await pelanggan(), 1000, notaId: nota);
    await kas(await shift(await laci('Laci utama')), JenisKas.uangAwal, 1, 1);
    await cetak(nota, HasilCetak.terkirim);
    await data
        .into(data.tabelCadanganCatatan)
        .insert(
          TabelCadanganCatatanCompanion.insert(
            id: idBaru(),
            usahaId: toko.tempat.usahaId,
            tokoId: toko.tempat.tokoId,
            perangkatId: toko.tempat.perangkatId,
            jenis: JenisCadangan.disimpan,
            namaFile: 'uji.kasirio',
            ukuranByte: 1,
            dibuatPada: data.sekarang(),
          ),
        );

    const catatan = [
      'aktivitas',
      'stok_riwayat',
      'nota',
      'nota_baris',
      'nota_modal',
      'nota_bayar',
      'nota_biaya',
      'kasbon_catatan',
      'shift_kas',
      'cetak_struk',
      'cadangan_catatan',
    ];
    for (final tabel in catatan) {
      expect(await jumlahBaris(tabel), greaterThan(0), reason: tabel);
      await expectLater(
        data.customStatement('UPDATE $tabel SET dibuat_pada = 0'),
        ditolakTabel('$tabel tidak boleh diubah'),
      );
      await expectLater(
        data.customStatement('DELETE FROM $tabel'),
        ditolakTabel('$tabel tidak boleh dihapus'),
      );
    }
    final aktivitas = await data.select(data.tabelAktivitas).getSingle();
    await expectLater(
      data
          .into(data.tabelAktivitas)
          .insert(aktivitas, mode: InsertMode.insertOrReplace),
      ditolakTabel('aktivitas tidak boleh dihapus'),
    );
  });

  group('stok', () {
    test('sama dengan jumlah riwayatnya, termasuk saat minus', () async {
      final gula = await toko.barang('Gula', kode: 'GL-1');
      final kopi = await toko.barang('Kopi', kode: 'KP-1');
      await toko.stok(gula, 22500);
      await toko.stok(gula, -500, AlasanStok.rusak);
      await toko.stok(kopi, 1000);
      await toko.stok(kopi, -3000, AlasanStok.terjual);

      final barang = SimpananBarang(data);
      expect((await barang.denganKode(toko.tempat, 'gl-1'))!.stok, 22000);
      expect((await barang.denganKode(toko.tempat, 'KP-1'))!.stok, -2000);

      final beda = await data.customSelect('''
        SELECT s.barang_id FROM stok s WHERE s.jumlah <> (
          SELECT sum(r.jumlah) FROM stok_riwayat r
          WHERE r.barang_id = s.barang_id AND r.toko_id = s.toko_id
        )''').get();
      expect(beda, isEmpty);
    });

    test('riwayat yang batal disimpan tidak mengubah stok', () async {
      final gula = await toko.barang('Gula');
      await toko.stok(gula, 1000);
      await expectLater(
        data.transaction(() async {
          await toko.stok(gula, 5000);
          throw StateError('batal');
        }),
        throwsStateError,
      );
      expect((await data.select(data.tabelStok).getSingle()).jumlah, 1000);
    });

    test('layar yang memantau stok ikut berubah', () async {
      final gula = await toko.barang('Gula');
      final jumlah = data
          .select(data.tabelStok)
          .watch()
          .map((s) => s.map((x) => x.jumlah).toList());
      final tunggu = expectLater(
        jumlah,
        emitsInOrder([
          <int>[],
          [1000],
        ]),
      );
      await pumpEventQueue();
      await toko.stok(gula, 1000);
      await tunggu;
    });

    test('sisa lapisan tidak bisa minus atau melebihi jumlah awal', () async {
      final gula = await toko.barang('Gula');
      final riwayat = await toko.stok(gula, 3000);
      final waktu = data.sekarang();
      await data
          .into(data.tabelStokLapisan)
          .insert(
            TabelStokLapisanCompanion.insert(
              id: idBaru(),
              usahaId: toko.tempat.usahaId,
              tokoId: toko.tempat.tokoId,
              barangId: gula,
              riwayatId: riwayat,
              masukPada: waktu,
              jumlahAwal: 3000,
              sisa: 3000,
              hargaBeli: 100,
              nilaiSisa: 300,
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
      Future<void> ubah(int sisa, int nilai) => data
          .update(data.tabelStokLapisan)
          .write(
            TabelStokLapisanCompanion(
              sisa: Value(sisa),
              nilaiSisa: Value(nilai),
            ),
          );
      await ubah(1000, 100);
      await ubah(0, 0);
      await expectLater(ubah(-1, 0), ditolakTabel('CHECK'));
      await expectLater(ubah(3001, 300), ditolakTabel('CHECK'));
      // Barang habis tidak boleh menyisakan modal.
      await expectLater(ubah(0, 1), ditolakTabel('CHECK'));
    });
  });

  group('nota', () {
    test('jumlah bayar harus sama dengan total', () async {
      const baris = [BarisUji(subtotal: 100000)];
      await toko.nota(
        baris: baris,
        bayar: [(JenisBayar.tunai, 40000), (JenisBayar.qris, 60000)],
      );
      await toko.nota(
        baris: baris,
        bayar: [(JenisBayar.tunai, 40000), (JenisBayar.kasbon, 60000)],
      );
      for (final kurang in [
        [(JenisBayar.tunai, 99999)],
        [(JenisBayar.tunai, 100000), (JenisBayar.qris, 1)],
        <(JenisBayar, int)>[],
      ]) {
        await expectLater(
          toko.nota(baris: baris, bayar: kurang),
          ditolakTabel('jumlah bayar tidak sama'),
        );
      }
    });

    test('yang ditolak tidak meninggalkan apa pun', () async {
      await expectLater(
        toko.nota(baris: const [BarisUji()], bayar: const []),
        ditolakTabel('jumlah bayar tidak sama'),
      );
      expect(await jumlahBaris('nota'), 0);
      expect(await jumlahBaris('nota_baris'), 0);
      // Nota berikutnya tetap bisa disimpan.
      await toko.nota(baris: const [BarisUji()]);
      expect(await jumlahBaris('nota'), 1);
    });

    test('bagian total harus cocok dengan rinciannya', () async {
      const baris = [BarisUji()];
      await toko.nota(baris: baris, biaya: 2000);
      await expectLater(
        toko.nota(baris: baris, subtotal: 9000),
        ditolakTabel('subtotal nota tidak sama'),
      );
      await expectLater(
        toko.nota(baris: baris, biaya: 2000, biayaLain: 1000),
        ditolakTabel('biaya nota tidak sama'),
      );
      await expectLater(
        toko.nota(baris: baris, mdr: 70),
        ditolakTabel('mdr nota tidak sama'),
      );
    });

    test('jumlah modal sama dengan jumlah barang', () async {
      final gula = await toko.barang('Gula');
      // 2 satuan berisi 12, diambil dari dua lapisan.
      BarisUji dus(int kedua) => BarisUji(
        barangId: gula,
        jumlah: 2000,
        isi: 12,
        modal: [(20000, 100), (kedua, 30)],
      );
      await toko.nota(baris: [dus(4000)]);
      await expectLater(
        toko.nota(baris: [dus(3999)]),
        ditolakTabel('modal nota tidak sama'),
      );
      // "Ketik harga saja" tidak punya stok, jadi tidak punya modal.
      await toko.nota(baris: const [BarisUji()]);
    });

    test('rincian tidak bisa ditambah setelah nota selesai', () async {
      final gula = await toko.barang('Gula');
      final nota = await toko.nota(baris: [BarisUji(barangId: gula)]);
      final baris = await data.select(data.tabelNotaBaris).getSingle();
      final selesai = ditolakTabel('nota sudah selesai');
      await expectLater(
        data
            .into(data.tabelNotaBaris)
            .insert(baris.copyWith(id: idBaru(), urutan: 9)),
        selesai,
      );
      await expectLater(
        toko.rincianBayar(nota, 9, JenisBayar.tunai, 1),
        selesai,
      );
      await expectLater(toko.rincianBiaya(nota, 1), selesai);
      await expectLater(toko.modal(baris.id, 9, 1, 1), selesai);
    });

    test('rincian tanpa nota ditolak', () async {
      await expectLater(
        data.transaction(() => toko.rincianBiaya(idBaru(), 1000)),
        ditolakTabel('FOREIGN KEY'),
      );
      expect(await jumlahBaris('nota_biaya'), 0);
      await toko.nota(baris: const [BarisUji()]);
    });

    test('semua retur tidak melebihi total nota', () async {
      final asal = await toko.nota(baris: const [BarisUji()]);
      Future<String> retur(int nilai, [JenisNota jenis = JenisNota.retur]) =>
          toko.nota(
            jenis: jenis,
            asal: asal,
            baris: [BarisUji(jumlah: -1000, subtotal: -nilai)],
          );
      await retur(6000);
      await expectLater(retur(4001), ditolakTabel('retur melebihi'));
      final kedua = await retur(4000);
      await expectLater(
        retur(1, JenisNota.batal),
        ditolakTabel('retur melebihi'),
      );
      // Nota baru untuk tukar barang bukan retur, jadi tidak dibatasi.
      await toko.nota(asal: kedua, baris: const [BarisUji()]);

      final omzet = await data
          .customSelect('SELECT sum(total) n FROM nota')
          .getSingle();
      expect(omzet.read<int>('n'), 10000);
    });

    test('MDR yang kembali boleh berbeda dari cara uangnya kembali', () async {
      final asal = await toko.nota(baris: const [BarisUji()]);
      await toko.nota(
        jenis: JenisNota.retur,
        asal: asal,
        baris: const [BarisUji(jumlah: -1000, subtotal: -10000)],
        mdr: -70,
      );
    });

    test('retur wajib menunjuk nota asal dan bernilai minus', () async {
      await expectLater(
        toko.nota(
          jenis: JenisNota.retur,
          baris: const [BarisUji(jumlah: -1000, subtotal: -10000)],
        ),
        ditolakTabel('CHECK'),
      );
      final asal = await toko.nota(baris: const [BarisUji()]);
      await expectLater(
        toko.nota(
          jenis: JenisNota.retur,
          asal: asal,
          baris: const [BarisUji()],
        ),
        ditolakTabel('CHECK'),
      );
    });

    test('nomor nota tidak bisa kembar', () async {
      await toko.nota(baris: const [BarisUji()]);
      final nota = await data.select(data.tabelNota).getSingle();
      await expectLater(
        data.transaction(() async {
          final id = idBaru();
          await toko.rincianBayar(id, 0, JenisBayar.tunai, 10000);
          await data
              .into(data.tabelNota)
              .insert(nota.copyWith(id: id, subtotal: 10000));
        }),
        ditolakTabel('UNIQUE'),
      );
    });
  });

  group('pesanan dengan jual menurut nominal', () {
    late String pesananId;

    setUp(() async {
      pesananId = idBaru();
      final waktu = data.sekarang();
      await data
          .into(data.tabelPesananTertahan)
          .insert(
            TabelPesananTertahanCompanion.insert(
              id: pesananId,
              usahaId: toko.tempat.usahaId,
              tokoId: toko.tempat.tokoId,
              perangkatId: toko.tempat.perangkatId,
              stafId: toko.pemilik.stafId,
              jenis: JenisPesanan.umum,
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
    });

    Future<void> simpan({
      required int jumlah,
      int? nominal,
      int? diskonPersen,
      int? diskonRupiah,
    }) async {
      final waktu = data.sekarang();
      await data
          .into(data.tabelPesananBaris)
          .insert(
            TabelPesananBarisCompanion.insert(
              id: idBaru(),
              usahaId: toko.tempat.usahaId,
              tokoId: toko.tempat.tokoId,
              pesananId: pesananId,
              urutan: 0,
              nama: 'Barang uji',
              jumlah: jumlah,
              harga: 15000,
              nominal: Value(nominal),
              diskonPersen: Value(diskonPersen),
              diskonRupiah: Value(diskonRupiah),
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
    }

    test('yang ditagih tetap sama setelah dibuka lagi', () async {
      final awal = hitungBarisNominal(harga: 15000, nominal: 10000);
      await simpan(jumlah: awal.jumlah.perseribu, nominal: 10000);

      final baris = await data.select(data.tabelPesananBaris).getSingle();
      expect(baris.jumlah, 667);
      expect(baris.nominal, 10000);
      final lagi = hitungBarisNominal(
        harga: baris.harga,
        nominal: baris.nominal!,
      );
      expect(lagi.subtotal, 10000);
      expect(lagi.jumlah.perseribu, baris.jumlah);
    });

    test('nominal harus lebih dari nol dan tanpa diskon baris', () async {
      for (final salah in [0, -1]) {
        await expectLater(
          simpan(jumlah: 667, nominal: salah),
          ditolakTabel('CHECK constraint failed'),
        );
      }
      await expectLater(
        simpan(jumlah: 667, nominal: 10000, diskonPersen: 1000),
        ditolakTabel('CHECK constraint failed'),
      );
      await expectLater(
        simpan(jumlah: 667, nominal: 10000, diskonRupiah: 500),
        ditolakTabel('CHECK constraint failed'),
      );
      expect(await jumlahBaris('pesanan_baris'), 0);

      await simpan(jumlah: 1000, diskonPersen: 1000);
      expect(await jumlahBaris('pesanan_baris'), 1);
    });
  });

  test('sisa kasbon adalah jumlah catatannya', () async {
    final budi = await pelanggan();
    await kasbon(budi, 50000, jatuhTempo: '2027-01-31');
    await kasbon(budi, -20000);
    final sisa = data.tabelKasbonCatatan.jumlah.sum();
    final hasil =
        await (data.selectOnly(data.tabelKasbonCatatan)
              ..addColumns([sisa])
              ..where(data.tabelKasbonCatatan.pelangganId.equals(budi)))
            .getSingle();
    expect(hasil.read(sisa), 30000);
    for (final salah in ['31-01-2027', '2027-02-30']) {
      await expectLater(
        kasbon(budi, 1, jatuhTempo: salah),
        ditolakTabel('CHECK'),
        reason: salah,
      );
    }
  });

  group('shift', () {
    test('saldo laci sama dengan jumlah catatannya', () async {
      final s = await shift(await laci('Laci utama'));
      await kas(s, JenisKas.uangAwal, 200000, 200000);
      await kas(s, JenisKas.penjualan, 50000, 250000);
      await kas(s, JenisKas.kasKeluar, -30000, 220000);
      await expectLater(
        kas(s, JenisKas.kasMasuk, 1000, 1000),
        ditolakTabel('saldo laci tidak sama'),
      );
    });

    test('satu laci dan satu staf hanya punya satu yang berjalan', () async {
      final utama = await laci('Laci utama');
      final kedua = await laci('Laci 2');
      final pertama = await shift(utama);
      await expectLater(shift(utama), ditolakTabel('UNIQUE'));
      await expectLater(shift(kedua), ditolakTabel('UNIQUE'));

      Future<void> tutup(TabelShiftCompanion isi) => (data.update(
        data.tabelShift,
      )..where((t) => t.id.equals(pertama))).write(isi);
      final waktu = Value(data.sekarang());
      await expectLater(
        tutup(TabelShiftCompanion(ditutupPada: waktu)),
        ditolakTabel('CHECK'),
      );
      await expectLater(
        tutup(
          TabelShiftCompanion(
            ditutupPada: waktu,
            seharusnya: const Value(200000),
            terhitung: const Value(100000),
            ditinggal: const Value(100001),
          ),
        ),
        ditolakTabel('CHECK'),
      );
      await tutup(
        TabelShiftCompanion(
          ditutupPada: waktu,
          seharusnya: const Value(200000),
          terhitung: const Value(199000),
          ditinggal: const Value(100000),
        ),
      );
      await shift(utama);
    });
  });

  test('struk gagal wajib punya sebab', () async {
    final nota = await toko.nota(baris: const [BarisUji()]);
    await cetak(nota, HasilCetak.gagal, SebabGagalCetak.kertasHabis);
    await cetak(nota, HasilCetak.terkirim);
    await expectLater(cetak(nota, HasilCetak.gagal), ditolakTabel('CHECK'));
  });

  test('pajak bawaan paling banyak satu per toko', () async {
    Future<void> pajak(String nama) {
      final waktu = data.sekarang();
      return data
          .into(data.tabelPajak)
          .insert(
            TabelPajakCompanion.insert(
              id: idBaru(),
              usahaId: toko.tempat.usahaId,
              tokoId: toko.tempat.tokoId,
              nama: nama,
              persen: 1100,
              bawaan: const Value(true),
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
    }

    await pajak('PPN');
    await expectLater(pajak('Pajak restoran'), ditolakTabel('UNIQUE'));
  });
}

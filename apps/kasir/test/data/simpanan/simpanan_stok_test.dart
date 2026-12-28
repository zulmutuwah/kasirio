import 'dart:math';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/metode_modal.dart';
import 'package:kasir/data/simpanan/simpanan_pin.dart';
import 'package:kasir/data/tabel/nota.dart';
import 'package:kasir/data/tabel/staf.dart';
import 'package:kasir/data/tabel/stok.dart';
import 'package:kasir/data/tabel/umum.dart';

import '../alat_barang.dart';
import '../alat_data.dart';
import '../alat_jualan.dart' show JualanUji;

void main() {
  late TokoUji toko;
  setUp(() async => toko = await TokoUji.buat());

  for (final metode in MetodeToko.values) {
    test('sisa lapisan = stok, dan terjual + sisa = nilai beli, '
        '${metode.nama}', () async {
      await toko.pakaiMetode(metode);
      final acak = Random(3);
      // Harga terakhir memang menilai ulang semua stok saat harganya
      // berubah, jadi diuji dengan satu harga.
      final tetap = metode == MetodeToko.hargaTerakhir;
      final id = await toko.barangBaru('Gula', hargaBeli: 777);
      var beli = 0;
      var terjual = 0;
      var stok = 0;
      for (var i = 0; i < 60; i++) {
        if (stok == 0 || acak.nextBool()) {
          final jumlah = tetap
              ? (1 + acak.nextInt(9)) * 1000
              : 1 + acak.nextInt(9000);
          final harga = tetap ? 777 : 1 + acak.nextInt(9000);
          await toko.datang(id, jumlah, harga);
          stok += jumlah;
          beli += Jumlah(jumlah).kali(harga);
        } else {
          final jumlah = 1 + acak.nextInt(stok);
          terjual += (await toko.jual(id, jumlah)).nilai;
          stok -= jumlah;
        }
        final rincian = await toko.rincian(id);
        expect(rincian.stok, stok);
        expect(terjual + rincian.nilai, beli);
        expect(await toko.stokCocok(), isTrue);
      }
    });
  }

  test('ganti metode tidak mengubah lapisan dan nota lama', () async {
    final id = await toko.barangBaru('Gula', hargaBeli: 0);
    await toko.datang(id, 10000, 100);
    await toko.datang(id, 10000, 200);
    final lama = await toko.jual(id, 5000);
    expect(lama.nilai, 750);
    final sebelum = await toko.lapisan(id);
    final bukti = await toko.bukti();
    await toko.stokToko.gantiMetode(
      toko.tempat,
      toko.pemilik,
      bukti,
      MetodeToko.baruDulu,
    );
    expect(await toko.lapisan(id), sebelum);
    expect(sebelum, [(10000, 5000, 100, 750), (10000, 10000, 200, 1500)]);

    // Baru berlaku untuk penjualan berikutnya: diambil dari yang terbaru.
    await toko.jual(id, 4000);
    expect(await toko.lapisan(id), [
      (10000, 5000, 100, 750),
      (10000, 6000, 200, 900),
    ]);
    expect(await toko.tindakan(), contains('pengaturan_diubah'));
  });

  test('stok minus ditutup dulu saat barang datang', () async {
    final id = await toko.barangBaru('Gula', stok: 2000);
    final jual = await toko.jual(id, 5000);
    expect(
      [for (final m in jual.modal) (m.lapisanId == null, m.nilai)],
      [(false, 200), (true, 300)],
    );
    expect((await toko.rincian(id)).stok, -3000);
    expect((await toko.rincian(id)).nilai, 0);

    await toko.datang(id, 2000, 150);
    expect((await toko.rincian(id)).stok, -1000);
    await toko.datang(id, 10000, 160);
    final rincian = await toko.rincian(id);
    expect((rincian.stok, rincian.nilai), (9000, 1440));
    expect(await toko.lapisan(id), [
      (2000, 0, 100, 0),
      (2000, 0, 150, 0),
      (10000, 9000, 160, 1440),
    ]);
    expect(await toko.stokCocok(), isTrue);
  });

  test('disimpan bersama nota di satu transaksi, lalu retur', () async {
    await toko.pakaiMetode(MetodeToko.lamaDulu);
    final id = await toko.barangBaru('Gula');
    await toko.datang(id, 2000, 100);
    await toko.datang(id, 3000, 200);
    final data = toko.data;

    Future<List<BagianModal>> simpanNota({bool gagal = false}) =>
        data.transaction(
          () => toko.stokToko.ubah(toko.tempat, toko.pemilik, (stok) async {
            final barisId = idBaru();
            final keluar = await stok.keluar(
              id,
              Jumlah(4000),
              alasan: AlasanStok.terjual,
              notaBarisId: barisId,
            );
            final notaId = idBaru();
            await data
                .into(data.tabelNotaBaris)
                .insert(
                  TabelNotaBarisCompanion.insert(
                    id: barisId,
                    usahaId: toko.tempat.usahaId,
                    tokoId: toko.tempat.tokoId,
                    notaId: notaId,
                    urutan: 0,
                    barangId: Value(id),
                    nama: 'Gula',
                    stokDihitung: true,
                    jumlah: 4000,
                    harga: 1000,
                    subtotal: 4000,
                    modal: Value(keluar.nilai),
                    dibuatPada: data.sekarang(),
                  ),
                );
            for (final (i, m) in keluar.modal.indexed) {
              await data
                  .into(data.tabelNotaModal)
                  .insert(
                    TabelNotaModalCompanion.insert(
                      id: idBaru(),
                      usahaId: toko.tempat.usahaId,
                      tokoId: toko.tempat.tokoId,
                      notaBarisId: barisId,
                      urutan: i,
                      lapisanId: Value(m.lapisanId),
                      jumlah: m.jumlah.perseribu,
                      hargaBeli: keluar.hargaBeli(m),
                      nilai: m.nilai,
                      dibuatPada: data.sekarang(),
                    ),
                  );
            }
            if (gagal) throw StateError('baterai habis');
            await data
                .into(data.tabelNota)
                .insert(
                  TabelNotaCompanion.insert(
                    id: notaId,
                    usahaId: toko.tempat.usahaId,
                    tokoId: toko.tempat.tokoId,
                    perangkatId: toko.tempat.perangkatId,
                    stafId: toko.pemilik.stafId,
                    nomor: 'TRX-1',
                    nomorUrut: 1,
                    jenis: JenisNota.jual,
                    waktu: data.sekarang(),
                    subtotal: 4000,
                    diskon: const Value(4000),
                    total: 0,
                    untung: 0,
                    dibuatPada: data.sekarang(),
                  ),
                );
            return keluar.modal;
          }),
        );

    await expectLater(simpanNota(gagal: true), throwsStateError);
    expect((await toko.rincian(id)).stok, 5000);
    expect(await data.select(data.tabelNotaBaris).get(), isEmpty);

    final modal = await simpanNota();
    expect([for (final m in modal) m.nilai], [200, 400]);
    final rincian = await toko.rincian(id);
    expect(
      (rincian.stok, rincian.terjual, rincian.penjualan),
      (1000, 4000, 4000),
    );
    final harga = await data.select(data.tabelNotaModal).get();
    expect({for (final m in harga) m.hargaBeli}, {100, 200});

    // Yang terakhir keluar kembali dulu, lalu lapisan yang sudah habis.
    await toko.stokToko.ubah(
      toko.tempat,
      toko.pemilik,
      (stok) => stok.kembali(
        id,
        modalKembali(modal, sudahKembali: Jumlah.nol, kembali: Jumlah(3000)),
      ),
    );
    expect(await toko.lapisan(id), [
      (2000, 1000, 100, 100),
      (3000, 3000, 200, 600),
    ]);
    expect(await toko.stokCocok(), isTrue);
  });

  test('retur barang yang terjual saat stok minus', () async {
    final id = await toko.barangBaru('Gula', stok: 1000);
    final jual = await toko.jual(id, 4000);
    Future<void> kembali(int sudah, int jumlah) => toko.stokToko.ubah(
      toko.tempat,
      toko.pemilik,
      (stok) => stok.kembali(
        id,
        modalKembali(
          jual.modal,
          sudahKembali: Jumlah(sudah),
          kembali: Jumlah(jumlah),
        ),
      ),
    );
    // Hanya menutup yang minus.
    await kembali(0, 2000);
    expect(await toko.lapisan(id), [(1000, 0, 100, 0)]);
    // Datang dulu, jadi sisanya masuk sebagai lapisan baru dan lapisan asal.
    await toko.datang(id, 1000, 300);
    await kembali(2000, 2000);
    expect(await toko.lapisan(id), [
      (1000, 1000, 100, 100),
      (1000, 0, 300, 0),
      (1000, 1000, 300, 100),
    ]);
    expect((await toko.rincian(id)).stok, 2000);
    expect(await toko.stokCocok(), isTrue);
  });

  test('dua baris barang yang sama memakai sisa stok baris pertama', () async {
    final id = await toko.barangBaru('Gula', stok: 3000);
    await toko.stokToko.ubah(toko.tempat, toko.pemilik, (stok) async {
      await stok.keluar(id, Jumlah(2000), alasan: AlasanStok.terjual);
      final kedua = await stok.keluar(
        id,
        Jumlah(2000),
        alasan: AlasanStok.terjual,
      );
      expect([for (final m in kedua.modal) m.lapisanId == null], [false, true]);
    });
    expect((await toko.rincian(id)).stok, -1000);
    expect(await toko.stokCocok(), isTrue);
  });

  test('barang tanpa hitungan stok tidak menulis riwayat', () async {
    final id = await toko.barangBaru('Fotokopi', dihitung: false);
    final jual = await toko.jual(id, 3000);
    expect((jual.nilai, jual.modal.single.lapisanId), (300, null));
    await toko.stokToko.ubah(
      toko.tempat,
      toko.pemilik,
      (stok) => stok.kembali(id, jual.modal),
    );
    expect(await toko.data.select(toko.data.tabelStokRiwayat).get(), isEmpty);
    await expectLater(
      toko.datang(id, 1000, 100),
      ditolak('Stok barang ini tidak dihitung.'),
    );
  });

  test('barang yang sudah dihapus tetap bisa dijual dari keranjang', () async {
    final id = await toko.barangBaru('Gula', stok: 3000);
    await toko.dataBarang.hapus(toko.tempat, toko.pemilik, id);
    expect((await toko.jual(id, 1000)).nilai, 100);
  });

  test('barang datang mengganti harga beli, alasan lain tidak', () async {
    final id = await toko.barangBaru('Gula', stok: 1000);
    final stok = toko.stokToko;
    await expectLater(
      stok.tambah(
        toko.tempat,
        toko.pemilik,
        id,
        jumlah: Jumlah.utuh(1),
        alasan: AlasanStok.barangDatang,
      ),
      ditolak('Isi harga beli barang yang datang.'),
    );
    await toko.datang(id, 1000, 150);
    expect((await toko.rincian(id)).barang.hargaBeli, 150);
    await stok.tambah(
      toko.tempat,
      toko.pemilik,
      id,
      jumlah: Jumlah.utuh(1),
      alasan: AlasanStok.koreksi,
      hargaBeli: 999,
    );
    // Barang gratis masuk bermodal nol, tetapi harga belinya tetap.
    await toko.datang(id, 1000, 0);
    final rincian = await toko.rincian(id);
    expect(rincian.barang.hargaBeli, 150);
    expect([for (final l in rincian.lapisan) l.hargaBeli], [100, 150, 150, 0]);
  });

  test('kurangi tidak melebihi stok, dan samakan mengikuti rak', () async {
    final id = await toko.barangBaru('Gula', stok: 6000);
    final stok = toko.stokToko;
    Future<void> kurangi(int jumlah) => stok.kurangi(
      toko.tempat,
      toko.pemilik,
      id,
      jumlah: Jumlah(jumlah),
      alasan: AlasanStok.rusak,
      catatan: ' pecah ',
    );
    Future<void> samakan(int hitungan, int tercatat) => stok.samakan(
      toko.tempat,
      toko.pemilik,
      id,
      hitungan: Jumlah(hitungan),
      tercatat: tercatat,
      alasan: AlasanStok.hilang,
    );
    await expectLater(kurangi(0), ditolak('Isi jumlahnya dulu.'));
    await expectLater(
      kurangi(6001),
      ditolak('Stok tercatat 6 Pcs. Pakai Samakan kalau jumlahnya berbeda.'),
    );
    await kurangi(1500);
    await expectLater(
      samakan(3000, 6000),
      ditolak(
        'Stoknya baru berubah menjadi 4,5 Pcs. Periksa lagi hitungannya.',
      ),
    );
    await samakan(3000, 4500);
    await samakan(5000, 3000);
    await expectLater(samakan(5000, 5000), ditolak('Jumlahnya sudah sama.'));
    await toko.jual(id, 7000);
    await samakan(1000, -2000);

    final riwayat = await stok.pantauRiwayat(toko.tempat, id).first;
    expect(
      [
        for (final r in riwayat)
          (r.riwayat.alasan, r.riwayat.jumlah, r.sesudah),
      ],
      [
        (AlasanStok.koreksi, 3000, 1000),
        (AlasanStok.terjual, -7000, -2000),
        (AlasanStok.koreksi, 2000, 5000),
        (AlasanStok.hilang, -1500, 3000),
        (AlasanStok.rusak, -1500, 4500),
        (AlasanStok.stokAwal, 6000, 6000),
      ],
    );
    expect(riwayat[4].riwayat.catatan, 'pecah');
    expect(riwayat.last.oleh, 'Kasir Utama');
    final keluar = await stok
        .pantauRiwayat(toko.tempat, id, masuk: false, paling: 2)
        .first;
    expect([for (final r in keluar) r.sesudah], [-2000, 3000]);
    expect(await toko.stokCocok(), isTrue);
  });

  group('perbaiki harga beli', () {
    late String id;
    late BuktiPemilik bukti;
    setUp(() async {
      bukti = await toko.bukti();
      id = await toko.barangBaru('Gula', hargaBeli: 100, stok: 10000);
      await toko.datang(id, 10000, 200);
    });

    Future<void> perbaiki(int ke, int harga) async =>
        toko.stokToko.perbaikiHarga(
          toko.tempat,
          toko.pemilik,
          bukti,
          (await toko.rincian(id)).lapisan[ke].id,
          hargaBeli: harga,
        );

    test('rata-rata: selisihnya dibagi, dan tercatat', () async {
      await perbaiki(0, 120);
      expect(await toko.lapisan(id), [
        (10000, 10000, 120, 1600),
        (10000, 10000, 200, 1600),
      ]);
      expect((await toko.rincian(id)).barang.hargaBeli, 200);
      final catatan = (await toko.data.select(toko.data.tabelAktivitas).get())
          .singleWhere((a) => a.tindakan == 'harga_beli_diperbaiki');
      expect(catatan.keterangan, startsWith('Gula, 10 Pcs: '));
      expect(catatan.disetujuiOleh, toko.pemilik.stafId);
    });

    test('lapisan terakhir ikut membetulkan harga beli barang', () async {
      await toko.pakaiMetode(MetodeToko.lamaDulu);
      await perbaiki(1, 180);
      expect(await toko.lapisan(id), [
        (10000, 10000, 100, 1000),
        (10000, 10000, 180, 1800),
      ]);
      expect((await toko.rincian(id)).barang.hargaBeli, 180);
    });

    test('hanya yang belum terjual', () async {
      await toko.pakaiMetode(MetodeToko.lamaDulu);
      final pertama = (await toko.rincian(id)).lapisan.first.id;
      final jual = await toko.jual(id, 10000);
      expect(jual.nilai, 1000);
      await expectLater(
        toko.stokToko.perbaikiHarga(
          toko.tempat,
          toko.pemilik,
          bukti,
          pertama,
          hargaBeli: 1,
        ),
        ditolak('Stok ini sudah habis terjual.'),
      );
    });
  });

  test('pemilik tanpa PIN bisa mengatur modal, dan tetap tercatat', () async {
    final id = await toko.barangBaru('Gula', hargaBeli: 100, stok: 1000);
    final lapisan = (await toko.rincian(id)).lapisan.single.id;
    Future<void> atur() async {
      await toko.stokToko.gantiMetode(
        toko.tempat,
        toko.pemilik,
        null,
        MetodeToko.lamaDulu,
      );
      await toko.stokToko.perbaikiHarga(
        toko.tempat,
        toko.pemilik,
        null,
        lapisan,
        hargaBeli: 120,
      );
    }

    await atur();
    expect(
      await toko.tindakan(),
      containsAll(['pengaturan_diubah', 'harga_beli_diperbaiki']),
    );
    final kasir = await toko.staf(Peran.kasir);
    await expectLater(
      toko.stokToko.gantiMetode(toko.tempat, kasir, null, MetodeToko.baruDulu),
      ditolak('Anda belum punya izin mengatur modal.'),
    );

    // Begitu PIN ada, PIN-nya wajib diisi.
    await toko.isiPinPemilik();
    await expectLater(atur(), ditolak('Perlu PIN pemilik.'));
  });

  test('izin tiap peran', () async {
    final id = await toko.barangBaru('Gula', stok: 5000);
    final bukti = await toko.bukti();
    final lapisanId = (await toko.rincian(id)).lapisan.single.id;
    for (final (peran, ubahStok) in [
      (Peran.pengelola, true),
      (Peran.adminStok, true),
      (Peran.kasir, false),
    ]) {
      final staf = await toko.staf(peran);
      final kurangi = toko.stokToko.kurangi(
        toko.tempat,
        staf,
        id,
        jumlah: Jumlah.utuh(1),
        alasan: AlasanStok.hilang,
      );
      await expectLater(
        kurangi,
        ubahStok ? completes : ditolak('Anda belum punya izin mengubah stok.'),
      );
      // Walaupun pemilik mengisi PIN-nya.
      final tolakModal = ditolak('Anda belum punya izin mengatur modal.');
      await expectLater(
        toko.stokToko.gantiMetode(
          toko.tempat,
          staf,
          bukti,
          MetodeToko.lamaDulu,
        ),
        tolakModal,
      );
      await expectLater(
        toko.stokToko.perbaikiHarga(
          toko.tempat,
          staf,
          bukti,
          lapisanId,
          hargaBeli: 1,
        ),
        tolakModal,
      );
      // Menjual tidak butuh izin Ubah stok.
      await toko.stokToko.ubah(
        toko.tempat,
        staf,
        (stok) => stok.keluar(id, Jumlah(100), alasan: AlasanStok.terjual),
      );
    }
    expect((await toko.rincian(id)).stok, 2700);
  });

  test('stok yang tampil ikut berubah sendiri', () async {
    final id = await toko.barangBaru('Gula', stok: 1000);
    final stok = toko.daftar.pantauRincian(toko.tempat, id).map((r) => r!.stok);
    final daftar = toko.daftar
        .pantau(toko.tempat, minta())
        .map((d) => d.single.stok);
    final tunggu = [
      expectLater(stok, emitsThrough(3000)),
      expectLater(daftar, emitsThrough(3000)),
    ];
    await pumpEventQueue();
    await toko.datang(id, 2000, 100);
    await Future.wait(tunggu);
  });

  test('catatan stok lama tanpa lapisan tetap bisa dijual', () async {
    final id = await toko.barangBaru('Gula', hargaBeli: 70);
    await toko.stok(id, 3000);
    final jual = await toko.jual(id, 2000);
    expect((jual.nilai, jual.modal.single.lapisanId), (140, null));
    expect((await toko.rincian(id)).stok, 1000);
  });
}

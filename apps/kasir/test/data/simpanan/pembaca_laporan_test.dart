import 'dart:math';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/hitungan_keranjang.dart';
import 'package:kasir/data/setelan_kasir.dart';
import 'package:kasir/data/setelan_shift.dart';
import 'package:kasir/data/simpanan/pembaca_laporan.dart';
import 'package:kasir/data/simpanan/pembaca_nota.dart';
import 'package:kasir/data/simpanan/simpanan_keranjang.dart';
import 'package:kasir/data/simpanan/simpanan_pengaturan.dart';
import 'package:kasir/data/simpanan/simpanan_shift.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/nota.dart';
import 'package:kasir/data/tabel/pembayaran.dart';
import 'package:kasir/data/tabel/staf.dart';

import '../alat_barang.dart';
import '../alat_data.dart';
import '../alat_jualan.dart';
import '../alat_nota.dart';
import '../alat_retur.dart';

void main() {
  // Jam setempat, seperti di toko. Test ini berlaku di zona waktu mana pun.
  late DateTime jam;
  late Duration langkah;
  late TokoUji toko;
  late PembacaLaporan laporan;
  final hariIni = DateTime(2026, 12, 27);

  setUp(() async {
    jam = DateTime(2026, 12, 27, 9);
    langkah = const Duration(milliseconds: 1);
    toko = await TokoUji.buat(() => jam = jam.add(langkah));
    laporan = PembacaLaporan(toko.data);
  });

  MintaLaporan minta({
    Masa? masa,
    String? stafId,
    String? cara,
    PecahanMasa? pecah,
    int barang = 5,
    bool banding = false,
  }) => (
    masa: masa,
    stafId: stafId,
    cara: cara,
    pecah: pecah,
    barang: barang,
    banding: banding,
  );

  Future<LaporanPenjualan> baca(
    MintaLaporan m, {
    Pelaku? oleh,
    PembacaLaporan? lewat,
  }) => (lewat ?? laporan)
      .pantauPenjualan(toko.tempat, (oleh ?? toko.pemilik).stafId, m)
      .first;

  Future<void> pakaiMdr(JenisBayar jenis, int persen) async {
    final cara = await toko.caraBayar(jenis);
    await (toko.data.update(toko.data.tabelCaraBayar)
          ..where((t) => t.id.equals(cara.id)))
        .write(TabelCaraBayarCompanion(mdrPersen: Value(persen)));
  }

  Future<void> pakaiPembulatan() =>
      SimpananPengaturan(toko.data)
          .simpan(toko.tempat, toko.pemilik, SetelanKasir.pembulatan, 500);

  /// Semua angka dihitung ulang dari notanya satu per satu, di Dart.
  Future<void> cocokDenganNota(
    LaporanPenjualan l,
    bool Function(Nota n) termasuk,
  ) async {
    final nota = [
      for (final n in await toko.data.select(toko.data.tabelNota).get())
        if (termasuk(n)) n,
    ];
    final id = {for (final n in nota) n.id};
    int jumlah(int Function(Nota n) kolom) =>
        nota.fold(0, (a, n) => a + kolom(n));
    final a = l.angka;
    expect(a.transaksi, nota.where((n) => n.jenis == JenisNota.jual).length);
    expect(a.dibatalkan, nota.where((n) => n.jenis == JenisNota.batal).length);
    expect(a.diretur, nota.where((n) => n.jenis == JenisNota.retur).length);
    expect(a.omzet, jumlah((n) => n.total));
    expect(a.pajak, jumlah((n) => n.pajak));
    expect(a.biayaLain, jumlah((n) => n.biayaLain));
    expect(a.laba!.mdr, jumlah((n) => n.mdr));
    expect(a.laba!.untung, jumlah((n) => n.untung - n.mdr));
    final baris = [
      for (final b in await toko.data.select(toko.data.tabelNotaBaris).get())
        if (id.contains(b.notaId)) b,
    ];
    expect(a.laba!.modal, baris.fold(0, (a, b) => a + (b.modal ?? 0)));
    if (baris.every((b) => b.modal != null)) expect(a.laba!.tanpaModal, 0);

    final uang = <String, int>{};
    for (final b in await toko.data.select(toko.data.tabelNotaBayar).get()) {
      if (!id.contains(b.notaId)) continue;
      uang.update(
        b.caraBayarId ?? caraKasbon,
        (j) => j + b.jumlah,
        ifAbsent: () => b.jumlah,
      );
    }
    expect({for (final c in l.perCara) c.id: c.jumlah}, uang);
    expect(l.perCara.fold(0, (a, c) => a + c.jumlah), a.omzet);
    if (l.perMasa.isNotEmpty) {
      expect(l.perMasa.fold(0, (a, m) => a + m.omzet), a.omzet);
      expect(l.perMasa.fold(0, (a, m) => a + m.transaksi), a.transaksi);
      expect(l.perMasa.fold(0, (a, m) => a + m.untung!), a.laba!.untung);
    }
  }

  test(
    'jual, kasbon, batal, retur, dan tukar sama dengan jumlah notanya',
    () async {
      await pakaiPembulatan();
      await pakaiMdr(JenisBayar.qris, 70);
      final kopi = await toko.barangBaru('Kopi', hargaBeli: 3100, stok: 20000);
      final siti = await toko.pelanggan('Bu Siti');
      final a = await toko.jualNota(
        toko.isiKeranjang(
          [
            toko.baris(kopi, nama: 'Kopi', jumlah: 3000, harga: 5000),
            toko.baris(null, nama: 'Barang lain', harga: 7000),
          ],
          diskonPersen: 1000,
          layanan: 500,
          pajak: 1100,
          biaya: [('Ongkos kirim', 2000)],
        ),
        kelipatan: 500,
        bayar: [(JenisBayar.tunai, 5000), (JenisBayar.qris, 20500)],
      );
      expect(a.nota.total, 25500);
      final b = await toko.jualNota(
        toko.isiKeranjang([
          toko.baris(kopi, nama: 'Kopi', jumlah: 2000, harga: 5000),
        ], pelangganId: siti),
        bayar: [(JenisBayar.tunai, 4000)],
        kasbon: true,
      );
      final c = await toko.jualNota(
        toko.isiKeranjang([toko.baris(kopi, nama: 'Kopi', harga: 5000)]),
        bayar: [(JenisBayar.qris, 5000)],
      );
      await toko.batalkan(c);
      await toko.retur(a, [1000, 0]);
      final retur = await toko.retur(b, [1000]);
      final isi = toko.isiKeranjang([
        toko.baris(kopi, nama: 'Kopi', jumlah: 4000, harga: 5000),
      ]);
      final pengganti = await toko.jualNota(
        IsiKeranjang(
          isi.keranjang,
          baris: isi.baris,
          tukar: TukarBarang(
            notaReturId: retur.nota.id,
            nomor: retur.nota.nomor,
            uangKembali: 0,
          ),
        ),
      );
      expect(pengganti.nota.notaAsalId, retur.nota.id);

      final l = await baca(
        minta(masa: Masa.hari(hariIni), pecah: PecahanMasa.jam),
      );
      await cocokDenganNota(l, (_) => true);
      // Nota pengganti tetap satu transaksi, dan nota asal tidak dibuang.
      expect(
        (l.angka.transaksi, l.angka.dibatalkan, l.angka.diretur),
        (4, 1, 2),
      );
      expect(l.kasbonBaru, 1000);
      expect(l.angka.laba!.tanpaModal, greaterThan(0));
      expect(
        [for (final b in l.barang) (b.nama, b.jumlah, b.omzet, b.tanpaModal)],
        [('Kopi', 7000, 35000, false), ('Barang lain', 1000, 7000, true)],
      );
      expect(l.barang.first.satuan, 'Pcs');
    },
  );

  test('campuran acak di beberapa hari selalu cocok', () async {
    final acak = Random(11);
    await pakaiPembulatan();
    await pakaiMdr(JenisBayar.qris, 70);
    await pakaiMdr(JenisBayar.kartu, 250);
    final siti = await toko.pelanggan('Bu Siti');
    final barang = [
      for (final (nama, beli) in [('Kopi', 1333), ('Teh', 777), ('Gula', 0)])
        await toko.barangBaru(nama, hargaBeli: beli, stok: 40000),
    ];
    final bisa = <NotaLengkap>[];
    final awal = jam;
    for (var i = 0; i < 70; i++) {
      jam = jam.add(Duration(minutes: acak.nextInt(400)));
      if (bisa.isNotEmpty && acak.nextInt(3) == 0) {
        final n = bisa.removeAt(acak.nextInt(bisa.length));
        if (acak.nextBool()) {
          await toko.batalkan(n);
        } else {
          await toko.retur(n, [
            for (final (j, b) in n.baris.indexed)
              j == 0 ? min(1000, b.baris.jumlah) : 0,
          ]);
          if (n.baris.first.baris.jumlah > 1000) {
            await toko.retur(n, [
              for (final (j, b) in n.baris.indexed)
                j == 0 ? b.baris.jumlah - 1000 : b.baris.jumlah,
            ]);
          }
        }
        continue;
      }
      final isi = toko.isiKeranjang(
        [
          for (var j = 0; j <= acak.nextInt(3); j++)
            toko.baris(
              [...barang, null][acak.nextInt(4)],
              jumlah: 333 + acak.nextInt(5000),
              harga: 900 + acak.nextInt(9000),
            ),
        ],
        pelangganId: siti,
        diskonPersen: acak.nextInt(2000),
        layanan: acak.nextInt(2) * 500,
        pajak: acak.nextInt(2) * 1100,
        biaya: [if (acak.nextBool()) ('Bungkus', 700)],
      );
      final total = isi.total(kelipatan: 500).total;
      final cara = [
        JenisBayar.tunai,
        JenisBayar.qris,
        JenisBayar.kartu,
      ][acak.nextInt(3)];
      final kasbon = acak.nextInt(4) == 0;
      bisa.add(
        await toko.jualNota(
          isi,
          kelipatan: 500,
          bayar: kasbon ? [(JenisBayar.tunai, total ~/ 3)] : [(cara, total)],
          kasbon: kasbon,
        ),
      );
    }
    expect(jam.difference(awal).inDays, greaterThan(5));
    for (final p in PecahanMasa.values) {
      await cocokDenganNota(await baca(minta(pecah: p)), (_) => true);
    }
    // Setiap hari cocok sendiri-sendiri.
    final semua = (await baca(minta())).masa!;
    for (final hari in semua.pecah(PecahanMasa.hari)) {
      await cocokDenganNota(
        await baca(minta(masa: hari, pecah: PecahanMasa.jam)),
        (n) => !n.waktu.isBefore(hari.mulai) && n.waktu.isBefore(hari.sampai),
      );
    }
    final qris = (await toko.caraBayar(JenisBayar.qris)).id;
    final bayar = await toko.data.select(toko.data.tabelNotaBayar).get();
    await cocokDenganNota(
      await baca(minta(cara: qris)),
      (n) => bayar.any((b) => b.notaId == n.id && b.caraBayarId == qris),
    );
    await cocokDenganNota(
      await baca(minta(cara: caraKasbon)),
      (n) => bayar.any((b) => b.notaId == n.id && b.jenis == JenisBayar.kasbon),
    );
  });

  test('pergantian hari memakai jam toko, dan hari kosong tetap ada', () async {
    // Jamnya berhenti, supaya notanya tepat di batas hari.
    langkah = Duration.zero;
    Future<NotaLengkap> jual(DateTime waktu, int harga) {
      jam = waktu;
      return toko.jualNota(toko.isiKeranjang([toko.baris(null, harga: harga)]));
    }

    final a = await jual(DateTime(2026, 12, 24, 23, 59, 59, 999), 1000);
    await jual(DateTime(2026, 12, 25), 2000);
    jam = DateTime(2026, 12, 27, 14);
    await toko.batalkan(a);

    Future<LaporanPenjualan> hari(int tanggal) => baca(
      minta(
        masa: Masa.hari(DateTime(2026, 12, tanggal)),
        pecah: PecahanMasa.jam,
      ),
    );
    expect((await hari(24)).angka.omzet, 1000);
    expect((await hari(24)).perMasa.last.omzet, 1000);
    expect((await hari(25)).angka.omzet, 2000);
    expect((await hari(25)).perMasa.first.omzet, 2000);

    final kosong = await hari(26);
    expect((kosong.angka.omzet, kosong.angka.transaksi), (0, 0));
    expect(kosong.angka.rataRata, 0);
    expect(kosong.angka.laba!.untung, 0);
    expect(kosong.perCara, isEmpty);
    expect(kosong.barang, isEmpty);
    expect(kosong.perMasa, hasLength(24));

    // Pembatalannya masuk hari dibatalkan, jadi hari itu minus.
    final batal = await hari(27);
    expect((batal.angka.omzet, batal.angka.transaksi), (-1000, 0));

    final semua = await baca(minta(pecah: PecahanMasa.hari));
    expect([for (final m in semua.perMasa) m.omzet], [1000, 2000, 0, -1000]);
  });

  test('hari ini dibandingkan dengan kemarin sampai jam yang sama', () async {
    Future<void> jual(DateTime waktu, int harga) async {
      jam = waktu;
      await toko.jualNota(toko.isiKeranjang([toko.baris(null, harga: harga)]));
    }

    await jual(DateTime(2026, 12, 26, 9), 4000);
    await jual(DateTime(2026, 12, 26, 18), 9000);
    await jual(DateTime(2026, 12, 27, 9), 6000);
    jam = DateTime(2026, 12, 27, 12);
    final m = minta(masa: Masa.hari(hariIni), banding: true);
    expect((await baca(m)).lalu!.angka.omzet, 4000);
    jam = DateTime(2026, 12, 28, 12);
    expect((await baca(m)).lalu!.angka.omzet, 13000);
    expect((await baca(minta())).lalu, isNull);
  });

  test('modal yang tidak diketahui dan harga beli nol ditandai', () async {
    final gratis = await toko.barangBaru('Stiker', hargaBeli: 0, stok: 9000);
    final kopi = await toko.barangBaru('Kopi', hargaBeli: 600, stok: 9000);
    await toko.jualNota(
      toko.isiKeranjang([
        toko.baris(kopi, harga: 1000),
        toko.baris(gratis, harga: 500),
        toko.baris(null, harga: 2000),
      ]),
    );
    final a = (await baca(minta())).angka;
    expect(a.omzet, 3500);
    expect(a.laba!.untung, 900);
    expect(a.laba!.tanpaModal, 2000);
    expect(a.bermodalNol, 500);
  });

  group('izin', () {
    test('kasir dan admin stok tidak bisa membaca laporan', () async {
      for (final peran in [Peran.kasir, Peran.adminStok]) {
        final oleh = (await toko.staf(peran)).stafId;
        final t = toko.tempat;
        for (final s in <Stream<Object>>[
          laporan.pantauPenjualan(t, oleh, minta()),
          laporan.pantauKasbon(t, oleh),
          laporan.pantauPilihan(t, oleh),
          laporan.pantauShift(t, oleh),
        ]) {
          await expectLater(
            s.first,
            ditolak('Anda belum punya izin melihat laporan.'),
          );
        }
      }
    });

    test('yang dinonaktifkan ditolak', () async {
      final oleh = await toko.staf(Peran.pengelola);
      expect((await baca(minta(), oleh: oleh)).angka.laba, isNotNull);
      await (toko.data.update(toko.data.tabelStaf)
            ..where((t) => t.id.equals(oleh.stafId)))
          .write(const TabelStafCompanion(aktif: Value(false)));
      await expectLater(baca(minta(), oleh: oleh), throwsA(anything));
    });

    /// Izin per staf baru ada di tahap 5. Kasir berizin laporan diuji lewat
    /// hak karangan.
    PembacaLaporan berizin({bool modal = false, bool semuaNota = true}) =>
        PembacaLaporan(
          toko.data,
          hak: (peran) => (
            lihat: true,
            modal: modal,
            semuaNota: semuaNota,
            kelolaShift: peran.name == 'pemilik',
          ),
        );

    test('tanpa izin modal, tidak ada modal dan untung', () async {
      final kasir = await toko.staf(Peran.kasir);
      final gratis = await toko.barangBaru('Stiker', hargaBeli: 0, stok: 9000);
      await toko.jualNota(
        toko.isiKeranjang([toko.baris(gratis), toko.baris(null)]),
      );
      final l = await baca(
        minta(pecah: PecahanMasa.hari, masa: Masa.hari(hariIni), banding: true),
        oleh: kasir,
        lewat: berizin(),
      );
      expect(l.angka.omzet, 2000);
      expect((l.angka.laba, l.lalu!.angka.laba), (null, null));
      expect(l.angka.bermodalNol, 0);
      expect(l.perMasa.single.untung, isNull);
      expect(l.barang.any((b) => b.tanpaModal), isFalse);
    });

    test('tanpa izin semua nota, hanya notanya sendiri', () async {
      final kasir = await toko.staf(Peran.kasir);
      await toko.jualNota(toko.isiKeranjang([toko.baris(null)]));
      await toko.jualNota(
        toko.isiKeranjang([toko.baris(null, harga: 700)]),
        pelaku: kasir,
      );
      final lewat = berizin(semuaNota: false);
      for (final stafId in [null, toko.pemilik.stafId]) {
        final l = await baca(
          minta(stafId: stafId),
          oleh: kasir,
          lewat: lewat,
        );
        expect(l.angka.omzet, 700);
      }
      final pilihan = await lewat
          .pantauPilihan(toko.tempat, kasir.stafId)
          .first;
      expect(pilihan.staf, isEmpty);
    });

    test('isi laci yang disembunyikan tidak bocor lewat laporan', () async {
      final kasir = await toko.staf(Peran.kasir);
      await toko.jualNota(toko.isiKeranjang([toko.baris(null, harga: 300)]));
      final shifts = SimpananShift(toko.data);
      final shift = await toko.bukaShift(kasir.stafId);
      await toko.jualNota(
        toko.isiKeranjang([toko.baris(null, harga: 5000)]),
        pelaku: kasir,
      );
      final m = minta(masa: Masa.hari(hariIni), pecah: PecahanMasa.jam);
      final lewat = berizin();
      Future<(int, int, int, bool)> lihat([Pelaku? oleh]) async {
        final l = await baca(m, oleh: oleh ?? kasir, lewat: lewat);
        expect(l.perCara.fold(0, (a, c) => a + c.jumlah), l.angka.omzet);
        expect(l.perMasa.fold(0, (a, c) => a + c.omzet), l.angka.omzet);
        return (
          l.angka.omzet,
          l.angka.transaksi,
          l.barang.first.jumlah,
          l.adaTersembunyi,
        );
      }

      expect(await lihat(), (5300, 2, 2000, false));
      await SimpananPengaturan(toko.data)
          .simpan(toko.tempat, toko.pemilik, SetelanShift.sembunyikan, true);
      expect(await lihat(), (300, 1, 1000, true));
      expect(await lihat(toko.pemilik), (5300, 2, 2000, false));
      expect(
        (await lewat.pantauShift(toko.tempat, kasir.stafId).first).banyak,
        0,
      );
      await shifts.tutup(toko.tempat, toko.pemilik, shift.id, terhitung: 5000);
      expect(await lihat(), (5300, 2, 2000, false));
    });
  });

  test('disaring menurut staf, beserta pilihannya', () async {
    final kasir = await toko.staf(Peran.kasir);
    await toko.jualNota(toko.isiKeranjang([toko.baris(null, harga: 900)]));
    await toko.jualNota(
      toko.isiKeranjang([toko.baris(null, harga: 700)]),
      pelaku: kasir,
    );
    final tunai = (await toko.caraBayar(JenisBayar.tunai)).id;
    expect((await baca(minta(stafId: kasir.stafId))).angka.omzet, 700);
    expect(
      (await baca(minta(stafId: kasir.stafId, cara: tunai))).angka.omzet,
      700,
    );
    expect(
      (await baca(minta(stafId: kasir.stafId, cara: caraKasbon))).masa,
      isNull,
    );
    await (toko.data.update(toko.data.tabelStaf)
          ..where((t) => t.id.equals(kasir.stafId)))
        .write(TabelStafCompanion(dihapusPada: Value(jam.toUtc())));
    final p = await laporan
        .pantauPilihan(toko.tempat, toko.pemilik.stafId)
        .first;
    expect(p.staf[kasir.stafId], 'Kasir (dihapus)');
    expect(p.cara.values, ['Tunai', 'QRIS', 'Transfer', 'Kartu', 'Kasbon']);
  });

  test('angkanya ikut berubah saat ada nota baru', () async {
    final omzet = laporan
        .pantauPenjualan(toko.tempat, toko.pemilik.stafId, minta())
        .map((l) => l.angka.omzet);
    final selesai = expectLater(omzet, emitsInOrder([0, 1000]));
    await pumpEventQueue();
    await toko.jualNota(toko.isiKeranjang([toko.baris(null)]));
    await selesai;
  });

  test('kasbon urut jatuh tempo, dikurangi returnya', () async {
    final siti = await toko.pelanggan('Bu Siti');
    Future<NotaLengkap> kasbon(int harga, int? tempo) => toko.jualNota(
      toko.isiKeranjang([
        toko.baris(null, jumlah: 2000, harga: harga),
      ], pelangganId: siti),
      bayar: const [],
      kasbon: true,
      tempoHari: tempo,
    );

    await kasbon(1000, null);
    final b = await kasbon(2000, 7);
    await kasbon(3000, 2);
    await toko.batalkan(await kasbon(9000, 1));
    await toko.retur(b, [1000]);
    final semua = await laporan
        .pantauKasbon(toko.tempat, toko.pemilik.stafId)
        .first;
    expect(
      [for (final k in semua) (k.pelanggan, k.sisa, k.jatuhTempo)],
      [
        ('Bu Siti', 6000, DateTime(2026, 12, 29)),
        ('Bu Siti', 2000, DateTime(2027, 1, 3)),
        ('Bu Siti', 2000, null),
      ],
    );
  });

  test('laporan shift memisahkan yang kurang dan yang lebih', () async {
    final shifts = SimpananShift(toko.data);
    final kasir = await toko.staf(Peran.kasir);
    Future<void> satu(DateTime buka, Pelaku oleh, int jual, int beda) async {
      jam = buka;
      final s = await toko.bukaShift(oleh.stafId, laci: 'Laci $buka');
      await toko.jualNota(
        toko.isiKeranjang([toko.baris(null, harga: jual)]),
        pelaku: oleh,
      );
      jam = jam.add(const Duration(hours: 8));
      await shifts.tutup(toko.tempat, oleh, s.id, terhitung: jual + beda);
    }

    await satu(DateTime(2026, 12, 25, 20), toko.pemilik, 9000, 5000);
    await satu(DateTime(2026, 12, 26, 20), kasir, 7000, -5000);
    await toko.bukaShift(kasir.stafId, laci: 'Berjalan');
    Future<LaporanShift> lihat({Masa? masa, String? kasirId}) => laporan
        .pantauShift(
          toko.tempat,
          toko.pemilik.stafId,
          masa: masa,
          kasirId: kasirId,
        )
        .first;
    final semua = await lihat();
    expect(
      (semua.banyak, semua.kurang, semua.lebih, semua.penjualanTunai),
      (2, 5000, 5000, 16000),
    );
    expect([for (final r in semua.daftar) r.shift.selisih], [-5000, 5000]);
    // Shift malam tetap milik hari dibukanya.
    final malam = await lihat(masa: Masa.hari(DateTime(2026, 12, 26)));
    expect(malam.daftar.single.kasir, 'Kasir');
    expect((await lihat(masa: Masa.hari(hariIni))).banyak, 0);
    expect((await lihat(kasirId: kasir.stafId)).kurang, 5000);
  });
}

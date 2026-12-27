import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/aplikasi/penyedia.dart';
import 'package:kasir/aplikasi/struk/pencetak.dart';
import 'package:kasir/aplikasi/struk/penyedia_struk.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/setelan_shift.dart';
import 'package:kasir/data/setelan_struk.dart';
import 'package:kasir/data/simpanan/simpanan_pengaturan.dart';
import 'package:kasir/data/simpanan/simpanan_printer.dart';
import 'package:kasir/data/simpanan/simpanan_shift.dart';
import 'package:kasir/data/simpanan/simpanan_staf.dart';
import 'package:kasir/data/simpanan/simpanan_struk.dart';
import 'package:kasir/data/simpanan/simpanan_toko.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/printer.dart';
import 'package:kasir/data/tabel/staf.dart';
import 'package:kasir/perangkat/printer.dart';

import '../data/alat_data.dart';
import '../data/alat_nota.dart';
import 'alat_struk.dart';

void main() {
  late TokoUji toko;
  late PrinterUji jalur;
  late ProviderContainer wadah;

  setUp(() async {
    toko = await TokoUji.buat();
    jalur = PrinterUji();
    wadah = ProviderContainer(
      overrides: [
        penyediaData.overrideWith((_) async => toko.data),
        penyediaJalurPrinter.overrideWithValue({Sambungan.jaringan: jalur}),
      ],
    );
    addTearDown(wadah.dispose);
    await wadah.read(penyediaTempat.future);
  });

  SimpananPrinter simpananPrinter() => SimpananPrinter(toko.data);
  SimpananStruk simpanan() => SimpananStruk(toko.data);
  Pencetak pencetak() => wadah.read(penyediaPencetak.notifier);

  Future<Printer> printer([String alamat = '192.168.1.50']) =>
      simpananPrinter().tambah(
        toko.tempat,
        toko.pemilik,
        sambungan: Sambungan.jaringan,
        alamat: alamat,
        nama: 'Printer $alamat',
      );

  Future<String> nota() async =>
      (await toko.jualNota(toko.isiKeranjang([toko.baris(null, harga: 14000)])))
          .nota
          .id;

  Future<List<String>> belum() async => [
    for (final s
        in await simpanan().pantauBelum(toko.tempat, toko.pemilik.stafId).first)
      s.notaId,
  ];

  Future<PekerjaanCetak> cetak(String id, Printer p, {int? lembar}) =>
      pencetak().cetakNota(toko.tempat, toko.pemilik, id, p, lembar: lembar);

  Future<Pelaku> staf(Peran peran) async {
    await toko.isiPinPemilik();
    await SimpananStaf(
      toko.data,
      hash: const HashUji(),
    ).tambah(toko.tempat, toko.pemilik, nama: peran.nama, peran: peran);
    final s = await (toko.data.select(
      toko.data.tabelStaf,
    )..where((t) => t.peran.equalsValue(peran))).getSingle();
    return Pelaku(s.id);
  }

  test('CETAK ULANG hanya kalau yang pertama sudah terkirim', () async {
    final p = await printer();
    final id = await nota();
    jalur.sebab = SebabGagalCetak.tidakTersambung;
    var hasil = await cetak(id, p);
    expect(
      (hasil.tahap, hasil.sebab),
      (TahapCetak.gagal, SebabGagalCetak.tidakTersambung),
    );
    expect(await belum(), [id]);

    jalur.sebab = null;
    hasil = await cetak(id, p, lembar: 3);
    expect((hasil.tahap, hasil.ulang), (TahapCetak.terkirim, false));
    expect(jalur.terakhir, isNot(contains('CETAK ULANG')));
    expect('TOTAL'.allMatches(jalur.terakhir), hasLength(3));
    expect(await belum(), isEmpty);

    hasil = await cetak(id, p);
    expect(hasil.ulang, isTrue);
    expect(jalur.terakhir, contains('CETAK ULANG'));

    // Cetak ulang yang gagal tidak masuk daftar.
    jalur.sebab = SebabGagalCetak.kertasHabis;
    hasil = await cetak(id, p);
    expect((hasil.tahap, hasil.ulang), (TahapCetak.gagal, true));
    expect(await belum(), isEmpty);
    final riwayat = await simpanan().riwayat(toko.tempat, id);
    expect([for (final c in riwayat.terkirim) c.lembar], [3, 1]);
  });

  test('dikeluarkan dari daftar, diurungkan, lalu gagal lagi', () async {
    final p = await printer();
    final (a, b) = (await nota(), await nota());
    jalur.sebab = SebabGagalCetak.tidakTersambung;
    await cetak(a, p);
    await cetak(b, p);
    await cetak(b, p);
    expect(await belum(), [b, a]);
    await simpanan().lewati(toko.tempat, toko.pemilik, [a, b]);
    expect(await belum(), isEmpty);
    await simpanan().kembalikan(toko.tempat, toko.pemilik, [a, b]);
    expect(await belum(), [b, a]);
    await simpanan().lewati(toko.tempat, toko.pemilik, [a, b]);
    await cetak(a, p);
    expect(await belum(), [a]);
  });

  test(
    'printer lambat: nota lain di printer lain tidak ikut menunggu',
    () async {
      final (p, q) = (await printer(), await printer('192.168.1.51'));
      final (a, b, c) = (await nota(), await nota(), await nota());
      final tahan = jalur.tahan = Completer<void>();
      final pertama = cetak(a, p);
      final kedua = cetak(b, p);
      // Menekan dua kali tidak mencetak dua kali.
      unawaited(cetak(a, p));
      await pumpEventQueue();
      expect(wadah.read(penyediaPencetak)[a]!.tahap, TahapCetak.jalan);
      jalur.tahan = null;
      await cetak(c, q);
      expect([for (final k in jalur.kiriman) k.$1], ['192.168.1.51']);
      tahan.complete();
      await pertama;
      await kedua;
      expect(
        [for (final k in jalur.kiriman) k.$1],
        ['192.168.1.51', '192.168.1.50', '192.168.1.50'],
      );
    },
  );

  test('cetak otomatis hanya di printer utama yang menyalakannya', () async {
    final p = await printer();
    final id = await nota();
    Future<void> otomatis() =>
        pencetak().cetakOtomatis(toko.tempat, toko.pemilik, id);
    await otomatis();
    expect(jalur.kiriman, isEmpty);
    await simpananPrinter().ubah(
      toko.tempat,
      toko.pemilik,
      p.copyWith(cetakOtomatis: true, lembar: 2),
    );
    await otomatis();
    expect('TOTAL'.allMatches(jalur.terakhir), hasLength(2));
  });

  test('gagal mencatat tidak mengubah yang terjadi di printer', () async {
    final p = await printer();
    final id = await nota();
    await toko.data.customStatement(
      'CREATE TRIGGER gagal_uji BEFORE INSERT ON cetak_struk '
      "BEGIN SELECT RAISE(ABORT, 'gagal uji'); END",
    );
    expect((await cetak(id, p)).tahap, TahapCetak.terkirim);
  });

  test('izin tiap peran', () async {
    final p = await printer();
    final id = await nota();
    for (final peran in Peran.values) {
      final pelaku = peran == Peran.pemilik ? toko.pemilik : await staf(peran);
      final atur = peran == Peran.pemilik || peran == Peran.pengelola;
      final hasil = await pencetak().cetakNota(toko.tempat, pelaku, id, p);
      expect(
        hasil.tahap,
        peran == Peran.adminStok ? TahapCetak.gagal : TahapCetak.terkirim,
        reason: peran.nama,
      );
      Matcher boleh(String untuk) =>
          atur ? completes : ditolak('Anda belum punya izin $untuk.');
      await expectLater(
        simpananPrinter().ubah(
          toko.tempat,
          pelaku,
          p.copyWith(nama: 'Printer ${peran.nama}'),
        ),
        boleh('mengatur printer'),
      );
      await expectLater(
        simpanan().simpanSetelan(
          toko.tempat,
          pelaku,
          SetelanStruk(atas: peran.nama),
        ),
        boleh('mengatur struk'),
      );
      if (peran == Peran.adminStok) {
        await expectLater(
          simpanan().lewati(toko.tempat, pelaku, [id]),
          ditolak('Anda belum punya izin mencetak struk.'),
        );
      }
    }
    expect((await simpanan().setelan(toko.tempat)).atas, Peran.pengelola.nama);
  });

  test('printer utama selalu tepat satu', () async {
    final (p, q) = (await printer(), await printer('192.168.1.51'));
    Future<List<(String, bool)>> semua() async => [
      for (final x in await simpananPrinter().semua(toko.tempat))
        (x.id, x.utama),
    ];
    expect(await semua(), [(p.id, true), (q.id, false)]);
    await expectLater(
      printer(),
      ditolak('Printer ini sudah ada, namanya Printer 192.168.1.50.'),
    );
    await simpananPrinter().ubah(
      toko.tempat,
      toko.pemilik,
      q.copyWith(utama: true, hurufPerBaris: 99),
    );
    expect(await semua(), [(q.id, true), (p.id, false)]);
    await simpananPrinter().hapus(toko.tempat, toko.pemilik, q.id);
    expect(await semua(), [(p.id, true)]);
    await simpananPrinter().hapus(
      toko.tempat,
      toko.pemilik,
      q.id,
      urungkan: true,
    );
    expect(await semua(), [(q.id, true), (p.id, false)]);
    expect(
      (await simpananPrinter().semua(toko.tempat)).first.hurufPerBaris,
      48,
    );
  });

  test('daftar struk gagal tetap ada setelah aplikasi mati', () async {
    final folder = await Directory.systemTemp.createTemp('struk_uji');
    addTearDown(() => hapusFolder(folder));
    final berkas = File('${folder.path}/data.db');
    var data = dataUji(NativeDatabase(berkas));
    final tempat = await SimpananToko(data).buat(nama: 'Toko Kenanga');
    var lain = await TokoUji.dariData(data);
    final n = await lain.jualNota(
      lain.isiKeranjang([lain.baris(null, harga: 14000)]),
    );
    await SimpananStruk(data).catat(
      tempat,
      lain.pemilik,
      n.nota.id,
      printerId: null,
      lembar: 1,
      sebab: SebabGagalCetak.tidakTersambung,
    );
    await data.close();

    data = dataUji(NativeDatabase(berkas));
    lain = await TokoUji.dariData(data);
    final daftar = await SimpananStruk(data)
        .pantauBelum(lain.tempat, lain.pemilik.stafId)
        .first;
    expect([for (final s in daftar) (s.notaId, s.total)], [(n.nota.id, 14000)]);
    await data.close();
  });

  test('total nota di shift berjalan disembunyikan dari kasir', () async {
    final kasir = await staf(Peran.kasir);
    final pengelola = await staf(Peran.pengelola);
    await SimpananPengaturan(toko.data)
        .simpan(toko.tempat, toko.pemilik, SetelanShift.sembunyikan, true);
    final shift = await toko.bukaShift(kasir.stafId);
    final n = await toko.jualNota(
      toko.isiKeranjang([toko.baris(null, harga: 14000)]),
      pelaku: kasir,
    );
    await simpanan().catat(
      toko.tempat,
      kasir,
      n.nota.id,
      printerId: null,
      lembar: 1,
      sebab: SebabGagalCetak.tidakTersambung,
    );

    Future<int?> total(String? stafId) async =>
        (await simpanan().pantauBelum(toko.tempat, stafId).first).single.total;
    expect(await total(kasir.stafId), isNull);
    expect(await total(null), isNull);
    expect(await total(pengelola.stafId), 14000);
    expect(await total(toko.pemilik.stafId), 14000);

    // Setelah shiftnya ditutup, daftarnya berubah sendiri.
    final kiriman = expectLater(
      simpanan()
          .pantauBelum(toko.tempat, kasir.stafId)
          .map((d) => d.single.total),
      emitsInOrder([null, 14000]),
    );
    await pumpEventQueue();
    await SimpananShift(toko.data)
        .tutup(toko.tempat, kasir, shift.id, terhitung: 14000);
    await kiriman;
  });
}

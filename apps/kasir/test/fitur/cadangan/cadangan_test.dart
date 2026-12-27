import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/aplikasi/penyedia.dart';
import 'package:kasir/aplikasi/penyedia_cadangan.dart';
import 'package:kasir/data/cadangan/ruang_nota.dart';
import 'package:kasir/data/tabel/cadangan.dart';
import 'package:kasir/fitur/cadangan/pita_cadangan.dart';
import 'package:kasir/fitur/cadangan/simpan_cadangan.dart';
import 'package:kasir/fitur/shift/pita_shift.dart';
import 'package:kasir/perangkat/berkas.dart';
import 'package:kasir/tampilan/tampilan.dart';

import '../../alat.dart';
import '../../data/alat_nota.dart';
import '../barang/alat_layar_barang.dart';
import 'alat_layar_cadangan.dart';

const _pitaCadangan = 'Penjualan baru belum dicadangkan.';
const _pitaGenting = 'Penyimpanan perangkat hampir habis.';
const _pitaSedikit = 'Penyimpanan perangkat hampir penuh.';

void main() {
  setUpAll(muatHuruf);

  late TempatUji tempat;
  late JendelaUji jendela;
  late List<String> dibagikan;
  late bool terkirim;
  int? bebas;

  Future<LayarUji> buka(WidgetTester tester, {int? sisa}) async {
    tempat = TempatUji();
    jendela = JendelaUji();
    dibagikan = [];
    terkirim = true;
    bebas = sisa;
    final uji = await LayarUji.buka(tester);
    uji.aplikasi.ganti = [
      penyediaTempatCadangan.overrideWith((_) async => tempat),
      penyediaRuangNota.overrideWith((_) async => RuangUji()),
      penyediaJendelaBerkas.overrideWithValue(jendela),
      penyediaBagikanFile.overrideWithValue((jalur) async {
        dibagikan.add(jalur);
        return terkirim;
      }),
      penyediaBacaRuang.overrideWithValue(
        () async => switch (bebas) {
          final b? => (bebas: b, semua: 64 * 1024 * satuMb),
          null => null,
        },
      ),
    ];
    await uji.aplikasi.bukaLagi();
    return uji;
  }

  Future<void> jual(LayarUji uji) => uji.kerjakan(
    uji.toko.jualNota(
      uji.toko.isiKeranjang([uji.toko.baris(null, harga: 10000)]),
    ),
  );

  Future<void> bukaShift(LayarUji uji) async {
    await uji.menu('Shift Kasir');
    await uji.isi('Uang awal di laci', '10000');
    await uji.ketuk('Buka shift');
    await uji.kabarHilang();
    await uji.menu('Transaksi Kasir');
  }

  Future<void> isiPin(LayarUji uji) async {
    await uji.ketikPin('2580');
    await uji.ketuk('Lanjut');
  }

  Future<List<JenisCadangan>> catatan(LayarUji uji) async => [
    for (final c in await uji.data.select(uji.data.tabelCadanganCatatan).get())
      c.jenis,
  ];

  for (final (nama, ukuran) in ukuranLayar) {
    for (final skala in [1.0, 1.5]) {
      testWidgets('muat dan mudah disentuh di $nama, huruf ${skala}x', (
        tester,
      ) async {
        final semantik = tester.ensureSemantics();
        aturLayar(tester, ukuran, skala: skala);
        final uji = await buka(tester, sisa: 20 * satuMb);
        tempat.daftarOtomatis = [DateTime(2026, 12), DateTime(2026, 6)];
        await jual(uji);
        await uji.menu('Transaksi Kasir');
        expect(find.text(_pitaGenting), findsOneWidget);
        await periksaSentuh(tester);
        await uji.ketuk('Kosongkan ruang');
        await periksaSentuh(tester);
        await uji.kembali();
        await uji.menu('Pengaturan');
        await uji.ketuk('Cadangan');
        await periksaSentuh(tester);
        await uji.ketuk('Simpan cadangan');
        await isiPin(uji);
        await uji.ketuk('Kunci dengan kata sandi');
        await periksaSentuh(tester);
        await uji.tutup();
        semantik.dispose();
      });
    }
  }

  testWidgets('pengingat: setelah penjualan pertama, hilang setelah disimpan, '
      'muncul lagi seminggu kemudian', (tester) async {
    final uji = await buka(tester);
    await bukaShift(uji);
    expect(find.text(_pitaCadangan), findsNothing);
    await jual(uji);
    expect(find.text(_pitaCadangan), findsOneWidget);

    await uji.ketuk('Simpan cadangan');
    await isiPin(uji);
    await uji.ketuk('Simpan ke file');
    expect(jendela.disimpan.single, startsWith('Kasirio Toko Kenanga 2026-'));
    expect(tempat.dibuat.single.kataSandi, isNull);
    expect(tempat.dibuang, 1);
    expect(find.textContaining('Cadangan tersimpan.'), findsOneWidget);
    expect(await catatan(uji), [JenisCadangan.disimpan]);
    expect(await uji.toko.tindakan(), contains('cadangan_disimpan'));
    await uji.kabarHilang();
    expect(find.text(_pitaCadangan), findsNothing);

    uji.aplikasi.maju(const Duration(days: 6));
    await jual(uji);
    expect(find.text(_pitaCadangan), findsNothing);
    uji.aplikasi.maju(const Duration(days: 2));
    await jual(uji);
    expect(find.text(_pitaCadangan), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('pengingat yang ditutup muncul lagi minggu depan', (
    tester,
  ) async {
    final uji = await buka(tester);
    await bukaShift(uji);
    await jual(uji);
    await tester.tap(
      find.descendant(
        of: find.byType(PitaCadangan),
        matching: find.byTooltip('Ingatkan nanti'),
      ),
    );
    await uji.kabarHilang();
    expect(find.text(_pitaCadangan), findsNothing);
    uji.aplikasi.maju(const Duration(days: 8));
    await jual(uji);
    expect(find.text(_pitaCadangan), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('hanya satu pengingat, menurut urutannya', (tester) async {
    final uji = await buka(tester, sisa: 20 * satuMb);
    await jual(uji);
    await uji.menu('Transaksi Kasir');
    final tutup = find.byTooltip('Ingatkan nanti');
    expect(find.text(_pitaGenting), findsOneWidget);
    expect(find.text('Shift belum dibuka.'), findsNothing);
    await tester.tap(tutup);
    await uji.kabarHilang();
    // Yang genting ditutup, jadi giliran shift.
    expect(find.text(_pitaGenting), findsNothing);
    expect(find.text('Shift belum dibuka.'), findsOneWidget);
    expect(find.text(_pitaCadangan), findsNothing);

    bebas = 200 * satuMb;
    await bukaShift(uji);
    await jual(uji);
    expect(find.byType(PitaShift), findsOneWidget);
    expect(find.text(_pitaCadangan), findsOneWidget);
    expect(find.text(_pitaSedikit), findsNothing);
    await tester.tap(tutup);
    await uji.kabarHilang();
    expect(find.text(_pitaSedikit), findsOneWidget);
    await tester.tap(tutup);
    await uji.kabarHilang();
    expect(find.text(_pitaSedikit), findsNothing);
    uji.aplikasi.maju(const Duration(days: 2));
    await jual(uji);
    expect(find.text(_pitaSedikit), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('kasir yang menekan pengingat dimintai PIN pemilik', (
    tester,
  ) async {
    final uji = await buka(tester);
    await uji.menu('Pengaturan');
    await uji.sebagai('Sari');
    await bukaShift(uji);
    await jual(uji);
    await uji.ketuk('Simpan cadangan');
    expect(find.text('PIN pemilik'), findsOneWidget);
    await uji.ketikPin('7391');
    await uji.ketuk('Lanjut');
    expect(find.text('Simpan ke file'), findsNothing);
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
    expect(tempat.dibuat, isEmpty);
    await uji.menu('Pengaturan');
    expect(find.text('Cadangan'), findsNothing);
    expect(find.text('Penyimpanan'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('kata sandi: paling sedikit 8, harus sama, lalu dipakai', (
    tester,
  ) async {
    final uji = await buka(tester);
    await uji.menu('Pengaturan');
    await uji.ketuk('Cadangan');
    expect(find.text('Belum pernah'), findsOneWidget);
    await uji.ketuk('Simpan cadangan');
    await isiPin(uji);
    await uji.ketuk('Kunci dengan kata sandi');
    await uji.isi('Kata sandi', 'pendek');
    await uji.ketuk('Bagikan', di: uji.dialog);
    expect(find.textContaining('Isi paling sedikit 8'), findsOneWidget);
    await uji.isi('Kata sandi', 'rahasia toko');
    await uji.isi('Ulangi kata sandi', 'rahasia tokoo');
    await uji.ketuk('Bagikan', di: uji.dialog);
    expect(find.textContaining('tidak sama'), findsOneWidget);
    expect(tempat.dibuat, isEmpty);
    await uji.isi('Ulangi kata sandi', 'rahasia toko');
    await uji.ketuk('Bagikan', di: uji.dialog);
    expect(tempat.dibuat.single.kataSandi, 'rahasia toko');
    expect(dibagikan, hasLength(1));
    await uji.kabarHilang();
    expect(find.text('Belum pernah'), findsNothing);
    await uji.tutup();
  });

  testWidgets('dibatalkan atau gagal tidak tercatat sebagai cadangan', (
    tester,
  ) async {
    final uji = await buka(tester);
    await uji.menu('Pengaturan');
    await uji.ketuk('Cadangan');
    await uji.ketuk('Simpan cadangan');
    await isiPin(uji);
    jendela.jawab = false;
    await uji.ketuk('Simpan ke file');
    terkirim = false;
    await uji.ketuk('Bagikan', di: uji.dialog);
    jendela.gagal = const GagalBerkas(penuh: true);
    await uji.ketuk('Simpan ke file');
    expect(find.textContaining('Ruangnya tidak cukup.'), findsOneWidget);
    tempat.gagalBuat = StateError('rusak');
    await uji.ketuk('Simpan ke file');
    expect(find.textContaining('Data toko tetap aman.'), findsOneWidget);
    expect(await catatan(uji), isEmpty);
    // Salinan sementaranya selalu dibuang.
    expect(tempat.dibuang, 4);
    await uji.tutup();
  });

  testWidgets('cadangan otomatis bisa dibagikan, yang lama bisa dihapus', (
    tester,
  ) async {
    final uji = await buka(tester, sisa: 2000 * satuMb);
    tempat.daftarOtomatis = [DateTime(2026, 12), DateTime(2026, 6)];
    await uji.menu('Pengaturan');
    await uji.ketuk('Cadangan');
    expect(find.text('Cadangan otomatis'), findsOneWidget);
    final bagikan = find.text('Bagikan').first;
    await tester.ensureVisible(bagikan);
    await tester.tap(bagikan);
    await tester.pumpAndSettle();
    await isiPin(uji);
    expect(dibagikan.single, contains('sebelum-2026'));
    await uji.kembali();
    await uji.ketuk('Penyimpanan');
    expect(find.text('Penyimpanan masih cukup.'), findsOneWidget);
    expect(find.textContaining('40 MB. Dipakai kalau'), findsOneWidget);
    await uji.ketuk('Hapus');
    await uji.ketuk('Hapus 1 file');
    expect(tempat.daftarOtomatis, hasLength(1));
    expect(find.text('Hapus'), findsNothing);
    await uji.tutup();
  });

  testWidgets('genting tanpa ruang khusus tidak menjanjikan apa-apa', (
    tester,
  ) async {
    final uji = await buka(tester, sisa: 20 * satuMb);
    await uji.menu('Pengaturan');
    await uji.ketuk('Penyimpanan');
    expect(find.textContaining('Jualan tetap jalan'), findsNothing);
    expect(find.textContaining('Kosongkan sebagian sekarang'), findsOneWidget);
    await uji.tutup();
  });

  test('nama file hanya berisi huruf yang diterima semua perangkat', () {
    final waktu = DateTime(2026, 12, 27, 15, 4);
    expect(
      namaFileCadangan('Toko "Bu/Rina" ☕ 24:7', waktu),
      'Kasirio Toko Bu Rina 24 7 2026-12-27 15.04.kasirio',
    );
    expect(namaFileCadangan('☕', waktu), 'Kasirio 2026-12-27 15.04.kasirio');
  });

  test('ukuran dibulatkan ke bawah', () {
    expect(tulisUkuran(1572864), '1,5 MB');
    expect(tulisUkuran(300 * satuMb - 1), '299 MB');
    expect(tulisUkuran(2 * 1024 * satuMb), '2 GB');
  });
}

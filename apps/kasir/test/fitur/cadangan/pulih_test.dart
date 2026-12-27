import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/aplikasi/gerbang.dart';
import 'package:kasir/aplikasi/penyedia.dart';
import 'package:kasir/data/cadangan/berkas_cadangan.dart';
import 'package:kasir/data/cadangan/ruang_nota.dart';
import 'package:kasir/data/cadangan/tempat_cadangan.dart';
import 'package:kasir/main.dart';
import 'package:kasir/perangkat/berkas.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:material_ui/material_ui.dart';

import '../../alat.dart';
import '../../alat_aplikasi.dart';
import '../../data/alat_data.dart';
import '../../data/cadangan/alat_cadangan.dart';
import 'alat_layar_cadangan.dart';

void main() {
  setUpAll(muatHuruf);

  late TempatUji tempat;
  late JendelaUji jendela;

  Future<AplikasiUji> buka(WidgetTester tester, {bool ada = true}) {
    tempat = TempatUji();
    jendela = JendelaUji();
    return AplikasiUji.buka(
      tester,
      pembuka: true,
      ganti: [
        penyediaTempatCadangan.overrideWith((_) async => tempat),
        penyediaJendelaBerkas.overrideWithValue(ada ? jendela : null),
      ],
    );
  }

  for (final (nama, ukuran) in ukuranLayar) {
    for (final skala in [1.0, 1.5]) {
      testWidgets('muat dan mudah disentuh di $nama, huruf ${skala}x', (
        tester,
      ) async {
        final semantik = tester.ensureSemantics();
        aturLayar(tester, ukuran, skala: skala);
        final uji = await buka(tester);
        await periksaSentuh(tester);
        await uji.ketuk('Kembalikan dari cadangan');
        await periksaSentuh(tester);
        tempat.hasilPeriksa = (_) => const BukanCadangan();
        await uji.ketuk('Pilih file cadangan');
        await periksaSentuh(tester);
        tempat.hasilPeriksa = (sandi) =>
            sandi == null ? const KataSandiCadangan(salah: false) : contohIsi;
        await uji.ketuk('Pilih file cadangan');
        await periksaSentuh(tester);
        await uji.isi('Kata sandi', 'rahasia toko');
        await uji.ketuk('Buka');
        await periksaSentuh(tester);
        await uji.tutup();
        semantik.dispose();
      });
    }
  }

  testWidgets(
    'pembuka: tanpa tombol akun, dan tombol kembali kembali ke sini',
    (tester) async {
      final uji = await buka(tester);
      expect(find.textContaining('akun'), findsNothing);
      await uji.ketuk('Mulai toko baru');
      expect(find.text('Toko baru'), findsOneWidget);
      await uji.kembali();
      await uji.ketuk('Kembalikan dari cadangan');
      await uji.kembali();
      expect(find.text('Mulai toko baru'), findsOneWidget);
      // File yang tidak jadi dipakai tidak ditinggalkan.
      expect(tempat.dibersihkan, 1);
      await uji.tutup();
    },
  );

  testWidgets('pengembalian tidak ditawarkan kalau perangkatnya belum bisa', (
    tester,
  ) async {
    final uji = await buka(tester, ada: false);
    expect(find.text('Mulai toko baru'), findsOneWidget);
    expect(find.text('Kembalikan dari cadangan'), findsNothing);
    await uji.tutup();
  });

  testWidgets('isinya tampil dulu, dan belum ada yang dipakai', (tester) async {
    final uji = await buka(tester);
    await uji.ketuk('Kembalikan dari cadangan');
    await uji.ketuk('Pilih file cadangan');
    for (final teks in ['Toko Kenanga', '128', '34', '2.415']) {
      expect(find.text(teks), findsOneWidget, reason: teks);
    }
    expect(find.textContaining('24 Des 2026'), findsOneWidget);
    expect(tempat.dipakai, 0);
    await uji.ketuk('Pilih file lain');
    expect(jendela.dipilih, 2);
    await uji.kembali();
    expect(find.text('Pilih file cadangan'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('file yang tidak bisa dipakai ditolak dengan jelas', (
    tester,
  ) async {
    final uji = await buka(tester);
    await uji.ketuk('Kembalikan dari cadangan');
    for (final (salah, pesan) in <(Object, String)>[
      (const BukanCadangan(), 'bukan cadangan Kasirio, atau filenya rusak'),
      (const CadanganRusak(), 'bukan cadangan Kasirio, atau filenya rusak'),
      (const CadanganLebihBaru(), 'Perbarui Kasirio di perangkat ini'),
      (const PenyimpananPenuh(), 'Penyimpanan perangkat ini tidak cukup'),
      (const FileSystemException('x'), 'Cadangannya belum bisa dipakai'),
    ]) {
      tempat.hasilPeriksa = (_) => salah;
      await uji.ketuk('Pilih file cadangan');
      expect(find.textContaining(pesan), findsOneWidget, reason: pesan);
      expect(find.text('Pakai data ini'), findsNothing);
    }
    jendela.gagal = const GagalBerkas(penuh: true);
    await uji.ketuk('Pilih file cadangan');
    expect(
      find.textContaining('Penyimpanan perangkat ini tidak cukup'),
      findsOneWidget,
    );
    jendela
      ..gagal = null
      ..jawab = false;
    await uji.ketuk('Pilih file cadangan');
    expect(find.byType(Pesan), findsNothing);
    await uji.tutup();
  });

  testWidgets('file terkunci meminta kata sandinya', (tester) async {
    final uji = await buka(tester);
    tempat.hasilPeriksa = (sandi) => sandi == 'rahasia toko'
        ? contohIsi
        : KataSandiCadangan(salah: sandi != null);
    await uji.ketuk('Kembalikan dari cadangan');
    await uji.ketuk('Pilih file cadangan');
    expect(find.text('Cadangan ini terkunci'), findsOneWidget);
    await uji.ketuk('Buka');
    expect(find.text('Isi kata sandinya dulu.'), findsOneWidget);
    await uji.isi('Kata sandi', 'salah sekali');
    await uji.ketuk('Buka');
    expect(find.textContaining('Kata sandinya salah.'), findsOneWidget);
    await uji.isi('Kata sandi', 'rahasia toko');
    await uji.ketuk('Buka');
    expect(find.text('Periksa isi cadangan'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('gagal saat dipakai: dijelaskan, dan toko baru tetap bisa', (
    tester,
  ) async {
    final uji = await buka(tester);
    tempat.gagalPakai = const FileSystemException('terputus');
    await uji.ketuk('Kembalikan dari cadangan');
    await uji.ketuk('Pilih file cadangan');
    await uji.ketuk('Pakai data ini');
    expect(
      find.textContaining('Cadangannya belum bisa dipakai'),
      findsOneWidget,
    );
    await uji.kembali();
    await uji.siap(pin: false);
    expect(find.text('Pengaturan'), findsWidgets);
    await uji.tutup();
  });

  // Dengan file dan database sungguhan di folder sementara.
  testWidgets('dari file sampai layar ganti kasir', (tester) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    addTearDown(
      () => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false,
    );
    late TempatCadangan baru;
    late File cadangan;
    await tester.runAsync(() async {
      final lama = await folderUji();
      baru = await folderUji();
      final toko = await tokoDiFile(lama);
      cadangan = (await lama.buat(
        nama: 'contoh.kasirio',
        waktu: DateTime(2026, 12, 24, 20, 15),
      ))!.file;
      await toko.data.close();
    });
    jendela = JendelaUji()
      ..isi = (tujuan) async {
        await cadangan.copy(tujuan.path);
      };

    Future<void> sampai(String teks) async {
      for (var i = 0; i < 300; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump(const Duration(milliseconds: 30));
        if (find.text(teks).evaluate().isNotEmpty) break;
      }
      expect(find.text(teks), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 500));
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          penyediaTempatCadangan.overrideWith((_) async => baru),
          penyediaHash.overrideWithValue(const HashUji()),
          penyediaJendelaBerkas.overrideWithValue(jendela),
        ],
        child: const AplikasiKasir(Gerbang()),
      ),
    );
    await sampai('Kembalikan dari cadangan');
    await tester.tap(find.text('Kembalikan dari cadangan'));
    await sampai('Pilih file cadangan');
    await tester.tap(find.text('Pilih file cadangan'));
    await sampai('Pakai data ini');
    expect(find.text('Toko Kenanga'), findsOneWidget);
    await tester.tap(find.text('Pakai data ini'));
    await sampai('Data Toko Kenanga sudah kembali.');
    // Pemiliknya punya PIN, jadi mulai dari layar ganti kasir.
    await sampai('Siapa yang bertugas?');
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump(const Duration(seconds: 6));
    expect(tester.takeException(), isNull);
  });
}

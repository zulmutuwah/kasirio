import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const ukuranLayar = [
  ('HP 360 px', Size(360, 780)),
  ('layar lebar', Size(1366, 768)),
];

/// Test memakai huruf sungguhan, supaya lebar tulisannya benar.
Future<void> muatHuruf() async {
  Future<void> muat(String keluarga, File berkas) async {
    final isi = await berkas.readAsBytes();
    await (FontLoader(
      keluarga,
    )..addFont(Future.value(ByteData.sublistView(isi)))).load();
  }

  await muat('Plus Jakarta Sans', File('assets/huruf/PlusJakartaSans.ttf'));
  final flutter = Platform.environment['FLUTTER_ROOT'];
  final ikon = File(
    '$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  if (ikon.existsSync()) await muat('MaterialIcons', ikon);
}

void aturLayar(WidgetTester tester, Size ukuran, {double skala = 1}) {
  tester.view.physicalSize = ukuran;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = skala;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Setiap tombol punya nama dan minimal 44 px. Layarnya ditinggikan sebentar,
/// karena tombol yang terpotong tepi geseran terbaca terlalu kecil.
Future<void> periksaSentuh(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  final asli = tester.view.physicalSize;
  tester.view.physicalSize = Size(asli.width, 3000);
  await tester.pumpAndSettle();
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(
    tester,
    meetsGuideline(
      const MinimumTapTargetGuideline(
        size: Size(44, 44),
        link: 'docs/DESAIN.md',
      ),
    ),
  );
  tester.view.physicalSize = asli;
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

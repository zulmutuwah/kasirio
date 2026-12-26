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

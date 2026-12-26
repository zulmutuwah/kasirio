// Membuat tangkapan layar untuk PR:
//   flutter test tool/tangkapan_test.dart
// Hasilnya ada di build/tangkapan.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/contoh/halaman_contoh.dart';
import 'package:kasir/main.dart';
import 'package:material_ui/material_ui.dart';

import '../test/alat.dart';

void main() {
  setUpAll(muatHuruf);

  Future<void> simpan(WidgetTester tester, String nama) async {
    await tester.pumpAndSettle();
    final kotak = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('tangkapan')),
    );
    await tester.runAsync(() async {
      final gambar = await kotak.toImage(pixelRatio: 2);
      final isi = await gambar.toByteData(format: ui.ImageByteFormat.png);
      final berkas = File('build/tangkapan/$nama.png');
      await berkas.parent.create(recursive: true);
      await berkas.writeAsBytes(isi!.buffer.asUint8List());
    });
  }

  Widget bingkai(Widget halaman) => RepaintBoundary(
    key: const ValueKey('tangkapan'),
    child: AplikasiKasir(halaman),
  );

  for (final (nama, ukuran, tinggi) in [
    ('hp', const Size(360, 780), 2320.0),
    ('lebar', const Size(1366, 768), 1240.0),
  ]) {
    testWidgets('contoh tampilan $nama', (tester) async {
      debugDisableShadows = false;
      aturLayar(tester, Size(ukuran.width, tinggi));
      await tester.pumpWidget(bingkai(const HalamanContoh()));
      await simpan(tester, 'contoh-$nama');

      await tester.tap(find.text('Buka dialog'));
      await tester.pumpAndSettle();
      aturLayar(tester, ukuran);
      await simpan(tester, 'dialog-$nama');
      debugDisableShadows = true;
    });
  }
}

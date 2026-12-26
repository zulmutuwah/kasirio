// Membuat tangkapan layar untuk PR:
//   flutter test tool/tangkapan_test.dart
// Hasilnya ada di build/tangkapan.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/alat.dart';
import '../test/alat_aplikasi.dart';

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

  Widget bingkai(Widget aplikasi) =>
      RepaintBoundary(key: const ValueKey('tangkapan'), child: aplikasi);

  for (final (nama, ukuran) in [
    ('hp', const Size(360, 780)),
    ('lebar', const Size(1366, 768)),
  ]) {
    testWidgets('toko baru dan PIN $nama', (tester) async {
      aturLayar(tester, ukuran);
      final uji = await AplikasiUji.buka(tester, bingkai: bingkai);
      Future<void> potret(String layar) => simpan(tester, '$layar-$nama');

      await tester.enterText(find.byType(TextField), 'Toko Kenanga');
      await potret('1-toko-baru');
      await uji.ketuk('Pilih jenis usaha');
      await potret('2-jenis-usaha');
      await uji.ketuk('Obat dan kosmetik');
      await uji.ketuk('Lanjut');
      await uji.ketikPin('1234');
      await potret('3-buat-pin');
      for (var i = 0; i < 4; i++) {
        await uji.ketuk('Hapus');
      }
      await uji.buatPin('2580');
      await potret('4-kode');
      final kode = uji.kodeDiLayar();
      await uji.ketuk('Sudah saya simpan');
      await tester.enterText(find.byType(TextField), 'AB');
      await uji.ketuk('Selesai');
      await potret('5-pastikan');
      await uji.ketuk('Lewati');
      await tester.pump(const Duration(seconds: 6));
      await potret('6-persiapan');
      await uji.ketuk('Coba PIN');
      for (var i = 0; i < 3; i++) {
        await uji.ketikPin('0000');
        await uji.ketuk('Lanjut');
      }
      await potret('7-pin-salah');
      await uji.ketuk('Lupa PIN', di: uji.dialog);
      await potret('8-lupa-pin');
      await uji.ketuk('Pakai kode pemulihan');
      await tester.enterText(find.byType(TextField), 'AAAABBBBCCCC');
      await uji.ketuk('Lanjut');
      await potret('9-kode-salah');
      await tester.enterText(find.byType(TextField), kode);
      await uji.ketuk('Lanjut');
      await potret('10-pin-baru');
      await uji.tutup();
    });
  }
}

// Membuat tangkapan layar untuk PR:
//   flutter test tool/tangkapan_test.dart
// Hasilnya ada di build/tangkapan.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/tampilan/tampilan.dart';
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
    testWidgets('menu dan staf $nama', (tester) async {
      aturLayar(tester, ukuran);
      final uji = await AplikasiUji.buka(tester, bingkai: bingkai);
      Future<void> potret(String layar) => simpan(tester, '$layar-$nama');

      await uji.siap();
      await potret('1-pengaturan');
      await uji.bukaMenu();
      await potret('2-menu');
      await uji.ketuk('Pusat Bantuan');
      await potret('3-bantuan');
      await uji.kembali();
      await uji.ketuk('Toko', di: find.byType(Baris));
      await potret('4-toko');
      await uji.kembali();
      await uji.ketuk('Staf');
      await uji.tambahStaf('Sari Rahmawati', pin: '7391');
      await uji.tambahStaf('Dimas', tugas: 'Admin stok');
      await uji.kabarHilang();
      await potret('5-staf');
      await uji.ketuk('Tambah staf');
      await uji.isi('Nama', 'dimas');
      await uji.ketuk('Simpan', di: uji.dialog);
      await potret('6-tambah-staf');
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
      await uji.kembali();
      await uji.ketuk('Profil dan PIN');
      await potret('7-profil');
      await uji.ketuk('Ganti kasir');
      await potret('8-ganti-kasir');
      await uji.ketuk('Sari Rahmawati');
      for (var i = 0; i < 3; i++) {
        await uji.ketikPin('0000');
        await uji.ketuk('Masuk');
      }
      await potret('9-pin-salah');
      await uji.ketikPin('7391');
      await uji.ketuk('Masuk');
      await potret('10-sebagai-kasir');
      await uji.tutup();
    });
  }
}

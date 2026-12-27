import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/main.dart';
import 'package:kasir/perangkat/kamera_ponsel.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../alat.dart';
import 'kamera_uji.dart';

void main() {
  setUpAll(muatHuruf);

  late KameraUji kamera;
  late DateTime jam;
  late List<String> terbaca;

  setUp(() {
    MobileScannerPlatform.instance = kamera = KameraUji();
    jam = DateTime.utc(2026, 12, 27, 8);
    terbaca = [];
  });

  Future<void> buka(
    WidgetTester tester, {
    Future<String?> Function(String kode)? hasil,
  }) async {
    await tester.pumpWidget(
      AplikasiKasir(
        LayarKamera(
          jam: () => jam,
          terbaca: (kode) {
            terbaca.add(kode);
            return hasil?.call(kode) ?? Future.value('Teh: 1 Pcs di keranjang');
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> lihat(
    WidgetTester tester,
    String kode, {
    int lewat = 250,
  }) async {
    jam = jam.add(Duration(milliseconds: lewat));
    kamera.lihat([barcode(kode)]);
    await tester.pumpAndSettle();
  }

  test('barcode garis didahulukan, yang meragukan dilewati', () {
    expect(pilihKode([]), isNull);
    expect(pilihKode([barcode(' ')]), isNull);
    expect(pilihKode([barcode('1'), barcode('1')]), '1');
    expect(pilihKode([barcode('1'), barcode('2')]), isNull);
    expect(
      pilihKode([
        barcode('https://contoh', BarcodeFormat.qrCode),
        barcode('1'),
      ]),
      '1',
    );
    expect(pilihKode([barcode('A1', BarcodeFormat.qrCode)]), 'A1');
  });

  testWidgets('kode yang diam di depan kamera hanya dihitung sekali', (
    tester,
  ) async {
    await buka(tester);
    for (var i = 0; i < 20; i++) {
      await lihat(tester, '8990001');
    }
    expect(terbaca, ['8990001']);
    expect(find.text('Teh: 1 Pcs di keranjang'), findsOneWidget);

    // Barang lain langsung terbaca, barang yang sama setelah diangkat.
    await lihat(tester, '8990002');
    await lihat(tester, '8990002', lewat: 1500);
    expect(terbaca, ['8990001', '8990002', '8990002']);
  });

  testWidgets('selama barang sebelumnya ditangani, kode lain menunggu', (
    tester,
  ) async {
    await buka(
      tester,
      hasil: (_) async {
        await Future<void>.delayed(const Duration(seconds: 5));
        return null;
      },
    );
    kamera.lihat([barcode('1')]);
    await tester.pump();
    kamera.lihat([barcode('2')]);
    await tester.pump();
    expect(terbaca, ['1']);
    await tester.pump(const Duration(seconds: 5));
    await lihat(tester, '1');
    expect(terbaca, ['1']);
    await lihat(tester, '2');
    expect(terbaca, ['1', '2']);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('kamera ditolak, lalu diizinkan dari pengaturan HP', (
    tester,
  ) async {
    kamera.ditolak = true;
    await buka(tester);
    expect(find.text('Kamera belum diizinkan'), findsOneWidget);

    // Pertanyaan izin menutup aplikasi sebentar. Tidak ditanya berulang.
    final siklus = tester.binding;
    siklus.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    siklus.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(kamera.dinyalakan, 1);

    kamera.ditolak = false;
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      siklus.handleAppLifecycleStateChanged(s);
    }
    await tester.pumpAndSettle();
    expect(find.text('Kamera belum diizinkan'), findsNothing);
    expect(kamera.menyala, isTrue);
  });

  testWidgets('kamera mati saat aplikasi ditinggal dan saat ditutup', (
    tester,
  ) async {
    await buka(tester);
    expect(kamera.menyala, isTrue);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pumpAndSettle();
    expect(kamera.menyala, isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(kamera.menyala, isTrue);

    await tester.tap(find.byTooltip('Nyalakan senter'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Matikan senter'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    expect(kamera.menyala, isFalse);
  });

  for (final (nama, ukuran) in ukuranLayar) {
    testWidgets('muat di $nama dengan huruf besar', (tester) async {
      aturLayar(tester, ukuran);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      kamera.ditolak = true;
      await buka(tester);
      expect(tester.takeException(), isNull);
      expect(find.byType(Tombol), findsNWidgets(2));
    });
  }
}

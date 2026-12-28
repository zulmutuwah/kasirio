import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/perangkat/alat_scan.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('membaca kode tanpa menekan tombol yang sedang terpilih', (
    tester,
  ) async {
    final terbaca = <String>[];
    var ditekan = 0;
    var aktif = true;
    var jam = DateTime(2026);
    final alat = AlatScan(
      terbaca: terbaca.add,
      aktif: () => aktif,
      jam: () => jam,
    )..mulai();
    addTearDown(alat.berhenti);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              TextButton(
                autofocus: true,
                onPressed: () => ditekan++,
                child: const Text('Tombol'),
              ),
              const TextField(),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    Future<void> scan(
      String kode, {
      Duration jeda = const Duration(milliseconds: 5),
      LogicalKeyboardKey tutup = LogicalKeyboardKey.enter,
    }) async {
      for (final huruf in kode.split('')) {
        jam = jam.add(jeda);
        await tester.sendKeyEvent(
          LogicalKeyboardKey(huruf.codeUnitAt(0)),
          character: huruf,
          physicalKey: PhysicalKeyboardKey.digit1,
        );
      }
      await tester.sendKeyEvent(tutup);
    }

    await scan('8990001');
    await scan('899-2', tutup: LogicalKeyboardKey.tab);
    expect(terbaca, ['8990001', '899-2']);
    expect(ditekan, 0);

    // Diketik pelan dengan tangan: hanya huruf terakhir yang tersisa.
    terbaca.clear();
    await scan('123', jeda: const Duration(seconds: 1));
    expect(terbaca, ['3']);

    // Enter biasa tetap menekan tombol.
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(ditekan, 1);

    terbaca.clear();
    aktif = false;
    await scan('8990001');
    aktif = true;
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await scan('8990001');
    expect(terbaca, isEmpty);
  });
}

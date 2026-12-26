import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (nama, ukuran) in [
    ('HP 360 px', const Size(360, 780)),
    ('layar lebar', const Size(1366, 768)),
  ]) {
    testWidgets('halaman pertama tampil utuh di $nama', (tester) async {
      tester.view.physicalSize = ukuran;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const AplikasiKasir());

      expect(find.text('Kasirio'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

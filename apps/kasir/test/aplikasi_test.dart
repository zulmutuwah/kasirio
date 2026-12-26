import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/contoh/halaman_contoh.dart';
import 'package:kasir/main.dart';
import 'package:material_ui/material_ui.dart';

import 'alat.dart';

void main() {
  setUpAll(muatHuruf);

  for (final (nama, ukuran) in ukuranLayar) {
    for (final skala in [1.0, 1.5]) {
      testWidgets('tidak ada yang terpotong di $nama, huruf ${skala}x', (
        tester,
      ) async {
        aturLayar(tester, ukuran, skala: skala);

        await tester.pumpWidget(const AplikasiKasir(HalamanPersiapan()));
        await tester.pumpAndSettle();
        expect(find.text('Kasirio'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Lihat contoh tampilan'));
        await tester.pumpAndSettle();
        expect(find.byType(HalamanContoh), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('area sentuh dan nama tombol cukup di $nama', (tester) async {
      final semantik = tester.ensureSemantics();
      aturLayar(tester, Size(ukuran.width, 3200));
      await tester.pumpWidget(const AplikasiKasir(HalamanContoh()));
      await tester.pumpAndSettle();

      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(
            size: Size(44, 44),
            link: 'docs/DESAIN.md',
          ),
        ),
      );
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantik.dispose();
    });
  }

  test('logo di aplikasi sama dengan logo di folder merek', () {
    String isi(String p) => File(p).readAsStringSync().trim();
    expect(
      isi('assets/logo/ikon-aplikasi.svg'),
      isi('../../merek/logo/ikon-aplikasi.svg'),
    );
  });
}

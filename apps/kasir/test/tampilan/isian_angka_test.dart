import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:material_ui/material_ui.dart';

import '../alat.dart';

void main() {
  setUpAll(muatHuruf);

  Future<void> pasang(WidgetTester tester, Widget isi) => tester.pumpWidget(
    MaterialApp(
      theme: temaKasirio(),
      home: Scaffold(body: SingleChildScrollView(child: isi)),
    ),
  );

  testWidgets('rupiah diberi titik, dan kursornya tetap di tempat', (
    tester,
  ) async {
    final p = TextEditingController();
    addTearDown(p.dispose);
    await pasang(tester, IsianRupiah(label: 'Harga', pengendali: p));
    await tester.enterText(find.byType(TextField), 'Rp 1250000');
    expect(p.text, '1.250.000');
    expect(bacaRupiah(p.text), 1250000);

    // Mengetik 9 setelah angka 1.
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '19.250.000',
        selection: TextSelection.collapsed(offset: 2),
      ),
    );
    await tester.pump();
    expect(p.text, '19.250.000');
    expect(p.selection.baseOffset, 2);

    await tester.enterText(find.byType(TextField), '12345678901');
    expect(p.text, '19.250.000');
    await tester.enterText(find.byType(TextField), '');
    expect(bacaRupiah(p.text), isNull);
  });

  testWidgets('jumlah menerima titik sebagai koma', (tester) async {
    final p = TextEditingController();
    addTearDown(p.dispose);
    await pasang(tester, IsianJumlah(label: 'Jumlah', pengendali: p));
    final isian = find.byType(TextField);
    await tester.enterText(isian, '2.5');
    expect(p.text, '2,5');
    for (final salah in ['2,5,1', '2,5551', '-1', 'dua']) {
      await tester.enterText(isian, salah);
      expect(p.text, '2,5', reason: salah);
    }
  });

  test('persen dan isian ulang', () {
    expect(bacaPersen('2,5'), 250);
    expect(bacaPersen(''), isNull);
    expect(isianPersen(250), '2,5');
    expect(isianRupiah(12500), '12.500');
    expect(isianRupiah(null), '');
    expect(isianJumlah(1250500), '1250,5');
  });

  test('tanggal dan jam', () {
    expect(tulisWaktu(DateTime(2026, 8, 5, 9, 7)), '5 Agu 2026, 09.07');
  });

  testWidgets('pilihan yang panjang bisa dicari', (tester) async {
    int? dipilih;
    await pasang(
      tester,
      IsianDropdown<int>(
        label: 'Kategori',
        contoh: 'Pilih',
        daftar: {for (var i = 1; i <= 30; i++) i: 'Kategori $i'},
        terpilih: null,
        dipilih: (i) => dipilih = i,
        tambah: ('Kategori baru', () => dipilih = -1),
      ),
    );
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pump();
    expect(find.text('Tidak ada yang cocok.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '27');
    await tester.pump();
    expect(find.text('Kategori 1'), findsNothing);
    await tester.tap(find.text('Kategori 27'));
    await tester.pumpAndSettle();
    expect(dipilih, 27);
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kategori baru'));
    expect(dipilih, -1);
  });
}

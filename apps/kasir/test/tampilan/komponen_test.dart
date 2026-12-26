import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/main.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:material_ui/material_ui.dart';

import '../alat.dart';

void main() {
  setUpAll(muatHuruf);

  Future<void> tampilkan(WidgetTester tester, Widget isi) => tester.pumpWidget(
    AplikasiKasir(Scaffold(body: SingleChildScrollView(child: isi))),
  );

  group('TombolPin', () {
    late String pin;
    late int selesai;

    Future<void> pasang(
      WidgetTester tester, {
      String awal = '',
      bool aktif = true,
    }) {
      pin = awal;
      selesai = 0;
      return tampilkan(
        tester,
        StatefulBuilder(
          builder: (_, ubah) => TombolPin(
            pin: pin,
            aktif: aktif,
            berubah: (v) => ubah(() => pin = v),
            selesai: () => selesai++,
          ),
        ),
      );
    }

    testWidgets('mengisi dan menghapus', (tester) async {
      await pasang(tester);
      for (final a in ['2', '5', '0']) {
        await tester.tap(find.text(a));
        await tester.pump();
      }
      expect(pin, '250');
      await tester.tap(find.text('Hapus'));
      await tester.pump();
      expect(pin, '25');
    });

    testWidgets('berhenti di 6 angka', (tester) async {
      await pasang(tester);
      for (var i = 0; i < 8; i++) {
        await tester.tap(find.text('7'));
        await tester.pump();
      }
      expect(pin, '777777');
    });

    testWidgets('tidak menerima angka selama menunggu', (tester) async {
      await pasang(tester, awal: '12', aktif: false);
      await tester.tap(find.text('3'));
      await tester.sendKeyEvent(LogicalKeyboardKey.digit4);
      await tester.pump();
      expect(pin, '12');
    });

    testWidgets('bisa memakai papan ketik', (tester) async {
      await pasang(tester);
      await tester.pump();
      for (final k in [
        LogicalKeyboardKey.digit1,
        LogicalKeyboardKey.digit2,
        LogicalKeyboardKey.digit3,
      ]) {
        await tester.sendKeyEvent(k);
        await tester.pump();
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(selesai, 0, reason: 'PIN minimal 4 angka');

      await tester.sendKeyEvent(LogicalKeyboardKey.digit4);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect((pin, selesai), ('1234', 1));

      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      expect(pin, '123');
    });
  });

  group('Isian', () {
    testWidgets('kata sandi bisa dilihat dan ditutup lagi', (tester) async {
      await tampilkan(tester, const Isian(label: 'Kata sandi', rahasia: true));
      bool tersembunyi() =>
          tester.widget<EditableText>(find.byType(EditableText)).obscureText;

      expect(tersembunyi(), isTrue);
      await tester.tap(find.text('Lihat'));
      await tester.pump();
      expect(tersembunyi(), isFalse);
      await tester.tap(find.text('Tutup'));
      await tester.pump();
      expect(tersembunyi(), isTrue);
    });

    testWidgets('pesan salah menggantikan keterangan', (tester) async {
      await tampilkan(
        tester,
        const Isian(label: 'Nama', keterangan: 'Boleh kosong', salah: 'Isi.'),
      );
      expect(find.text('Isi.'), findsOneWidget);
      expect(find.text('Boleh kosong'), findsNothing);
    });
  });

  testWidgets('Tombol tanpa tindakan tidak bisa ditekan', (tester) async {
    await tampilkan(tester, const Tombol('Bayar', ditekan: null));
    expect(tester.widget<TextButton>(find.byType(TextButton)).enabled, isFalse);
  });

  testWidgets('Pilihan memberi tahu yang dipilih', (tester) async {
    int? hasil;
    await tampilkan(
      tester,
      Pilihan(
        daftar: const {1: 'Satu', 2: 'Dua'},
        terpilih: 1,
        dipilih: (v) => hasil = v,
      ),
    );
    await tester.tap(find.text('Dua'));
    expect(hasil, 2);
  });

  testWidgets('kabar dengan Urungkan', (tester) async {
    var urung = false;
    await tampilkan(
      tester,
      Builder(
        builder: (context) => Tombol(
          'Hapus',
          ditekan: () =>
              kabari(context, 'Terhapus.', urungkan: () => urung = true),
        ),
      ),
    );
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Urungkan'));
    expect(urung, isTrue);
  });

  for (final (nama, ukuran) in ukuranLayar) {
    testWidgets('dialog di $nama', (tester) async {
      aturLayar(tester, ukuran);
      await tampilkan(
        tester,
        Builder(
          builder: (context) => Tombol(
            'Buka',
            ditekan: () => bukaDialog<void>(
              context,
              judul: 'Judul dialog',
              isi: (_) => const Text('Isi dialog'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();

      final hp = ukuran.width <= lebarHp;
      expect(
        find.byType(BottomSheet),
        hp ? findsOneWidget : findsNothing,
        reason: 'di HP dialog muncul dari bawah',
      );
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
      expect(find.text('Isi dialog'), findsNothing);
    });
  }

  test('huruf awal nama', () {
    expect(Inisial.huruf('Kasir Utama'), 'KU');
    expect(Inisial.huruf('  sari '), 'S');
    expect(Inisial.huruf(''), '?');
  });
}

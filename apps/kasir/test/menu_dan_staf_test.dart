import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/aplikasi/versi.dart';
import 'package:kasir/data/tabel/usaha.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:material_ui/material_ui.dart';

import 'alat.dart';
import 'alat_aplikasi.dart';

void main() {
  setUpAll(muatHuruf);

  for (final (nama, ukuran) in ukuranLayar) {
    for (final skala in [1.0, 1.5]) {
      testWidgets('semua halaman muat di $nama, huruf ${skala}x', (
        tester,
      ) async {
        final semantik = tester.ensureSemantics();
        aturLayar(tester, ukuran, skala: skala);
        final uji = await AplikasiUji.buka(tester);
        Future<void> periksa() async {
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        }

        await uji.siap();
        await periksa();
        await uji.ketuk('Toko', di: find.byType(Baris));
        await periksa();
        await uji.ketuk('Pilih jenis usaha');
        await periksa();
        await uji.kembali();
        await uji.ketuk('Lainnya');
        await periksa();
        await uji.kembali();
        await uji.ketuk('Staf');
        await uji.tambahStaf('Sari Rahmawati', pin: '7391');
        await uji.ketuk('Sari Rahmawati');
        await periksa();
        await tester.tap(find.byTooltip('Tutup'));
        await tester.pumpAndSettle();
        await uji.kembali();
        for (final halaman in ['Pusat Bantuan', 'Status Akun']) {
          await uji.bukaMenu();
          await periksa();
          await uji.ketuk(halaman);
          await periksa();
        }
        await uji.kembali();
        await periksa();
        await uji.ke('Pengaturan');
        await uji.gantiKasir();
        await periksa();
        await uji.ketuk('Sari Rahmawati');
        await periksa();
        await uji.ketuk('Lupa PIN staf');
        await periksa();
        await uji.tutup();
        semantik.dispose();
      });
    }
  }

  testWidgets('ganti kasir dengan PIN, dan tetap terkunci setelah ditutup', (
    tester,
  ) async {
    final uji = await AplikasiUji.buka(tester);
    await uji.siap();
    await uji.ketuk('Staf');
    await uji.tambahStaf('Sari', pin: '7391');
    await uji.kembali();
    await uji.gantiKasir();
    expect(find.text('Siapa yang bertugas?'), findsOneWidget);

    // Menutup aplikasi atau menekan kembali tidak membuka kuncinya.
    await uji.kembali();
    await uji.bukaLagi();
    expect(find.text('Siapa yang bertugas?'), findsOneWidget);

    await uji.ketuk('Sari');
    await uji.ketikPin('2580');
    await uji.ketuk('Masuk');
    expect(find.text('PIN salah. Coba lagi.'), findsOneWidget);
    await uji.ketikPin('7391');
    await uji.ketuk('Masuk');
    expect(find.text('Sari sekarang bertugas.'), findsOneWidget);
    expect(find.text('Transaksi Kasir'), findsOneWidget);
    await uji.ke('Pengaturan');

    // Kasir tidak melihat pengaturan toko, staf, dan PIN pemilik.
    expect(find.text('Toko Kenanga'), findsNothing);
    expect(find.text('Staf'), findsNothing);
    await uji.ketuk('Profil dan PIN');
    expect(find.text('Ganti PIN'), findsNothing);
    expect(find.text('Ganti nama'), findsNothing);

    // Dibuka lagi tetap sebagai Sari, bukan pemilik.
    await uji.bukaLagi();
    await uji.ke('Pengaturan');
    expect(find.text('Staf'), findsNothing);
    await uji.gantiKasir();
    await uji.ketuk('Kasir Utama');
    await uji.ketikPin('2580');
    await uji.ketuk('Masuk');
    await uji.ke('Pengaturan');
    expect(find.text('Staf'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('salah 5 kali hanya mengunci orang itu', (tester) async {
    final uji = await AplikasiUji.buka(tester);
    await uji.siap();
    await uji.ketuk('Staf');
    await uji.tambahStaf('Sari', pin: '7391');
    await uji.tambahStaf('Dimas', tugas: 'Pengelola');
    await uji.kembali();
    await uji.gantiKasir();
    await uji.ketuk('Sari');
    for (var i = 0; i < 5; i++) {
      await uji.ketikPin('0000');
      await uji.ketuk('Masuk');
    }
    expect(find.text('Tunggu 60 detik, lalu coba lagi.'), findsOneWidget);
    // Di layar lebar daftarnya tetap terlihat. Dimas tidak punya PIN.
    await uji.ketuk('Dimas');
    expect(find.text('Dimas sekarang bertugas.'), findsOneWidget);
    await uji.ke('Pengaturan');
    expect(find.text('Toko Kenanga'), findsOneWidget);
    expect(find.text('Staf'), findsNothing);
    await uji.tutup();
  });

  testWidgets('menambah staf meminta PIN pemilik dibuat dulu', (tester) async {
    final uji = await AplikasiUji.buka(tester);
    await uji.siap(pin: false);
    await uji.ketuk('Staf');
    await uji.ketuk('Tambah staf');
    expect(find.textContaining('Supaya staf tidak bisa'), findsOneWidget);
    // Tidak jadi: tidak ada staf yang bisa ditambah.
    await uji.kembali();
    expect(find.text('Simpan'), findsNothing);
    await uji.ketuk('Tambah staf');
    await uji.buatPin('2580');

    // Langsung dilanjutkan ke isian staf.
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('Isi nama staf dulu.'), findsOneWidget);
    await uji.isi('Nama', 'kasir utama');
    await uji.isi('PIN (boleh kosong)', '12');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('PIN harus 4 sampai 6 angka.'), findsOneWidget);
    await uji.isi('PIN (boleh kosong)', '');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('Nama ini sudah dipakai.'), findsOneWidget);
    await uji.isi('Nama', 'Sari');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('Kasir, belum punya PIN'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('staf diubah, dinonaktifkan, lalu tidak bisa masuk', (
    tester,
  ) async {
    final uji = await AplikasiUji.buka(tester);
    await uji.siap();
    await uji.ketuk('Staf');
    await uji.tambahStaf('Sari');
    await uji.ketuk('Sari');
    await uji.ketuk('Admin stok', di: uji.dialog);
    await uji.isi('PIN (boleh kosong)', '7391');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('Admin stok, sudah punya PIN'), findsOneWidget);
    await uji.ketuk('Sari');
    await uji.ketuk('Nonaktifkan', di: uji.dialog);
    expect(find.text('Nonaktif'), findsOneWidget);
    await uji.kembali();
    expect(find.text('1 orang'), findsOneWidget);
    await uji.gantiKasir();
    expect(find.text('Sari'), findsNothing);
    await uji.tutup();
  });

  testWidgets('pemilik lupa PIN tanpa staf: jualan sebagai kasir', (
    tester,
  ) async {
    final uji = await AplikasiUji.buka(tester);
    await uji.siap();
    await uji.gantiKasir();
    await uji.ketuk('Kasir Utama');
    await uji.ketuk('Lupa PIN');
    await uji.ketuk('Coba PIN lagi');
    expect(find.text('PIN Kasir Utama'), findsOneWidget);
    await uji.ketuk('Lupa PIN');
    await uji.ketuk('Jualan sebagai kasir');
    expect(
      find.text('Sekarang Kasir yang bertugas. Ini tercatat.'),
      findsOneWidget,
    );
    expect(find.text('Transaksi Kasir'), findsOneWidget);
    await uji.kabarHilang();

    // Izinnya hanya kasir, dan masih bertugas setelah dibuka lagi.
    await uji.bukaLagi();
    expect(find.text('Transaksi Kasir'), findsOneWidget);
    await uji.ke('Pengaturan');
    expect(find.text('Staf'), findsNothing);
    expect(find.text('Cadangan'), findsNothing);
    await uji.gantiKasir();
    await uji.ketuk('Kasir Utama');
    await uji.ketuk('Lupa PIN');
    expect(find.text('Jualan sebagai kasir'), findsNothing);
    expect(find.textContaining('Kasir tetap bisa masuk'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('pemilik lupa PIN dan ada staf: pilih yang bertugas', (
    tester,
  ) async {
    final uji = await AplikasiUji.buka(tester);
    await uji.siap();
    await uji.ketuk('Staf');
    await uji.tambahStaf('Sari');
    await uji.tambahStaf('Dimas');
    await uji.tambahStaf('Budi', tugas: 'Admin stok');
    await uji.kembali();
    await uji.gantiKasir();
    await uji.ketuk('Kasir Utama');
    await uji.ketuk('Lupa PIN');
    expect(
      find.textContaining('Dimas dan Sari tetap bisa masuk'),
      findsOneWidget,
    );
    await uji.ketuk('Pilih siapa yang bertugas');
    expect(find.text('PIN Kasir Utama'), findsNothing);
    await uji.ketuk('Sari');
    expect(find.text('Sari sekarang bertugas.'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('ganti PIN: PIN lama diisi, lalu PIN baru yang berlaku', (
    tester,
  ) async {
    final uji = await AplikasiUji.buka(tester);
    await uji.siap();
    await uji.ketuk('Profil dan PIN');
    await uji.ketuk('Ganti PIN');
    await uji.ketikPin('2580');
    await uji.ketuk('Lanjut');
    await uji.buatPin('7391');
    await uji.ketuk('Ganti kasir');
    await uji.ketuk('Kasir Utama');
    await uji.ketikPin('2580');
    await uji.ketuk('Masuk');
    expect(find.text('PIN salah. Coba lagi.'), findsOneWidget);
    await uji.ketikPin('7391');
    await uji.ketuk('Masuk');
    expect(find.text('Transaksi Kasir'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('data toko dan nama pemilik bisa diubah', (tester) async {
    final uji = await AplikasiUji.buka(tester);
    await uji.siap(pin: false);
    await uji.ketuk('Toko', di: find.byType(Baris));
    await uji.isi('Nama toko', '');
    await uji.ketuk('Simpan');
    expect(find.text('Isi nama toko dulu.'), findsOneWidget);
    await uji.isi('Nama toko', 'Toko Melati');
    await uji.isi('Kota (boleh kosong)', 'Bandung');
    await uji.ketuk('Pilih jenis usaha');
    await uji.ketuk('Grosir');

    // Kembali tanpa menyimpan ditanya dulu.
    await uji.kembali();
    expect(find.text('Perubahan belum disimpan'), findsOneWidget);
    await uji.ketuk('Lanjut mengisi');
    await uji.ketuk('Simpan');
    expect(find.text('Toko Melati'), findsOneWidget);
    final toko = await uji.data.select(uji.data.tabelToko).getSingle();
    final usaha = await uji.data.select(uji.data.tabelUsaha).getSingle();
    expect(
      (toko.nama, toko.kota, toko.motto, usaha.jenis),
      ('Toko Melati', 'Bandung', null, JenisUsaha.grosir),
    );

    await uji.ketuk('Toko', di: find.byType(Baris));
    await uji.isi('Nama toko', 'Salah');
    await tester.pump();
    await uji.kembali();
    await uji.ketuk('Buang perubahan');
    expect(find.text('Toko Melati'), findsOneWidget);

    await uji.ketuk('Profil dan PIN');
    await uji.ketuk('Ganti nama');
    await uji.isi('Nama', 'Bu Wati');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('Bu Wati'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('menu samping dan bantuan', (tester) async {
    final uji = await AplikasiUji.buka(tester);
    await uji.siap(pin: false);
    await uji.bukaMenu();
    expect(find.text('Pemilik, Toko Kenanga'), findsOneWidget);
    expect(find.text('Kasirio versi $versiAplikasi'), findsOneWidget);
    await uji.ketuk('Pusat Bantuan');
    await tester.enterText(find.byType(TextField), 'internet');
    await tester.pump();
    expect(find.text('Apakah Kasirio butuh internet?'), findsOneWidget);
    expect(find.text('Bagaimana cara ganti kasir?'), findsNothing);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(find.text('Tidak ditemukan. Coba kata lain.'), findsOneWidget);
    // Tombol kembali membawa ke halaman awal dulu.
    await uji.kembali();
    expect(find.text('Transaksi Kasir'), findsOneWidget);
    await uji.bukaMenu();
    await uji.ketuk('Kasir Utama');
    expect(find.text('Sedang masuk'), findsOneWidget);
    await uji.tutup();
  });

  test('versi di aplikasi sama dengan pubspec', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains(
        RegExp('^version: ${RegExp.escape(versiAplikasi)}\\+', multiLine: true),
      ),
    );
  });
}

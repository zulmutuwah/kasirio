import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/contoh/halaman_contoh.dart';
import 'package:kasir/data/cadangan/ruang_nota.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/main.dart';
import 'package:material_ui/material_ui.dart';

import 'alat.dart';
import 'alat_aplikasi.dart';

void main() {
  setUpAll(muatHuruf);

  for (final (nama, ukuran) in ukuranLayar) {
    for (final skala in [1.0, 1.5]) {
      testWidgets('seluruh alur muat di $nama, huruf ${skala}x', (
        tester,
      ) async {
        aturLayar(tester, ukuran, skala: skala);
        final uji = await AplikasiUji.buka(tester);

        await uji.ketuk('Lanjut');
        expect(
          find.text('Isi nama toko dulu. Nama ini tampil di struk.'),
          findsOneWidget,
        );
        await uji.ketuk('Pilih jenis usaha');
        await uji.ketuk('Obat dan kosmetik');
        await uji.ketuk('Tambah nomor HP dan alamat');
        await uji.isiToko();

        expect(find.text('Toko siap dipakai.'), findsOneWidget);
        await uji.ke('Pengaturan');
        await uji.ketuk('Profil dan PIN');
        await uji.kabarHilang();
        await uji.ketuk('Buat PIN');
        await uji.buatPin('2580');
        await uji.kabarHilang();
        await uji.ketuk('Ganti PIN');
        await uji.ketuk('Lupa PIN', di: uji.dialog);
        expect(find.text('Lupa PIN pemilik'), findsOneWidget);
        await uji.ketuk('Kembali');
        await uji.ketuk('Ganti kasir');
        await uji.ketuk('Kasir Utama');
        await uji.ketuk('Lupa PIN');
        await uji.ketuk('Jualan sebagai kasir');
        expect(find.text('Transaksi Kasir'), findsOneWidget);
        await uji.tutup();
      });
    }

    testWidgets('area sentuh dan nama tombol cukup di $nama', (tester) async {
      final semantik = tester.ensureSemantics();
      Future<void> periksa() async {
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
      }

      aturLayar(tester, Size(ukuran.width, 3200));
      await tester.pumpWidget(const AplikasiKasir(HalamanContoh()));
      await tester.pumpAndSettle();
      await periksa();
      await tester.pumpWidget(const SizedBox());

      final uji = await AplikasiUji.buka(tester);
      await uji.ketuk('Pilih jenis usaha');
      await periksa();
      await uji.isiToko();
      await uji.ke('Pengaturan');
      await uji.ketuk('Profil dan PIN');
      await uji.ketuk('Buat PIN');
      await periksa();
      await uji.buatPin('2580');
      await uji.ketuk('Lupa PIN');
      await periksa();
      await uji.tutup();
      semantik.dispose();
    });
  }

  testWidgets('toko tersimpan, dan langsung ke Kasir tanpa PIN', (
    tester,
  ) async {
    final uji = await AplikasiUji.buka(tester);
    await uji.ketuk('Pilih jenis usaha');
    await uji.ketuk('Kelontong');
    await uji.ketuk('Tambah nomor HP dan alamat');
    await tester.enterText(find.byType(TextField).at(1), '0812-0000-0000');
    await uji.isiToko();
    final toko = await uji.data.select(uji.data.tabelToko).getSingle();
    expect(
      (toko.nama, toko.telepon, toko.alamat),
      ('Toko Kenanga', '0812-0000-0000', null),
    );

    expect(find.text('Transaksi Kasir'), findsOneWidget);

    await uji.bukaLagi();
    expect(find.text('Transaksi Kasir'), findsOneWidget);
    await uji.ke('Pengaturan');
    await uji.ketuk('Profil dan PIN');
    await uji.ketuk('Buat PIN');
    expect(find.text('Buat PIN pemilik'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('PIN harus diulangi sama, dan diingatkan dicatat', (
    tester,
  ) async {
    final uji = await AplikasiUji.buka(tester);
    await uji.siap(pin: false);
    await uji.ketuk('Profil dan PIN');
    expect(find.text('Lupa PIN'), findsNothing);
    await uji.ketuk('Buat PIN');
    const catat = 'Catat PIN ini. Kalau lupa, PIN belum bisa dibuat ulang.';
    expect(find.text(catat), findsOneWidget);
    await uji.ketikPin('1234');
    expect(find.text('PIN ini mudah ditebak orang lain.'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await uji.ketuk('Hapus');
    }
    await uji.ketikPin('2580');
    await uji.ketuk('Lanjut');
    expect(find.text(catat), findsOneWidget);
    await uji.ketikPin('2581');
    await uji.ketuk('Simpan PIN');
    expect(find.text('PIN-nya tidak sama. Coba ulangi.'), findsOneWidget);

    // Tombol kembali mengulang dari awal, belum menyimpan apa pun.
    await uji.kembali();
    expect(find.text('Buat PIN pemilik'), findsOneWidget);
    await uji.buatPin('2580');
    expect(find.text('PIN pemilik sudah aktif.'), findsOneWidget);
    expect(find.text('Sudah dibuat'), findsOneWidget);
    expect(find.text('Lupa PIN'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('PIN salah 5 kali menunggu, lalu bisa lagi', (tester) async {
    final uji = await AplikasiUji.buka(tester);
    await uji.siap();
    await uji.ketuk('Profil dan PIN');
    await uji.ketuk('Ganti PIN');
    for (final pesan in [
      'PIN salah. Coba lagi.',
      'PIN salah. Coba lagi.',
      'PIN salah. Sisa 2 kali coba.',
      'PIN salah. Sisa 1 kali coba.',
      'Tunggu 60 detik, lalu coba lagi.',
    ]) {
      await uji.ketikPin('0000');
      await uji.ketuk('Lanjut');
      expect(find.text(pesan), findsOneWidget);
    }
    // Menutup dialog tidak menghapus waktu tunggunya.
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
    uji.maju(const Duration(seconds: 30));
    await uji.ketuk('Ganti PIN');
    expect(find.text('Tunggu 30 detik, lalu coba lagi.'), findsOneWidget);

    uji.maju(const Duration(seconds: 30));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Tunggu 29 detik, lalu coba lagi.'), findsOneWidget);
    for (var i = 0; i < 29; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await uji.ketikPin('2580');
    await uji.ketuk('Lanjut');
    expect(find.text('Buat PIN baru'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('lupa PIN saat pemilik masih masuk: jangan ganti kasir', (
    tester,
  ) async {
    final uji = await AplikasiUji.buka(tester);
    await uji.siap();
    await uji.ketuk('Profil dan PIN');
    await uji.ketuk('Ganti PIN');
    await uji.ketuk('Lupa PIN', di: uji.dialog);
    expect(find.textContaining('Anda masih masuk'), findsOneWidget);
    expect(find.textContaining('Jangan ganti kasir dulu.'), findsOneWidget);
    expect(find.text('Jualan sebagai kasir'), findsNothing);
    expect(find.text('Pilih siapa yang bertugas'), findsNothing);
    await uji.ketuk('Kembali');
    expect(find.text('Profil dan PIN'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('data yang gagal dibuka bisa dicoba lagi', (tester) async {
    final uji = await AplikasiUji.buka(tester, gagal: [Exception('rusak')]);
    expect(find.text('Data toko belum bisa dibuka'), findsOneWidget);
    await uji.ketuk('Coba lagi');
    expect(find.text('Mulai toko baru'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('tidak ada ruang untuk cadangan sebelum versi baru', (
    tester,
  ) async {
    final uji = await AplikasiUji.buka(
      tester,
      gagal: [const PenyimpananPenuh()],
    );
    expect(find.text('Penyimpanan perangkat habis'), findsOneWidget);
    expect(
      find.textContaining('Jangan menghapus aplikasi Kasirio'),
      findsOneWidget,
    );
    await uji.ketuk('Coba lagi');
    expect(find.text('Mulai toko baru'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('data dari aplikasi yang lebih baru tidak disentuh', (
    tester,
  ) async {
    final uji = await AplikasiUji.buka(
      tester,
      gagal: [const DataLebihBaru(2, 1)],
    );
    expect(find.text('Aplikasinya terlalu lama'), findsOneWidget);
    await uji.tutup();
  });

  test('logo di aplikasi sama dengan logo di folder merek', () {
    String isi(String p) => File(p).readAsStringSync().trim();
    expect(
      isi('assets/logo/ikon-aplikasi.svg'),
      isi('../../merek/logo/ikon-aplikasi.svg'),
    );
  });
}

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

        await uji.buatPin('2580');
        await uji.ketuk('Sudah saya simpan');
        await uji.ketuk('Lewati');
        await uji.ke('Pengaturan');
        await uji.ketuk('Profil dan PIN');
        await uji.ketuk('Ganti PIN');
        await uji.ketuk('Lupa PIN', di: uji.dialog);
        await uji.ketuk('Pakai kode pemulihan');
        expect(find.text('Masukkan kode pemulihan'), findsOneWidget);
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
      await periksa();
      await uji.buatPin('2580');
      await periksa();
      await uji.ketuk('Sudah saya simpan');
      await periksa();
      await uji.tutup();
      semantik.dispose();
    });
  }

  testWidgets('toko tersimpan, dan PIN bisa dilewati', (tester) async {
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

    await uji.ketuk('Nanti saja');
    expect(find.text('PIN bisa dibuat saat dibutuhkan.'), findsOneWidget);
    expect(find.text('Transaksi Kasir'), findsOneWidget);

    // Dibuka lagi: langsung ke halaman utama, tidak menawarkan PIN lagi.
    await uji.bukaLagi();
    expect(find.text('Transaksi Kasir'), findsOneWidget);
    await uji.ke('Pengaturan');
    await uji.ketuk('Profil dan PIN');
    await uji.ketuk('Buat PIN');
    expect(find.text('Buat PIN pemilik'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('PIN harus diulangi sama, lalu kode dipastikan', (tester) async {
    final uji = await AplikasiUji.buka(tester);
    await uji.isiToko();
    await uji.ketikPin('1234');
    expect(find.text('PIN ini mudah ditebak orang lain.'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await uji.ketuk('Hapus');
    }
    await uji.ketikPin('2580');
    await uji.ketuk('Lanjut');
    await uji.ketikPin('2581');
    await uji.ketuk('Simpan PIN');
    expect(find.text('PIN-nya tidak sama. Coba ulangi.'), findsOneWidget);
    await uji.ketikPin('2580');
    await uji.ketuk('Simpan PIN');

    final kode = uji.kodeDiLayar();
    await uji.ketuk('Salin');
    expect(uji.disalin, kode);

    // Tombol kembali tidak boleh menghilangkan kodenya.
    await uji.kembali();
    expect(uji.kodeDiLayar(), kode);

    await uji.ketuk('Sudah saya simpan');
    await tester.enterText(find.byType(TextField), 'AAAA');
    await uji.ketuk('Selesai');
    expect(
      find.text('Belum cocok. Lihat lagi kode yang Anda simpan.'),
      findsOneWidget,
    );
    await uji.ketuk('Lihat kodenya lagi');
    expect(uji.kodeDiLayar(), kode);
    await uji.ketuk('Sudah saya simpan');
    await tester.enterText(
      find.byType(TextField),
      kode.substring(10).toLowerCase(),
    );
    await uji.ketuk('Selesai');
    expect(find.text('Toko siap dipakai.'), findsOneWidget);
    await uji.ke('Pengaturan');
    await uji.ketuk('Profil dan PIN');
    expect(find.textContaining('Sudah disimpan.'), findsOneWidget);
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

  testWidgets('lupa PIN: kode, PIN baru, dan tidak ditanya dua kali', (
    tester,
  ) async {
    final uji = await AplikasiUji.buka(tester);
    await uji.isiToko();
    await uji.buatPin('2580');
    final kode = uji.kodeDiLayar();
    await uji.ketuk('Sudah saya simpan');
    await uji.ketuk('Lewati');
    await uji.ke('Pengaturan');
    await uji.ketuk('Profil dan PIN');
    expect(find.textContaining('Belum dipastikan tersimpan.'), findsOneWidget);

    await uji.ketuk('Ganti PIN');
    await uji.ketuk('Lupa PIN', di: uji.dialog);
    await uji.ketuk('Pakai kode pemulihan');
    await tester.enterText(find.byType(TextField), 'k7qm');
    await uji.ketuk('Lanjut');
    expect(
      find.text('Kodenya 12 huruf dan angka. Baru terisi 4.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), 'AAAABBBBCCCC');
    await uji.ketuk('Lanjut');
    expect(
      find.text('Kodenya tidak cocok. Periksa lagi hurufnya.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), kode);
    await uji.ketuk('Lanjut');
    expect(find.text('Buat PIN baru'), findsOneWidget);
    await uji.buatPin('7391');
    final kodeBaru = uji.kodeDiLayar();
    expect(kodeBaru, isNot(kode));
    await uji.ketuk('Sudah saya simpan');
    await tester.enterText(find.byType(TextField), kodeBaru.substring(10));
    await uji.ketuk('Selesai');
    // PIN-nya sudah baru, jadi Ganti PIN tidak dilanjutkan lagi.
    expect(find.text('Profil dan PIN'), findsOneWidget);
    expect(find.textContaining('Sudah disimpan.'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('kode baru meminta PIN dulu', (tester) async {
    final uji = await AplikasiUji.buka(tester);
    await uji.isiToko();
    await uji.buatPin('2580');
    final kode = uji.kodeDiLayar();
    await uji.ketuk('Sudah saya simpan');
    await uji.ketuk('Lewati');
    await uji.ke('Pengaturan');
    await uji.ketuk('Profil dan PIN');
    await uji.ketuk('Buat kode pemulihan baru');
    expect(find.text('Untuk membuat kode pemulihan baru.'), findsOneWidget);
    await uji.ketikPin('2580');
    await uji.ketuk('Lanjut');
    expect(uji.kodeDiLayar(), isNot(kode));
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

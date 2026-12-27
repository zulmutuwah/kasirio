import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:kasir/aplikasi/sambungan_pesanan.dart';
import 'package:kasir/aplikasi/sambungan_struk.dart';
import 'package:kasir/data/setelan_kasir.dart';
import 'package:kasir/data/simpanan/simpanan_cara_bayar.dart';
import 'package:kasir/data/simpanan/simpanan_pengaturan.dart';
import 'package:kasir/data/tabel/pembayaran.dart';
import 'package:kasir/fitur/kasir/bayar/layar_bayar.dart';
import 'package:kasir/fitur/kasir/bayar/layar_selesai.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:material_ui/material_ui.dart';

import '../../alat.dart';
import '../../alat_aplikasi.dart';
import '../../data/alat_data.dart';
import '../../data/alat_jualan.dart';
import '../../data/alat_nota.dart';

void main() {
  setUpAll(muatHuruf);

  String rp(int n) => tulisRupiah(n);

  /// Kasir dengan satu barang seharga Rp 14.000 di keranjang.
  Future<(AplikasiUji, TokoUji)> siap(
    WidgetTester tester, {
    Size ukuran = const Size(360, 780),
    double skala = 1,
    bool keBayar = true,
  }) async {
    aturLayar(tester, ukuran, skala: skala);
    final uji = await AplikasiUji.buka(tester);
    await uji.siap(halaman: 'Transaksi Kasir');
    final toko = await TokoUji.dariData(uji.data);
    final id = await toko.barang('Teh', hargaJual: 14000);
    await toko.stok(id, 9000);
    await toko.pelanggan('Bu Rina');
    await tester.pumpAndSettle();
    await uji.ketuk('Teh');
    if (find.text('Lanjut').evaluate().isNotEmpty) await uji.ketuk('Lanjut');
    if (keBayar) await uji.ketuk('Bayar');
    return (uji, toko);
  }

  Future<void> tekan(AplikasiUji uji, List<String> angka) async {
    for (final a in angka) {
      await uji.ketuk(a, di: find.byType(PapanAngka));
    }
  }

  Finder tombol(String teks) => find.widgetWithText(Tombol, teks);
  bool bisa(WidgetTester tester, String teks) =>
      tester.widget<Tombol>(tombol(teks)).ditekan != null;

  for (final (nama, ukuran) in ukuranLayar) {
    for (final skala in [1.0, 1.5]) {
      testWidgets('muat dan mudah disentuh di $nama, huruf ${skala}x', (
        tester,
      ) async {
        final semantik = tester.ensureSemantics();
        final (uji, _) = await siap(tester, ukuran: ukuran, skala: skala);

        await periksaSentuh(tester);
        for (final cara in ['QRIS', 'Bagi dua', 'Kasbon']) {
          await uji.ketuk(cara);
          await periksaSentuh(tester);
        }
        await uji.ketuk('Tunai');
        await uji.ketuk('20.000');
        await periksaSentuh(tester);
        await uji.ketuk('Selesaikan');
        expect(find.byType(LayarSelesai), findsOneWidget);
        await periksaSentuh(tester);
        await uji.tutup();
        semantik.dispose();
      });
    }
  }

  testWidgets('uang pas di HP: tiga ketukan sejak barang masuk keranjang', (
    tester,
  ) async {
    final (uji, toko) = await siap(tester);
    // Lanjut dan Bayar sudah ditekan.
    await uji.ketuk('Selesaikan');
    expect(find.text('Nota tersimpan'), findsOneWidget);
    expect(find.text('Kembalian'), findsNothing);
    await uji.ketuk('Transaksi baru');
    // Kembali ke daftar barang, bukan keranjang kosong.
    expect(find.text('Transaksi Kasir'), findsOneWidget);
    expect(find.text('Teh'), findsOneWidget);
    expect(await toko.banyak('nota'), 1);
    await uji.tutup();
  });

  testWidgets('papan angka mengganti uang pas, lalu kembaliannya tampil', (
    tester,
  ) async {
    final (uji, toko) = await siap(tester);
    await tekan(uji, ['1', '0', '000']);
    expect(find.text('Uangnya masih kurang ${rp(4000)}.'), findsOneWidget);
    expect(bisa(tester, 'Selesaikan'), isFalse);
    await tekan(uji, ['Hapus', 'Hapus', 'Hapus', 'Hapus', '5', '000']);
    expect(find.text(rp(1000)), findsOneWidget);
    await uji.ketuk('50.000');
    expect(find.text('Kembalian'), findsOneWidget);
    expect(find.text(rp(36000)), findsOneWidget);
    await uji.ketuk('Selesaikan');
    expect(find.text(rp(36000)), findsOneWidget);
    final bayar = await uji.data.select(uji.data.tabelNotaBayar).getSingle();
    expect((bayar.jumlah, bayar.diterima), (14000, 50000));
    expect(await toko.banyak('keranjang_baris'), 0);
    await uji.tutup();
  });

  testWidgets('papan ketik komputer mengganti uang pas', (tester) async {
    final (uji, _) = await siap(tester, ukuran: const Size(1366, 768));
    final isian = tester.widget<TextField>(find.byType(TextField));
    expect(isian.keyboardType, TextInputType.none);
    expect(isian.controller!.selection.textInside('14.000'), '14.000');
    await tester.enterText(find.byType(TextField), '20000');
    await tester.pump();
    expect(isian.controller!.text, '20.000');
    expect(find.text(rp(6000)), findsOneWidget);
    // Enter dari alat scan tidak menyimpan nota.
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.byType(LayarBayar), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('tekan Selesaikan dua kali hanya membuat satu nota', (
    tester,
  ) async {
    final (uji, toko) = await siap(tester);
    final titik = tester.getCenter(tombol('Selesaikan'));
    await tester.tapAt(titik);
    await tester.tapAt(titik);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(find.byType(LayarSelesai), findsOneWidget);
    expect(await toko.banyak('nota'), 1);
    await uji.tutup();
  });

  testWidgets('gagal menyimpan: keranjang utuh dan bisa diulang', (
    tester,
  ) async {
    final (uji, toko) = await siap(tester);
    await uji.data.customStatement(
      'CREATE TRIGGER gagal_uji BEFORE INSERT ON nota '
      "BEGIN SELECT RAISE(ABORT, 'gagal uji'); END",
    );
    await uji.ketuk('Selesaikan');
    expect(find.textContaining('keranjangnya masih utuh'), findsOneWidget);
    expect(await toko.banyak('nota'), 0);
    expect(await toko.banyak('keranjang_baris'), 1);

    await uji.data.customStatement('DROP TRIGGER gagal_uji');
    await uji.ketuk('Selesaikan');
    expect(find.text('Nota tersimpan'), findsOneWidget);
    expect(await toko.banyak('nota'), 1);
    await uji.tutup();
  });

  testWidgets('bagi dua: jumlah kedua mengikuti sisanya', (tester) async {
    final (uji, _) = await siap(tester);
    await uji.ketuk('Bagi dua');
    expect(find.text('Isi jumlah untuk kedua cara bayar.'), findsOneWidget);
    await tekan(uji, ['4', '000']);
    expect(find.text('10.000'), findsOneWidget);
    expect(bisa(tester, 'Selesaikan'), isTrue);
    // Memilih cara yang sama menukar keduanya.
    await uji.ketuk('QRIS', di: find.byType(IsianDropdown<String>));
    await uji.ketuk('Tunai', di: find.byType(IsianDropdown<String>).last);
    await uji.ketuk('Selesaikan');
    final bayar = await uji.data.select(uji.data.tabelNotaBayar).get();
    expect(
      [for (final b in bayar) (b.jenis, b.jumlah)],
      [(JenisBayar.qris, 4000), (JenisBayar.tunai, 10000)],
    );
    await uji.tutup();
  });

  testWidgets('sisa tunai menjadi kasbon pelanggan', (tester) async {
    final (uji, _) = await siap(tester);
    await tekan(uji, ['5', '000']);
    await uji.ketuk('Catat sisa ${rp(9000)} sebagai kasbon');
    expect(find.text('Pilih pelanggan yang berhutang dulu.'), findsOneWidget);
    expect(bisa(tester, 'Selesaikan'), isFalse);
    await uji.ketuk('Pilih pelanggan');
    await uji.ketuk('Bu Rina', di: uji.dialog);
    await uji.ketuk('Tanpa batas');
    await uji.ketuk('Isi sendiri');
    expect(find.textContaining('Isi jatuh temponya'), findsOneWidget);
    await uji.isi('Berapa hari lagi', '45');
    await tester.pumpAndSettle();
    expect(find.text(rp(9000)), findsOneWidget);
    await uji.ketuk('Selesaikan');
    expect(find.text('Jatuh tempo'), findsOneWidget);
    expect(find.text('Bu Rina'), findsOneWidget);
    final kasbon = await uji.data
        .select(uji.data.tabelKasbonCatatan)
        .getSingle();
    expect(kasbon.jumlah, 9000);
    expect(kasbon.jatuhTempo, isNotNull);
    await uji.tutup();
  });

  testWidgets('kasbon dimatikan dan cara bayar berpotongan', (tester) async {
    final (uji, toko) = await siap(tester, keBayar: false);
    final cara = SimpananCaraBayar(uji.data);
    for (final jenis in [JenisBayar.tunai, JenisBayar.transfer]) {
      final c = await toko.caraBayar(jenis);
      await cara.ubah(toko.tempat, toko.pemilik, c.id, aktif: false);
    }
    await SimpananPengaturan(uji.data)
        .simpan(toko.tempat, toko.pemilik, SetelanKasir.kasbon, false);
    await tester.pumpAndSettle();
    await uji.ketuk('Bayar');
    expect(find.text('Kasbon'), findsNothing);
    expect(find.text('Tunai'), findsNothing);
    expect(find.textContaining('dengan QRIS toko'), findsOneWidget);
    await uji.ketuk('Selesaikan');
    expect(find.text('Nota tersimpan'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('nota bertotal nol langsung bisa diselesaikan', (tester) async {
    final (uji, toko) = await siap(tester, keBayar: false);
    await uji.ketuk('Diskon');
    await uji.isi('Besar diskon (%)', '100');
    await uji.ketuk('Pakai diskon ini');
    await uji.ketuk('Bayar');
    expect(find.text('Tidak ada yang perlu dibayar.'), findsOneWidget);
    await uji.ketuk('Selesaikan');
    expect(find.text('Nota tersimpan'), findsOneWidget);
    expect(await toko.banyak('nota_bayar'), 0);
    await uji.tutup();
  });

  testWidgets('titik sambung struk dan pesanan', (tester) async {
    aturLayar(tester, const Size(360, 780));
    final uji = await AplikasiUji.buka(tester);
    final kejadian = <String>[];
    uji.ganti = [
      penyediaSambunganStruk.overrideWithValue(
        SambunganStruk(
          cetak: (_, n) async => kejadian.add('cetak ${n.nota.total}'),
          kabar: (n) => const Text('Struk belum tercetak'),
        ),
      ),
      penyediaSambunganPesanan.overrideWithValue(
        SambunganPesanan(
          tahan: (_) async => kejadian.add('tahan'),
          setelahBayar: (_, _, n) async => kejadian.add('pesanan'),
        ),
      ),
    ];
    await uji.bukaLagi();
    await uji.siap(halaman: 'Transaksi Kasir');
    final toko = await TokoUji.dariData(uji.data);
    await toko.barang('Teh', hargaJual: 14000);
    await tester.pumpAndSettle();
    await uji.ketuk('Teh');
    await uji.ketuk('Lanjut');
    await uji.ketuk('Tahan');
    await uji.ketuk('Bayar');
    await uji.ketuk('Selesaikan');
    expect(find.text('Bagikan struk'), findsNothing);
    await uji.ketuk('Cetak struk');
    expect(kejadian, ['tahan', 'pesanan', 'cetak 14000']);
    expect(
      tester.getTopLeft(find.text('Struk belum tercetak')).dy,
      greaterThan(tester.getTopLeft(find.text('Transaksi baru')).dy),
    );
    await uji.tutup();
  });
}

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:kasir/aplikasi/sambungan.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/setelan_kasir.dart';
import 'package:kasir/data/simpanan/simpanan_pengaturan.dart';
import 'package:kasir/data/tabel/umum.dart';
import 'package:kasir/fitur/kasir/kendali_keranjang.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../alat.dart';
import '../../alat_aplikasi.dart';
import '../../data/alat_data.dart';
import '../../data/alat_jualan.dart';
import '../../perangkat/kamera_uji.dart';

void main() {
  setUpAll(muatHuruf);

  Future<String> barang(
    AplikasiUji uji,
    String nama, {
    String? kode,
    int harga = 10000,
    int beli = 6000,
    int stok = 10000,
    String satuan = 'Pcs',
  }) async {
    final toko = await TokoUji.dari(uji.data);
    final id = await toko.barang(nama, kode: kode, hargaJual: harga);
    final d = uji.data;
    await (d.update(d.tabelBarang)..where((t) => t.id.equals(id))).write(
      TabelBarangCompanion(hargaBeli: Value(beli), satuan: Value(satuan)),
    );
    if (stok != 0) await toko.stok(id, stok);
    await uji.tester.pumpAndSettle();
    return id;
  }

  Future<void> atur<T>(AplikasiUji uji, Setelan<T> setelan, T nilai) async {
    final toko = await TokoUji.dari(uji.data);
    await SimpananPengaturan(uji.data)
        .simpan(toko.tempat, toko.pemilik, setelan, nilai);
    await uji.tester.pumpAndSettle();
  }

  String rp(int n) => tulisRupiah(n);

  Future<void> ketukTanda(WidgetTester tester, String tanda) async {
    await tester.ensureVisible(find.byTooltip(tanda));
    await tester.tap(find.byTooltip(tanda));
    await tester.pumpAndSettle();
  }

  for (final (nama, ukuran) in ukuranLayar) {
    for (final skala in [1.0, 1.5]) {
      testWidgets('muat dan mudah disentuh di $nama, huruf ${skala}x', (
        tester,
      ) async {
        final semantik = tester.ensureSemantics();
        aturLayar(tester, ukuran, skala: skala);
        final uji = await AplikasiUji.buka(tester);
        Future<void> periksa() async {
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(
            tester,
            meetsGuideline(
              const MinimumTapTargetGuideline(
                size: Size(44, 44),
                link: 'docs/DESAIN.md',
              ),
            ),
          );
        }

        await uji.siap(halaman: 'Transaksi Kasir');
        expect(find.text('Belum ada barang'), findsOneWidget);
        await periksa();
        await barang(uji, 'Beras Pandan Wangi Cap Bunga 5 kg', harga: 78500);
        await barang(uji, 'Telur', satuan: 'kg', harga: 28000, stok: 1000);
        await atur(uji, SetelanKasir.jualNominal, true);
        await atur(uji, SetelanKasir.nomorMeja, true);
        await atur(uji, SetelanKasir.perkiraanUntung, true);
        await atur(uji, SetelanKasir.lihatHargaBeli, true);
        await periksa();
        await uji.ketuk('Telur');
        await periksa();
        await uji.ketuk('1½');
        await uji.ketuk('Tambahkan', di: uji.dialog);
        await uji.ketuk('Beras Pandan Wangi Cap Bunga 5 kg');
        await periksa();
        await atur(uji, SetelanKasir.tampilan, TampilanBarang.kotak);
        await periksa();
        if (find.text('Lanjut').evaluate().isNotEmpty) {
          await uji.ketuk('Lanjut');
        }
        await periksa();
        for (final t in ['Pelanggan', 'Meja', 'Diskon', 'Pajak', 'Biaya']) {
          await uji.ketuk(t);
          await periksa();
          await tester.tap(find.byTooltip('Tutup'));
          await tester.pumpAndSettle();
        }
        await uji.ketuk('Telur', di: find.byType(Kartu));
        await periksa();
        await tester.tap(find.byTooltip('Tutup'));
        await tester.pumpAndSettle();
        await uji.tutup();
        semantik.dispose();
      });
    }
  }

  testWidgets('HP: pilih barang, buka keranjang, lalu pulih setelah mati', (
    tester,
  ) async {
    aturLayar(tester, const Size(360, 780));
    final uji = await AplikasiUji.buka(tester);
    await uji.siap(halaman: 'Transaksi Kasir');
    await barang(uji, 'Teh Botol', harga: 5000);
    await barang(uji, 'Sabun', harga: 4000);
    await uji.ketuk('Teh Botol');
    await uji.ketuk('Teh Botol');
    await uji.ketuk('Sabun');
    expect(find.text('2 barang'), findsOneWidget);
    expect(find.text(rp(14000)), findsOneWidget);

    await uji.ketuk('Lanjut');
    expect(find.text('Keranjang'), findsOneWidget);
    // Pembayaran belum disambungkan.
    expect(find.text('Bayar'), findsNothing);
    expect(find.text('Tahan'), findsNothing);

    await ketukTanda(tester, 'Hapus Sabun');
    expect(find.text('1 barang'), findsOneWidget);
    await uji.ketuk('Urungkan');
    expect(find.text('2 barang'), findsOneWidget);

    await uji.bukaLagi();
    expect(find.text('2 barang'), findsOneWidget);
    await uji.ketuk('Lanjut');
    expect(find.textContaining('Keranjang terakhir dibuka'), findsOneWidget);

    // Tombol kembali menutup keranjang dulu.
    await uji.kembali();
    expect(find.text('Transaksi Kasir'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('kasir kosong: ketik harga saja', (tester) async {
    aturLayar(tester, const Size(1366, 768));
    final uji = await AplikasiUji.buka(tester);
    await uji.siap(halaman: 'Transaksi Kasir');
    // Halaman Barang belum disambungkan.
    expect(find.text('Tambah barang'), findsNothing);
    expect(find.text('Langkah pertama'), findsNothing);
    await uji.ketuk('Ketik harga saja');
    await uji.ketuk('Tambahkan', di: uji.dialog);
    expect(find.text('Isi harganya dulu.'), findsOneWidget);
    await uji.isi('Harga', '1500000');
    expect(find.text('1.500.000'), findsOneWidget);
    await uji.ketuk('Tambahkan', di: uji.dialog);
    expect(find.text('Barang lain'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('titik sambung: tambah barang, langkah pertama, dan bayar', (
    tester,
  ) async {
    aturLayar(tester, const Size(1366, 768));
    final diminta = <String?>[];
    final dibayar = <KeranjangSiap>[];
    final uji = await AplikasiUji.buka(tester);
    uji.ganti = [
      penyediaSambunganKasir.overrideWithValue(
        SambunganKasir(
          tambahBarang: (_, {String? kode}) async => diminta.add(kode),
          bayar: (_, siap) async => dibayar.add(siap),
        ),
      ),
    ];
    await uji.bukaLagi();
    await uji.siap(halaman: 'Transaksi Kasir');
    expect(find.text('Langkah pertama'), findsOneWidget);
    await uji.ketuk('Tambah barang pertama');
    expect(diminta, [null]);

    await barang(uji, 'Teh', kode: 'TEH-1');
    expect(find.text('Sudah'), findsOneWidget);
    await ketukTanda(tester, 'Tutup panduan');
    expect(find.text('Langkah pertama'), findsNothing);

    await uji.ketuk('Teh');
    await uji.ketuk('Bayar');
    expect(dibayar.single.total.total, 10000);
    await uji.tutup();
  });

  testWidgets('alat scan menambah barang, kode asing ditanyakan', (
    tester,
  ) async {
    aturLayar(tester, const Size(1366, 768));
    final uji = await AplikasiUji.buka(tester);
    await uji.siap(halaman: 'Transaksi Kasir');
    await barang(uji, 'Teh', kode: '8990001');
    Future<void> scan(String kode) async {
      for (final h in kode.split('')) {
        await tester.sendKeyEvent(
          LogicalKeyboardKey(h.codeUnitAt(0)),
          character: h,
          physicalKey: PhysicalKeyboardKey.digit1,
        );
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
    }

    await scan('8990001');
    await scan('8990001');
    expect(find.text('2 Pcs'), findsOneWidget);
    await scan('777');
    expect(find.text('Barang belum ada'), findsOneWidget);
    // Selama ditanya, alat scan tidak menambah apa pun.
    await scan('8990001');
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
    expect(find.text('2 Pcs'), findsOneWidget);

    // Scan selagi kolom cari dipilih, lalu mencari nama biasa.
    final cari = find.byType(TextField);
    await tester.enterText(cari, '8990001');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(find.text('3 Pcs'), findsOneWidget);
    expect(tester.widget<TextField>(cari).controller!.text, isEmpty);
    await tester.enterText(cari, 'kopi');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(find.text('Barang tidak ditemukan'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('scan kamera menambah barang dan bertanya di depannya', (
    tester,
  ) async {
    final kamera = KameraUji();
    MobileScannerPlatform.instance = kamera;
    aturLayar(tester, const Size(360, 780));
    final uji = await AplikasiUji.buka(tester);
    await uji.siap(halaman: 'Transaksi Kasir');
    await barang(uji, 'Teh', kode: '8990001');
    await barang(uji, 'Telur', kode: '8990002', satuan: 'kg');
    Future<void> lihat(String kode) async {
      kamera.lihat([barcode(kode)]);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();
    }

    await ketukTanda(tester, 'Scan dengan kamera');
    await lihat('8990001');
    expect(find.text('Teh: 1 Pcs di keranjang'), findsOneWidget);

    // Selama dialog terbuka, yang terlihat kamera tidak dihitung.
    await lihat('8990002');
    await lihat('8990001');
    await uji.isi('Jumlah (kg)', '0,5');
    await uji.ketuk('Tambahkan', di: uji.dialog);
    expect(find.text('Telur: 0,5 kg di keranjang'), findsOneWidget);

    await lihat('777');
    expect(find.text('Barang belum ada'), findsOneWidget);
    await uji.ketuk('Ketik harga saja', di: uji.dialog);
    await lihat('8990001');
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
    await uji.ketuk('Selesai');
    expect(kamera.menyala, isFalse);
    expect(find.text('2 barang'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('timbangan, uang pembeli, harga sementara, dan diskon', (
    tester,
  ) async {
    aturLayar(tester, const Size(1366, 900));
    final uji = await AplikasiUji.buka(tester);
    await uji.siap(halaman: 'Transaksi Kasir');
    await barang(uji, 'Telur', satuan: 'kg', harga: 28000);
    await atur(uji, SetelanKasir.jualNominal, true);

    await uji.ketuk('Telur');
    await uji.isi('Jumlah (kg)', '1.5');
    await tester.pump();
    expect(find.text(rp(42000)), findsOneWidget);
    await uji.ketuk('Tambahkan', di: uji.dialog);
    expect(find.text('1,5 kg'), findsOneWidget);

    await uji.ketuk('Telur', di: find.byType(Kartu));
    await uji.isi('Harga per kg', '27.000');
    await uji.ketuk('Rupiah');
    await uji.isi('Besar diskon (Rp)', '30000');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('Diskonnya melebihi harganya.'), findsOneWidget);
    await uji.isi('Besar diskon (Rp)', '1000');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(
      find.text('${rp(27000)} per kg, diskon ${rp(1000)}, harga sementara'),
      findsOneWidget,
    );
    expect(find.text(rp(39000)), findsNWidgets(2));

    await uji.ketuk('Telur', di: find.byType(Kartu));
    await uji.ketuk('Uang pembeli');
    await uji.isi('Dibeli seharga', '10000');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('Senilai ${rp(10000)}, dapat 0,37 kg'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('diskon, pajak, biaya, dan pelanggan baru', (tester) async {
    aturLayar(tester, const Size(1366, 1000));
    final uji = await AplikasiUji.buka(tester);
    await uji.siap(halaman: 'Transaksi Kasir');
    final d = uji.data;
    final toko = await TokoUji.dari(d);
    await d
        .into(d.tabelPajak)
        .insert(
          TabelPajakCompanion.insert(
            id: idBaru(),
            usahaId: toko.tempat.usahaId,
            tokoId: toko.tempat.tokoId,
            nama: 'PPN',
            persen: 1100,
            dibuatPada: d.sekarang(),
            diubahPada: d.sekarang(),
          ),
        );
    await barang(uji, 'Beras', harga: 100000);
    await uji.ketuk('Beras');
    await uji.ketuk('Diskon');
    await uji.isi('Besar diskon (%)', '10');
    await uji.ketuk('Pakai diskon ini');
    await uji.ketuk('Pajak');
    await uji.ketuk('PPN', di: uji.dialog);
    await uji.ketuk('Biaya');
    await uji.isi('Nama biaya lain', 'Ongkos kirim');
    await uji.isi('Besar biaya', '5000');
    await uji.ketuk('Tambah biaya');
    await uji.ketuk('Selesai');
    final total = hitungTotalNota(
      subtotal: 100000,
      diskon: DiskonPersen(Persen(1000)),
      pajak: Persen(1100),
      biayaLain: 5000,
    );
    expect(find.text(rp(total.total)), findsOneWidget);
    expect(find.text(rp(-10000)), findsOneWidget);

    await uji.ketuk('Pelanggan');
    await uji.isi('Cari nama atau nomor HP', 'Bu Rina');
    await tester.pumpAndSettle();
    await uji.ketuk('Tambah pelanggan');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('Bu Rina'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('kasir: stok kurang tetap jalan, di bawah modal butuh PIN', (
    tester,
  ) async {
    aturLayar(tester, const Size(1366, 900));
    final dibayar = <KeranjangSiap>[];
    final uji = await AplikasiUji.buka(tester);
    uji.ganti = [
      penyediaSambunganKasir.overrideWithValue(
        SambunganKasir(bayar: (_, siap) async => dibayar.add(siap)),
      ),
    ];
    await uji.bukaLagi();
    await uji.siap();
    await uji.ketuk('Staf');
    await uji.tambahStaf('Sari');
    await uji.kembali();
    await uji.gantiKasir();
    await uji.ketuk('Sari');
    await barang(uji, 'Teh', stok: 0);
    await uji.ketuk('Teh');
    expect(find.textContaining('Stok kurang: Teh'), findsOneWidget);
    expect(find.text('Diskon'), findsNothing);
    await uji.ketuk('Teh', di: find.byType(Kartu));
    expect(find.text('Harga per Pcs'), findsNothing);
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
    await uji.ketuk('Bayar');
    expect(dibayar.single.disetujuiOleh, isNull);

    await barang(uji, 'Rugi', harga: 5000);
    await uji.ketuk('Rugi');
    await uji.ketuk('Bayar');
    expect(find.text('Untuk menjual di bawah harga beli.'), findsOneWidget);
    expect(dibayar, hasLength(1));
    await uji.ketikPin('2580');
    await uji.ketuk('Lanjut', di: uji.dialog);
    expect(dibayar.last.disetujuiOleh, isNotNull);

    // Sudah disetujui, dan diminta lagi kalau jumlahnya bertambah.
    await uji.ketuk('Bayar');
    expect(dibayar, hasLength(3));
    await ketukTanda(tester, 'Tambah Rugi');
    await uji.ketuk('Bayar');
    expect(uji.dialog, findsOneWidget);
    await uji.tutup();
  });

  testWidgets('admin stok tidak masuk ke kasir', (tester) async {
    final uji = await AplikasiUji.buka(tester);
    await uji.siap();
    await uji.ketuk('Staf');
    await uji.tambahStaf('Dimas', tugas: 'Admin stok');
    await uji.kembali();
    await uji.gantiKasir();
    await uji.ketuk('Dimas');
    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Transaksi'), findsNothing);
    await uji.bukaMenu();
    expect(find.text('Transaksi Kasir'), findsNothing);
    await uji.tutup();
  });
}

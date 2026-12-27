import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/aplikasi/sambungan.dart';
import 'package:kasir/aplikasi/struk/penyedia_struk.dart';
import 'package:kasir/data/simpanan/simpanan_printer.dart';
import 'package:kasir/data/tabel/printer.dart';
import 'package:kasir/fitur/kasir/layar_kasir.dart';
import 'package:kasir/fitur/struk/layar_printer.dart';
import 'package:kasir/perangkat/printer.dart';

import '../data/alat_nota.dart';
import '../fitur/barang/alat_layar_barang.dart';
import '../struk/alat_struk.dart';

void main() {
  testWidgets('kode dari kasir terisi di barang baru, lalu bisa dijual', (
    tester,
  ) async {
    final uji = await LayarUji.buka(tester);
    await uji.menu('Transaksi Kasir');
    final kasir = tester.element(find.byType(LayarKasir));
    final sambungan = ProviderScope.containerOf(kasir)
        .read(penyediaSambunganKasir);
    sambungan.tambahBarang!(kasir, kode: '8990001').ignore();
    await tester.pumpAndSettle();
    expect(uji.nilai('Kode atau barcode (boleh kosong)'), '8990001');
    await uji.isi('Nama barang', 'Teh Botol');
    await uji.isi('Harga jual per Pcs', '5000');
    await uji.ketuk('Simpan');
    expect(find.text('Transaksi Kasir'), findsOneWidget);
    expect(find.text('Teh Botol'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('Manajemen berisi Pelanggan dan Potongan menurut izinnya', (
    tester,
  ) async {
    final uji = await LayarUji.buka(tester);
    await uji.manajemen('Pelanggan');
    expect(find.text('Tambah pelanggan'), findsOneWidget);
    await uji.kembali();
    await uji.ketuk('Diskon, Pajak, Biaya');
    expect(find.text('Diskon, Pajak, Biaya'), findsOneWidget);
    await uji.kembali();
    await uji.menu('Pengaturan');
    await uji.sebagai('Sari');
    await uji.menu('Manajemen');
    expect(find.text('Pelanggan'), findsOneWidget);
    expect(find.text('Diskon, Pajak, Biaya'), findsNothing);
    await uji.tutup();
  });

  testWidgets('rekap shift dicetak di printer, dan hanya satu pita tampil', (
    tester,
  ) async {
    final uji = await LayarUji.buka(tester);
    final printer = PrinterUji();
    uji.aplikasi.ganti = [
      penyediaJalurPrinter.overrideWithValue({Sambungan.jaringan: printer}),
    ];
    await uji.aplikasi.bukaLagi();
    await uji.menu('Transaksi Kasir');
    expect(find.text('Shift belum dibuka.'), findsOneWidget);

    // Struk yang tertunda didahulukan. Setelah ditutup, giliran shift.
    final simpanan = SimpananPrinter(uji.data);
    final toko = uji.toko;
    final alat = await uji.kerjakan(
      simpanan.tambah(
        toko.tempat,
        toko.pemilik,
        sambungan: Sambungan.jaringan,
        alamat: '192.168.1.50',
        nama: 'Printer depan',
        lebarKertas: 58,
      ),
    );
    final nota = await uji.kerjakan(
      toko.jualNota(toko.isiKeranjang([toko.baris(null, harga: 5000)])),
    );
    printer.sebab = SebabGagalCetak.kertasHabis;
    final wadah = ProviderScope.containerOf(
      tester.element(find.byType(LayarKasir)),
    );
    await uji.kerjakan(
      wadah
          .read(penyediaPencetak.notifier)
          .cetakNota(toko.tempat, toko.pemilik, nota.nota.id, alat),
    );
    await tester.pumpAndSettle();
    expect(find.text('1 struk belum tercetak'), findsOneWidget);
    expect(find.text('Shift belum dibuka.'), findsNothing);
    await tester.tap(find.byTooltip('Tutup pengingat struk'));
    await tester.pumpAndSettle();
    expect(find.text('Shift belum dibuka.'), findsOneWidget);

    await uji.menu('Shift Kasir');
    await uji.isi('Uang awal di laci', '10000');
    await uji.ketuk('Buka shift');
    await uji.kabarHilang();
    await uji.ketuk('Tutup shift');
    await uji.isi('Uang yang ada di laci', '10000');
    await uji.ketuk('Tutup shift');
    await uji.ketuk('Ya, tutup shift');
    await uji.kabarHilang();
    await uji.ketuk('Cetak rekap');
    expect(
      find.textContaining('Kertas di Printer depan habis'),
      findsOneWidget,
    );
    await uji.kabarHilang();
    printer.sebab = null;
    await uji.ketuk('Cetak rekap');
    expect(find.text('Rekap dikirim ke Printer depan.'), findsOneWidget);
    expect(printer.terakhir, contains('REKAP SHIFT'));
    await uji.tutup();
  });

  testWidgets('cetak rekap tanpa printer membuka halaman printer', (
    tester,
  ) async {
    final uji = await LayarUji.buka(tester);
    await uji.menu('Shift Kasir');
    await uji.isi('Uang awal di laci', '0');
    await uji.ketuk('Buka shift');
    await uji.kabarHilang();
    await uji.ketuk('Tutup shift');
    await uji.isi('Uang yang ada di laci', '0');
    await uji.ketuk('Tutup shift');
    await uji.ketuk('Ya, tutup shift');
    await uji.kabarHilang();
    await uji.ketuk('Cetak rekap');
    expect(find.byType(LayarPrinter), findsOneWidget);
    await uji.kembali();
    await uji.tutup();
  });
}

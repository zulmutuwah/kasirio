import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/aplikasi/sambungan.dart';
import 'package:kasir/fitur/kasir/layar_kasir.dart';

import '../fitur/barang/alat_layar_barang.dart';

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
}

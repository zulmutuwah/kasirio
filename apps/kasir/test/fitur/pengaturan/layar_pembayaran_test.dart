import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:kasir/data/setelan_kasir.dart';
import 'package:kasir/data/simpanan/simpanan_kasir.dart';
import 'package:material_ui/material_ui.dart';

import '../../alat.dart';
import '../../data/alat_data.dart';
import '../../data/alat_nota.dart';
import '../barang/alat_layar_barang.dart';

void main() {
  setUpAll(muatHuruf);

  Future<void> tutupDialog(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Tutup'));
    await tester.pumpAndSettle();
  }

  for (final (nama, ukuran) in ukuranLayar) {
    for (final skala in [1.0, 1.5]) {
      testWidgets('muat dan mudah disentuh di $nama, huruf ${skala}x', (
        tester,
      ) async {
        final semantik = tester.ensureSemantics();
        aturLayar(tester, ukuran, skala: skala);
        final uji = await LayarUji.buka(tester);

        await uji.ketuk('Pembayaran');
        await periksaSentuh(tester);
        for (final t in ['QRIS', 'Biaya layanan', 'Tambah cara bayar']) {
          await uji.ketuk(t);
          await periksaSentuh(tester);
          await tutupDialog(tester);
        }
        await uji.kembali();
        await uji.ketuk('Transaksi');
        await tester.ensureVisible(find.text('Nomor urut struk'));
        await tester.pumpAndSettle();
        await periksaSentuh(tester);
        await uji.tutup();
        semantik.dispose();
      });
    }
  }

  testWidgets('potongan bank, cara bayar baru, layanan, dan pembulatan', (
    tester,
  ) async {
    aturLayar(tester, const Size(360, 780));
    final uji = await LayarUji.buka(tester);
    await uji.ketuk('Pembayaran');
    await uji.ketuk('QRIS');
    expect(find.text('Hapus'), findsNothing);
    await uji.isi('Potongan bank (%)', '0,7');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('Dipotong 0,7%'), findsOneWidget);

    await uji.ketuk('Tunai');
    expect(find.text('Potongan bank (%)'), findsNothing);
    await tutupDialog(tester);

    await uji.ketuk('Tambah cara bayar');
    await uji.isi('Nama', 'kasbon');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('Nama ini sudah dipakai.'), findsOneWidget);
    await uji.isi('Nama', 'Dompet');
    await uji.ketuk('Simpan', di: uji.dialog);
    await uji.kabarHilang();
    await uji.ketuk('Dompet');
    await uji.ketuk('Hapus');
    expect(find.text('Dompet'), findsNothing);
    await uji.ketuk('Urungkan');
    expect(find.text('Dompet'), findsOneWidget);

    await uji.ketuk('Biaya layanan');
    await uji.isi('Besar layanan (%)', '101');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('Persennya paling banyak 100.'), findsOneWidget);
    await uji.isi('Besar layanan (%)', '5');
    await uji.ketuk('Simpan', di: uji.dialog);
    await uji.ketuk(tulisRupiah(500));
    expect(find.textContaining(tulisRupiah(12500)), findsOneWidget);
    await uji.ketuk('Kasbon');
    final pilihan = await uji.kerjakan(
      SimpananKasir(uji.data).ambilPilihan(uji.toko.tempat),
    );
    expect(
      (pilihan.layanan, pilihan.pembulatan, pilihan.kasbon),
      (500, 500, false),
    );
    await uji.tutup();
  });

  testWidgets('nomor urut dimulai lagi dari 1', (tester) async {
    aturLayar(tester, const Size(360, 780));
    final uji = await LayarUji.buka(tester);
    await uji.kerjakan(
      uji.toko.jualNota(uji.toko.isiKeranjang([uji.toko.baris(null)])),
    );
    await uji.ketuk('Transaksi');
    expect(find.text('Nota berikutnya nomor 2'), findsOneWidget);
    await uji.ketuk('Mulai dari 1');
    expect(find.text('Nota berikutnya nomor 1'), findsOneWidget);
    expect(find.text('Mulai dari 1'), findsNothing);
    await uji.ketuk('Setiap hari');
    await uji.ketuk('Tidak pernah');
    expect(find.text('Tidak pernah'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('kasir tidak melihat Pembayaran', (tester) async {
    final uji = await LayarUji.buka(tester);
    await uji.sebagai('Sari');
    await uji.menu('Pengaturan');
    expect(find.text('Pembayaran'), findsNothing);
    await uji.tutup();
  });

  test('pilihan yang tidak wajar ditolak', () async {
    final toko = await TokoUji.buat();
    final kasir = SimpananKasir(toko.data);
    for (final (setelan, nilai, pesan) in [
      (SetelanKasir.layanan, 10001, 'Biaya layanannya paling banyak 100%.'),
      (SetelanKasir.pembulatan, 250, 'Pilih pembulatannya lagi.'),
    ]) {
      await expectLater(
        kasir.aturPilihan(toko.tempat, toko.pemilik, setelan, nilai),
        ditolak(pesan),
      );
    }
  });
}

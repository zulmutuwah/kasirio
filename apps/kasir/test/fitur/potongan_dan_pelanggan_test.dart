import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart' show tulisRupiah;
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/fitur/pelanggan/layar_pelanggan.dart';
import 'package:kasir/fitur/potongan/layar_potongan.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:material_ui/material_ui.dart';

import '../alat.dart';
import '../alat_aplikasi.dart';
import '../data/alat_data.dart';

void main() {
  setUpAll(muatHuruf);

  /// Belum ada di menu, jadi dibuka langsung.
  Future<void> buka(
    AplikasiUji uji,
    Widget Function(Tempat tempat, Pelaku pelaku) halaman,
  ) async {
    final toko = await TokoUji.dariData(uji.data);
    uji.tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(
          MaterialPageRoute<void>(
            builder: (_) => halaman(toko.tempat, toko.pemilik),
          ),
        );
    await uji.tester.pumpAndSettle();
  }

  for (final (nama, ukuran) in ukuranLayar) {
    testWidgets('diskon, pajak, biaya di $nama', (tester) async {
      final semantik = tester.ensureSemantics();
      aturLayar(tester, ukuran, skala: 1.5);
      final uji = await AplikasiUji.buka(tester);
      await uji.siap(pin: false);
      await buka(uji, (t, p) => LayarPotongan(tempat: t, pelaku: p));

      await uji.ketuk('Tambah diskon');
      await uji.ketuk('Simpan', di: uji.dialog);
      expect(find.text('Isi namanya dulu.'), findsOneWidget);
      expect(find.text('Isi besar diskonnya dulu.'), findsOneWidget);
      await uji.isi('Nama', 'Langganan');
      await uji.isi('Besar diskon (%)', '7,5');
      await uji.ketuk('Simpan', di: uji.dialog);
      expect(find.text('7,5%'), findsOneWidget);

      await uji.ketuk('Tambah pajak');
      await uji.isi('Nama', 'PPN');
      await uji.isi('Besar pajak (%)', '11');
      await uji.ketuk('Pakai di setiap nota baru');
      await uji.ketuk('Simpan', di: uji.dialog);
      expect(find.text('11%, dipakai di setiap nota baru'), findsOneWidget);

      await uji.ketuk('Tambah biaya');
      await uji.isi('Nama', 'Bungkus');
      await uji.isi('Besar biaya', '1000');
      await uji.ketuk('Simpan', di: uji.dialog);
      expect(find.text(tulisRupiah(1000)), findsOneWidget);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      await uji.ketuk('Langganan');
      await uji.ketuk('Hapus', di: uji.dialog);
      expect(find.text('Langganan'), findsNothing);
      await uji.ketuk('Urungkan');
      expect(find.text('Langganan'), findsOneWidget);
      await uji.tutup();
      semantik.dispose();
    });

    testWidgets('pelanggan ditambah, dicari, dan diubah di $nama', (
      tester,
    ) async {
      aturLayar(tester, ukuran);
      final uji = await AplikasiUji.buka(tester);
      await uji.siap(pin: false);
      await buka(uji, (t, p) => LayarPelanggan(tempat: t, pelaku: p));
      await uji.ketuk('Tambah pelanggan');
      await uji.ketuk('Simpan', di: uji.dialog);
      expect(find.text('Isi nama pelanggan dulu.'), findsOneWidget);
      await uji.isi('Nama', 'Bu Rina');
      await uji.isi('Nomor HP (boleh kosong)', '0812-0000-0001');
      await uji.ketuk('Simpan', di: uji.dialog);
      await uji.isi('Cari nama atau nomor HP', '08120000');
      await tester.pumpAndSettle();
      await uji.ketuk('Bu Rina', di: find.byType(Kartu));
      await uji.isi('Nama', 'Bu Rina Melati');
      await uji.ketuk('Simpan', di: uji.dialog);
      expect(find.text('Bu Rina Melati'), findsOneWidget);
      await uji.tutup();
    });
  }

  testWidgets('pengaturan Transaksi langsung berlaku di kasir', (tester) async {
    final uji = await AplikasiUji.buka(tester);
    await uji.siap(pin: false);
    await uji.ketuk('Transaksi');
    await uji.ketuk('Nomor meja');
    await uji.ketuk('Kotak');
    await uji.kembali();
    await uji.ke('Transaksi Kasir');
    await uji.ketuk('Ketik harga saja');
    await uji.isi('Harga', '1000');
    await uji.ketuk('Tambahkan', di: uji.dialog);
    expect(find.text('Meja'), findsOneWidget);
    await uji.tutup();
  });
}

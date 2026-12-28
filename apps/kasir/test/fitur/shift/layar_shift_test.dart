import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:kasir/aplikasi/sambungan_shift.dart';
import 'package:kasir/data/setelan_shift.dart';
import 'package:kasir/data/simpanan/simpanan_shift.dart';
import 'package:kasir/data/tabel/pembayaran.dart';
import 'package:kasir/fitur/shift/isian_buka_shift.dart';
import 'package:kasir/fitur/shift/layar_rincian_shift.dart';
import 'package:kasir/fitur/shift/layar_tutup_shift.dart';
import 'package:kasir/fitur/shift/pita_shift.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:material_ui/material_ui.dart';

import '../../alat.dart';
import '../../data/alat_nota.dart';
import '../barang/alat_layar_barang.dart';

void main() {
  setUpAll(muatHuruf);

  String rp(int n) => tulisRupiah(n);

  Future<void> bukaShift(LayarUji uji, String uang) async {
    await uji.menu('Shift Kasir');
    await uji.isi('Uang awal di laci', uang);
    await uji.ketuk('Buka shift');
    await uji.kabarHilang();
  }

  Future<void> jual(
    LayarUji uji,
    int harga, [
    List<(JenisBayar, int)>? bayar,
  ]) => uji.kerjakan(
    uji.toko.jualNota(
      uji.toko.isiKeranjang([uji.toko.baris(null, harga: harga)]),
      bayar: bayar,
    ),
  );

  Future<void> kas(LayarUji uji, String jenis, String uang, String ket) async {
    await uji.ketuk(jenis, di: find.byType(Tombol));
    await uji.isi('Jumlah', uang);
    await uji.isi('Keterangan', ket);
    await uji.ketuk('Simpan', di: uji.dialog);
    await uji.kabarHilang();
  }

  Future<void> tutup(LayarUji uji) async {
    await uji.ketuk('Tutup shift');
    await uji.ketuk('Ya, tutup shift');
    await uji.kabarHilang();
  }

  Finder angka(String nama, String nilai) => find.descendant(
    of: find.ancestor(of: find.text(nama), matching: find.byType(KotakAngka)),
    matching: find.text(nilai),
  );

  for (final (nama, ukuran) in ukuranLayar) {
    for (final skala in [1.0, 1.5]) {
      testWidgets('muat dan mudah disentuh di $nama, huruf ${skala}x', (
        tester,
      ) async {
        final semantik = tester.ensureSemantics();
        aturLayar(tester, ukuran, skala: skala);
        final uji = await LayarUji.buka(tester);
        await uji.menu('Transaksi Kasir');
        expect(find.text('Shift belum dibuka.'), findsOneWidget);
        await periksaSentuh(tester);
        await uji.menu('Shift Kasir');
        await periksaSentuh(tester);
        await uji.isi('Uang awal di laci', '1250000');
        await uji.ketuk('Buka shift');
        await uji.kabarHilang();
        await jual(uji, 1234500);
        await jual(uji, 98000, [(JenisBayar.qris, 98000)]);
        await kas(uji, 'Kas keluar', '21000', 'Beli galon dan sabun cuci');
        await periksaSentuh(tester);
        await uji.ketuk('Semua gerakan uang');
        await periksaSentuh(tester);
        await uji.kembali();
        await uji.ketuk('Pengaturan Shift');
        await periksaSentuh(tester);
        await uji.ketuk('Laci utama');
        await periksaSentuh(tester);
        await uji.kembali();
        await uji.kembali();
        await uji.ketuk('Tutup shift');
        await periksaSentuh(tester);
        await uji.ketuk('Hitung lembar');
        await periksaSentuh(tester);
        await uji.ketuk('Ketik jumlah');
        await uji.isi('Uang yang ada di laci', '2460000');
        await tutup(uji);
        expect(find.byType(LayarRincianShift), findsOneWidget);
        await periksaSentuh(tester);
        await uji.kembali();
        await uji.ketuk('Riwayat Shift');
        await periksaSentuh(tester);
        await uji.tutup();
        semantik.dispose();
      });
    }
  }

  testWidgets('buka, jual, kas, tutup, lalu uang awal berikutnya terisi', (
    tester,
  ) async {
    final uji = await LayarUji.buka(tester);
    await bukaShift(uji, '100000');
    await jual(uji, 14000);
    await jual(uji, 20000, [(JenisBayar.qris, 20000)]);
    await kas(uji, 'Kas masuk', '50000', 'Uang receh');
    await kas(uji, 'Kas keluar', '4000', 'Parkir');
    expect(angka('Seharusnya di laci', rp(160000)), findsOneWidget);
    expect(find.text('+${rp(50000)}'), findsOneWidget);
    expect(find.text(rp(-4000)), findsWidgets);

    await uji.ketuk('Tutup shift');
    await uji.isi('Uang yang ada di laci', '155000');
    expect(angka('Selisih', 'Kurang ${rp(5000)}'), findsOneWidget);
    await uji.isi('Ditinggal untuk shift berikutnya', '160000');
    await uji.ketuk('Tutup shift');
    expect(find.text('Ya, tutup shift'), findsNothing);
    expect(
      find.text('Melebihi uang di laci. Paling banyak ${rp(155000)}.'),
      findsOneWidget,
    );
    await uji.isi('Ditinggal untuk shift berikutnya', '75000');
    expect(find.text('Yang diambil dari laci ${rp(80000)}.'), findsOneWidget);
    await uji.isi('Catatan (boleh kosong)', 'Salah kembalian');
    await tutup(uji);

    expect(find.text('Rincian Shift'), findsOneWidget);
    expect(find.text('Uang kurang'), findsOneWidget);
    expect(find.text('Salah kembalian'), findsOneWidget);
    // Titik sambungnya belum terisi.
    expect(find.text('Cetak rekap'), findsOneWidget);
    await uji.kembali();
    expect(uji.nilai('Uang awal di laci'), '75.000');
    await uji.ketuk('Riwayat Shift');
    expect(find.text('Kurang ${rp(5000)}'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('hitung lembar mengisi jumlahnya', (tester) async {
    final uji = await LayarUji.buka(tester);
    await bukaShift(uji, '0');
    await uji.ketuk('Tutup shift');
    await uji.ketuk('Hitung lembar');
    await uji.ketuk('Tutup shift');
    expect(
      find.text('Isi uang yang ada di laci. Kalau kosong, isi 0.'),
      findsOneWidget,
    );
    Finder lembar(int p) => find.descendant(
      of: find
          .ancestor(of: find.text(rp(p)).first, matching: find.byType(Row))
          .first,
      matching: find.byType(TextField),
    );
    await tester.enterText(lembar(50000), '3');
    await tester.enterText(lembar(2000), '4');
    await tester.pumpAndSettle();
    expect(angka('Uang di laci', rp(158000)), findsOneWidget);
    await uji.ketuk('Ketik jumlah');
    expect(uji.nilai('Uang yang ada di laci'), '158.000');
    await uji.tutup();
  });

  testWidgets('pengingat di kasir bisa dibuka, ditutup, dan dimatikan', (
    tester,
  ) async {
    final uji = await LayarUji.buka(tester);
    await uji.barang('Teh', hargaJual: 5000);
    await uji.menu('Transaksi Kasir');
    final pita = find.text('Shift belum dibuka.');
    expect(pita, findsOneWidget);
    // Jualan tetap bisa.
    await uji.ketuk('Teh');
    expect(find.text('Bayar'), findsWidgets);

    await tester.tap(find.byTooltip('Tutup pengingat'));
    await tester.pumpAndSettle();
    expect(pita, findsNothing);
    await uji.menu('Pengaturan');
    await uji.menu('Transaksi Kasir');
    expect(pita, findsNothing);
    await uji.aplikasi.bukaLagi();
    expect(pita, findsOneWidget);

    await uji.ketuk('Buka shift');
    await uji.ketuk('Buka shift', di: find.byType(IsianBukaShift));
    expect(pita, findsNothing);
    expect(await uji.kerjakan(uji.toko.banyak('shift')), 1);
    await uji.kabarHilang();

    // Aplikasi mati selagi shift berjalan.
    await uji.aplikasi.bukaLagi();
    expect(pita, findsNothing);
    await uji.menu('Shift Kasir');
    expect(find.text('Hitungan laci'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('pengingat hilang kalau dimatikan di pengaturan', (tester) async {
    final uji = await LayarUji.buka(tester);
    await uji.ketuk('Shift');
    await uji.ketuk('Ingatkan buka shift');
    await uji.kembali();
    await uji.menu('Transaksi Kasir');
    expect(find.byType(PitaShift), findsOneWidget);
    expect(find.text('Shift belum dibuka.'), findsNothing);
    await uji.tutup();
  });

  testWidgets('hitungan tersembunyi tidak bocor di layar kasir', (
    tester,
  ) async {
    aturLayar(tester, const Size(1366, 4000));
    final uji = await LayarUji.buka(tester);
    final simpanan = SimpananShift(uji.data);
    await uji.kerjakan(
      simpanan.atur(
        uji.toko.tempat,
        uji.toko.pemilik,
        SetelanShift.sembunyikan,
        true,
      ),
    );
    await uji.sebagai('Sari');
    await bukaShift(uji, '100000');
    await jual(uji, 17300);
    await jual(uji, 41900, [(JenisBayar.qris, 41900)]);
    await kas(uji, 'Kas masuk', '2000', 'Receh');

    // 119.300 seharusnya, 17.300 penjualan, 41.900 di luar laci.
    void bersih() {
      for (final bocor in ['119.300', '117.300', '17.300', '41.900', '102.0']) {
        expect(find.textContaining(bocor), findsNothing, reason: bocor);
      }
      for (final kata in ['Penjualan tunai', 'Isi laci', 'Hitungan laci']) {
        expect(find.textContaining(kata), findsNothing, reason: kata);
      }
    }

    expect(find.text('Tersembunyi'), findsOneWidget);
    bersih();
    await uji.ketuk('Semua catatan');
    expect(find.text('Receh'), findsOneWidget);
    bersih();
    await uji.kembali();
    // Kas keluar yang terlalu besar tidak memberi tahu isinya.
    await uji.ketuk('Kas keluar');
    await uji.isi('Jumlah', '500000');
    await uji.isi('Keterangan', 'Setor ke rumah');
    await uji.ketuk('Simpan', di: uji.dialog);
    bersih();
    await uji.kabarHilang();
    await uji.ketuk('Tutup shift');
    await uji.isi('Uang yang ada di laci', '5000');
    expect(find.text('Selisih'), findsNothing);
    bersih();
    await uji.ketuk('Tutup shift');
    expect(find.text('Ya, tutup shift'), findsOneWidget);
    bersih();
    await uji.ketuk('Ya, tutup shift');
    // Setelah ditutup, semuanya terlihat.
    expect(find.text('Hitungan laci'), findsOneWidget);
    expect(find.text('Uang lebih'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('ganti kasir di tengah shift', (tester) async {
    aturLayar(tester, const Size(1366, 2000));
    final uji = await LayarUji.buka(tester);
    await bukaShift(uji, '50000');
    await uji.menu('Pengaturan');
    await uji.sebagai('Sari');
    await uji.menu('Shift Kasir');
    expect(find.textContaining('Ini shift Kasir Utama.'), findsOneWidget);
    expect(find.text('Tutup shift'), findsNothing);
    // Laci satu-satunya sedang dipakai.
    expect(find.text('Buka shift sendiri'), findsNothing);
    expect(find.text('Pengaturan Shift'), findsNothing);
    await kas(uji, 'Kas keluar', '5000', 'Es batu');
    expect(angka('Seharusnya di laci', rp(45000)), findsOneWidget);
    await uji.kerjakan(
      SimpananShift(uji.data)
          .simpanLaci(uji.toko.tempat, uji.toko.pemilik, nama: 'Laci 2'),
    );
    await uji.ketuk('Buka shift sendiri');
    await uji.isi('Uang awal di laci', '10000');
    await uji.ketuk('Buka shift', di: find.byType(IsianBukaShift));
    expect(angka('Seharusnya di laci', rp(10000)), findsOneWidget);
    expect(find.text('Tutup shift'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('admin stok tidak punya menu Shift Kasir', (tester) async {
    final uji = await LayarUji.buka(tester);
    await uji.sebagai('Dimas', tugas: 'Admin stok');
    await uji.aplikasi.bukaMenu();
    expect(find.text('Manajemen'), findsWidgets);
    expect(find.text('Shift Kasir'), findsNothing);
    expect(find.text('Operasional'), findsNothing);
    await uji.tutup();
  });

  testWidgets('isian yang belum disimpan ditanya dulu', (tester) async {
    final uji = await LayarUji.buka(tester);
    await bukaShift(uji, '0');
    await uji.ketuk('Tutup shift');
    await uji.isi('Uang yang ada di laci', '1000');
    await uji.kembali();
    expect(find.text('Perubahan belum disimpan'), findsOneWidget);
    await uji.ketuk('Buang perubahan');
    expect(find.byType(LayarTutupShift), findsNothing);
    await uji.tutup();
  });

  testWidgets('laci ditambah, diganti namanya, dan dihapus', (tester) async {
    final uji = await LayarUji.buka(tester);
    await uji.ketuk('Shift');
    await uji.ketuk('Tambah laci');
    await uji.isi('Nama laci', 'laci utama');
    await uji.ketuk('Simpan', di: uji.dialog);
    expect(find.text('Nama laci ini sudah dipakai.'), findsOneWidget);
    await uji.isi('Nama laci', 'Laci belakang');
    await uji.ketuk('Simpan', di: uji.dialog);
    await uji.kabarHilang();
    await uji.ketuk('Laci belakang');
    await uji.isi('Nama laci', 'Laci depan');
    await uji.ketuk('Simpan', di: uji.dialog);
    await uji.kabarHilang();
    await uji.ketuk('Laci depan');
    await uji.ketuk('Hapus laci');
    await uji.ketuk('Ya, hapus laci');
    await uji.kabarHilang();
    expect(find.text('Laci depan'), findsNothing);
    expect(find.text('Laci utama'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('rekap dibagikan, dan dicetak kalau tersambung', (tester) async {
    final uji = await LayarUji.buka(tester);
    String? dibagikan;
    const saluran = MethodChannel('dev.fluttercommunity.plus/share');
    final kurir = tester.binding.defaultBinaryMessenger;
    kurir.setMockMethodCallHandler(saluran, (p) async {
      dibagikan = (p.arguments as Map)['text'] as String?;
      return 'dev.fluttercommunity.plus/share/unavailable';
    });
    addTearDown(() => kurir.setMockMethodCallHandler(saluran, null));
    var dicetak = 0;
    uji.aplikasi.ganti = [
      penyediaSambunganShift.overrideWithValue(
        SambunganShift(
          cetakRekap: (_, rekap) async {
            dicetak += rekap.baris(32).length;
            throw Exception('kertas habis');
          },
        ),
      ),
    ];
    await uji.aplikasi.bukaLagi();
    expect(find.byType(PitaShift), findsNothing);
    await bukaShift(uji, '10000');
    await uji.ketuk('Tutup shift');
    await uji.isi('Uang yang ada di laci', '10000');
    await tutup(uji);
    await uji.ketuk('Cetak rekap');
    expect(dicetak, greaterThan(10));
    expect(
      find.text('Rekap belum tercetak. Shiftnya sudah tersimpan, coba lagi.'),
      findsOneWidget,
    );
    await uji.ketuk('Bagikan rekap');
    expect(dibagikan, contains('Selisih: Cocok'));
    await uji.tutup();
  });
}

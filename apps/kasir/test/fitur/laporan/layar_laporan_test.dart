import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart' show tulisRupiah;
import 'package:kasir/data/setelan_shift.dart';
import 'package:kasir/data/simpanan/pembaca_nota.dart';
import 'package:kasir/data/simpanan/simpanan_pengaturan.dart';
import 'package:kasir/data/simpanan/simpanan_shift.dart';
import 'package:kasir/data/tabel/pembayaran.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:material_ui/material_ui.dart';

import '../../alat.dart';
import '../../data/alat_nota.dart';
import '../../data/alat_retur.dart';
import '../barang/alat_layar_barang.dart';

void main() {
  setUpAll(muatHuruf);

  Future<NotaLengkap> jual(
    LayarUji uji,
    String? id,
    String nama,
    int jumlah,
    int harga, {
    String? pelanggan,
    List<(JenisBayar, int)>? bayar,
  }) => uji.kerjakan(
    uji.toko.jualNota(
      uji.toko.isiKeranjang([
        uji.toko.baris(id, nama: nama, jumlah: jumlah, harga: harga),
      ], pelangganId: pelanggan),
      bayar: bayar,
      kasbon: pelanggan != null,
    ),
  );

  /// Angka di samping [nama], di kartu atau kotak angka.
  void nilai(String nama, String isi) => expect(
    find.bySemanticsLabel(
      RegExp('${RegExp.escape(nama)}\\s+${RegExp.escape(isi)}'),
    ),
    findsWidgets,
    reason: '$nama $isi',
  );

  /// Daftarnya baru dibuat saat digeser sampai ke sana.
  Future<void> geserKe(WidgetTester tester, String teks) async {
    await tester.scrollUntilVisible(
      find.text(teks),
      200,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .last,
    );
    await tester.pumpAndSettle();
  }

  /// Kemarin 10.000. Hari ini kasbon 15.000, barang tanpa modal 2.000, dan
  /// satu nota 5.000 yang dibatalkan.
  Future<void> isiDuaHari(LayarUji uji) async {
    final kopi = await uji.barang(
      'Kopi',
      hargaBeli: 3000,
      hargaJual: 5000,
      stok: 20000,
    );
    final siti = await uji.kerjakan(uji.toko.pelanggan('Bu Siti'));
    await jual(uji, kopi, 'Kopi', 2000, 5000);
    uji.aplikasi.maju(const Duration(days: 1, minutes: 5));
    await jual(
      uji,
      kopi,
      'Kopi',
      3000,
      5000,
      pelanggan: siti,
      bayar: [(JenisBayar.tunai, 5000)],
    );
    await jual(uji, null, 'Barang lain', 1000, 2000);
    final salah = await jual(uji, kopi, 'Kopi', 1000, 5000);
    await uji.kerjakan(uji.toko.batalkan(salah));
  }

  for (final (nama, ukuran) in ukuranLayar) {
    for (final skala in [1.0, 1.5]) {
      testWidgets('semua laporan, $nama skala $skala', (tester) async {
        aturLayar(tester, ukuran, skala: skala);
        final uji = await LayarUji.buka(tester);
        final semantik = tester.ensureSemantics();
        await isiDuaHari(uji);

        await uji.menu('Laporan');
        await periksaSentuh(tester);

        await uji.ketuk('Ringkasan Harian');
        nilai('Omzet', tulisRupiah(17000));
        nilai('Untung', tulisRupiah(6000));
        expect(find.text('Naik 70%'), findsOneWidget);
        expect(find.text('Naik 50%'), findsOneWidget);
        expect(find.text('Sudah dikurangi 1 pembatalan.'), findsOneWidget);
        nilai('Harga modal tidak diketahui', tulisRupiah(-2000));
        nilai('Modal barang terjual', tulisRupiah(-9000));
        expect(find.textContaining('tidak dihitung untungnya'), findsOneWidget);
        nilai('Kasbon', tulisRupiah(10000));
        expect(find.text('Paling ramai'), findsOneWidget);
        expect(find.text('Bu Siti'), findsOneWidget);
        await periksaSentuh(tester);
        await uji.ketuk('Kemarin');
        nilai('Omzet', tulisRupiah(10000));
        expect(find.text('Bu Siti'), findsNothing);
        await uji.ketuk('Lihat semua nota');
        expect(find.text('Nota 1'), findsOneWidget);
        expect(find.text('Nota 1, Bu Siti'), findsNothing);
        await uji.kembali();
        await uji.kembali();

        await uji.ketuk('Laporan Penjualan');
        nilai('Omzet', tulisRupiah(27000));
        expect(find.text('Per hari'), findsOneWidget);
        expect(find.byType(GrafikBatang), findsOneWidget);
        await periksaSentuh(tester);
        await tester.ensureVisible(find.byType(GrafikBatang));
        await tester.pumpAndSettle();
        // Batang paling kiri adalah enam hari yang lalu, tanpa penjualan.
        final kotak = tester.getRect(
          find.descendant(
            of: find.byType(GrafikBatang),
            matching: find.byType(GestureDetector),
          ),
        );
        await tester.tapAt(kotak.centerLeft + const Offset(4, 0));
        await tester.pumpAndSettle();
        expect(find.textContaining(': ${tulisRupiah(0)}'), findsOneWidget);
        await uji.ketuk(
          'Untung',
          di: find.byWidgetPredicate((w) => w is Pilihan).last,
        );
        await uji.ketuk('Saring');
        await periksaSentuh(tester);
        await tester.tap(find.byTooltip('Tutup'));
        await tester.pumpAndSettle();
        await uji.ketuk('Pilih tanggal');
        await periksaSentuh(tester);
        await tester.tap(find.byTooltip('Tutup'));
        await tester.pumpAndSettle();
        await uji.kembali();

        await uji.ketuk('Laporan Transaksi');
        await geserKe(tester, 'Nota 1, Bu Siti');
        await periksaSentuh(tester);
        await tester.drag(find.byType(HalamanDaftar), const Offset(0, 3000));
        await tester.pumpAndSettle();
        await uji.ketuk('Semua');
        final tahun = uji.data.sekarang().toLocal().year;
        await geserKe(tester, 'Tahun $tahun');
        await uji.ketuk('Tahun $tahun');
        await geserKe(tester, 'Desember $tahun');
        await uji.ketuk('Desember $tahun');
        await periksaSentuh(tester);
        await geserKe(tester, '3 transaksi, untung ${tulisRupiah(6000)}');
        await geserKe(tester, '1 transaksi, untung ${tulisRupiah(4000)}');
        await uji.ketuk('1 transaksi, untung ${tulisRupiah(4000)}');
        await geserKe(tester, 'Nota 1');
        await uji.ketuk('Nota 1');
        expect(find.text('Batalkan nota'), findsOneWidget);
        for (var i = 0; i < 4; i++) {
          await uji.kembali();
        }
        await tester.drag(find.byType(HalamanDaftar), const Offset(0, 3000));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'siti');
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();
        expect(find.text('Nota 1, Bu Siti'), findsOneWidget);
        await uji.kembali();

        await uji.ketuk('Laporan Shift');
        expect(
          find.text('Tidak ada shift yang ditutup di waktu ini.'),
          findsOneWidget,
        );
        await periksaSentuh(tester);
        await uji.kembali();
        semantik.dispose();
        await uji.tutup();
      });
    }
  }

  testWidgets('hari berganti saat layarnya terbuka', (tester) async {
    aturLayar(tester, ukuranLayar.first.$2);
    final uji = await LayarUji.buka(tester);
    await jual(uji, null, 'Barang lain', 1000, 2000);
    await uji.menu('Laporan');
    await uji.ketuk('Ringkasan Harian');
    expect(find.text('Lihat semua nota'), findsOneWidget);
    uji.aplikasi.maju(const Duration(days: 1));
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada penjualan hari ini.'), findsOneWidget);
    // Nota baru langsung terhitung.
    await jual(uji, null, 'Barang lain', 1000, 7000);
    expect(find.text('Belum ada penjualan hari ini.'), findsNothing);
    expect(find.text(tulisRupiah(7000)), findsWidgets);
    await uji.kembali();
    await uji.tutup();
  });

  testWidgets('memilih rentang tanggal di kalender', (tester) async {
    aturLayar(tester, ukuranLayar.first.$2);
    final uji = await LayarUji.buka(tester);
    await isiDuaHari(uji);
    final kini = uji.data.sekarang().toLocal();
    await uji.menu('Laporan');
    await uji.ketuk('Laporan Penjualan');
    await uji.ketuk('Pilih tanggal');
    // Yang belum terjadi tidak bisa dipilih.
    expect(
      tester
          .widget<InkWell>(
            find.ancestor(
              of: find.text('${kini.day + 1}'),
              matching: find.byType(InkWell),
            ),
          )
          .onTap,
      isNull,
    );
    await uji.ketuk('${kini.day - 1}', di: uji.dialog);
    await uji.ketuk('Tampilkan');
    expect(find.text(tulisRupiah(10000)), findsWidgets);
    expect(find.text('Per jam'), findsOneWidget);
    // Dibalik pun jadi rentang yang benar.
    await uji.ketuk(
      tulisTanggal(DateTime(kini.year, kini.month, kini.day - 1)),
    );
    await uji.ketuk('${kini.day}', di: uji.dialog);
    await uji.ketuk('${kini.day - 1}', di: uji.dialog);
    await uji.ketuk('Tampilkan');
    expect(find.text(tulisRupiah(27000)), findsWidgets);
    expect(find.text('Per hari'), findsOneWidget);
    await uji.kembali();
    await uji.tutup();
  });

  testWidgets('menyaring menurut cara bayar', (tester) async {
    aturLayar(tester, ukuranLayar.first.$2);
    final uji = await LayarUji.buka(tester);
    await isiDuaHari(uji);
    await uji.menu('Laporan');
    await uji.ketuk('Laporan Penjualan');
    await uji.ketuk('Saring');
    await tester.tap(find.byType(IsianDropdown<String?>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kasbon').last);
    await tester.pumpAndSettle();
    await uji.ketuk('Tampilkan');
    expect(find.text('Saring: Kasbon'), findsOneWidget);
    expect(find.text(tulisRupiah(15000)), findsWidgets);
    await uji.ketuk('Lihat semua nota');
    expect(find.text('Nota 1, Bu Siti'), findsOneWidget);
    expect(find.text('Nota 2'), findsNothing);
    await uji.kembali();
    await uji.ketuk('Saring: Kasbon');
    await uji.ketuk('Hapus saringan');
    expect(find.text('Saring'), findsOneWidget);
    await uji.kembali();
    await uji.tutup();
  });

  testWidgets('kurang dan lebih di laporan shift dipisah', (tester) async {
    aturLayar(tester, ukuranLayar.first.$2);
    final uji = await LayarUji.buka(tester);
    final toko = uji.toko;
    final shift = SimpananShift(uji.data);
    final laci = (await uji.kerjakan(shift.pantauLaci(toko.tempat).first))
        .first
        .laci;
    for (final terhitung in [1500, 5000]) {
      final s = await uji.kerjakan(
        shift.buka(toko.tempat, toko.pemilik, laciId: laci.id, uangAwal: 0),
      );
      await jual(uji, null, 'Barang lain', 1000, 2000);
      await uji.kerjakan(
        shift.tutup(toko.tempat, toko.pemilik, s.id, terhitung: terhitung),
      );
    }
    await uji.menu('Laporan');
    await uji.ketuk('Laporan Shift');
    expect(find.text(tulisRupiah(500)), findsOneWidget);
    expect(find.text(tulisRupiah(3000)), findsOneWidget);
    expect(find.text(tulisRupiah(4000)), findsOneWidget);
    await periksaSentuh(tester);
    await uji.ketuk('Lebih ${tulisRupiah(3000)}');
    await uji.kembali();
    await uji.kembali();
    await uji.tutup();
  });

  testWidgets('kasir tidak punya menu Laporan', (tester) async {
    aturLayar(tester, ukuranLayar.first.$2);
    final uji = await LayarUji.buka(tester);
    await uji.kerjakan(
      SimpananPengaturan(uji.data).simpan(
        uji.toko.tempat,
        uji.toko.pemilik,
        SetelanShift.sembunyikan,
        true,
      ),
    );
    await uji.sebagai('Sari');
    await uji.aplikasi.bukaMenu();
    expect(find.text('Daftar Nota'), findsOneWidget);
    expect(find.text('Laporan'), findsNothing);
    await uji.tutup();
  });
}

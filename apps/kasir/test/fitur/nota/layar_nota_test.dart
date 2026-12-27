import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart' show tulisRupiah;
import 'package:kasir/data/setelan_shift.dart';
import 'package:kasir/data/simpanan/simpanan_pengaturan.dart';
import 'package:kasir/data/simpanan/simpanan_shift.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/nota.dart';
import 'package:kasir/data/tabel/pembayaran.dart';
import 'package:kasir/data/tabel/staf.dart';
import 'package:kasir/fitur/kasir/layar_kasir.dart';
import 'package:kasir/fitur/nota/layar_retur.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:material_ui/material_ui.dart';

import '../../alat.dart';
import '../../data/alat_barang.dart';
import '../../data/alat_nota.dart';
import '../barang/alat_layar_barang.dart';

void main() {
  setUpAll(muatHuruf);

  Future<List<(JenisNota, int)>> nota(LayarUji uji) async => [
    for (final n in await uji.kerjakan(
      uji.data.select(uji.data.tabelNota).get(),
    ))
      (n.jenis, n.total),
  ];

  for (final (nama, ukuran) in ukuranLayar) {
    for (final skala in [1.0, 1.5]) {
      testWidgets('retur bertahap lalu batal, $nama skala $skala', (
        tester,
      ) async {
        aturLayar(tester, ukuran, skala: skala);
        final uji = await LayarUji.buka(tester);
        final toko = uji.toko;
        final kopi = await uji.barang('Kopi', hargaJual: 5000, stok: 10000);
        final siti = await uji.kerjakan(toko.pelanggan('Bu Siti'));
        await uji.kerjakan(
          toko.jualNota(
            toko.isiKeranjang([
              toko.baris(kopi, nama: 'Kopi', jumlah: 3000, harga: 5000),
              toko.baris(null, nama: 'Barang lain', harga: 2000),
            ], pelangganId: siti),
            bayar: [(JenisBayar.tunai, 10000)],
            kasbon: true,
          ),
        );
        await uji.kerjakan(
          toko.jualNota(toko.isiKeranjang([toko.baris(null, harga: 3000)])),
        );

        await uji.menu('Daftar Nota');
        await periksaSentuh(tester);
        await uji.ketuk('Nota 1, Bu Siti');
        await periksaSentuh(tester);
        await uji.ketuk('Retur atau tukar barang');
        await periksaSentuh(tester);
        await tester.tap(find.byTooltip('Tambah Kopi'));
        await tester.pumpAndSettle();
        await uji.ketuk('Alasan lain');
        await periksaSentuh(tester);
        await uji.ketuk('Simpan retur');
        expect(find.text('Tulis alasannya dulu.'), findsOneWidget);
        await uji.isi('Tulis alasannya', 'Salah ukuran');
        await uji.ketuk('Simpan retur');
        await uji.kabarHilang();
        expect(find.text('Retur 3'), findsWidgets);
        expect(find.text('Kasbon berkurang'), findsOneWidget);
        expect(find.text('Alasan lain, Salah ukuran'), findsOneWidget);
        await periksaSentuh(tester);

        await uji.kembali();
        expect(find.text('Sebagian barangnya sudah diretur.'), findsOneWidget);
        expect(find.text('Batalkan nota'), findsNothing);
        await uji.ketuk('Retur atau tukar barang');
        await uji.ketuk('Pilih semua');
        await uji.ketuk('Barang rusak');
        // Kasbonnya tinggal 2.000.
        expect(find.text('Kembalikan Tunai'), findsOneWidget);
        expect(find.text(tulisRupiah(10000)), findsOneWidget);
        await periksaSentuh(tester);
        await uji.ketuk('Simpan retur');
        await uji.kabarHilang();
        await uji.kembali();
        expect(find.text('Semua barangnya sudah diretur.'), findsOneWidget);
        expect(find.text('Retur atau tukar barang'), findsNothing);
        await uji.kembali();

        await uji.ketuk('Nota 2');
        await uji.ketuk('Batalkan nota');
        await uji.ketuk('Salah input', di: uji.dialog);
        await periksaSentuh(tester);
        await uji.ketuk('Batalkan nota', di: uji.dialog);
        await uji.kabarHilang();
        expect(find.text('Pembatalan 5'), findsWidgets);
        await uji.kembali();
        expect(find.text('Nota ini sudah dibatalkan.'), findsOneWidget);
        await uji.kembali();
        expect(find.text('Diretur semua'), findsOneWidget);
        expect(find.byType(Lencana), findsNWidgets(2));
        expect(await nota(uji), [
          (JenisNota.jual, 17000),
          (JenisNota.jual, 3000),
          (JenisNota.retur, -5000),
          (JenisNota.retur, -12000),
          (JenisNota.batal, -3000),
        ]);
        expect(await uji.kerjakan(toko.stokCocok()), isTrue);
        await uji.tutup();
      });
    }

    testWidgets('tukar barang sampai nota baru, $nama', (tester) async {
      aturLayar(tester, ukuran, skala: 1.5);
      final uji = await LayarUji.buka(tester);
      final toko = uji.toko;
      final kopi = await uji.barang('Kopi', hargaJual: 5000, stok: 10000);
      await uji.barang('Teh', hargaJual: 8000, stok: 10000);
      await uji.kerjakan(
        toko.jualNota(
          toko.isiKeranjang([toko.baris(kopi, nama: 'Kopi', harga: 5000)]),
        ),
      );
      Future<void> bukaTukar() async {
        await uji.menu('Daftar Nota');
        await uji.ketuk('Nota 1');
        await uji.ketuk('Retur atau tukar barang');
        await uji.ketuk('Pilih semua');
        await uji.ketuk('Pelanggan batal');
        await uji.ketuk('Tukar barang');
      }

      // Keranjang yang berisi tidak tertimpa, dan returnya belum tersimpan.
      await uji.menu('Transaksi Kasir');
      await tester.tap(find.byTooltip('Tutup panduan'));
      await tester.pumpAndSettle();
      await uji.ketuk('Teh');
      await bukaTukar();
      expect(find.textContaining('Keranjangnya masih berisi.'), findsOneWidget);
      expect(await nota(uji), hasLength(1));
      await uji.kembali();
      await uji.kembali();
      await uji.menu('Transaksi Kasir');
      if (ukuran.width < 600) await uji.ketuk('Lanjut');
      await uji.ketuk('Kosongkan');
      await uji.kabarHilang();
      if (ukuran.width < 600) await uji.kembali();

      await bukaTukar();
      await uji.kabarHilang();
      expect(find.byType(LayarRetur), findsNothing);
      expect(find.byType(LayarKasir), findsOneWidget);
      expect(find.textContaining('Pilih barang penggantinya.'), findsOneWidget);
      await uji.ketuk('Teh');
      await periksaSentuh(tester);
      expect(
        find.textContaining('pembeli menambah ${tulisRupiah(3000)}'),
        findsOneWidget,
      );
      if (ukuran.width < 600) {
        await uji.ketuk('Lanjut');
        expect(find.textContaining('pembeli menambah'), findsWidgets);
        await periksaSentuh(tester);
      }
      await uji.ketuk('Bayar');
      await uji.ketuk('Uang pas');
      await uji.ketuk('Selesaikan');
      await uji.ketuk('Transaksi baru');
      expect(find.textContaining('Tukar barang.'), findsNothing);
      final semua = await uji.kerjakan(
        uji.data.select(uji.data.tabelNota).get(),
      );
      expect(
        [for (final n in semua) (n.jenis, n.total)],
        [
          (JenisNota.jual, 5000),
          (JenisNota.retur, -5000),
          (JenisNota.jual, 8000),
        ],
      );
      expect(semua[2].notaAsalId, semua[1].id);
      await uji.menu('Daftar Nota');
      await uji.ketuk('Retur 2');
      expect(find.textContaining('Barang penggantinya'), findsOneWidget);
      await uji.kembali();
      await uji.tutup();
    });
  }

  testWidgets('pengelola perlu PIN pemilik', (tester) async {
    aturLayar(tester, ukuranLayar.first.$2);
    final uji = await LayarUji.buka(tester);
    final toko = uji.toko;
    await uji.kerjakan(
      toko.jualNota(toko.isiKeranjang([toko.baris(null, harga: 3000)])),
    );
    await uji.sebagai('Dewi', tugas: 'Pengelola');
    await uji.menu('Daftar Nota');
    await uji.ketuk('Nota 1');
    await uji.ketuk('Batalkan nota');
    await uji.ketuk('Salah input', di: uji.dialog);
    await uji.ketuk('Batalkan nota', di: uji.dialog);
    expect(find.text('Untuk membatalkan nota.'), findsOneWidget);
    // Batal di tengah tidak menyimpan apa pun.
    await tester.tap(find.byTooltip('Tutup').last);
    await tester.pumpAndSettle();
    expect(await nota(uji), hasLength(1));
    await uji.ketuk('Batalkan nota', di: uji.dialog);
    await uji.ketikPin('2580');
    await uji.ketuk('Lanjut');
    await uji.kabarHilang();
    expect(find.text('Disetujui'), findsOneWidget);
    expect(await nota(uji), hasLength(2));
    await uji.kembali();
    await uji.kembali();
    await uji.tutup();
  });

  testWidgets('kasir melihat notanya sendiri, tanpa tombol retur dan jumlah '
      'yang disembunyikan', (tester) async {
    aturLayar(tester, ukuranLayar.first.$2);
    final uji = await LayarUji.buka(tester);
    final toko = uji.toko;
    await uji.kerjakan(
      SimpananPengaturan(uji.data)
          .simpan(toko.tempat, toko.pemilik, SetelanShift.sembunyikan, true),
    );
    await uji.kerjakan(
      toko.jualNota(toko.isiKeranjang([toko.baris(null, harga: 3000)])),
    );
    await uji.sebagai('Sari');
    final sari = (await uji.kerjakan(uji.data.select(uji.data.tabelStaf).get()))
        .firstWhere((s) => s.peran == Peran.kasir);
    final shift = SimpananShift(uji.data);
    final laci = (await uji.kerjakan(shift.pantauLaci(toko.tempat).first))
        .first
        .laci;
    await uji.kerjakan(
      shift.buka(toko.tempat, Pelaku(sari.id), laciId: laci.id, uangAwal: 0),
    );
    await uji.kerjakan(
      toko.jualNota(
        toko.isiKeranjang([toko.baris(null, harga: 4000)]),
        pelaku: Pelaku(sari.id),
      ),
    );
    await uji.menu('Daftar Nota');
    expect(find.text('Nota 2'), findsOneWidget);
    expect(find.text('Nota 1'), findsNothing);
    expect(find.textContaining('Rp'), findsNothing);
    expect(find.textContaining('Tunai'), findsNothing);
    await uji.ketuk('Nota 2');
    expect(find.text('Cetak struk'), findsOneWidget);
    expect(find.text('Batalkan nota'), findsNothing);
    expect(find.text('Retur atau tukar barang'), findsNothing);
    await uji.kembali();
    await uji.tutup();
  });

  testWidgets('mencari dan menyaring nota', (tester) async {
    aturLayar(tester, ukuranLayar.first.$2);
    final uji = await LayarUji.buka(tester);
    final toko = uji.toko;
    await uji.menu('Daftar Nota');
    expect(find.text('Belum ada nota.'), findsOneWidget);
    for (final nama in ['Kopi', 'Teh']) {
      await uji.kerjakan(
        toko.jualNota(toko.isiKeranjang([toko.baris(null, nama: nama)])),
      );
    }
    expect(find.text('Nota 1'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'teh');
    await tester.pumpAndSettle();
    expect(find.text('Nota 1'), findsNothing);
    expect(find.text('Hari ini'), findsNothing);
    await uji.ketuk('Retur');
    expect(find.textContaining('Tidak ada nota yang cocok.'), findsOneWidget);
    await tester.tap(find.byTooltip('Hapus pencarian'));
    await uji.ketuk('Semua');
    expect(find.text('Nota 1'), findsOneWidget);
    await uji.tutup();
  });
}

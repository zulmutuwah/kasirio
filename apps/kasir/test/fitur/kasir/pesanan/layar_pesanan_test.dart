import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/hitungan_keranjang.dart';
import 'package:kasir/data/setelan_kasir.dart';
import 'package:kasir/data/simpanan/simpanan_pengaturan.dart';
import 'package:kasir/data/simpanan/simpanan_pesanan.dart';
import 'package:kasir/fitur/kasir/bagian/daftar_barang.dart';
import 'package:kasir/fitur/kasir/bayar/layar_bayar.dart';
import 'package:kasir/fitur/kasir/pesanan/layar_pesanan.dart';
import 'package:kasir/fitur/kasir/pesanan/layar_pisah.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:material_ui/material_ui.dart';

import '../../../alat.dart';
import '../../../alat_aplikasi.dart';
import '../../../data/alat_data.dart';
import '../../../data/alat_jualan.dart';

const _semua = (teks: '', jenis: null, arsip: false, paling: 100);

void main() {
  setUpAll(muatHuruf);

  String rp(int n) => tulisRupiah(n);

  /// Kasir dengan Teh (Rp 5.000) dan Beras (Rp 15.000), belum ada isinya.
  Future<(AplikasiUji, TokoUji, {String teh, String beras})> siap(
    WidgetTester tester, {
    Size ukuran = const Size(360, 780),
    double skala = 1,
    bool meja = false,
  }) async {
    aturLayar(tester, ukuran, skala: skala);
    final uji = await AplikasiUji.buka(tester);
    await uji.siap(halaman: 'Transaksi Kasir');
    final toko = await TokoUji.dariData(uji.data);
    final teh = await toko.barang('Teh', hargaJual: 5000);
    final beras = await toko.barang('Beras', hargaJual: 15000);
    await toko.stok(teh, 9000);
    await toko.stok(beras, 9000);
    if (meja) {
      await SimpananPengaturan(uji.data)
          .simpan(toko.tempat, toko.pemilik, SetelanKasir.nomorMeja, true);
    }
    await tester.pumpAndSettle();
    return (uji, toko, teh: teh, beras: beras);
  }

  Future<List<PesananLengkap>> daftar(TokoUji toko) =>
      SimpananPesanan(toko.data).cari(toko.tempat, _semua);

  Future<void> isi(AplikasiUji uji, List<String> barang) async {
    for (final b in barang) {
      await uji.ketuk(b, di: find.byType(DaftarBarangKasir));
    }
    if (find.text('Lanjut').evaluate().isNotEmpty) await uji.ketuk('Lanjut');
  }

  Future<void> tahan(AplikasiUji uji, String nama, {String? meja}) async {
    await uji.ketuk('Tahan');
    await uji.isi('Nama pesanan (boleh kosong)', nama);
    if (meja != null) await uji.isi('Nomor meja (boleh kosong)', meja);
    await uji.ketuk('Tahan', di: uji.dialog);
    await uji.kabarHilang();
  }

  Future<void> bukaDaftar(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.receipt_long_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(LayarPesanan), findsOneWidget);
  }

  Future<void> tanda(WidgetTester tester, String nama) async {
    await tester.ensureVisible(find.byTooltip(nama));
    await tester.tap(find.byTooltip(nama));
    await tester.pumpAndSettle();
  }

  for (final (nama, ukuran) in ukuranLayar) {
    for (final skala in [1.0, 1.5]) {
      testWidgets('muat dan mudah disentuh di $nama, huruf ${skala}x', (
        tester,
      ) async {
        final semantik = tester.ensureSemantics();
        final (uji, _, teh: _, beras: _) = await siap(
          tester,
          ukuran: ukuran,
          skala: skala,
          meja: true,
        );
        await periksaSentuh(tester);
        await bukaDaftar(tester);
        expect(find.text('Belum ada pesanan tertahan'), findsOneWidget);
        await periksaSentuh(tester);
        await uji.kembali();
        await isi(uji, ['Teh', 'Teh']);
        await uji.ketuk('Tahan');
        await periksaSentuh(tester);
        await uji.isi('Nama pesanan (boleh kosong)', 'Ibu Sri Rahayu');
        await uji.isi('Nomor meja (boleh kosong)', '5');
        await uji.ketuk('Tahan', di: uji.dialog);
        await uji.kabarHilang();
        await isi(uji, ['Teh', 'Beras']);
        await tahan(uji, 'Pak Budi');
        await periksaSentuh(tester);
        await bukaDaftar(tester);
        await periksaSentuh(tester);
        await uji.ketuk('Pak Budi');
        await periksaSentuh(tester);
        await uji.ketuk('Gabung dengan pesanan lain');
        await uji.ketuk('Ibu Sri Rahayu', di: uji.dialog);
        await periksaSentuh(tester);
        await uji.ketuk('Lanjut', di: uji.dialog);
        await periksaSentuh(tester);
        await tester.tap(find.byTooltip('Tutup'));
        await tester.pumpAndSettle();
        await uji.ketuk('Pak Budi');
        await uji.ketuk('Pisah nota');
        expect(find.byType(LayarPisah), findsOneWidget);
        await tanda(tester, 'Tambah Teh');
        await periksaSentuh(tester);
        await uji.kembali();
        await periksaSentuh(tester);
        await uji.tutup();
        semantik.dispose();
      });
    }
  }

  testWidgets('tahan, tutup aplikasi, buka lagi, ubah, lalu bayar', (
    tester,
  ) async {
    final (uji, toko, :teh, beras: _) = await siap(tester);
    await isi(uji, ['Teh', 'Beras']);
    await tahan(uji, 'Bu Sri');
    // Kembali ke daftar barang untuk pembeli berikutnya.
    expect(find.text('Transaksi Kasir'), findsOneWidget);
    expect(find.text('Lanjut'), findsNothing);
    expect(find.byTooltip('Pesanan tertahan, 1'), findsOneWidget);

    await uji.bukaLagi();
    expect(find.byTooltip('Pesanan tertahan, 1'), findsOneWidget);
    await bukaDaftar(tester);
    await uji.ketuk('Bu Sri');
    await uji.ketuk('Buka pesanan');
    expect(find.text('Keranjang'), findsOneWidget);
    expect(find.text('Bu Sri'), findsOneWidget);
    await tanda(tester, 'Tambah Teh');
    await uji.ketuk('Bayar');
    await uji.ketuk('Selesaikan');
    await uji.ketuk('Transaksi baru');
    expect(find.byTooltip('Pesanan tertahan'), findsOneWidget);
    expect(await daftar(toko), isEmpty);
    final nota = await uji.data.select(uji.data.tabelNota).getSingle();
    expect((nota.total, nota.pesananId != null), (25000, true));
    final stok = await (uji.data.select(
      uji.data.tabelStok,
    )..where((t) => t.barangId.equals(teh))).getSingle();
    expect(stok.jumlah, 7000);
    await uji.tutup();
  });

  testWidgets('membuka pesanan menahan isi keranjang dan memberi tahu', (
    tester,
  ) async {
    final (uji, toko, teh: _, beras: _) = await siap(
      tester,
      ukuran: const Size(1366, 768),
    );
    await isi(uji, ['Teh']);
    await tahan(uji, 'Bu Sri');
    await isi(uji, ['Beras']);
    await bukaDaftar(tester);
    await uji.ketuk('Bu Sri');
    expect(
      find.textContaining('Isi keranjang yang sekarang ikut ditahan'),
      findsOneWidget,
    );
    await uji.ketuk('Buka pesanan');
    expect(find.text('Isi keranjang sebelumnya ikut ditahan.'), findsOneWidget);
    expect((await daftar(toko)).map((p) => p.isi.baris.single.nama).toSet(), {
      'Teh',
      'Beras',
    });
    await uji.kabarHilang();
    // Mengosongkan tidak menghapus pesanannya.
    await uji.ketuk('Kosongkan');
    expect(
      find.text('Keranjang dikosongkan. Pesanannya masih tertahan.'),
      findsOneWidget,
    );
    expect(await daftar(toko), hasLength(2));
    await uji.tutup();
  });

  testWidgets('menghapus baris terakhir melepas pesanannya', (tester) async {
    final (uji, toko, teh: _, beras: _) = await siap(tester);
    await isi(uji, ['Teh']);
    await tahan(uji, 'Bu Sri');
    await bukaDaftar(tester);
    await uji.ketuk('Bu Sri');
    await uji.ketuk('Buka pesanan');
    await tanda(tester, 'Hapus Teh');
    expect(
      find.text('Teh dihapus. Pesanannya masih tertahan.'),
      findsOneWidget,
    );
    await uji.kabarHilang();
    // Pembeli berikutnya tidak memakai pesanan itu.
    await uji.kembali();
    await isi(uji, ['Beras']);
    await uji.ketuk('Bayar');
    await uji.ketuk('Selesaikan');
    final nota = await uji.data.select(uji.data.tabelNota).getSingle();
    expect(nota.pesananId, isNull);
    expect((await daftar(toko)).single.sebutan, 'Bu Sri');
    await uji.tutup();
  });

  testWidgets('pisah nota langsung ke pembayaran, sisanya tetap', (
    tester,
  ) async {
    final (uji, toko, teh: _, beras: _) = await siap(tester);
    await isi(uji, ['Teh', 'Teh', 'Teh', 'Beras']);
    await uji.ketuk('Pisah nota');
    Tombol bayar() => tester.widget<Tombol>(
      find.widgetWithText(Tombol, 'Bayar yang dipilih'),
    );
    expect(bayar().ditekan, isNull);
    await tanda(tester, 'Tambah Teh');
    await uji.ketuk('0 dari 1');
    await uji.isi('Dibayar sekarang', '2');
    await uji.ketuk('Pakai jumlah ini');
    expect(find.text('Isi paling banyak 1.'), findsOneWidget);
    await uji.isi('Dibayar sekarang', '0,5');
    await uji.ketuk('Pakai jumlah ini');
    expect(find.text(rp(12500)), findsOneWidget);
    expect(find.text(rp(17500)), findsOneWidget);
    await uji.ketuk('Bayar yang dipilih');
    expect(find.byType(LayarBayar), findsOneWidget);
    await uji.ketuk('Selesaikan');
    final nota = await uji.data.select(uji.data.tabelNota).getSingle();
    expect(nota.total, 12500);
    final sisa = (await daftar(toko)).single;
    expect(sisa.isi.baris.map((b) => b.jumlah), [2000, 500]);
    await uji.tutup();
  });

  for (final (nama, ukuran) in ukuranLayar) {
    testWidgets('pisah dari daftar pesanan juga ke pembayaran, $nama', (
      tester,
    ) async {
      final (uji, toko, teh: _, beras: _) = await siap(tester, ukuran: ukuran);
      await isi(uji, ['Teh', 'Teh']);
      await tahan(uji, 'Bu Sri');
      await bukaDaftar(tester);
      await uji.ketuk('Bu Sri');
      await uji.ketuk('Pisah nota');
      await tanda(tester, 'Tambah Teh');
      await uji.ketuk('Bayar yang dipilih');
      expect(find.byType(LayarBayar), findsOneWidget);
      await uji.ketuk('Selesaikan');
      expect((await daftar(toko)).single.isi.baris.single.jumlah, 1000);
      await uji.tutup();
    });
  }

  testWidgets('semua barang dipilih tidak bisa dipisah', (tester) async {
    final (uji, _, teh: _, beras: _) = await siap(tester);
    await isi(uji, ['Teh', 'Teh']);
    await uji.ketuk('Pisah nota');
    await uji.ketuk('0 dari 2');
    await uji.ketuk('Semuanya, 2');
    expect(find.textContaining('Semua barang dipilih.'), findsOneWidget);
    expect(
      tester
          .widget<Tombol>(find.widgetWithText(Tombol, 'Bayar yang dipilih'))
          .ditekan,
      isNull,
    );
    await uji.tutup();
  });

  testWidgets('gabung meminta persetujuan dulu', (tester) async {
    final (uji, toko, teh: _, beras: _) = await siap(tester);
    await isi(uji, ['Teh']);
    await tahan(uji, 'Bu Sri');
    await isi(uji, ['Teh', 'Beras']);
    await tahan(uji, 'Pak Budi');
    await bukaDaftar(tester);
    await uji.ketuk('Bu Sri');
    await uji.ketuk('Gabung dengan pesanan lain');
    await uji.ketuk('Pak Budi', di: uji.dialog);
    await uji.ketuk('Lanjut', di: uji.dialog);
    expect(
      find.textContaining('Barang yang sama dijumlahkan: Teh.'),
      findsOneWidget,
    );
    expect(find.text(rp(25000)), findsOneWidget);
    expect(await daftar(toko), hasLength(2));
    await uji.ketuk('Gabungkan 2 pesanan');
    expect(find.text('Bu Sri + Pak Budi'), findsOneWidget);
    expect((await daftar(toko)).single.isi.total(kelipatan: 0).total, 25000);
    await uji.tutup();
  });

  testWidgets('hapus ke Arsip, urungkan, pulihkan, cari, dan saring', (
    tester,
  ) async {
    final (uji, toko, teh: _, beras: _) = await siap(tester, meja: true);
    await isi(uji, ['Teh']);
    await tahan(uji, 'Bu Sri');
    await isi(uji, ['Beras']);
    await tahan(uji, '', meja: '7');
    await bukaDaftar(tester);
    expect(find.text('Semua (2)'), findsOneWidget);
    await uji.ketuk('Makan di tempat');
    expect(find.text('Pesanan meja 7'), findsOneWidget);
    expect(find.text('Bu Sri'), findsNothing);
    await uji.ketuk('Umum');
    expect(find.text('Bu Sri'), findsOneWidget);
    expect(find.text('Pesanan meja 7'), findsNothing);
    await tester.enterText(find.byType(TextField), 'nasi');
    await tester.pumpAndSettle();
    expect(find.text('Tidak ditemukan'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'teh');
    await tester.pumpAndSettle();
    await uji.ketuk('Bu Sri');
    await uji.ketuk('Hapus pesanan');
    expect(await daftar(toko), hasLength(1));
    await uji.ketuk('Urungkan');
    expect(await daftar(toko), hasLength(2));
    await uji.kabarHilang();
    await uji.ketuk('Bu Sri');
    await uji.ketuk('Hapus pesanan');
    await uji.kabarHilang();
    await tester.ensureVisible(find.text('Arsip'));
    await uji.ketuk('Arsip');
    await uji.ketuk('Bu Sri');
    expect(find.text('Buka pesanan'), findsNothing);
    await uji.ketuk('Pulihkan');
    expect(find.text('Arsip masih kosong'), findsNothing);
    expect(await daftar(toko), hasLength(2));
    await uji.tutup();
  });

  testWidgets('stok kurang dan harga berubah hanya mengingatkan', (
    tester,
  ) async {
    final (uji, toko, :teh, beras: _) = await siap(tester);
    await isi(uji, ['Teh']);
    await tahan(uji, 'Bu Sri');
    await (uji.data.update(uji.data.tabelBarang)
          ..where((t) => t.id.equals(teh)))
        .write(const TabelBarangCompanion(hargaJual: Value(6000)));
    await toko.stok(teh, -9000);
    await tester.pumpAndSettle();
    await bukaDaftar(tester);
    await uji.ketuk('Bu Sri');
    expect(find.textContaining('Stok kurang: Teh'), findsOneWidget);
    expect(find.textContaining('Teh (sekarang ${rp(6000)})'), findsOneWidget);
    await uji.ketuk('Buka pesanan');
    expect(find.textContaining('Stok kurang: Teh'), findsOneWidget);
    await uji.ketuk('Bayar');
    await uji.ketuk('Selesaikan');
    final nota = await uji.data.select(uji.data.tabelNota).getSingle();
    expect(nota.total, 5000);
    await uji.tutup();
  });

  testWidgets('meja yang masih punya pesanan diberi tahu', (tester) async {
    final (uji, _, teh: _, beras: _) = await siap(tester, meja: true);
    await isi(uji, ['Teh']);
    await tahan(uji, '', meja: '5');
    await isi(uji, ['Beras']);
    await uji.ketuk('Tahan');
    await uji.isi('Nomor meja (boleh kosong)', '5');
    await tester.pumpAndSettle();
    expect(find.textContaining('sudah punya pesanan lain'), findsOneWidget);
    await uji.tutup();
  });

  testWidgets('kasir biasa boleh menahan dan membuka pesanan', (tester) async {
    final (uji, toko, teh: _, beras: _) = await siap(tester);
    await uji.ke('Pengaturan');
    await uji.ketuk('Staf');
    await uji.tambahStaf('Sari', pin: '7391');
    await uji.kabarHilang();
    await uji.kembali();
    await uji.gantiKasir();
    await uji.ketuk('Sari');
    await uji.ketikPin('7391');
    await uji.ketuk('Masuk');
    await uji.kabarHilang();
    await uji.ke('Transaksi Kasir');
    await isi(uji, ['Teh']);
    await tahan(uji, 'Bu Sri');
    expect((await daftar(toko)).single.pembuat, 'Sari');
    await bukaDaftar(tester);
    await uji.ketuk('Bu Sri');
    await uji.ketuk('Buka pesanan');
    expect(find.text('Keranjang'), findsOneWidget);
    await uji.tutup();
  });
}

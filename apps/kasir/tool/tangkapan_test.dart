// Membuat tangkapan layar untuk PR:
//   flutter test tool/tangkapan_test.dart
// Hasilnya ada di build/tangkapan.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:kasir/data/simpanan/simpanan_kategori.dart';
import 'package:kasir/data/tabel/stok.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:material_ui/material_ui.dart';

import '../test/alat.dart';
import '../test/alat_aplikasi.dart';
import '../test/data/alat_barang.dart';
import '../test/fitur/barang/alat_layar_barang.dart';

void main() {
  setUpAll(muatHuruf);

  Future<void> simpan(WidgetTester tester, String nama) async {
    await tester.pumpAndSettle();
    final kotak = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const ValueKey('tangkapan')),
    );
    await tester.runAsync(() async {
      final gambar = await kotak.toImage(pixelRatio: 2);
      final isi = await gambar.toByteData(format: ui.ImageByteFormat.png);
      final berkas = File('build/tangkapan/$nama.png');
      await berkas.parent.create(recursive: true);
      await berkas.writeAsBytes(isi!.buffer.asUint8List());
    });
  }

  Widget bingkai(Widget aplikasi) =>
      RepaintBoundary(key: const ValueKey('tangkapan'), child: aplikasi);

  for (final (nama, ukuran) in [
    ('hp', const Size(360, 780)),
    ('lebar', const Size(1366, 768)),
  ]) {
    testWidgets('menu dan staf $nama', (tester) async {
      aturLayar(tester, ukuran);
      final uji = await AplikasiUji.buka(tester, bingkai: bingkai);
      Future<void> potret(String layar) => simpan(tester, '$layar-$nama');

      await uji.siap();
      await potret('1-pengaturan');
      await uji.bukaMenu();
      await potret('2-menu');
      await uji.ketuk('Pusat Bantuan');
      await potret('3-bantuan');
      await uji.kembali();
      await uji.ketuk('Toko', di: find.byType(Baris));
      await potret('4-toko');
      await uji.kembali();
      await uji.ketuk('Staf');
      await uji.tambahStaf('Sari Rahmawati', pin: '7391');
      await uji.tambahStaf('Dimas', tugas: 'Admin stok');
      await uji.kabarHilang();
      await potret('5-staf');
      await uji.ketuk('Tambah staf');
      await uji.isi('Nama', 'dimas');
      await uji.ketuk('Simpan', di: uji.dialog);
      await potret('6-tambah-staf');
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
      await uji.kembali();
      await uji.ketuk('Profil dan PIN');
      await potret('7-profil');
      await uji.ketuk('Ganti kasir');
      await potret('8-ganti-kasir');
      await uji.ketuk('Sari Rahmawati');
      for (var i = 0; i < 3; i++) {
        await uji.ketikPin('0000');
        await uji.ketuk('Masuk');
      }
      await potret('9-pin-salah');
      await uji.ketikPin('7391');
      await uji.ketuk('Masuk');
      await potret('10-sebagai-kasir');
      await uji.tutup();
    });

    testWidgets('barang dan stok $nama', (tester) async {
      aturLayar(tester, ukuran);
      final uji = await LayarUji.buka(tester, bingkai: bingkai);
      final toko = uji.toko;
      Future<void> potret(String layar) =>
          simpan(tester, 'barang-stok/$layar-$nama');

      final kategori = <String, String>{};
      for (final k in ['Sembako', 'Minuman', 'Jasa']) {
        kategori[k] = await uji.kerjakan(
          SimpananKategori(uji.data).tambah(toko.tempat, toko.pemilik, k),
        );
      }
      final gula = await uji.barang(
        'Gula Pasir 1 Kg',
        hargaBeli: 15500,
        hargaJual: 18000,
        stok: 20000,
        minimum: 10000,
        kategoriId: kategori['Sembako'],
      );
      await uji.barang(
        'Minyak Goreng 2 Liter',
        hargaBeli: 34000,
        hargaJual: 38500,
        stok: 3000,
        minimum: 6000,
        kategoriId: kategori['Sembako'],
      );
      await uji.barang(
        'Air Mineral 600 ml',
        hargaBeli: 2600,
        hargaJual: 4000,
        kategoriId: kategori['Minuman'],
      );
      await uji.barang(
        'Teh Botol',
        hargaBeli: 3800,
        hargaJual: 5000,
        stok: 48000,
        kategoriId: kategori['Minuman'],
      );
      await uji.barang(
        'Fotokopi',
        hargaBeli: 150,
        hargaJual: 500,
        dihitung: false,
        kategoriId: kategori['Jasa'],
      );
      uji.aplikasi.maju(const Duration(days: 3));
      await uji.kerjakan(toko.datang(gula, 24000, 16000));
      uji.aplikasi.maju(const Duration(hours: 2));
      await uji.kerjakan(
        toko.stokToko.kurangi(
          toko.tempat,
          toko.pemilik,
          gula,
          jumlah: Jumlah.utuh(6),
          alasan: AlasanStok.dipakaiSendiri,
        ),
      );
      uji.aplikasi.maju(const Duration(hours: 1));
      await uji.kerjakan(
        toko.stokToko.kurangi(
          toko.tempat,
          toko.pemilik,
          gula,
          jumlah: Jumlah.utuh(1),
          alasan: AlasanStok.rusak,
          catatan: 'Bungkusnya sobek',
        ),
      );

      await uji.aplikasi.bukaMenu();
      await potret('1-menu');
      await uji.ketuk('Manajemen');
      await potret('2-manajemen');
      await uji.ketuk('Barang dan Jasa');
      await potret('3-barang');
      await uji.ketuk('Urut: nama');
      await potret('4-saring');
      await uji.ketuk('Lihat barang');
      await uji.ketuk('Gula Pasir 1 Kg');
      await potret('5-rincian');
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -420));
      await potret('6-rincian-stok');
      await tester.ensureVisible(find.text('Ubah harga').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ubah harga').first);
      await potret('7-harga-beli');
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
      await uji.ketuk('Riwayat stok');
      await potret('8-riwayat');
      await uji.kembali();
      await uji.ketuk('Tambah barang');
      await potret('9-tambah');
      await uji.isi('Nama barang', 'Kopi Bubuk');
      await uji.ketuk('Tanpa kategori');
      await potret('10-kategori-dropdown');
      await uji.ketuk('Minuman');
      await uji.isi('Harga beli per Pcs', '12000');
      await uji.isi('Untung dari modal (boleh kosong)', '20');
      await uji.ketuk('Isian lain');
      await tester.ensureVisible(find.text('Harga beli per Pcs'));
      await potret('11-harga');
      await uji.kembali();
      await uji.ketuk('Buang perubahan');
      await uji.kembali();
      await uji.ketuk('Kategori Barang');
      await potret('12-kategori');
      await uji.kembali();
      await uji.ketuk('Manajemen Stok');
      await potret('13-stok');
      await uji.ketuk('Minyak Goreng 2 Liter');
      await uji.isi('Jumlah', '12');
      await uji.ketuk('Simpan', di: uji.dialog);
      await potret('14-barang-datang');
      await uji.ketuk('Samakan');
      await uji.isi('Hitungan di rak', '2');
      await potret('15-samakan');
      await tester.tap(find.byTooltip('Tutup'));
      await tester.pumpAndSettle();
      await uji.kembali();
      await uji.menu('Pengaturan');
      await uji.ketuk('Metode Modal');
      await uji.ketuk('Barang lama dulu');
      await potret('16-metode-modal');
      await uji.kembali();
      await uji.sebagai('Sari Rahmawati');
      await uji.manajemen('Barang dan Jasa');
      await uji.ketuk('Gula Pasir 1 Kg');
      await potret('17-rincian-kasir');
      await uji.tutup();
    });
  }
}

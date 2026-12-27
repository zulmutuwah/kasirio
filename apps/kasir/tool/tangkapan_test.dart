// Membuat tangkapan layar untuk PR:
//   flutter test tool/tangkapan_test.dart
// Hasilnya ada di build/tangkapan.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/setelan_kasir.dart';
import 'package:kasir/data/simpanan/simpanan_pengaturan.dart';
import 'package:kasir/data/simpanan/simpanan_potongan.dart';
import 'package:kasir/data/tabel/umum.dart';
import 'package:kasir/fitur/pelanggan/layar_pelanggan.dart';
import 'package:kasir/fitur/potongan/layar_potongan.dart';
import 'package:kasir/perangkat/kamera_ponsel.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:material_ui/material_ui.dart';

import '../test/alat.dart';
import '../test/alat_aplikasi.dart';
import '../test/data/alat_data.dart';
import '../test/data/alat_jualan.dart';
import '../test/perangkat/kamera_uji.dart';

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

    testWidgets('kasir $nama', (tester) async {
      aturLayar(tester, ukuran);
      final uji = await AplikasiUji.buka(tester, bingkai: bingkai);
      Future<void> potret(String layar) => simpan(tester, 'kasir/$layar-$nama');
      Future<void> tutupDialog() async {
        await tester.tap(find.byTooltip('Tutup'));
        await tester.pumpAndSettle();
      }

      await uji.siap(halaman: 'Transaksi Kasir');
      await potret('1-kosong');
      await uji.ketuk('Ketik harga saja');
      await potret('2-ketik-harga');
      await tutupDialog();

      final toko = await _isiToko(uji.data);
      await tester.pumpAndSettle();
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.text('Teh Botol 350 ml').first);
        await tester.pumpAndSettle();
      }
      await uji.ketuk('Beras Pandan Wangi 5 kg');
      await uji.ketuk('Telur Ayam');
      await uji.ketuk('Uang pembeli');
      await uji.isi('Dibeli seharga', '20000');
      await tester.pump();
      await potret('3-timbangan');
      await uji.ketuk('Tambahkan', di: uji.dialog);
      await potret('4-daftar');
      if (nama == 'hp') await uji.ketuk('Lanjut');
      await uji.ketuk('Diskon');
      await potret('5-diskon');
      await uji.ketuk('Langganan', di: uji.dialog);
      await uji.ketuk('Pelanggan');
      await potret('6-pelanggan');
      await uji.ketuk('Bu Rina', di: uji.dialog);
      await potret('7-keranjang');
      await uji.ketuk('Beras Pandan Wangi 5 kg', di: find.byType(Kartu));
      await potret('8-ubah-barang');
      await tutupDialog();
      if (nama == 'hp') await uji.kembali();
      await SimpananPengaturan(uji.data).simpan(
        toko.tempat,
        toko.pemilik,
        SetelanKasir.tampilan,
        TampilanBarang.kotak,
      );
      await potret('9-kotak');

      await uji.ke('Pengaturan');
      await uji.ketuk('Transaksi');
      await potret('10-pengaturan-transaksi');
      for (final (layar, halaman) in [
        (
          '11-potongan',
          LayarPotongan(tempat: toko.tempat, pelaku: toko.pemilik),
        ),
        (
          '12-pelanggan',
          LayarPelanggan(tempat: toko.tempat, pelaku: toko.pemilik),
        ),
      ]) {
        tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .push(MaterialPageRoute<void>(builder: (_) => halaman));
        await potret(layar);
      }
      final kamera = KameraUji();
      MobileScannerPlatform.instance = kamera;
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(
            MaterialPageRoute<void>(
              builder: (_) => LayarKamera(
                terbaca: (_) async => 'Teh Botol 350 ml: 2 Botol di keranjang',
              ),
            ),
          );
      await tester.pumpAndSettle();
      kamera.lihat([barcode('8990001')]);
      await tester.pumpAndSettle();
      await potret('13-scan-kamera');
      await uji.tutup();
    });
  }
}

/// Barang, potongan, dan pelanggan karangan.
Future<TokoUji> _isiToko(DataKasirio d) async {
  final toko = await TokoUji.dari(d);
  final waktu = d.sekarang();
  final kategori = <String, String>{};
  for (final nama in ['Sembako', 'Minuman', 'Kebersihan']) {
    final id = kategori[nama] = idBaru();
    await d
        .into(d.tabelKategori)
        .insert(
          TabelKategoriCompanion.insert(
            id: id,
            usahaId: toko.tempat.usahaId,
            nama: nama,
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
        );
  }
  for (final (nama, jenis, satuan, jual, beli, stok, diskon) in [
    ('Beras Pandan Wangi 5 kg', 'Sembako', 'Karung', 78500, 71000, 12000, null),
    ('Telur Ayam', 'Sembako', 'kg', 28000, 25500, 8500, null),
    ('Gula Pasir', 'Sembako', 'kg', 17500, 15800, 24000, null),
    ('Teh Botol 350 ml', 'Minuman', 'Botol', 5000, 3600, 1000, null),
    ('Kopi Sachet', 'Minuman', 'Pcs', 2000, 1500, 60000, null),
    ('Air Mineral 600 ml', 'Minuman', 'Botol', 4000, 2300, 0, null),
    ('Sabun Mandi', 'Kebersihan', 'Pcs', 4500, 3400, 30000, 1000),
    ('Sampo Botol', 'Kebersihan', 'Botol', 24500, 20000, 7000, null),
  ]) {
    final id = await toko.barang(
      nama,
      kategoriId: kategori[jenis],
      hargaJual: jual,
    );
    await (d.update(d.tabelBarang)..where((t) => t.id.equals(id))).write(
      TabelBarangCompanion(
        satuan: Value(satuan),
        hargaBeli: Value(beli),
        diskonPersen: Value(diskon),
      ),
    );
    if (stok > 0) await toko.stok(id, stok);
  }
  final potongan = SimpananPotongan(d);
  await potongan.simpanDiskon(
    toko.tempat,
    toko.pemilik,
    nama: 'Langganan',
    persen: 500,
  );
  await potongan.simpanPajak(
    toko.tempat,
    toko.pemilik,
    nama: 'PPN',
    persen: 1100,
    bawaan: true,
  );
  await potongan.simpanBiaya(
    toko.tempat,
    toko.pemilik,
    nama: 'Bungkus',
    rupiah: 1000,
    otomatis: false,
  );
  for (final (nama, telepon) in [
    ('Bu Rina', '0812-0000-0001'),
    ('Pak Budi', null),
  ]) {
    await d
        .into(d.tabelPelanggan)
        .insert(
          TabelPelangganCompanion.insert(
            id: idBaru(),
            usahaId: toko.tempat.usahaId,
            nama: nama,
            telepon: Value(telepon),
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
        );
  }
  await SimpananPengaturan(d)
      .simpan(toko.tempat, toko.pemilik, SetelanKasir.jualNominal, true);
  return toko;
}

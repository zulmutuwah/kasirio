import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/simpanan/simpanan_toko.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:material_ui/material_ui.dart';

import '../../alat_aplikasi.dart';
import '../../data/alat_barang.dart';
import '../../data/alat_data.dart';

/// Aplikasi yang tokonya sudah siap, dengan PIN 2580 kecuali diminta tanpa PIN.
class LayarUji {
  LayarUji._(this.aplikasi, this.toko);

  final AplikasiUji aplikasi;
  final TokoUji toko;

  static Future<LayarUji> buka(
    WidgetTester tester, {
    Widget Function(Widget aplikasi)? bingkai,
    bool pin = true,
  }) async {
    final aplikasi = await AplikasiUji.buka(tester, bingkai: bingkai);
    await aplikasi.siap(pin: pin);
    final data = aplikasi.data;
    final tempat = (await SimpananToko(data).tempat())!;
    final pemilik = await data.select(data.tabelStaf).getSingle();
    return LayarUji._(aplikasi, TokoUji.dari(data, tempat, Pelaku(pemilik.id)));
  }

  WidgetTester get tester => aplikasi.tester;
  DataKasirio get data => aplikasi.data;
  Finder get dialog => aplikasi.dialog;

  Future<void> ketuk(String teks, {Finder? di}) => aplikasi.ketuk(teks, di: di);
  Future<void> isi(String label, String teks) async {
    await aplikasi.isi(label, teks);
    await tester.pumpAndSettle();
  }

  Future<void> kembali() => aplikasi.kembali();

  /// Hanya tombol PIN, karena isian di belakangnya bisa bertuliskan 0.
  Future<void> ketikPin(String pin) async {
    for (final angka in pin.split('')) {
      await ketuk(angka, di: find.byType(TombolPin));
    }
  }

  Future<void> kabarHilang() => aplikasi.kabarHilang();
  Future<void> tutup() => aplikasi.tutup();

  /// Menjalankan [tugas] di data sambil layarnya tetap berjalan. Tanpa ini,
  /// perubahan data yang sedang dipantau layar tidak pernah selesai.
  Future<T> kerjakan<T>(Future<T> tugas) async {
    var selesai = false;
    tugas.then((_) => selesai = true, onError: (_) => selesai = true);
    for (var i = 0; i < 5000 && !selesai; i++) {
      await tester.pump(const Duration(milliseconds: 1));
    }
    if (!selesai) fail('Pekerjaan di data tidak selesai.');
    final hasil = await tugas;
    await tester.pumpAndSettle();
    return hasil;
  }

  Future<void> menu(String judul) async {
    await aplikasi.bukaMenu();
    await ketuk(judul, di: find.byType(Drawer));
  }

  Future<void> manajemen(String judul) async {
    await menu('Manajemen');
    await ketuk(judul);
  }

  Future<String> barang(
    String nama, {
    int hargaBeli = 100,
    int hargaJual = 1000,
    int stok = 0,
    int? minimum,
    bool dihitung = true,
    String? kategoriId,
  }) async {
    aplikasi.maju(const Duration(minutes: 1));
    return kerjakan(
      toko.barangBaru(
        nama,
        hargaBeli: hargaBeli,
        hargaJual: hargaJual,
        stok: stok,
        minimum: minimum,
        dihitung: dihitung,
        kategoriId: kategoriId,
      ),
    );
  }

  /// Menambah staf, lalu masuk sebagai staf itu. Dimulai dari Pengaturan.
  Future<void> sebagai(String nama, {String? tugas}) async {
    await ketuk('Staf');
    await aplikasi.tambahStaf(nama, tugas: tugas, pin: '7391');
    await kabarHilang();
    await kembali();
    await aplikasi.gantiKasir();
    await ketuk(nama);
    await ketikPin('7391');
    await ketuk('Masuk');
    await kabarHilang();
  }

  String nilai(String label) => tester
      .widget<TextField>(
        find.descendant(
          of: find.ancestor(of: find.text(label), matching: find.byType(Isian)),
          matching: find.byType(TextField),
        ),
      )
      .controller!
      .text;

  /// Harga beli contohnya Rp 777, jadi mudah dicari.
  void tidakAdaModal() {
    expect(find.textContaining('777'), findsNothing);
    for (final kata in ['Modal', 'Untung', 'Terakhir']) {
      expect(find.textContaining(kata), findsNothing, reason: kata);
    }
  }
}

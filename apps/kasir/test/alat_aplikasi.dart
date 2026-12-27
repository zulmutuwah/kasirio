import 'package:drift/drift.dart' show QueryExecutor;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/aplikasi/gerbang.dart';
import 'package:kasir/aplikasi/penyedia.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/main.dart';
import 'package:kasir/tampilan/tampilan.dart';
import 'package:material_ui/material_ui.dart';

import 'data/alat_data.dart';

/// Menjalankan aplikasi dari layar pertama dengan data di memori.
class AplikasiUji {
  AplikasiUji._(this.tester, this._gagal, this._bingkai, this._penyimpanan);

  final WidgetTester tester;

  /// Pengganti penyedia, misalnya titik sambung ke fitur lain.
  List<Override> ganti = const [];
  final List<Object> _gagal;
  final Widget Function(Widget aplikasi) _bingkai;
  final QueryExecutor? _penyimpanan;
  DateTime _jam = DateTime.utc(2026, 12, 26, 8);
  late final DataKasirio data = dataUji(_penyimpanan, () => _jam);
  String? disalin;
  var _ke = 0;

  /// Berhenti di isian toko baru, atau di layar Pembuka kalau [pembuka].
  /// [gagal] adalah kesalahan yang muncul lebih dulu saat data dibuka. Tanpa
  /// [penyimpanan], datanya di memori.
  static Future<AplikasiUji> buka(
    WidgetTester tester, {
    List<Object> gagal = const [],
    Widget Function(Widget aplikasi)? bingkai,
    bool pembuka = false,
    List<Override> ganti = const [],
    QueryExecutor? penyimpanan,
  }) async {
    final uji = AplikasiUji._(
      tester,
      [...gagal],
      bingkai ?? (a) => a,
      penyimpanan,
    )..ganti = ganti;
    final kurir = tester.binding.defaultBinaryMessenger;
    kurir.setMockMethodCallHandler(SystemChannels.platform, (p) async {
      if (p.method == 'Clipboard.setData') {
        uji.disalin = (p.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(
      () => kurir.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    await uji.bukaLagi();
    if (!pembuka && gagal.isEmpty) await uji.ketuk('Mulai toko baru');
    return uji;
  }

  /// Seperti menutup lalu membuka aplikasi lagi.
  Future<void> bukaLagi() async {
    await tester.pumpWidget(
      ProviderScope(
        key: ValueKey(_ke++),
        overrides: [
          penyediaData.overrideWith((ref) async {
            if (_gagal.isNotEmpty) throw _gagal.removeAt(0);
            return data;
          }),
          penyediaHash.overrideWithValue(const HashUji()),
          ...ganti,
        ],
        child: _bingkai(const AplikasiKasir(Gerbang())),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Memajukan jam perangkat.
  void maju(Duration lama) => _jam = _jam.add(lama);

  Finder get dialog {
    final bawah = find.byType(BottomSheet);
    return bawah.evaluate().isEmpty ? find.byType(Dialog) : bawah;
  }

  Future<void> ketuk(String teks, {Finder? di}) async {
    var sasaran = find.text(teks);
    if (di != null) sasaran = find.descendant(of: di, matching: sasaran);
    await tester.ensureVisible(sasaran);
    await tester.pumpAndSettle();
    await tester.tap(sasaran);
    // Menunggu datanya tersimpan, lalu layarnya berganti.
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  Future<void> kembali() async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  Future<void> isiToko([String nama = 'Toko Kenanga']) async {
    if (find.text('Mulai toko baru').evaluate().isNotEmpty) {
      await ketuk('Mulai toko baru');
    }
    await tester.enterText(find.byType(TextField).first, nama);
    await ketuk('Lanjut');
  }

  Future<void> ketikPin(String pin) async {
    for (final angka in pin.split('')) {
      await ketuk(angka);
    }
  }

  Future<void> buatPin(String pin) async {
    await ketikPin(pin);
    await ketuk('Lanjut');
    await ketikPin(pin);
    await ketuk('Simpan PIN');
  }

  /// Dari toko baru sampai ke [halaman], dengan PIN 2580 kalau [pin].
  Future<void> siap({bool pin = true, String halaman = 'Pengaturan'}) async {
    await isiToko();
    if (pin) {
      await buatPin('2580');
      await ketuk('Sudah saya simpan');
      await ketuk('Lewati');
    } else {
      await ketuk('Nanti saja');
    }
    await kabarHilang();
    if (halaman != 'Transaksi Kasir') await ke(halaman);
  }

  /// Membuka halaman lewat menu samping.
  Future<void> ke(String halaman) async {
    await bukaMenu();
    await ketuk(halaman, di: find.byType(Drawer));
  }

  /// Menunggu kabar singkat di bawah layar hilang.
  Future<void> kabarHilang() async {
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  }

  Future<void> bukaMenu() async {
    await tester.tap(find.byType(DrawerButton));
    await tester.pumpAndSettle();
  }

  /// Menambah staf dari halaman Staf.
  Future<void> tambahStaf(String nama, {String? tugas, String pin = ''}) async {
    await ketuk('Tambah staf');
    await isi('Nama', nama);
    if (tugas != null) await ketuk(tugas, di: dialog);
    await isi('PIN (boleh kosong)', pin);
    await ketuk('Simpan', di: dialog);
  }

  Future<void> isi(String label, String teks) => tester.enterText(
    find.descendant(
      of: find.ancestor(of: find.text(label), matching: find.byType(Isian)),
      matching: find.byType(TextField),
    ),
    teks,
  );

  /// Mengunci dari Pengaturan.
  Future<void> gantiKasir() async {
    await ketuk('Profil dan PIN');
    await ketuk('Ganti kasir');
  }

  String kodeDiLayar() => tester
      .widget<Text>(
        find.textContaining(RegExp(r'^[A-Z0-9]{4}-[A-Z0-9]{4}-[A-Z0-9]{4}$')),
      )
      .data!;

  /// Wajib di akhir test, supaya tidak ada yang masih menunggu.
  Future<void> tutup() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }
}

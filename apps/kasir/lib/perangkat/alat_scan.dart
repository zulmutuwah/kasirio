import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Alat scan USB atau Bluetooth, yang bekerja seperti papan ketik: mengetik
/// kodenya dengan cepat, lalu menekan Enter atau Tab.
///
/// Dipakai saat tidak ada kolom yang sedang diisi. Kalau ada, ketikannya masuk
/// ke kolom itu seperti biasa.
class AlatScan {
  AlatScan({
    required this.terbaca,
    required this.aktif,
    this.jam = DateTime.now,
  });

  final ValueChanged<String> terbaca;

  /// Tidak membaca saat halaman lain atau dialog sedang di depan.
  final ValueGetter<bool> aktif;
  final DateTime Function() jam;

  /// Jeda terpanjang antar huruf. Lebih dari ini berarti kode baru.
  static const _jeda = Duration(milliseconds: 300);
  static final _penutup = {
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.tab,
  };

  final _kode = StringBuffer();
  DateTime? _terakhir;

  void mulai() => FocusManager.instance.addEarlyKeyEventHandler(_tombol);

  void berhenti() => FocusManager.instance.removeEarlyKeyEventHandler(_tombol);

  KeyEventResult _tombol(KeyEvent tombol) {
    if (tombol is! KeyDownEvent) return KeyEventResult.ignored;
    if (!aktif() || _sedangMengetik) {
      _kode.clear();
      return KeyEventResult.ignored;
    }
    final sekarang = jam();
    if (_terakhir case final t? when sekarang.difference(t) > _jeda) {
      _kode.clear();
    }
    _terakhir = sekarang;

    if (_penutup.contains(tombol.logicalKey)) {
      final kode = _kode.toString().trim();
      _kode.clear();
      if (kode.isEmpty) return KeyEventResult.ignored;
      terbaca(kode);
      // Enter dari alat scan tidak boleh ikut menekan tombol di layar.
      return KeyEventResult.handled;
    }
    final huruf = tombol.character;
    if (huruf == null || huruf.isEmpty || huruf.codeUnitAt(0) < 0x20) {
      return KeyEventResult.ignored;
    }
    _kode.write(huruf);
    return KeyEventResult.ignored;
  }

  static bool get _sedangMengetik =>
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<EditableText>() !=
      null;
}

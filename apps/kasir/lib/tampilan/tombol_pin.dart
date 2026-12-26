import 'package:flutter/services.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:material_ui/material_ui.dart';

import 'tema.dart';
import 'warna.dart';

/// Titik isian dan tombol angka untuk PIN. PIN-nya disimpan oleh pemanggil.
class TombolPin extends StatelessWidget {
  const TombolPin({
    super.key,
    required this.pin,
    required this.berubah,
    this.salah,
    this.peringatan,
    this.aktif = true,
    this.selesai,
  });

  final String pin;
  final ValueChanged<String> berubah;
  final String? salah;

  /// Tidak menghalangi, misalnya PIN yang mudah ditebak. Kalah oleh [salah].
  final String? peringatan;

  /// Mati selama menunggu karena terlalu banyak salah.
  final bool aktif;

  /// Dipanggil saat tombol Enter di papan ketik ditekan.
  final VoidCallback? selesai;

  void _tambah(String angka) {
    if (aktif && pin.length < pinTerpanjang) berubah(pin + angka);
  }

  void _hapus() {
    if (aktif && pin.isNotEmpty) berubah(pin.substring(0, pin.length - 1));
  }

  KeyEventResult _ketik(FocusNode node, KeyEvent kejadian) {
    if (kejadian is KeyUpEvent) return KeyEventResult.ignored;
    final huruf = kejadian.character;
    if (huruf != null && RegExp(r'^[0-9]$').hasMatch(huruf)) {
      _tambah(huruf);
      return KeyEventResult.handled;
    }
    if (kejadian.logicalKey == LogicalKeyboardKey.backspace) {
      _hapus();
      return KeyEventResult.handled;
    }
    // Enter hanya untuk PIN kalau fokusnya tidak sedang di salah satu tombol.
    if (node.hasPrimaryFocus &&
        (kejadian.logicalKey == LogicalKeyboardKey.enter ||
            kejadian.logicalKey == LogicalKeyboardKey.numpadEnter)) {
      if (aktif && pin.length >= pinTerpendek) selesai?.call();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    Widget angka(String a) => _Tuts(
      ditekan: aktif ? () => _tambah(a) : null,
      child: Text(a, style: Huruf.tombolPin),
    );

    return Focus(
      autofocus: true,
      onKeyEvent: _ketik,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 300),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Semantics(
                container: true,
                liveRegion: true,
                label: '${pin.length} angka terisi',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 14,
                  children: [
                    for (var i = 0; i < pinTerpanjang; i++)
                      _Titik(terisi: i < pin.length, wajib: i < pinTerpendek),
                  ],
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 30),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    salah ?? peringatan ?? '',
                    textAlign: TextAlign.center,
                    style: Huruf.label.copyWith(
                      color: salah == null
                          ? Warna.peringatanTeks
                          : Warna.bahaya,
                    ),
                  ),
                ),
              ),
              for (final deret in const ['123', '456', '789'])
                Row(
                  spacing: 8,
                  children: [
                    for (final a in deret.split('')) Expanded(child: angka(a)),
                  ],
                ),
              Row(
                spacing: 8,
                children: [
                  const Expanded(child: SizedBox(height: 56)),
                  Expanded(child: angka('0')),
                  Expanded(
                    child: _Tuts(
                      ditekan: aktif && pin.isNotEmpty ? _hapus : null,
                      child: Text('Hapus', style: Huruf.label),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Titik extends StatelessWidget {
  const _Titik({required this.terisi, required this.wajib});

  final bool terisi;

  /// Dua titik terakhir lebih pudar, karena PIN boleh hanya 4 angka.
  final bool wajib;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: terisi ? Warna.navy : null,
        border: Border.all(
          width: 2,
          color: terisi
              ? Warna.navy
              : wajib
              ? Warna.garisIsian
              : Warna.garisKontrol,
        ),
      ),
    );
  }
}

class _Tuts extends StatelessWidget {
  const _Tuts({required this.ditekan, required this.child});

  final VoidCallback? ditekan;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: ditekan != null,
      child: Material(
        color: ditekan == null ? Warna.latar : Warna.permukaan,
        shape: const RoundedRectangleBorder(
          borderRadius: sudutTombol,
          side: BorderSide(color: Warna.garisKontrol),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: ditekan,
          highlightColor: Warna.sekunder,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Center(
              heightFactor: 1,
              child: Opacity(opacity: ditekan == null ? 0.5 : 1, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

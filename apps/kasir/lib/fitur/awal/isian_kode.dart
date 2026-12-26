import 'dart:math';

import 'package:flutter/services.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:material_ui/material_ui.dart';

import '../../tampilan/tampilan.dart';

/// Isian untuk kode pemulihan, seluruhnya atau 4 huruf terakhirnya.
class IsianKode extends StatelessWidget {
  const IsianKode({
    super.key,
    required this.label,
    required this.panjang,
    required this.pengendali,
    required this.berubah,
    required this.selesai,
    this.contoh,
    this.salah,
  });

  final String label;

  /// Tanpa tanda hubung.
  final int panjang;
  final TextEditingController pengendali;
  final VoidCallback berubah;
  final VoidCallback selesai;
  final String? contoh;
  final String? salah;

  @override
  Widget build(BuildContext context) => Isian(
    label: label,
    kode: true,
    contoh: contoh,
    pengendali: pengendali,
    salah: salah,
    // Papan ketik tanpa saran kata, supaya kodenya tidak ikut dihafal.
    papanKetik: TextInputType.visiblePassword,
    penyaring: [PenyaringKode(panjang)],
    berubah: (_) => berubah(),
    selesai: (_) => selesai(),
  );
}

/// Mengubah isian menjadi huruf besar dan mengisi tanda hubungnya.
class PenyaringKode extends TextInputFormatter {
  const PenyaringKode(this.panjang);

  final int panjang;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue lama,
    TextEditingValue baru,
  ) {
    final semua = rapikanKode(baru.text);
    final kode = semua.substring(0, min(semua.length, panjang));
    final letak = baru.selection.end;
    final sebelum = letak < 0
        ? kode.length
        : min(rapikanKode(baru.text.substring(0, letak)).length, kode.length);
    return TextEditingValue(
      text: tulisKode(kode),
      selection: TextSelection.collapsed(
        offset: tulisKode(kode.substring(0, sebelum)).length,
      ),
    );
  }
}

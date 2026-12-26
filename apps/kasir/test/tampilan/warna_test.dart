import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/tampilan/warna.dart';
import 'package:material_ui/material_ui.dart';

/// Kontras dihitung dari warnanya. `textContrastGuideline` bawaan Flutter
/// membaca gambar berukuran 1x, jadi huruf kecil terbaca lebih pudar.
double kontras(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  const putih = Colors.white;
  const pasangan = {
    'tombol utama': (putih, Warna.utama),
    'tombol utama ditekan': (putih, Warna.utamaDitekan),
    'tombol sekunder': (Warna.utamaDitekan, Warna.sekunder),
    'tombol sekunder ditekan': (Warna.utamaDitekan, Warna.sekunderDitekan),
    'tombol bahaya': (Warna.bahaya, Warna.bahayaLatar),
    'tautan': (Warna.utamaDitekan, Warna.latar),
    'pilihan aktif': (putih, Warna.navy),
    'teks': (Warna.teks, Warna.latar),
    'teks kedua': (Warna.teksKedua, Warna.latar),
    'teks kedua di kotak abu': (Warna.teksKedua, Warna.mati),
    'contoh isian': (Warna.teksPudar, Warna.permukaan),
    'pesan salah': (Warna.bahaya, Warna.latar),
    'pesan bahaya': (Warna.bahayaTeks, Warna.bahayaLatar),
    'pesan peringatan': (Warna.peringatanTeks, Warna.peringatanLatar),
    'pesan berhasil': (Warna.berhasilTeks, Warna.berhasilLatar),
    'status berhasil': (Warna.berhasil, Warna.latar),
    'status peringatan': (Warna.peringatan, Warna.latar),
    'Urungkan': (Warna.sekunderDitekan, Warna.navy),
  };
  for (final MapEntry(key: nama, value: (teks, latar)) in pasangan.entries) {
    test('kontras $nama minimal 4,5', () {
      expect(kontras(teks, latar), greaterThanOrEqualTo(4.5));
    });
  }
}

import 'package:material_ui/material_ui.dart';

/// Warna Kasirio. Perannya ada di docs/DESAIN.md.
abstract final class Warna {
  static const utama = Color(0xFF2563EB);
  static const utamaDitekan = Color(0xFF1D4ED8);
  static const sekunder = Color(0xFFDBEAFE);
  static const sekunderDitekan = Color(0xFFBFDBFE);
  static const fokus = Color(0xFF93C5FD);

  /// Pilihan yang sedang aktif, misalnya kategori dan cara bayar.
  static const navy = Color(0xFF0F172A);

  static const berhasil = Color(0xFF047857);
  static const berhasilLatar = Color(0xFFD1FAE5);
  static const berhasilTeks = Color(0xFF065F46);
  static const peringatan = Color(0xFFB45309);
  static const peringatanLatar = Color(0xFFFEF3C7);
  static const peringatanTeks = Color(0xFF78350F);
  static const bahaya = Color(0xFFB91C1C);
  static const bahayaLatar = Color(0xFFFEE2E2);
  static const bahayaTeks = Color(0xFF991B1B);

  static const teks = Color(0xFF0F172A);
  static const teksKedua = Color(0xFF475569);
  static const teksPudar = Color(0xFF64748B);

  static const latar = Color(0xFFF8FAFC);
  static const permukaan = Color(0xFFFFFFFF);
  static const mati = Color(0xFFE2E8F0);
  static const garis = Color(0xFFE2E8F0);
  static const garisKontrol = Color(0xFFCBD5E1);
  static const garisIsian = Color(0xFF94A3B8);
}

import 'package:material_ui/material_ui.dart';

import 'warna.dart';

/// Lebar terbesar yang masih memakai susunan HP.
const lebarHp = 760.0;

/// Lebar terbesar layar satu tugas, seperti PIN dan toko baru.
const lebarSatuTugas = 420.0;

const sudutTombol = BorderRadius.all(Radius.circular(8));
const sudutKartu = BorderRadius.all(Radius.circular(10));

bool layarHp(BuildContext context) =>
    MediaQuery.sizeOf(context).width <= lebarHp;

abstract final class Huruf {
  static const keluarga = 'Plus Jakarta Sans';

  /// Angka sama lebar, supaya kolom uang rata.
  static const _angkaRata = [FontFeature.tabularFigures()];

  static TextStyle _gaya(double ukuran, int tebal, double tinggi) => TextStyle(
    fontFamily: keluarga,
    fontSize: ukuran,
    fontWeight: FontWeight(tebal),
    fontVariations: [FontVariation.weight(tebal.toDouble())],
    fontFeatures: _angkaRata,
    height: tinggi,
    color: Warna.teks,
  );

  /// Total dan kembalian. Selalu angka terbesar di layar.
  static final angkaBesar = _gaya(38, 800, 1.2);
  static final judulHalaman = _gaya(22, 800, 1.25);
  static final judulBilah = _gaya(18, 800, 1.2);
  static final judulKartu = _gaya(15, 700, 1.4);
  static final isi = _gaya(15, 400, 1.55).copyWith(color: Warna.teksKedua);
  static final isian = _gaya(16, 400, 1.3);
  static final isianKode = _gaya(20, 700, 1.3).copyWith(letterSpacing: 1.2);

  /// Kode pemulihan yang harus disalin.
  static final kode = _gaya(27, 800, 1.3).copyWith(letterSpacing: 1.35);
  static final baris = _gaya(15, 600, 1.4);
  static final label = _gaya(14, 600, 1.4);
  static final keterangan = _gaya(
    13,
    400,
    1.45,
  ).copyWith(color: Warna.teksKedua);
  static final tombol = _gaya(15, 700, 1.2);
  static final tombolPin = _gaya(22, 700, 1.2);
}

ThemeData temaKasirio() {
  final skema = ColorScheme.fromSeed(
    seedColor: Warna.utama,
    primary: Warna.utama,
    onPrimary: Colors.white,
    error: Warna.bahaya,
    surface: Warna.permukaan,
    onSurface: Warna.teks,
    outline: Warna.garisKontrol,
  );
  return ThemeData(
    colorScheme: skema,
    fontFamily: Huruf.keluarga,
    scaffoldBackgroundColor: Warna.latar,
    splashFactory: NoSplash.splashFactory,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    textTheme: TextTheme(
      bodyLarge: Huruf.isian,
      bodyMedium: Huruf.isi,
      titleLarge: Huruf.judulHalaman,
      titleMedium: Huruf.judulKartu,
      labelLarge: Huruf.tombol,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Warna.permukaan,
      surfaceTintColor: Colors.transparent,
      foregroundColor: Warna.teks,
      titleTextStyle: Huruf.judulBilah,
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 0,
      shape: const Border(bottom: BorderSide(color: Warna.garis)),
    ),
    dividerTheme: const DividerThemeData(
      color: Warna.garis,
      thickness: 1,
      space: 1,
    ),
  );
}

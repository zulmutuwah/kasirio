import 'dart:async';

import 'package:flutter/services.dart';

import '../data/tabel/printer.dart';
import 'printer.dart';

/// Printer Bluetooth dan USB lewat `JembatanPrinter.kt`.
class PrinterAndroid implements JalurPrinter, PencariPrinter {
  const PrinterAndroid.bluetooth() : _jenis = 'bluetooth';
  const PrinterAndroid.usb() : _jenis = 'usb';

  static const saluran = MethodChannel('com.kasirio.kasir/printer');

  /// Jembatannya punya batas waktu sendiri yang lebih pendek. Ini hanya
  /// jaga-jaga kalau ia tidak pernah menjawab, supaya antrean cetak tidak
  /// macet.
  static const batas = Duration(minutes: 3);

  final String _jenis;

  @override
  Future<List<PrinterDitemukan>> cari() async => [
    for (final p in await _panggil<List<Object?>>('cari') ?? const [])
      if (p case {'nama': final String nama, 'alamat': final String alamat})
        (nama: nama, alamat: alamat),
  ];

  @override
  Future<void> kirim(String alamat, List<int> isi) => _panggil<void>('kirim', {
    'alamat': alamat,
    'isi': Uint8List.fromList(isi),
  });

  @override
  Future<void> periksa(String alamat) =>
      _panggil<void>('periksa', {'alamat': alamat});

  @override
  Future<void> bukaPengaturan({required bool izin}) =>
      _panggil<void>('bukaPengaturan', {'izin': izin});

  Future<T?> _panggil<T>(
    String nama, [
    Map<String, Object> isi = const {},
  ]) async {
    try {
      return await saluran
          .invokeMethod<T>(nama, {'jenis': _jenis, ...isi})
          .timeout(batas);
    } on PlatformException catch (e) {
      throw GagalCetak(
        SebabGagalCetak.values.firstWhere(
          (s) => s.kode == e.code,
          orElse: () => SebabGagalCetak.lain,
        ),
      );
    } on MissingPluginException {
      throw const GagalCetak(SebabGagalCetak.lain);
    } on TimeoutException {
      throw const GagalCetak(SebabGagalCetak.tidakTersambung);
    }
  }
}

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/tabel/printer.dart';
import 'printer_android.dart';
import 'printer_jaringan.dart';

/// Cetakan tidak sampai seluruhnya ke printer.
class GagalCetak implements Exception {
  const GagalCetak(this.sebab);

  final SebabGagalCetak sebab;

  @override
  String toString() => 'GagalCetak: ${sebab.kode}';
}

/// Satu cara menyambung ke printer. Setiap panggilan membuka dan menutup
/// sambungannya sendiri, dan selalu selesai dalam waktu terbatas.
abstract interface class JalurPrinter {
  /// Selesai kalau semua [isi] sudah terkirim. Selain itu [GagalCetak].
  Future<void> kirim(String alamat, List<int> isi);

  /// Selesai kalau printernya siap. Tidak mencetak apa pun.
  Future<void> periksa(String alamat);
}

typedef PrinterDitemukan = ({String nama, String alamat});

/// Cara sambung yang printernya dipilih dari daftar, bukan diketik alamatnya.
abstract interface class PencariPrinter {
  /// Printer yang sudah dikenal perangkat ini. [GagalCetak] kalau belum
  /// diizinkan atau Bluetooth mati.
  Future<List<PrinterDitemukan>> cari();

  /// Membuka pengaturan perangkat: izin aplikasi ini, atau Bluetooth.
  Future<void> bukaPengaturan({required bool izin});
}

/// Cara sambung yang bekerja di perangkat ini. Yang tidak ada di sini tidak
/// ditampilkan.
final penyediaJalurPrinter = Provider<Map<Sambungan, JalurPrinter>>(
  (_) => {
    if (Platform.isAndroid) ...const {
      Sambungan.bluetooth: PrinterAndroid.bluetooth(),
      Sambungan.usb: PrinterAndroid.usb(),
    },
    Sambungan.jaringan: const PrinterJaringan(),
  },
);

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Membaca kode dengan kamera. Paketnya hanya dikenal oleh yang mengisi
/// [penyediaScanKamera], supaya bisa diganti tanpa mengubah layar.
abstract interface class ScanKamera {
  /// Membuka kamera sampai ditutup. [terbaca] dipanggil untuk setiap kode.
  Future<void> buka(
    BuildContext context, {
    required Future<void> Function(String kode) terbaca,
  });
}

/// Kosong berarti perangkat ini belum bisa, dan tombolnya tidak tampil.
final penyediaScanKamera = Provider<ScanKamera?>((_) => null);

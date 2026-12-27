import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'kamera_ponsel.dart';

/// Membaca kode dengan kamera. Paketnya hanya dikenal oleh [KameraPonsel],
/// supaya bisa diganti tanpa mengubah layar.
abstract interface class ScanKamera {
  /// Membuka kamera sampai ditutup. [terbaca] dipanggil untuk setiap kode.
  /// Hasilnya ditampilkan di kamera, misalnya nama barang dan jumlahnya.
  Future<void> buka(
    BuildContext context, {
    required Future<String?> Function(String kode) terbaca,
  });
}

/// Kosong berarti perangkat ini belum bisa, dan tombolnya tidak tampil.
final penyediaScanKamera = Provider<ScanKamera?>(
  (_) => switch (defaultTargetPlatform) {
    TargetPlatform.android || TargetPlatform.iOS => const KameraPonsel(),
    _ => null,
  },
);

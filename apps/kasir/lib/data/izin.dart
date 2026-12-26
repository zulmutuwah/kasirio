import 'tabel/staf.dart';

/// Izin bawaan peran, menurut docs/PRODUK.md. Izin per staf menyusul di
/// tahap 5.
extension IzinPeran on Peran {
  bool get bolehUbahToko => this == Peran.pemilik || this == Peran.pengelola;

  /// Khusus pemilik, dan tidak bisa diberikan ke peran lain.
  bool get bolehAturStaf => this == Peran.pemilik;
}

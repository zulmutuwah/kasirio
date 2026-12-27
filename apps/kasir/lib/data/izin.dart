import 'tabel/staf.dart';

/// Izin bawaan peran, menurut docs/PRODUK.md. Izin per staf menyusul di
/// tahap 5.
extension IzinPeran on Peran {
  bool get bolehUbahToko => this == Peran.pemilik || this == Peran.pengelola;

  /// Khusus pemilik, dan tidak bisa diberikan ke peran lain.
  bool get bolehAturStaf => this == Peran.pemilik;
}

/// Barang, stok, dan modal. Semua peran boleh melihat stok.
extension IzinBarang on Peran {
  bool get bolehUbahStok => this != Peran.kasir;
  bool get bolehUbahBarang => this != Peran.kasir;
  bool get bolehHapusBarang => this == Peran.pemilik || this == Peran.pengelola;

  /// Harga beli, modal, dan untung. Tanpa izin ini angkanya tidak tampil di
  /// mana pun.
  bool get bolehLihatModal => this == Peran.pemilik || this == Peran.pengelola;

  /// Metode modal dan harga beli lapisan stok. Khusus pemilik, dengan PIN.
  bool get bolehAturModal => this == Peran.pemilik;
}

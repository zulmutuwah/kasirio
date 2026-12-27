import 'bulat.dart';

/// Jumlah barang sebagai bilangan bulat per seribu, misalnya 0,333 kg = 333
/// dan 2 pcs = 2000.
extension type const Jumlah._(int perseribu) {
  factory Jumlah(int perseribu) {
    tidakMinus(perseribu, 'perseribu');
    return Jumlah._(perseribu);
  }

  /// Jumlah tanpa pecahan, misalnya `Jumlah.utuh(2)` untuk 2 pcs.
  factory Jumlah.utuh(int banyak) => Jumlah(banyak * 1000);

  static const nol = Jumlah._(0);

  /// [rupiah] per satuan dikali jumlah ini, dibulatkan ke rupiah terdekat.
  int kali(int rupiah) {
    tidakMinus(rupiah, 'rupiah');
    return bagian(rupiah, perseribu, 1000);
  }

  Jumlah operator +(Jumlah lain) => Jumlah._(perseribu + lain.perseribu);

  /// Ditolak kalau hasilnya minus.
  Jumlah operator -(Jumlah lain) => Jumlah(perseribu - lain.perseribu);

  bool operator <(Jumlah lain) => perseribu < lain.perseribu;
  bool operator >(Jumlah lain) => perseribu > lain.perseribu;

  /// Yang lebih kecil dari keduanya.
  Jumlah palingBanyak(Jumlah batas) => this > batas ? batas : this;
}

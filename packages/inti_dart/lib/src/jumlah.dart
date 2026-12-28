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

/// Menulis jumlah barang untuk layar dan struk, misalnya `1.250` dan `2,5`.
/// Boleh minus, karena stok bisa minus.
String tulisJumlah(int perseribu) {
  final mutlak = perseribu.abs();
  final utuh = (mutlak ~/ 1000).toString();
  final pecahan = (mutlak % 1000)
      .toString()
      .padLeft(3, '0')
      .replaceFirst(RegExp(r'0+$'), '');
  final hasil = StringBuffer(perseribu < 0 ? '-' : '');
  for (var i = 0; i < utuh.length; i++) {
    if (i > 0 && (utuh.length - i) % 3 == 0) hasil.write('.');
    hasil.write(utuh[i]);
  }
  if (pecahan.isNotEmpty) hasil.write(',$pecahan');
  return hasil.toString();
}

/// Membaca jumlah yang diketik, misalnya `2` atau `2,5`. Kosong kalau bukan
/// angka, atau lebih dari tiga angka di belakang koma.
Jumlah? bacaJumlah(String teks) {
  final cocok = RegExp(r'^(\d{1,9})(?:,(\d{0,3}))?$').firstMatch(teks.trim());
  if (cocok == null) return null;
  final pecahan = (cocok[2] ?? '').padRight(3, '0');
  return Jumlah(int.parse(cocok[1]!) * 1000 + int.parse(pecahan));
}

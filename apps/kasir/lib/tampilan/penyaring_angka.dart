import 'package:flutter/services.dart';
import 'package:inti_dart/inti_dart.dart';

/// Rupiah terbesar yang bisa diketik: 9 angka.
const _angkaRupiah = 9;

/// Titik ribuan ditulis sendiri selama harga diketik.
class PenyaringRupiah extends TextInputFormatter {
  const PenyaringRupiah();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue lama,
    TextEditingValue baru,
  ) {
    final angka = baru.text.replaceAll(RegExp('[^0-9]'), '');
    if (angka.length > _angkaRupiah) return lama;
    final teks = angka.isEmpty ? '' : tulisAngka(int.parse(angka));
    return TextEditingValue(
      text: teks,
      selection: TextSelection.collapsed(offset: teks.length),
    );
  }
}

/// Angka utuh dengan titik ribuan, tanpa "Rp".
String tulisAngka(int nilai) => tulisJumlah(nilai * 1000);

/// Kosong kalau belum diisi.
int? bacaUang(String teks) =>
    int.tryParse(teks.replaceAll(RegExp('[^0-9]'), ''));

/// Jumlah barang dan persen: angka dengan paling banyak [pecahan] angka di
/// belakang koma. Titik dari papan ketik angka dianggap koma.
class PenyaringPecahan extends TextInputFormatter {
  PenyaringPecahan({required int utuh, required int pecahan})
    : _pola = RegExp('^\\d{0,$utuh}(,\\d{0,$pecahan})?\$');

  /// Paling banyak 99.999,999.
  static final jumlah = PenyaringPecahan(utuh: 5, pecahan: 3);
  static final persen = PenyaringPecahan(utuh: 3, pecahan: 2);

  final RegExp _pola;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue lama,
    TextEditingValue baru,
  ) {
    final teks = baru.text.replaceAll('.', ',');
    return _pola.hasMatch(teks) ? baru.copyWith(text: teks) : lama;
  }
}

/// Untuk mengisi kolom ketikan, jadi tanpa titik ribuan.
String isiJumlah(int perseribu) => tulisJumlah(perseribu).replaceAll('.', '');

/// Perseratus persen, misalnya "7,5" menjadi 750. Kosong kalau belum diisi
/// atau lebih dari 100.
int? bacaPersenPotongan(String teks) {
  final nilai = bacaJumlah(teks);
  if (nilai == null || nilai.perseribu > 100000) return null;
  return nilai.perseribu ~/ 10;
}

/// Misalnya 750 menjadi "7,5".
String isiPersen(int perseratus) => isiJumlah(perseratus * 10);

String tulisPersen(int perseratus) => '${isiPersen(perseratus)}%';

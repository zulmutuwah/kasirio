import '../../perangkat/esc_pos.dart';

/// Menyusun baris-baris cetakan selebar [lebar] huruf. Dipakai struk dan
/// cetakan lain, misalnya rekap shift.
class PenulisStruk {
  PenulisStruk(this.lebar) : assert(lebar > 0);

  final int lebar;
  final _baris = <BarisCetak>[];

  List<BarisCetak> get baris => List.unmodifiable(_baris);

  void tengah(String teks, {bool tebal = false}) {
    for (final b in _lipat(teks)) {
      _tulis(' ' * ((lebar - b.length) ~/ 2) + b, tebal);
    }
  }

  void kiri(String teks, {bool tebal = false}) {
    for (final b in _lipat(teks)) {
      _tulis(b, tebal);
    }
  }

  /// Nama di kiri dan nilainya rata kanan. Kalau tidak muat sebaris, nilainya
  /// turun ke bawah, tidak pernah dipotong.
  void dua(String nama, String nilai, {bool tebal = false}) {
    final a = _lipat(nama);
    final b = _lipat(nilai);
    if (a.length == 1 &&
        b.length == 1 &&
        a.single.length + b.single.length < lebar) {
      _tulis(a.single + b.single.padLeft(lebar - a.single.length), tebal);
      return;
    }
    kiri(nama, tebal: tebal);
    for (final n in b) {
      _tulis(n.padLeft(lebar), tebal);
    }
  }

  void garis() => _tulis('-' * lebar, false);

  void kosong([int banyak = 1]) {
    for (var i = 0; i < banyak; i++) {
      _tulis('', false);
    }
  }

  void _tulis(String teks, bool tebal) =>
      _baris.add(BarisCetak(teks, tebal: tebal));

  /// Dilipat di antara kata. Kata yang lebih panjang dari kertas dipenggal.
  List<String> _lipat(String teks) {
    final hasil = <String>[];
    var isi = '';
    for (var kata in hurufPrinter(teks).split(' ')) {
      if (kata.isEmpty) continue;
      if (isi.isNotEmpty && isi.length + 1 + kata.length > lebar) {
        hasil.add(isi);
        isi = '';
      }
      while (kata.length > lebar) {
        hasil.add(kata.substring(0, lebar));
        kata = kata.substring(lebar);
      }
      isi = isi.isEmpty ? kata : '$isi $kata';
    }
    if (isi.isNotEmpty) hasil.add(isi);
    return hasil;
  }
}

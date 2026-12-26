import 'dart:math';

import 'package:inti_dart/inti_dart.dart';
import 'package:test/test.dart';

void main() {
  test('PIN 4 sampai 6 angka', () {
    for (final pin in ['2580', '25801', '258013', '0000']) {
      expect(pinSah(pin), isTrue, reason: pin);
    }
    for (final pin in ['', '258', '2580134', '25a0', '25 80', '٢٥٨٠']) {
      expect(pinSah(pin), isFalse, reason: pin);
    }
  });

  test('PIN yang mudah ditebak', () {
    for (final pin in ['1111', '000000', '1234', '345678', '4321', '7890']) {
      expect(pinMudahDitebak(pin), isTrue, reason: pin);
    }
    for (final pin in ['2580', '1122', '1357', '11', '123']) {
      expect(pinMudahDitebak(pin), isFalse, reason: pin);
    }
  });

  test('kode pemulihan 12 huruf tanpa huruf yang mudah tertukar', () {
    final acak = Random(1);
    final semua = {for (var i = 0; i < 500; i++) kodePemulihanBaru(acak)};
    expect(semua, hasLength(500));
    expect(semua, everyElement(matches(RegExp(r'^[A-HJKMNP-Z2-9]{12}$'))));
  });

  test('kode ditulis berkelompok dan dibaca bebas', () {
    expect(tulisKode('K7QM4TXR92HD'), 'K7QM-4TXR-92HD');
    expect(tulisKode('K7QM4'), 'K7QM-4');
    expect(tulisKode(''), '');
    expect(rapikanKode(' k7qm-4txr 92hd '), 'K7QM4TXR92HD');
  });
}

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
}

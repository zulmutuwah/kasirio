import 'package:inti_dart/inti_dart.dart';
import 'package:test/test.dart';

void main() {
  test('menulis dan membaca jumlah', () {
    for (final (perseribu, teks) in [
      (0, '0'),
      (2000, '2'),
      (2500, '2,5'),
      (333, '0,333'),
      (10, '0,01'),
      (1250000, '1.250'),
      (-3000, '-3'),
      (-500, '-0,5'),
    ]) {
      expect(tulisJumlah(perseribu), teks);
    }
    expect(bacaJumlah('2')?.perseribu, 2000);
    expect(bacaJumlah(' 2,5 ')?.perseribu, 2500);
    expect(bacaJumlah('2,')?.perseribu, 2000);
    expect(bacaJumlah('0,018')?.perseribu, 18);
    for (final salah in ['', ',5', '2,5555', '-1', '2.5', 'dua']) {
      expect(bacaJumlah(salah), isNull, reason: salah);
    }
  });
}

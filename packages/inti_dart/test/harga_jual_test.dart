import 'package:inti_dart/inti_dart.dart';
import 'package:test/test.dart';

import 'contoh.dart';

void main() {
  final contoh = bacaContoh('harga_jual');

  test('harga jual dari persen untung', () {
    for (final soal in daftar(contoh['dari_untung'])) {
      expect(
        hargaDariUntung(
          modal: soal['modal'] as int,
          untung: Persen(soal['persen'] as int),
        ),
        soal['harga'],
        reason: '$soal',
      );
    }
  });

  test('persen untung dari harga jual', () {
    for (final soal in daftar(contoh['persen_untung'])) {
      expect(
        persenUntung(
          hargaJual: soal['harga'] as int,
          modal: soal['modal'] as int,
        ),
        soal['persen'],
        reason: '$soal',
      );
    }
  });
}

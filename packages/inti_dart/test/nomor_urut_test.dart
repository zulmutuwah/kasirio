import 'package:inti_dart/inti_dart.dart';
import 'package:test/test.dart';

import 'contoh.dart';

void main() {
  for (final soal in daftar(bacaContoh('nomor_urut')['soal'])) {
    test(soal['nama'], () {
      expect(
        nomorUrutBerikutnya(
          ulang: UlangNomor.values.byName(namaDart(soal['ulang'] as String)),
          sekarang: DateTime.parse(soal['sekarang'] as String),
          terakhir: soal['terakhir'] as int?,
          waktuTerakhir: switch (soal['waktu_terakhir']) {
            final String waktu => DateTime.parse(waktu),
            _ => null,
          },
        ),
        soal['hasil'],
      );
    });
  }
}

import 'package:inti_dart/inti_dart.dart';
import 'package:test/test.dart';

import 'contoh.dart';

void main() {
  final contoh = bacaContoh('shift');

  group('laci dan tutup shift', () {
    for (final soal in daftar(contoh['soal'])) {
      test(soal['nama'], () {
        final gerakan = [
          for (final g
              in (soal['gerakan'] as List<dynamic>).cast<List<dynamic>>())
            (
              jenis: JenisGerakan.values.byName(namaDart(g[0] as String)),
              jumlah: g[1] as int,
            ),
        ];
        expect(saldoLaci(gerakan), soal['saldo']);
        final hasil = hitungTutupShift(
          gerakan: gerakan,
          terhitung: soal['terhitung'] as int,
          ditinggal: soal['ditinggal'] as int,
        );
        expect({
          'seharusnya': hasil.seharusnya,
          'selisih': hasil.selisih,
          'diambil': hasil.diambil,
        }, soal['hasil']);
        if (soal['per_jenis'] case final Soal perJenis?) {
          expect(jumlahPerJenis(gerakan), {
            for (final MapEntry(:key, :value) in perJenis.entries)
              JenisGerakan.values.byName(namaDart(key)): value,
          });
        }
      });
    }
  });

  group('hitung lembar', () {
    for (final soal in daftar(contoh['lembar'])) {
      test(soal['nama'], () {
        final lembar = (soal['lembar'] as Soal).map(
          (pecahan, banyak) => MapEntry(int.parse(pecahan), banyak as int),
        );
        expect(hitungLembar(lembar), soal['hasil']);
      });
    }
  });

  test('uang yang ditinggal tidak boleh melebihi isi laci', () {
    expect(
      () =>
          hitungTutupShift(gerakan: const [], terhitung: 1000, ditinggal: 1001),
      throwsArgumentError,
    );
  });
}

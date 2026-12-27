import 'package:inti_dart/inti_dart.dart';
import 'package:test/test.dart';

import 'contoh.dart';

void main() {
  group('contoh hitungan', () {
    for (final soal in daftar(bacaContoh('total_nota')['soal'])) {
      test(soal['nama'], () {
        final hasil = bacaTotal(soal['masukan'] as Soal);

        expect({
          'diskon': hasil.diskon,
          'layanan': hasil.layanan,
          'pajak': hasil.pajak,
          'biaya_lain': hasil.biayaLain,
          'pembulatan': hasil.pembulatan,
          'total': hasil.total,
        }, soal['hasil']);
      });
    }
  });

  group('angka minus ditolak', () {
    test('subtotal', () {
      expect(() => hitungTotalNota(subtotal: -1), throwsArgumentError);
    });
    test('diskon rupiah', () {
      expect(
        () => hitungTotalNota(subtotal: 100, diskon: const DiskonRupiah(-1)),
        throwsArgumentError,
      );
    });
    test('biaya lain', () {
      expect(
        () => hitungTotalNota(subtotal: 100, biayaLain: -1),
        throwsArgumentError,
      );
    });
    test('kelipatan', () {
      expect(
        () => hitungTotalNota(subtotal: 100, kelipatan: -500),
        throwsArgumentError,
      );
    });
    test('persen', () => expect(() => Persen(-1), throwsArgumentError));
  });
}

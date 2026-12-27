import 'package:inti_dart/inti_dart.dart';
import 'package:test/test.dart';

import 'contoh.dart';

void main() {
  group('contoh hitungan', () {
    for (final soal in daftar(bacaContoh('harga_baris')['soal'])) {
      test(soal['nama'], () {
        final m = soal['masukan'] as Soal;
        final harga = m['harga'] as int;
        final hasil = m.containsKey('nominal')
            ? hitungBarisNominal(harga: harga, nominal: m['nominal'] as int)
            : hitungBaris(
                harga: harga,
                jumlah: Jumlah(m['jumlah'] as int),
                diskon: bacaDiskon(m),
                tambahan: m['tambahan'] as int? ?? 0,
              );
        expect({
          'diskon': hasil.diskon,
          'jumlah': hasil.jumlah.perseribu,
          'subtotal': hasil.subtotal,
        }, soal['hasil']);
      });
    }
  });

  test('masukan yang salah ditolak', () {
    expect(() => Jumlah(-1), throwsArgumentError);
    expect(() => Jumlah.utuh(1) - Jumlah.utuh(2), throwsArgumentError);
    expect(
      () => hitungBaris(harga: -1, jumlah: Jumlah.utuh(1)),
      throwsArgumentError,
    );
    expect(
      () => hitungBarisNominal(harga: 0, nominal: 1000),
      throwsArgumentError,
    );
    expect(
      () => hitungBarisNominal(harga: 1000, nominal: 0),
      throwsArgumentError,
    );
  });
}

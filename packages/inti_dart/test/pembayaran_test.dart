import 'package:inti_dart/inti_dart.dart';
import 'package:test/test.dart';

import 'contoh.dart';

void main() {
  group('contoh hitungan', () {
    for (final soal in daftar(bacaContoh('pembayaran')['soal'])) {
      test(soal['nama'], () {
        final total = soal['total'] as int;
        final kasbon = soal['kasbon'] as bool? ?? false;
        final bayar = [
          for (final b in daftar(soal['bayar']))
            b['tunai'] == true
                ? Bayar.tunai(b['jumlah'] as int)
                : Bayar.selainTunai(
                    b['jumlah'] as int,
                    mdrPersen: Persen(b['mdr_persen'] as int? ?? 0),
                    mdrRupiah: b['mdr_rupiah'] as int? ?? 0,
                  ),
        ];
        final masalah = periksaBayar(
          total: total,
          bayar: bayar,
          kasbon: kasbon,
        );
        if (soal['masalah'] case final String nama) {
          expect(masalah, MasalahBayar.values.byName(namaDart(nama)));
          expect(
            () => hitungBayar(total: total, bayar: bayar, kasbon: kasbon),
            throwsArgumentError,
          );
          return;
        }
        expect(masalah, isNull);
        final hasil = hitungBayar(total: total, bayar: bayar, kasbon: kasbon);
        expect({
          'diterima': hasil.diterima,
          'kembalian': hasil.kembalian,
          'mdr': hasil.mdr,
          'sisa_kasbon': hasil.sisaKasbon,
          'tunai_masuk': hasil.tunaiMasuk,
        }, soal['hasil']);
        expect(
          hasil.diterima.fold(0, (a, b) => a + b) + hasil.sisaKasbon,
          total,
        );
      });
    }
  });

  group('uang cepat', () {
    for (final soal in daftar(bacaContoh('uang_cepat')['soal'])) {
      test(soal['nama'], () {
        expect(uangCepat(soal['total'] as int), soal['hasil']);
      });
    }
  });

  test('sisa tagihan dan kembalian tidak pernah minus', () {
    expect((sisaTagihan(100, 30), kembalianDari(100, 30)), (70, 0));
    expect((sisaTagihan(100, 150), kembalianDari(100, 150)), (0, 50));
  });

  test('masukan yang salah ditolak', () {
    expect(
      () => periksaBayar(total: 1, bayar: const [Bayar.tunai(-1)]),
      throwsArgumentError,
    );
    expect(
      () => periksaBayar(
        total: 3,
        bayar: const [Bayar.tunai(1), Bayar.tunai(1), Bayar.tunai(1)],
      ),
      throwsArgumentError,
    );
  });
}

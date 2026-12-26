import 'dart:convert';
import 'dart:io';

import 'package:inti_dart/inti_dart.dart';
import 'package:test/test.dart';

void main() {
  group('contoh hitungan', () {
    final berkas = File('../contoh_hitungan/total_nota.json');
    final isi = jsonDecode(berkas.readAsStringSync()) as Map<String, dynamic>;
    final daftar = (isi['soal'] as List<dynamic>).cast<Map<String, dynamic>>();

    for (final soal in daftar) {
      test(soal['nama'], () {
        final masukan = (soal['masukan'] as Map<String, dynamic>)
            .cast<String, int>();
        final hasil = hitungTotalNota(
          subtotal: masukan['subtotal']!,
          diskon: switch (masukan) {
            {'diskon_persen': final int p} => DiskonPersen(Persen(p)),
            {'diskon_rupiah': final int r} => DiskonRupiah(r),
            _ => null,
          },
          layanan: Persen(masukan['layanan_persen'] ?? 0),
          pajak: Persen(masukan['pajak_persen'] ?? 0),
          biayaLain: masukan['biaya_lain'] ?? 0,
          kelipatan: masukan['kelipatan'] ?? 0,
        );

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

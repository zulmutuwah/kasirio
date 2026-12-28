import 'package:inti_dart/inti_dart.dart';
import 'package:test/test.dart';

import 'contoh.dart';

void main() {
  final contoh = bacaContoh('batas_staf');

  void cocok(LewatBatas hasil, Soal soal) {
    expect({'baris': hasil.baris, 'nota': hasil.nota}, soal['hasil']);
    expect(hasil.perluPin, hasil.nota || hasil.baris.isNotEmpty);
  }

  group('batas diskon', () {
    for (final soal in daftar(contoh['diskon'])) {
      test(soal['nama'], () {
        cocok(
          periksaBatasDiskon(
            batas: Persen(soal['batas'] as int),
            diskonNota: soal['diskon_nota'] as int? ?? 0,
            baris: [
              for (final b in daftar(soal['baris']))
                HargaDiperiksa(
                  hargaNormal: b['harga_normal'] as int,
                  hargaJual: b['harga_jual'] as int,
                  jumlah: Jumlah(b['jumlah'] as int),
                  diskonBawaan: b['diskon_bawaan'] as int? ?? 0,
                ),
            ],
          ),
          soal,
        );
      });
    }
  });

  group('batas harga modal', () {
    for (final soal in daftar(contoh['modal'])) {
      test(soal['nama'], () {
        cocok(
          periksaBatasModal(
            diskonNota: soal['diskon_nota'] as int? ?? 0,
            baris: [
              for (final b
                  in (soal['baris'] as List<dynamic>).cast<List<dynamic>>())
                (subtotal: b[0] as int, modal: b[1] as int?),
            ],
          ),
          soal,
        );
      });
    }
  });
}

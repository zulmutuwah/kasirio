import 'package:inti_dart/inti_dart.dart';
import 'package:test/test.dart';

import 'contoh.dart';

List<BarisPesanan> _baca(Object? isi) => [
  for (final b in daftar(isi))
    BarisPesanan(
      barang: b['barang'] as String,
      jumlah: Jumlah(b['jumlah'] as int),
      diskon: bacaDiskon(b),
      hargaSementara: b['harga_sementara'] as int?,
      nominal: b['nominal'] as int?,
    ),
];

List<Soal> _tulis(List<BarisPesanan> baris) => [
  for (final b in baris)
    {
      'barang': b.barang,
      'jumlah': b.jumlah.perseribu,
      if (b.diskon case DiskonRupiah(:final rupiah)) 'diskon_rupiah': rupiah,
      'harga_sementara': ?b.hargaSementara,
      'nominal': ?b.nominal,
    },
];

void main() {
  final contoh = bacaContoh('pesanan');

  group('pisah nota', () {
    for (final soal in daftar(contoh['pisah'])) {
      test(soal['nama'], () {
        final dibayar = [
          for (final j in (soal['dibayar'] as List<dynamic>).cast<int>())
            Jumlah(j),
        ];
        final pesanan = _baca(soal['pesanan']);
        final hasil = pisahNota(pesanan, dibayar);
        expect(_tulis(hasil.dipisah), soal['dipisah']);
        expect(_tulis(hasil.sisa), soal['sisa']);

        // Dibayar dua kali mengurangi stok sama banyak dengan sekali bayar.
        for (final asal in pesanan) {
          var stok = barangMasuk(
            const StokBarang(),
            id: 'A',
            jumlah: Jumlah.utuh(10),
            hargaBeli: 7777,
          ).stok;
          final sekali = barangKeluar(
            stok,
            metode: MetodeModal.fifo,
            jumlah: asal.jumlah,
            hargaBeli: 7777,
          );
          var modal = 0;
          for (final b in [...hasil.dipisah, ...hasil.sisa]) {
            if (b.barang != asal.barang) continue;
            final keluar = barangKeluar(
              stok,
              metode: MetodeModal.fifo,
              jumlah: b.jumlah,
              hargaBeli: 7777,
            );
            stok = keluar.stok;
            modal += keluar.nilai;
          }
          expect(stok.stok, sekali.stok.stok);
          expect(
            modal + stok.lapisan.single.nilai,
            sekali.nilai + sekali.stok.lapisan.single.nilai,
          );
        }
      });
    }

    test('melebihi isi pesanan ditolak', () {
      final pesanan = [BarisPesanan(barang: 'kopi', jumlah: Jumlah.utuh(1))];
      expect(() => pisahNota(pesanan, [Jumlah.utuh(2)]), throwsArgumentError);
      expect(() => pisahNota(pesanan, const []), throwsArgumentError);
    });
  });

  group('gabung pesanan', () {
    for (final soal in daftar(contoh['gabung'])) {
      test(soal['nama'], () {
        final hasil = gabungPesanan([
          for (final p in soal['pesanan'] as List<dynamic>) _baca(p),
        ]);
        expect(_tulis(hasil.baris), soal['hasil']);
        expect(hasil.kembaliBawaan.toList(), soal['kembali_bawaan']);
      });
    }
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/tabel/printer.dart';
import 'package:kasir/perangkat/esc_pos.dart';
import 'package:kasir/perangkat/printer.dart';
import 'package:kasir/perangkat/printer_jaringan.dart';

import '../struk/alat_struk.dart';

void main() {
  test('perintah ESC/POS: tebal, lembar, baris kosong, dan potong', () {
    expect(
      perintahCetak(
        [const BarisCetak('A', tebal: true), const BarisCetak('b')],
        lembar: 2,
        barisKosong: 3,
        potong: true,
      ),
      [
        for (var i = 0; i < 2; i++) ...[
          0x1b, 0x40, //
          0x1b, 0x45, 1, 0x41, 0x0a, 0x1b, 0x45, 0,
          0x62, 0x0a,
          0x1b, 0x64, 3,
          0x1d, 0x56, 0x42, 0,
        ],
      ],
    );
    expect(perintahCetak([const BarisCetak('b')], barisKosong: 0), [
      0x1b, 0x40, 0x62, 0x0a, //
    ]);
  });

  test('nama barang tidak bisa menjadi perintah printer', () {
    expect(hurufPrinter('A\x1b@\x00\x1dV½ “é”'), 'A@V1/2 "e"');
  });

  test('alamat printer', () {
    expect(PrinterJaringan.baca(' 192.168.1.50 '), ('192.168.1.50', 9100));
    expect(PrinterJaringan.baca('10.0.0.2:9101'), ('10.0.0.2', 9101));
    for (final salah in [
      '',
      'printer',
      '192.168.1',
      '192.168.1.256',
      '1.2.3.4:0',
    ]) {
      expect(PrinterJaringan.baca(salah), isNull, reason: salah);
    }
  });

  group('printer jaringan', () {
    const jalur = PrinterJaringan(
      batasSambung: Duration(milliseconds: 800),
      batasJawab: Duration(milliseconds: 200),
      batasMacet: Duration(milliseconds: 500),
      batasPastikan: Duration(milliseconds: 500),
    );
    Matcher gagal(SebabGagalCetak sebab) =>
        throwsA(isA<GagalCetak>().having((e) => e.sebab, 'sebab', sebab));
    const tidakTersambung = SebabGagalCetak.tidakTersambung;
    const siap = 0x12;
    const habis = 0x72;
    final isi = List.filled(5000, 0x41);

    Future<SoketUji> buka({
      int? Function(int ke)? jawab,
      int? putusSetelah,
      bool macet = false,
    }) async {
      final soket = await SoketUji.buka(
        jawab: jawab,
        putusSetelah: putusSetelah,
        macet: macet,
      );
      addTearDown(soket.tutup);
      return soket;
    }

    test('yang diam saja tetap menerima semuanya', () async {
      final soket = await buka();
      await jalur.periksa(soket.alamat);
      soket.terima.clear();
      await jalur.kirim(soket.alamat, isi);
      await pumpEventQueue();
      expect(soket.terima, [...tanyaKertas, ...isi]);
    });

    test('yang menjawab dipastikan dua kali', () async {
      final soket = await buka(jawab: (_) => siap);
      await jalur.kirim(soket.alamat, isi);
      expect(soket.terima, [...tanyaKertas, ...isi, ...tanyaKertas]);
    });

    test('kertas habis sebelum mencetak: tidak ada yang dikirim', () async {
      final soket = await buka(jawab: (_) => habis);
      await expectLater(
        jalur.kirim(soket.alamat, isi),
        gagal(SebabGagalCetak.kertasHabis),
      );
      expect(soket.terima, tanyaKertas);
      await expectLater(
        jalur.periksa(soket.alamat),
        gagal(SebabGagalCetak.kertasHabis),
      );
    });

    test('kertas habis di tengah mencetak', () async {
      final soket = await buka(jawab: (ke) => ke == 0 ? siap : habis);
      await expectLater(
        jalur.kirim(soket.alamat, isi),
        gagal(SebabGagalCetak.kertasHabis),
      );
    });

    test('putus sebelum pengiriman', () async {
      final soket = await SoketUji.buka();
      final alamat = soket.alamat;
      await soket.tutup();
      await expectLater(jalur.kirim(alamat, isi), gagal(tidakTersambung));
      await expectLater(jalur.periksa('salah'), gagal(tidakTersambung));
    });

    test('putus di tengah pengiriman', () async {
      final soket = await buka(putusSetelah: 1000);
      // Cukup panjang untuk tidak muat di penampung jaringan.
      await expectLater(
        jalur.kirim(soket.alamat, List.filled(20 << 20, 0x41)),
        gagal(tidakTersambung),
      );
    });

    test('putus sebelum memastikan semuanya diterima', () async {
      final soket = await buka(jawab: (_) => siap, putusSetelah: 5000);
      await expectLater(jalur.kirim(soket.alamat, isi), gagal(tidakTersambung));
    });

    test('macet: berhenti menunggu', () async {
      final soket = await buka(macet: true);
      final jam = Stopwatch()..start();
      await expectLater(
        jalur.kirim(soket.alamat, List.filled(20 << 20, 0x41)),
        gagal(tidakTersambung),
      );
      expect(jam.elapsed, lessThan(const Duration(seconds: 10)));
    });
  });
}

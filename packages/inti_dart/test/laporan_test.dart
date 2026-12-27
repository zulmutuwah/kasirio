import 'package:inti_dart/inti_dart.dart';
import 'package:test/test.dart';

import 'contoh.dart';

void main() {
  final contoh = bacaContoh('laporan');

  group('angka penjualan', () {
    for (final soal in daftar(contoh['angka'])) {
      test(soal['nama'], () {
        int baca(String nama) => soal[nama] as int? ?? 0;
        final a = AngkaPenjualan(
          transaksi: baca('transaksi'),
          omzet: baca('omzet'),
          pajak: baca('pajak'),
          biayaLain: baca('biaya_lain'),
          modal: baca('modal'),
          untungNota: baca('untung_nota'),
          mdr: baca('mdr'),
        );
        expect({
          'untung': a.untung,
          'tanpa_modal': a.tanpaModal,
          'rata_rata': a.rataRata,
        }, soal['hasil']);
      });
    }
  });

  group('persen naik turun', () {
    for (final soal in daftar(contoh['persen'])) {
      test(soal['nama'], () {
        expect(
          persenBerubah(soal['kini'] as int, soal['lalu'] as int),
          soal['hasil'],
        );
      });
    }
  });

  group('masa sebelumnya', () {
    DateTime w(Object? teks) => DateTime.parse(teks! as String);
    for (final soal in daftar(contoh['sebelumnya'])) {
      test(soal['nama'], () {
        final masa = Masa.antara(w(soal['mulai']), w(soal['sampai']));
        final hasil = soal['hasil'] as List<dynamic>;
        expect(
          masa.sebelumnya(w(soal['kini'])),
          Masa(w(hasil[0]), w(hasil[1])),
        );
      });
    }
  });

  group('memecah masa', () {
    test('potongannya bersambung dan tidak ada yang terlewat', () {
      final masa = Masa.antara(DateTime(2027, 12, 30), DateTime(2028, 3, 2));
      for (final p in PecahanMasa.values) {
        final semua = masa.pecah(p);
        expect(semua.first.mulai, masa.mulai);
        expect(semua.last.sampai, masa.sampai);
        for (var i = 1; i < semua.length; i++) {
          expect(semua[i].mulai, semua[i - 1].sampai);
        }
      }
      expect(masa.pecah(PecahanMasa.hari), hasLength(64));
      expect(masa.pecah(PecahanMasa.bulan), hasLength(4));
      expect(masa.pecah(PecahanMasa.tahun), hasLength(2));
      expect(Masa.hari(masa.mulai).pecah(PecahanMasa.jam), hasLength(24));
    });

    test('tanggal terakhir dan banyak harinya', () {
      expect(Masa.bulan(2028, 2).banyakHari, 29);
      expect(Masa.bulan(2028, 2).hariTerakhir, DateTime(2028, 2, 29));
      expect(Masa.tahun(2027).banyakHari, 365);
      expect(
        Masa.hari(DateTime(2027, 5, 3, 23, 59)),
        Masa.hari(DateTime(2027, 5, 3)),
      );
    });

    test('menolak UTC dan urutan terbalik', () {
      final hari = DateTime(2027);
      expect(() => Masa(hari.toUtc(), hari), throwsArgumentError);
      expect(() => Masa.antara(hari, DateTime(2026, 5)), throwsArgumentError);
    });
  });
}

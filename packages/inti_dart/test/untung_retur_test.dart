import 'dart:math';

import 'package:inti_dart/inti_dart.dart';
import 'package:test/test.dart';

import 'contoh.dart';

void main() {
  group('contoh untung', () {
    for (final soal in daftar(bacaContoh('untung')['soal'])) {
      test(soal['nama'], () {
        final baris = [
          for (final b in daftar(soal['baris']))
            BarisTerjual(
              jumlah: Jumlah(b['jumlah'] as int),
              subtotal: b['subtotal'] as int,
              modal: switch (b['modal']) {
                final int modal => [
                  modalTanpaStok(jumlah: Jumlah.utuh(1), hargaBeli: modal),
                ],
                _ => null,
              },
              modalTambahan: b['modal_tambahan'] as int? ?? 0,
            ),
        ];
        final nota = untungNota(bacaTotal(soal['total'] as Soal), baris);
        expect({
          'untung_baris': [for (final b in baris) b.untung],
          'untung_nota': nota,
          'untung_bersih': untungBersih(
            untungNota: nota,
            mdr: soal['mdr'] as int? ?? 0,
            komisi: soal['komisi'] as int? ?? 0,
          ),
        }, soal['hasil']);
      });
    }
  });

  group('contoh retur', () {
    for (final soal in daftar(bacaContoh('retur')['soal'])) {
      test(soal['nama'], () {
        final total = bacaTotal(soal['total'] as Soal);
        final mdr = soal['mdr'] as int? ?? 0;
        final baris = [
          for (final b in daftar(soal['baris']))
            BarisTerjual(
              jumlah: Jumlah(b['jumlah'] as int),
              subtotal: b['subtotal'] as int,
              modal: b['modal'] == null ? null : bacaModal(b['modal']),
            ),
        ];
        var sudah = List.filled(baris.length, Jumlah.nol);
        for (final r in daftar(soal['retur'])) {
          final kembali = [
            for (final j in (r['kembali'] as List<dynamic>).cast<int>())
              Jumlah(j),
          ];
          final hasil = hitungRetur(
            total: total,
            baris: baris,
            kembali: kembali,
            sudahKembali: sudah,
            mdr: mdr,
          );
          expect(_tulis(hasil), r['hasil']);
          sudah = [
            for (var i = 0; i < baris.length; i++) sudah[i] + kembali[i],
          ];
        }
        if (soal['batal'] case final Soal batal) {
          expect(
            _tulis(hitungPembatalan(total: total, baris: baris, mdr: mdr)),
            batal,
          );
        }
      });
    }
  });

  test('retur bertahap selalu berjumlah persis sama dengan notanya', () {
    final acak = Random(3);
    for (var putaran = 0; putaran < 500; putaran++) {
      final baris = [
        for (var i = 0; i <= acak.nextInt(4); i++)
          () {
            final a = Jumlah(1 + acak.nextInt(5000));
            final b = Jumlah(1 + acak.nextInt(5000));
            return BarisTerjual(
              jumlah: a + b,
              subtotal: acak.nextInt(5) == 0 ? 0 : acak.nextInt(200000),
              modal: acak.nextInt(4) == 0
                  ? null
                  : [
                      BagianModal(
                        lapisanId: 'A',
                        jumlah: a,
                        nilai: acak.nextInt(90000),
                      ),
                      BagianModal(
                        lapisanId: 'B',
                        jumlah: b,
                        nilai: acak.nextInt(90000),
                      ),
                    ],
              modalTambahan: 0,
            );
          }(),
      ];
      final total = hitungTotalNota(
        subtotal: baris.fold(0, (a, b) => a + b.subtotal),
        diskon: DiskonPersen(Persen(acak.nextInt(10001))),
        layanan: Persen(acak.nextInt(1000)),
        pajak: Persen(acak.nextInt(1200)),
        biayaLain: acak.nextInt(5000),
        kelipatan: 500,
      );
      final mdr = acak.nextInt(3000);

      var sudah = List.filled(baris.length, Jumlah.nol);
      var nilai = 0, untung = 0, modal = 0, mdrKembali = 0;
      for (var kali = 0; kali < 4; kali++) {
        final kembali = [
          for (final (i, b) in baris.indexed)
            kali == 3
                ? b.jumlah - sudah[i]
                : Jumlah(acak.nextInt((b.jumlah - sudah[i]).perseribu + 1)),
        ];
        final r = hitungRetur(
          total: total,
          baris: baris,
          kembali: kembali,
          sudahKembali: sudah,
          mdr: mdr,
        );
        expect(r.total, greaterThanOrEqualTo(0));
        expect(r.mdr, greaterThanOrEqualTo(0));
        expect(r.subtotalBaris.fold(0, (a, b) => a + b), r.nilai.subtotal);
        nilai += r.total;
        untung += r.untung;
        mdrKembali += r.mdr;
        modal += r.modal.fold(0, (a, m) => a + jumlahModal(m));
        sudah = [for (var i = 0; i < baris.length; i++) sudah[i] + kembali[i]];
      }
      expect(nilai, total.total - total.biayaLain);
      expect(untung, untungNota(total, baris));
      expect(modal, baris.fold(0, (a, b) => a + jumlahModal(b.modal ?? [])));
      expect(mdrKembali, lessThanOrEqualTo(mdr));
    }
  });

  group('contoh uang retur', () {
    for (final soal in daftar(bacaContoh('uang_retur')['soal'])) {
      test(soal['nama'], () {
        final uang = bagiUangRetur(
          nilai: soal['nilai'] as int,
          sisaKasbon: soal['sisa_kasbon'] as int,
        );
        final cara = bagiCaraKembali(
          uang: uang.uangKembali,
          dibayar: (soal['dibayar'] as List<dynamic>).cast<int>(),
          sudahKembali: (soal['sudah_kembali'] as List<dynamic>?)?.cast<int>(),
        );
        expect({
          'potong_kasbon': uang.potongKasbon,
          'uang_kembali': uang.uangKembali,
          'per_cara': cara.perCara,
          'di_luar': cara.diLuar,
        }, soal['hasil']);
      });
    }
  });

  test('retur bertahap tidak pernah minus dan jumlahnya tepat', () {
    final acak = Random(1);
    for (var n = 0; n < 5000; n++) {
      final baris = [
        for (var i = 0; i <= acak.nextInt(4); i++)
          BarisTerjual(
            jumlah: Jumlah(1000 * (1 + acak.nextInt(4))),
            subtotal: acak.nextInt(8) == 0 ? 0 : 100 * (1 + acak.nextInt(300)),
            modal: null,
          ),
      ];
      final subtotal = baris.fold(0, (a, b) => a + b.subtotal);
      // Potongannya sering habis-habisan, karena di situ pembulatannya terasa.
      final diskon = acak.nextBool() ? subtotal : acak.nextInt(subtotal + 1);
      final layanan = acak.nextInt(subtotal ~/ 10 + 1);
      final kotor = subtotal - diskon + layanan;
      final kelipatan = const [1, 100, 500, 1000][acak.nextInt(4)];
      final total = TotalNota(
        subtotal: subtotal,
        diskon: diskon,
        layanan: layanan,
        pajak: 0,
        biayaLain: 0,
        pembulatan: acak.nextBool() ? -(kotor % kelipatan) : -kotor % kelipatan,
      );
      var sudah = [for (final _ in baris) Jumlah.nol];
      var sisa = total.total;
      while (true) {
        final kembali = [
          for (final (i, b) in baris.indexed)
            Jumlah(
              1000 *
                  acak.nextInt(
                    (b.jumlah.perseribu - sudah[i].perseribu) ~/ 1000 + 1,
                  ),
            ),
        ];
        final r = hitungRetur(
          total: total,
          baris: baris,
          kembali: kembali,
          sudahKembali: sudah,
        );
        expect(r.total, greaterThanOrEqualTo(0));
        sisa -= r.total;
        expect(sisa, greaterThanOrEqualTo(0));
        sudah = [for (var i = 0; i < baris.length; i++) sudah[i] + kembali[i]];
        if ([for (final (i, b) in baris.indexed) sudah[i] == b.jumlah]
            .every((habis) => habis)) {
          break;
        }
      }
      expect(sisa, 0);
    }
  });

  test('masukan yang salah ditolak', () {
    final total = hitungTotalNota(subtotal: 1000);
    final baris = [
      BarisTerjual(jumlah: Jumlah.utuh(2), subtotal: 1000, modal: null),
    ];
    expect(
      () => hitungRetur(
        total: total,
        baris: baris,
        kembali: [Jumlah.utuh(2)],
        sudahKembali: [Jumlah.utuh(1)],
      ),
      throwsArgumentError,
    );
    expect(
      () => hitungRetur(total: total, baris: baris, kembali: const []),
      throwsArgumentError,
    );
    expect(
      () => bagiCaraKembali(uang: 1, dibayar: [1], sudahKembali: const []),
      throwsArgumentError,
    );
    expect(
      () => untungNota(hitungTotalNota(subtotal: 999), baris),
      throwsArgumentError,
    );
  });
}

Map<String, Object> _tulis(NilaiRetur r) => {
  'subtotal': r.nilai.subtotal,
  'subtotal_baris': r.subtotalBaris,
  'diskon': r.nilai.diskon,
  'layanan': r.nilai.layanan,
  'pajak': r.nilai.pajak,
  'biaya_lain': r.nilai.biayaLain,
  'pembulatan': r.nilai.pembulatan,
  'total': r.total,
  'mdr': r.mdr,
  'untung': r.untung,
  'modal': [for (final m in r.modal) tulisModal(m)],
};

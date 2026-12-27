import 'dart:math';

import 'package:inti_dart/inti_dart.dart';
import 'package:test/test.dart';

import 'contoh.dart';

void main() {
  group('contoh hitungan', () {
    for (final soal in daftar(bacaContoh('modal')['soal'])) {
      test(soal['nama'], () {
        final metode = MetodeModal.values.byName(
          namaDart(soal['metode'] as String),
        );
        var stok = const StokBarang();
        for (final k in daftar(soal['kejadian'])) {
          switch (k) {
            case {
              'masuk': final String id,
              'jumlah': final int jumlah,
              'harga': final int harga,
            }:
              final hasil = barangMasuk(
                stok,
                id: id,
                jumlah: Jumlah(jumlah),
                hargaBeli: harga,
              );
              expect(hasil.nilaiPenutup, k['nilai_penutup'] ?? 0);
              stok = hasil.stok;
            case {'keluar': final int jumlah, 'harga_barang': final int harga}:
              final hasil = barangKeluar(
                stok,
                metode: metode,
                jumlah: Jumlah(jumlah),
                hargaBeli: harga,
              );
              expect(tulisModal(hasil.modal), k['modal']);
              expect(hasil.nilai, k['nilai']);
              stok = hasil.stok;
            case {
              'kembali': final Object modal,
              'lapisan_baru': final String id,
            }:
              final hasil = barangKembali(
                stok,
                modal: bacaModal(modal),
                idLapisanBaru: id,
              );
              expect(hasil.nilaiPenutup, k['nilai_penutup'] ?? 0);
              stok = hasil.stok;
            case {
              'perbaiki': final String id,
              'harga_lama': final int lama,
              'harga_baru': final int baru,
            }:
              stok = perbaikiHargaBeli(
                stok,
                id: id,
                metode: metode,
                hargaLama: lama,
                hargaBaru: baru,
              );
            default:
              fail('kejadian tidak dikenal: $k');
          }
        }
        final hasil = soal['hasil'] as Soal;
        expect([
          for (final l in stok.lapisan) [l.id, l.sisa.perseribu, l.nilai],
        ], hasil['lapisan']);
        expect(stok.minus.perseribu, hasil['minus']);
        expect(
          nilaiStok(
            stok,
            metode: metode,
            hargaBeli: hasil['harga_barang'] as int? ?? 0,
          ),
          hasil['nilai_stok'],
        );
        if (hasil case {'modal_satuan': final int modal}) {
          expect(modalSatuan(stok, metode: metode, hargaBeli: 0), modal);
        }
      });
    }
  });

  for (final metode in MetodeModal.values) {
    test('nilai terjual + sisa = nilai beli, ${metode.name}', () {
      final acak = Random(7);
      for (var putaran = 0; putaran < 200; putaran++) {
        // Harga terakhir memakai satu harga, karena harga baru memang
        // mengganti nilai semua stok.
        final hargaTetap = 1 + acak.nextInt(50000);
        var stok = const StokBarang();
        var beli = 0;
        var terjual = 0;
        for (var i = 0; i < 40; i++) {
          final harga = metode == MetodeModal.hargaTerakhir
              ? hargaTetap
              : acak.nextInt(50000);
          if (stok.stok == 0 || acak.nextBool()) {
            // Harga terakhir memakai jumlah utuh, supaya nilai belinya tidak
            // dibulatkan berkali-kali.
            final jumlah = metode == MetodeModal.hargaTerakhir
                ? Jumlah.utuh(1 + acak.nextInt(20))
                : Jumlah(1 + acak.nextInt(20000));
            stok = barangMasuk(
              stok,
              id: '$i',
              jumlah: jumlah,
              hargaBeli: harga,
            ).stok;
            beli += jumlah.kali(harga);
          } else {
            final hasil = barangKeluar(
              stok,
              metode: metode,
              jumlah: Jumlah(1 + acak.nextInt(stok.stok)),
              hargaBeli: harga,
            );
            stok = hasil.stok;
            terjual += hasil.nilai;
            expect(hasil.modal.every((m) => m.nilai >= 0), isTrue);
          }
          expect(
            terjual + nilaiStok(stok, metode: metode, hargaBeli: hargaTetap),
            beli,
          );
        }
      }
    });
  }

  test('jual lalu kembali semua memulihkan stok dan nilainya', () {
    final acak = Random(8);
    for (final metode in [
      MetodeModal.fifo,
      MetodeModal.lifo,
      MetodeModal.rataRata,
    ]) {
      for (var putaran = 0; putaran < 200; putaran++) {
        var stok = const StokBarang();
        for (var i = 0; i < 4; i++) {
          stok = barangMasuk(
            stok,
            id: '$i',
            jumlah: Jumlah(1 + acak.nextInt(9999)),
            hargaBeli: acak.nextInt(50000),
          ).stok;
        }
        final semua = stok.stok;
        final nilai = nilaiStok(stok, metode: metode, hargaBeli: 0);
        final jual = Jumlah(3 + acak.nextInt(semua - 2));
        final keluar = barangKeluar(
          stok,
          metode: metode,
          jumlah: jual,
          hargaBeli: 0,
        );
        stok = keluar.stok;
        var sudah = Jumlah.nol;
        for (final kembali in [
          Jumlah(1),
          Jumlah(jual.perseribu ~/ 3),
          Jumlah(jual.perseribu - 1 - jual.perseribu ~/ 3),
        ]) {
          stok = barangKembali(
            stok,
            modal: modalKembali(
              keluar.modal,
              sudahKembali: sudah,
              kembali: kembali,
            ),
            idLapisanBaru: 'baru',
          ).stok;
          sudah += kembali;
        }
        expect(stok.stok, semua);
        expect(stok.lapisan, hasLength(4));
        expect(nilaiStok(stok, metode: metode, hargaBeli: 0), nilai);
      }
    }
  });

  test('modal satuan memakai harga beli barang kalau stoknya habis', () {
    for (final metode in MetodeModal.values) {
      expect(
        modalSatuan(const StokBarang(), metode: metode, hargaBeli: 700),
        700,
      );
    }
    final stok = barangMasuk(
      const StokBarang(),
      id: 'A',
      jumlah: Jumlah.utuh(1),
      hargaBeli: 500,
    ).stok;
    expect(
      modalSatuan(stok, metode: MetodeModal.hargaTerakhir, hargaBeli: 700),
      700,
    );
  });

  test('masukan yang salah ditolak', () {
    final stok = barangMasuk(
      const StokBarang(),
      id: 'A',
      jumlah: Jumlah.utuh(1),
      hargaBeli: 100,
    ).stok;
    expect(
      () => barangMasuk(stok, id: 'A', jumlah: Jumlah.utuh(1), hargaBeli: 1),
      throwsArgumentError,
    );
    expect(
      () => barangKembali(
        stok,
        modal: [
          BagianModal(lapisanId: 'Z', jumlah: Jumlah.utuh(1), nilai: 100),
        ],
        idLapisanBaru: 'R',
      ),
      throwsArgumentError,
    );
    expect(
      () => modalKembali(
        [BagianModal(lapisanId: 'A', jumlah: Jumlah.utuh(2), nilai: 100)],
        sudahKembali: Jumlah.utuh(1),
        kembali: Jumlah.utuh(2),
      ),
      throwsArgumentError,
    );
  });
}

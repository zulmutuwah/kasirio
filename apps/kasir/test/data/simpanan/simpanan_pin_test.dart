import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/simpanan/pemeriksa_pin.dart';
import 'package:kasir/data/simpanan/simpanan_pin.dart';

import '../alat_data.dart';

void main() {
  late TokoUji uji;
  late SimpananPin simpanan;
  late DateTime jam;

  setUp(() async {
    jam = DateTime.utc(2026, 12, 26, 8);
    uji = await TokoUji.buat(() => jam);
    simpanan = SimpananPin(uji.data, hash: const HashUji());
  });

  Future<Staf> pemilik() => simpanan.pemilik(uji.tempat);
  Future<HasilPeriksa<BuktiPemilik>> pin(String v) =>
      simpanan.periksaPin(uji.tempat, v);
  Future<HasilPeriksa<BuktiPemilik>> kode(String v) =>
      simpanan.periksaKode(uji.tempat, v);
  Future<PinBaru> buat([String v = '2580']) =>
      simpanan.buatPertama(uji.tempat, v);
  Future<BuktiPemilik> bukti(Future<HasilPeriksa<BuktiPemilik>> hasil) async =>
      (await hasil as Cocok<BuktiPemilik>).bukti;

  Matcher tidakCocok(int sisa) =>
      isA<TidakCocok>().having((h) => h.sisaCoba, 'sisaCoba', sisa);
  Matcher menunggu(int detik) => isA<HarusMenunggu>().having(
    (h) => h.sisa,
    'sisa',
    Duration(seconds: detik),
  );

  test('PIN pertama disimpan sebagai hash dan dicatat', () async {
    final baru = await buat();
    final p = await pemilik();
    expect(p.pinHash, 'uji:2580');
    expect(p.kodePemulihanHash, 'uji:${baru.kode}');
    expect(p.kodePemulihanDipastikan, isFalse);
    expect(await uji.tindakan(), ['toko_dibuat', 'pin_dibuat']);
    final catatan = await uji.data.select(uji.data.tabelAktivitas).get();
    expect(catatan.last.keterangan, isNull);
  });

  test('PIN pertama tidak bisa menimpa PIN yang ada', () async {
    await buat();
    await expectLater(buat('9999'), ditolak('PIN pemilik sudah dibuat.'));
    expect(await pin('2580'), isA<Cocok<BuktiPemilik>>());
  });

  test('PIN harus 4 sampai 6 angka', () async {
    for (final salah in ['258', '2580134', '25a0', '']) {
      await expectLater(buat(salah), ditolak('PIN harus 4 sampai 6 angka.'));
    }
    expect((await pemilik()).pinHash, isNull);
  });

  test('kode dibaca tanpa membedakan huruf besar dan tanda hubung', () async {
    final k = (await buat()).kode.toLowerCase();
    final ditulis =
        '${k.substring(0, 4)}-${k.substring(4, 8)} '
        '${k.substring(8)}';
    expect(await kode(ditulis), isA<Cocok<BuktiPemilik>>());
  });

  test('lupa PIN: kode hanya bisa dipakai sekali', () async {
    final lama = (await buat()).kode;
    await simpanan.pastikanKode(uji.tempat);
    final b = await bukti(kode(lama));
    final baru = await simpanan.ganti(uji.tempat, b, '7391');

    expect(baru.kode, isNot(lama));
    expect(await pin('7391'), isA<Cocok<BuktiPemilik>>());
    expect(await pin('2580'), isA<TidakCocok>());
    expect(await kode(lama), isA<TidakCocok>());
    expect((await pemilik()).kodePemulihanDipastikan, isFalse);
    expect(await uji.tindakan(), contains('pin_dibuat_ulang'));
    await expectLater(
      simpanan.ganti(uji.tempat, b, '1111'),
      ditolak('PIN sudah diganti. Ulangi dari awal.'),
    );
  });

  test('kode tetap berlaku kalau PIN baru belum jadi dibuat', () async {
    final k = (await buat()).kode;
    await kode(k);
    expect(await kode(k), isA<Cocok<BuktiPemilik>>());
  });

  test('mengganti PIN dengan PIN lama', () async {
    await buat();
    await simpanan.ganti(uji.tempat, await bukti(pin('2580')), '7391');
    expect(await uji.tindakan(), contains('pin_diganti'));
  });

  test('kode baru tidak mengubah PIN', () async {
    final lama = (await buat()).kode;
    final b = await bukti(pin('2580'));
    final baru = await simpanan.buatKodeBaru(uji.tempat, b);
    expect(await kode(lama), isA<TidakCocok>());
    expect(await kode(baru.kode), isA<Cocok<BuktiPemilik>>());
    expect(await pin('2580'), isA<Cocok<BuktiPemilik>>());
    expect(await uji.tindakan(), contains('kode_pemulihan_dibuat'));
  });

  group('salah 5 kali', () {
    setUp(buat);

    test('menunggu 1 menit, lalu bisa mencoba lagi', () async {
      for (final sisa in [4, 3, 2, 1]) {
        expect(await pin('0000'), tidakCocok(sisa));
      }
      expect(await pin('0000'), menunggu(60));
      jam = jam.add(const Duration(seconds: 20));
      expect(await pin('2580'), menunggu(40));
      expect(
        await simpanan.sisaTunggu(uji.tempat),
        const Duration(seconds: 40),
      );
      jam = jam.add(const Duration(seconds: 40));
      expect(await pin('0000'), tidakCocok(4));
      expect(await pin('2580'), isA<Cocok<BuktiPemilik>>());
    });

    test('PIN dan kode dihitung bersama', () async {
      await pin('0000');
      await pin('0000');
      await kode('AAAABBBBCCCC');
      expect(await kode('AAAABBBBCCCC'), tidakCocok(1));
      expect(await pin('0000'), menunggu(60));
    });

    test('hitungan tidak hilang saat aplikasi dibuka lagi', () async {
      for (var i = 0; i < 4; i++) {
        await pin('0000');
      }
      final lagi = SimpananPin(uji.data, hash: const HashUji());
      expect(await lagi.periksaPin(uji.tempat, '0000'), menunggu(60));
    });

    test('isian yang benar menghapus hitungan', () async {
      for (var i = 0; i < 4; i++) {
        await pin('0000');
      }
      expect(await pin('2580'), isA<Cocok<BuktiPemilik>>());
      expect(await pin('0000'), tidakCocok(4));
    });

    test('jam dimundurkan tidak mengunci lebih dari 1 menit', () async {
      for (var i = 0; i < 5; i++) {
        await pin('0000');
      }
      jam = jam.subtract(const Duration(days: 365));
      expect(await pin('2580'), menunggu(60));
      jam = jam.add(const Duration(seconds: 60));
      expect(await pin('2580'), isA<Cocok<BuktiPemilik>>());
    });
  });
}

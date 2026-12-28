import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/simpanan/pemeriksa_pin.dart';
import 'package:kasir/data/simpanan/simpanan_pin.dart';
import 'package:kasir/data/simpanan/umum.dart';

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
  Future<BuktiPemilik> buat([String v = '2580']) =>
      simpanan.buatPertama(uji.tempat, uji.pemilik, v);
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
    await buat();
    final p = await pemilik();
    expect(p.pinHash, 'uji:2580');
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

  test('hanya pemilik yang bisa membuat PIN pertama', () async {
    await expectLater(
      simpanan.buatPertama(uji.tempat, const Pelaku('orang-lain'), '2580'),
      ditolak('Hanya pemilik yang bisa membuat PIN ini.'),
    );
    expect((await pemilik()).pinHash, isNull);
  });

  test('mengganti PIN membuat bukti dan PIN lama tidak berlaku', () async {
    final lama = await buat();
    final b = await bukti(pin('2580'));
    final baru = await simpanan.ganti(uji.tempat, b, '7391');
    expect(await pin('7391'), isA<Cocok<BuktiPemilik>>());
    expect(await pin('2580'), isA<TidakCocok>());
    expect(await uji.tindakan(), contains('pin_diganti'));
    for (final usang in [lama, b]) {
      await expectLater(
        simpanan.ganti(uji.tempat, usang, '1111'),
        ditolak('PIN sudah diganti. Ulangi dari awal.'),
      );
    }
    await simpanan.ganti(uji.tempat, baru, '8264');
  });

  test('bukti wajib hanya kalau PIN sudah dibuat', () async {
    await simpanan.pastikanBukti(uji.tempat, null);
    final lama = await buat();
    await expectLater(
      simpanan.pastikanBukti(uji.tempat, null),
      ditolak('Perlu PIN pemilik.'),
    );
    await simpanan.pastikanBukti(uji.tempat, lama);
    await simpanan.ganti(uji.tempat, lama, '7391');
    await expectLater(
      simpanan.pastikanBukti(uji.tempat, lama),
      ditolak('PIN sudah diganti. Ulangi dari awal.'),
    );
  });

  test('sisa kode pemulihan versi lama tidak mengganggu', () async {
    await buat();
    await uji.data
        .update(uji.data.tabelStaf)
        .write(
          const TabelStafCompanion(
            kodePemulihanHash: Value('uji:K7QM4TXR92HD'),
            kodePemulihanDipastikan: Value(true),
          ),
        );
    expect(await pin('K7QM4TXR92HD'), isA<TidakCocok>());
    await simpanan.ganti(uji.tempat, await bukti(pin('2580')), '7391');
    final p = await pemilik();
    expect((p.kodePemulihanHash, p.kodePemulihanDipastikan), (null, false));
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

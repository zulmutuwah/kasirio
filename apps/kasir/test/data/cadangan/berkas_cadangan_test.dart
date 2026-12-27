import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/cadangan/berkas_cadangan.dart';

import '../alat_data.dart';

void main() {
  late Directory folder;
  late File asal;
  late File bungkus;
  late File hasil;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('kasirio_uji_');
    addTearDown(() => hapusFolder(folder));
    asal = File('${folder.path}/asal');
    bungkus = File('${folder.path}/bungkus');
    hasil = File('${folder.path}/hasil');
  });

  Uint8List acak(int panjang) {
    final r = Random(7);
    return Uint8List.fromList([
      for (var i = 0; i < panjang; i++) r.nextInt(256),
    ]);
  }

  // Isi acak tidak mengecil, jadi jumlah bloknya ikut panjangnya.
  for (final panjang in [0, 1, 65000, 65536, 200000]) {
    for (final sandi in [null, 'rahasia toko']) {
      test(
        'bolak-balik $panjang byte, ${sandi ?? 'tanpa kata sandi'}',
        () async {
          final isi = acak(panjang);
          await asal.writeAsBytes(isi);
          await bungkusCadangan(asal, bungkus, kataSandi: sandi);
          await bukaBungkus(bungkus, hasil, kataSandi: sandi);
          expect(await hasil.readAsBytes(), isi);
        },
      );
    }
  }

  test('kata sandi salah dan kata sandi kosong dibedakan', () async {
    await asal.writeAsBytes(acak(1000));
    await bungkusCadangan(asal, bungkus, kataSandi: 'rahasia toko');
    Matcher sandi({required bool salah}) => throwsA(
      isA<KataSandiCadangan>().having((e) => e.salah, 'salah', salah),
    );
    await expectLater(bukaBungkus(bungkus, hasil), sandi(salah: false));
    await expectLater(
      bukaBungkus(bungkus, hasil, kataSandi: 'rahasia tokO'),
      sandi(salah: true),
    );
  });

  test('isi yang terkunci tidak terbaca di file', () async {
    await asal.writeAsString('Sari Rahmawati ' * 100);
    await bungkusCadangan(asal, bungkus, kataSandi: 'rahasia toko');
    final terkunci = await bungkus.readAsBytes();
    await bungkusCadangan(asal, bungkus, kataSandi: 'rahasia toko');
    expect(await bungkus.readAsBytes(), isNot(terkunci));
    expect(String.fromCharCodes(terkunci), isNot(contains('Sari')));
  });

  for (final sandi in [null, 'rahasia toko']) {
    final nama = sandi == null ? 'polos' : 'terkunci';

    test('satu byte berubah selalu ketahuan, $nama', () async {
      await asal.writeAsBytes(acak(150000));
      await bungkusCadangan(asal, bungkus, kataSandi: sandi);
      final utuh = await bungkus.readAsBytes();
      final r = Random(3);
      final tempat = [
        18,
        utuh.length - 1,
        utuh.length ~/ 2,
        for (var i = 0; i < 12; i++) r.nextInt(utuh.length),
      ];
      for (final i in tempat) {
        await bungkus.writeAsBytes(Uint8List.fromList(utuh)..[i] ^= 0x01);
        await expectLater(
          bukaBungkus(bungkus, hasil, kataSandi: sandi),
          throwsA(isA<CadanganDitolak>()),
          reason: 'byte ke-$i',
        );
      }
    });

    test('file yang terpotong atau ditambahi ketahuan, $nama', () async {
      await asal.writeAsBytes(acak(150000));
      await bungkusCadangan(asal, bungkus, kataSandi: sandi);
      final utuh = await bungkus.readAsBytes();
      final kepala = sandi == null ? 18 : 18 + 44;
      for (final panjang in [
        kepala,
        kepala + 10,
        // Tepat di batas blok pertama.
        kepala + 65536 + 16,
        utuh.length - 1,
      ]) {
        await bungkus.writeAsBytes(utuh.sublist(0, panjang));
        await expectLater(
          bukaBungkus(bungkus, hasil, kataSandi: sandi),
          throwsA(isA<CadanganRusak>()),
          reason: 'dipotong di $panjang',
        );
      }
      await bungkus.writeAsBytes([...utuh, 0]);
      await expectLater(
        bukaBungkus(bungkus, hasil, kataSandi: sandi),
        throwsA(isA<CadanganRusak>()),
      );
    });
  }

  test('file lain dan bungkus dari versi lebih baru ditolak', () async {
    for (final isi in ['', 'KASIRIO', 'foto liburan yang bukan cadangan']) {
      await bungkus.writeAsString(isi);
      await expectLater(
        bukaBungkus(bungkus, hasil),
        throwsA(isA<BukanCadangan>()),
      );
    }
    await asal.writeAsBytes(acak(10));
    await bungkusCadangan(asal, bungkus);
    final isi = await bungkus.readAsBytes();
    await bungkus.writeAsBytes(isi..[16] = versiBerkasCadangan + 1);
    await expectLater(
      bukaBungkus(bungkus, hasil),
      throwsA(isA<CadanganLebihBaru>()),
    );
  });
}

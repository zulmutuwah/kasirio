import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/perangkat/berkas.dart';
import 'package:kasir/perangkat/penyimpanan.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final kurir =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  void jawab(MethodChannel saluran, Future<Object?> Function(MethodCall) isi) {
    kurir.setMockMethodCallHandler(saluran, isi);
    addTearDown(() => kurir.setMockMethodCallHandler(saluran, null));
  }

  const jendela = JendelaBerkasAndroid();

  test('memilih dan menyimpan lewat Android', () async {
    final diminta = <MethodCall>[];
    jawab(JendelaBerkasAndroid.saluran, (p) async {
      diminta.add(p);
      return p.method == 'simpan';
    });
    expect(await jendela.pilih(File('a.kasirio')), isFalse);
    expect(await jendela.simpan(File('b'), nama: 'c.kasirio'), isTrue);
    expect(diminta.first.arguments, {'file': 'a.kasirio'});
    expect(diminta.last.arguments, {'file': 'b', 'nama': 'c.kasirio'});
  });

  test('gagal dibedakan antara penuh dan yang lain', () async {
    Matcher gagal(bool penuh) =>
        throwsA(isA<GagalBerkas>().having((e) => e.penuh, 'penuh', penuh));
    await expectLater(jendela.pilih(File('a')), gagal(false));
    for (final kode in ['penuh', 'lain']) {
      jawab(
        JendelaBerkasAndroid.saluran,
        (_) async => throw PlatformException(code: kode),
      );
      await expectLater(jendela.pilih(File('a')), gagal(kode == 'penuh'));
    }
  });

  test('sisa ruang yang tidak masuk akal dianggap tidak terbaca', () async {
    expect(await bacaRuang(), isNull);
    expect(await bukaPengaturanPenyimpanan(), isFalse);
    Object? isi = {'bebas': 5, 'semua': 9};
    jawab(
      const MethodChannel('com.kasirio.kasir/penyimpanan'),
      (_) async => isi,
    );
    expect(await bacaRuang(), (bebas: 5, semua: 9));
    expect(await bukaPengaturanPenyimpanan(), isTrue);
    isi = {'bebas': 5, 'semua': 0};
    expect(await bacaRuang(), isNull);
  });
}

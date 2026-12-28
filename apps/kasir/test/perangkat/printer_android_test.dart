import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/tabel/printer.dart';
import 'package:kasir/perangkat/printer.dart';
import 'package:kasir/perangkat/printer_android.dart';

void main() {
  final kurir =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  final panggilan = <MethodCall>[];

  void jawab(Object? Function(MethodCall p) isi) =>
      kurir.setMockMethodCallHandler(PrinterAndroid.saluran, (p) async {
        panggilan.add(p);
        return isi(p);
      });

  setUp(panggilan.clear);
  tearDown(() => kurir.setMockMethodCallHandler(PrinterAndroid.saluran, null));

  Matcher gagal(SebabGagalCetak sebab) =>
      throwsA(isA<GagalCetak>().having((e) => e.sebab, 'sebab', sebab));

  test('mengirim isi dan alamatnya apa adanya', () async {
    jawab((_) => null);
    await const PrinterAndroid.bluetooth().kirim('00:11', [27, 64, 255]);
    expect(panggilan.single.method, 'kirim');
    expect(panggilan.single.arguments, {
      'jenis': 'bluetooth',
      'alamat': '00:11',
      'isi': Uint8List.fromList([27, 64, 255]),
    });
  });

  test('daftar printer', () async {
    jawab(
      (_) => [
        {'nama': 'Printer A', 'alamat': '0416:5011'},
      ],
    );
    expect(await const PrinterAndroid.usb().cari(), [
      (nama: 'Printer A', alamat: '0416:5011'),
    ]);
    expect((panggilan.single.arguments as Map)['jenis'], 'usb');
  });

  // Kodenya ditulis ulang di sini dengan sengaja: kalau salah satu sisi
  // berubah, petunjuk ke kasir menjadi salah.
  for (final (kode, sebab) in [
    ('tidak_tersambung', SebabGagalCetak.tidakTersambung),
    ('kertas_habis', SebabGagalCetak.kertasHabis),
    ('bluetooth_mati', SebabGagalCetak.bluetoothMati),
    ('izin_ditolak', SebabGagalCetak.izinDitolak),
    ('lain', SebabGagalCetak.lain),
    ('kode_baru', SebabGagalCetak.lain),
  ]) {
    test('kesalahan $kode', () async {
      jawab((_) => throw PlatformException(code: kode));
      const printer = PrinterAndroid.bluetooth();
      await expectLater(printer.kirim('00:11', [1]), gagal(sebab));
      await expectLater(printer.periksa('00:11'), gagal(sebab));
      await expectLater(printer.cari(), gagal(sebab));
    });
  }

  test('jembatan yang tidak ada dianggap gagal, bukan macet', () async {
    await expectLater(
      const PrinterAndroid.usb().periksa('0416:5011'),
      gagal(SebabGagalCetak.lain),
    );
  });
}

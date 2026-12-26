import 'package:inti_dart/inti_dart.dart';
import 'package:test/test.dart';

void main() {
  test('uang ditulis dengan titik setiap tiga angka', () {
    expect(tulisRupiah(0), 'Rp\u00a00');
    expect(tulisRupiah(500), 'Rp\u00a0500');
    expect(tulisRupiah(1000), 'Rp\u00a01.000');
    expect(tulisRupiah(107000), 'Rp\u00a0107.000');
    expect(tulisRupiah(1122484000), 'Rp\u00a01.122.484.000');
  });

  test('uang minus', () {
    expect(tulisRupiah(-500), '-Rp\u00a0500');
    expect(tulisRupiah(-25000), '-Rp\u00a025.000');
  });
}

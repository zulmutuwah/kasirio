import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/fitur/awal/isian_kode.dart';

void main() {
  TextEditingValue ketik(String teks, [int? letak]) =>
      const PenyaringKode(12).formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(
          text: teks,
          selection: TextSelection.collapsed(offset: letak ?? teks.length),
        ),
      );

  test('huruf besar, tanda hubung sendiri, dan paling banyak 12', () {
    expect(ketik('k7qm').text, 'K7QM');
    expect(ketik('k7qm4').text, 'K7QM-4');
    expect(ketik(' k7qm 4txr/92hdZZZ').text, 'K7QM-4TXR-92HD');
  });

  test('kursor tetap di tempatnya saat memperbaiki di tengah', () {
    // Baru saja mengetik x setelah K7.
    final hasil = ketik('K7xQM-4', 3);
    expect(hasil.text, 'K7XQ-M4');
    expect(hasil.selection.baseOffset, 3);
  });

  test('menghapus melewati tanda hubung', () {
    expect(ketik('K7QM-').text, 'K7QM');
  });
}

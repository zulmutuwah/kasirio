import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/hash_pin.dart';

void main() {
  const ringan = HashArgon2(memori: 64, putaran: 1);

  test('cocok hanya dengan isian yang sama', () async {
    final hash = await ringan.buat('2580');
    expect(await ringan.cocok('2580', hash), isTrue);
    expect(await ringan.cocok('2581', hash), isFalse);
    expect(await ringan.cocok('02580', hash), isFalse);
  });

  test(
    'PIN yang sama menghasilkan hash berbeda, tanpa angka aslinya',
    () async {
      final a = await ringan.buat('258013');
      final b = await ringan.buat('258013');
      expect(a, isNot(b));
      expect(a, startsWith(r'argon2id$64$1$'));
      expect(a, isNot(contains('258013')));
    },
  );

  test('hash dengan ukuran lama tetap berlaku', () async {
    final lama = await ringan.buat('2580');
    expect(await const HashArgon2().cocok('2580', lama), isTrue);
  });

  test('ukuran bawaan bisa dipakai', () async {
    const bawaan = HashArgon2();
    final hash = await bawaan.buat('2580');
    expect(hash, startsWith(r'argon2id$19456$2$'));
    expect(await bawaan.cocok('2580', hash), isTrue);
  });

  test('hash yang tidak dikenal ditolak', () async {
    expect(await ringan.cocok('2580', '2580'), isFalse);
    expect(await ringan.cocok('2580', ''), isFalse);
  });
}

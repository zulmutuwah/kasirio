import 'dart:math';

const pinTerpendek = 4;
const pinTerpanjang = 6;

/// Panjang kode pemulihan, tanpa tanda hubung.
const panjangKodePemulihan = 12;

/// Tanpa 0, O, 1, I, dan L, karena mudah tertukar saat dibaca.
const _hurufKode = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

bool pinSah(String pin) =>
    pin.length >= pinTerpendek &&
    pin.length <= pinTerpanjang &&
    RegExp(r'^[0-9]+$').hasMatch(pin);

/// Angka kembar atau berurutan, misalnya 1111, 1234, atau 9876.
bool pinMudahDitebak(String pin) =>
    pin.length >= pinTerpendek &&
    (pin.split('').toSet().length == 1 ||
        '01234567890'.contains(pin) ||
        '09876543210'.contains(pin));

/// Kode baru tanpa tanda hubung. [acak] harus [Random.secure] di aplikasi.
String kodePemulihanBaru(Random acak) => [
  for (var i = 0; i < panjangKodePemulihan; i++)
    _hurufKode[acak.nextInt(_hurufKode.length)],
].join();

/// Membuang spasi dan tanda hubung, lalu membuat semuanya huruf besar.
String rapikanKode(String teks) =>
    teks.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');

/// Bentuk yang dibaca orang: XXXX-XXXX-XXXX.
String tulisKode(String kode) => [
  for (var i = 0; i < kode.length; i += 4)
    kode.substring(i, min(i + 4, kode.length)),
].join('-');

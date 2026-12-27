import 'simpanan/simpanan_pengaturan.dart';
import 'tabel/pengaturan.dart';

/// Pengaturan Shift. Berlaku untuk seluruh toko.
abstract final class SetelanShift {
  /// Kasir menghitung uang laci tanpa melihat hitungan aplikasi.
  static final sembunyikan = Setelan.nyala(
    'shift_sembunyikan_hitungan',
    Lingkup.toko,
    bawaan: false,
  );

  /// Pengingat di layar kasir. Jualan tetap bisa.
  static final ingatkan = Setelan.nyala(
    'shift_ingatkan',
    Lingkup.toko,
    bawaan: true,
  );
}

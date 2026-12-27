import 'simpanan/simpanan_pengaturan.dart';
import 'tabel/pengaturan.dart';

/// Kapan pengingat penyimpanan terakhir ditutup, dalam milidetik. Dipisah,
/// supaya yang genting tetap muncul walaupun yang biasa baru ditutup.
abstract final class SetelanRuang {
  static final sedikitDitunda = _waktu('ruang_sedikit_ditunda');
  static final gentingDitunda = _waktu('ruang_genting_ditunda');

  static const jeda = Duration(days: 1);

  static Setelan<int> _waktu(String kunci) =>
      Setelan.angka(kunci, Lingkup.perangkat, bawaan: 0);
}

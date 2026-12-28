import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/data_kasirio.dart';
import '../data/simpanan/umum.dart';
import '../fitur/shift/pita_shift.dart';
import '../fitur/shift/rekap_shift.dart';
import '../fitur/struk/cetak.dart';

/// Yang menghubungkan shift dengan kasir dan printer. Yang kosong tidak
/// tampil.
class SambunganShift {
  const SambunganShift({this.pita, this.cetakRekap});

  /// Pengingat di atas daftar barang. Tidak pernah menghalangi jualan. Kalau
  /// tidak perlu, menampilkan pengingat [lain].
  final Widget Function(Tempat tempat, Staf petugas, Widget? lain)? pita;

  /// Tombol Cetak rekap di Rincian Shift. Isinya dari `RekapShift.baris`
  /// sesuai lebar kertasnya. Kalau gagal, lempar kesalahannya.
  final Future<void> Function(BuildContext context, RekapShift rekap)?
  cetakRekap;
}

final penyediaSambunganShift = Provider<SambunganShift>(
  (ref) => SambunganShift(
    pita: (tempat, petugas, lain) =>
        PitaShift(tempat: tempat, petugas: petugas, lain: lain),
    cetakRekap: (context, rekap) => cetakLembar(context, 'Rekap', rekap.baris),
  ),
);

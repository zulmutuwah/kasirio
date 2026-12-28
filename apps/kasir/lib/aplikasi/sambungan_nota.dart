import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/simpanan/pembaca_nota.dart';
import '../data/simpanan/simpanan_keranjang.dart';
import '../fitur/kasir/kendali_keranjang.dart';
import '../fitur/nota/isian_batal.dart';
import '../fitur/nota/layar_retur.dart';
import '../fitur/struk/layar_rincian_nota.dart';

/// Yang menghubungkan nota, struk, dan keranjang.
class SambunganNota {
  const SambunganNota({
    this.buka = bukaRincianNota,
    this.batalkan,
    this.retur,
    this.tukar,
  });

  /// Membuka Rincian Nota.
  final Future<void> Function(BuildContext context, String notaId) buka;

  /// Tombol di Rincian Nota. Yang kosong tidak tampil.
  final Future<void> Function(BuildContext context, NotaLengkap nota)? batalkan;
  final Future<void> Function(BuildContext context, NotaLengkap nota)? retur;

  /// Melanjutkan retur dengan nota baru. Kosong berarti tombol Tukar barang
  /// tidak tampil.
  final LanjutTukar? tukar;
}

/// Jalan dari retur ke keranjang.
class LanjutTukar {
  const LanjutTukar({required this.keranjangKosong, required this.mulai});

  /// Diperiksa sebelum returnya disimpan.
  final Future<bool> Function() keranjangKosong;

  /// Membuka Transaksi Kasir dengan keranjang untuk barang penggantinya.
  final void Function(TukarBarang tukar) mulai;
}

final penyediaSambunganNota = Provider<SambunganNota>(
  (ref) => SambunganNota(
    batalkan: bukaBatalNota,
    retur: bukaRetur,
    tukar: LanjutTukar(
      keranjangKosong: () async =>
          (await ref.read(penyediaKeranjang.future)).isi.lepas,
      mulai: (tukar) {
        ref.read(penyediaKeranjang.notifier).mulaiTukar(tukar);
        ref.read(penyediaKeKasir.notifier).minta();
      },
    ),
  ),
);

/// Bertambah setiap kali halaman lain meminta Transaksi Kasir dibuka.
final penyediaKeKasir = NotifierProvider<KeKasir, int>(KeKasir.new);

class KeKasir extends Notifier<int> {
  @override
  int build() => 0;

  void minta() => state++;
}

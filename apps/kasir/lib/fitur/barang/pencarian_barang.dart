import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_barang.dart';
import '../../data/simpanan/daftar_barang.dart';
import '../../data/simpanan/simpanan_barang.dart';

/// Yang sama di Barang dan Jasa dan Manajemen Stok: mencari, menyaring, dan
/// memuat sambungan daftarnya.
mixin PencarianBarang<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  static const _sekaliMuat = 60;

  String teks = '';
  String? kategoriId;
  SaringStok saring = SaringStok.semua;
  UrutBarang urut = UrutBarang.abjad;
  int _paling = _sekaliMuat;

  /// Hasil terakhir, tetap tampil selama hasil barunya dibaca.
  List<BarangStok>? _lama;

  bool get hanyaBerstok;

  bool get disaring =>
      teks.trim().isNotEmpty ||
      kategoriId != null ||
      saring != SaringStok.semua;

  PermintaanBarang get _minta => (
    teks: teks.trim(),
    kategoriId: kategoriId,
    saring: saring,
    urut: urut,
    hanyaBerstok: hanyaBerstok,
    paling: _paling,
  );

  /// Dipanggil sekali di `build`.
  AsyncValue<List<BarangStok>> pantauBarang() {
    final data = ref.watch(penyediaBarang(_minta));
    if (data.value case final baru?) {
      _lama = baru;
    } else if (_lama case final lama? when !data.hasError) {
      return AsyncData(lama);
    }
    return data;
  }

  void ubahPencarian(VoidCallback ubah) => setState(() {
    ubah();
    _paling = _sekaliMuat;
  });

  void muatLagi() {
    if ((_lama?.length ?? 0) < _paling) return;
    setState(() => _paling += _sekaliMuat);
  }

  void cobaLagi() => ref.invalidate(penyediaBarang(_minta));
}

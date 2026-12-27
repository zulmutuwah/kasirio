import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../aplikasi/penyedia_pesanan.dart';
import '../../../data/data_kasirio.dart' show Staf;
import '../../../data/simpanan/umum.dart';
import '../../../tampilan/tampilan.dart';
import 'layar_pesanan.dart';

/// Pembuka Pesanan Tertahan di kanan atas Transaksi Kasir, dengan banyaknya
/// pesanan yang belum dibayar.
class TombolPesanan extends ConsumerWidget {
  const TombolPesanan({
    super.key,
    required this.tempat,
    required this.petugas,
    required this.dibuka,
  });

  final Tempat tempat;
  final Staf petugas;

  /// Pesanannya sudah ada di keranjang. Di HP tombol ini hilang begitu
  /// keranjangnya tampil, jadi lanjutannya dikerjakan layar yang memasangnya.
  final ValueChanged<PesananDibuka> dibuka;

  Future<void> _buka(BuildContext context) async {
    final hasil = await Navigator.of(context).push(
      MaterialPageRoute<PesananDibuka>(
        builder: (_) => LayarPesanan(tempat: tempat, petugas: petugas),
      ),
    );
    if (hasil != null && context.mounted) dibuka(hasil);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final banyak = ref.watch(penyediaBanyakPesanan).value ?? 0;
    return IconButton(
      onPressed: () => _buka(context),
      tooltip: banyak == 0 ? 'Pesanan tertahan' : 'Pesanan tertahan, $banyak',
      icon: Badge(
        isLabelVisible: banyak > 0,
        backgroundColor: Warna.peringatanLatar,
        textColor: Warna.peringatanTeks,
        textStyle: Huruf.label.copyWith(fontSize: 12, height: 1.2),
        largeSize: 18,
        offset: const Offset(10, -8),
        label: ExcludeSemantics(
          child: Text(
            banyak > 99 ? '99+' : '$banyak',
            textScaler: TextScaler.noScaling,
          ),
        ),
        child: const Icon(Icons.receipt_long_outlined),
      ),
    );
  }
}

import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../../data/simpanan/simpanan_keranjang.dart';
import '../../../tampilan/tampilan.dart';

/// Bagian total yang tidak nol. Kalau tidak ada, cukup totalnya di bawah.
class RincianTotal extends StatelessWidget {
  const RincianTotal(this.isi, {super.key, required this.total});

  final IsiKeranjang isi;
  final TotalNota total;

  @override
  Widget build(BuildContext context) {
    final k = isi.keranjang;
    final rincian = [
      if (total.diskon > 0)
        (
          [
            'Diskon',
            ?k.namaDiskon,
            if (k.diskonPersen != null) tulisPersen(k.diskonPersen!),
          ].join(' '),
          -total.diskon,
        ),
      if (total.layanan > 0)
        ('Layanan ${tulisPersen(k.layananPersen)}', total.layanan),
      if (total.pajak > 0)
        (
          '${k.namaPajak ?? 'Pajak'} ${tulisPersen(k.pajakPersen)}',
          total.pajak,
        ),
      for (final b in isi.biaya) (b.nama, b.jumlah),
      if (total.pembulatan > 0) ('Pembulatan', total.pembulatan),
    ];
    if (rincian.isEmpty) return const SizedBox();
    return Column(
      spacing: 4,
      children: [
        for (final (nama, jumlah) in [('Subtotal', total.subtotal), ...rincian])
          BarisUang(nama, tulisRupiah(jumlah)),
      ],
    );
  }
}

/// Nama di kiri dan jumlah uangnya di kanan.
class BarisUang extends StatelessWidget {
  const BarisUang(this.nama, this.jumlah, {super.key});

  final String nama;
  final String jumlah;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Expanded(child: Text(nama, style: Huruf.isi)),
        Text(jumlah, style: Huruf.baris),
      ],
    ),
  );
}

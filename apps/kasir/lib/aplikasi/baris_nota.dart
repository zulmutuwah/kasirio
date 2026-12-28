import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../data/simpanan/daftar_nota.dart';
import '../data/simpanan/pembaca_nota.dart';
import '../tampilan/tampilan.dart';
import 'sebutan_nota.dart';

/// Satu nota di Daftar Nota dan laporan.
class BarisNota extends StatelessWidget {
  const BarisNota(this.n, {super.key, required this.ditekan});

  final RingkasNota n;
  final VoidCallback ditekan;

  @override
  Widget build(BuildContext context) {
    final total = n.total;
    return Baris(
      [sebutanNota(n.jenis, n.nomorUrut), ?n.pelanggan].join(', '),
      keterangan: [
        if (n.barang case final nama?)
          n.banyakBarang == 1
              ? nama
              : '$nama dan ${n.banyakBarang - 1} barang lain',
        [tulisWaktu(n.waktu), ?n.caraBayar, n.kasir].join(', '),
      ].join('\n'),
      akhir: total == null && n.status == StatusNota.selesai
          ? null
          : ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 4,
                children: [
                  if (total != null)
                    Text(
                      tulisRupiah(total),
                      textAlign: TextAlign.end,
                      style: Huruf.label,
                    ),
                  if (n.status != StatusNota.selesai)
                    Lencana(
                      n.status.nama,
                      bahaya: n.status == StatusNota.dibatalkan,
                    ),
                ],
              ),
            ),
      ditekan: ditekan,
    );
  }
}

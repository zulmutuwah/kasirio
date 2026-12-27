import 'package:material_ui/material_ui.dart';

import '../../data/data_kasirio.dart';
import '../../data/simpanan/rincian_shift.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'layar_rincian_shift.dart';
import 'umum.dart';

/// Satu shift yang sudah ditutup, di riwayat dan laporan.
class BarisShift extends StatelessWidget {
  const BarisShift(
    this.r, {
    super.key,
    required this.tempat,
    required this.petugas,
  });

  final RingkasShift r;
  final Tempat tempat;
  final Staf petugas;

  @override
  Widget build(BuildContext context) {
    final selisih = r.shift.selisih!;
    return Baris(
      '${r.kasir}, ${r.laci}',
      keterangan: tulisRentang(r.shift.dibukaPada, r.shift.ditutupPada!),
      akhir: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.32,
        ),
        child: Text(
          tulisSelisih(selisih),
          textAlign: TextAlign.end,
          style: Huruf.label.copyWith(color: warnaSelisih(selisih)),
        ),
      ),
      ditekan: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => LayarRincianShift(
            tempat: tempat,
            petugas: petugas,
            shiftId: r.shift.id,
          ),
        ),
      ),
    );
  }
}

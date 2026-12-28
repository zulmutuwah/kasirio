import 'package:material_ui/material_ui.dart';

import 'pesan.dart';
import 'tema.dart';
import 'tombol.dart';

/// Pengingat di atas layar kasir: satu kalimat, satu tindakan, dan tombol
/// tutup. Tidak pernah menghalangi jualan.
class PitaPengingat extends StatelessWidget {
  const PitaPengingat(
    this.teks, {
    super.key,
    this.jenis = JenisPesan.peringatan,
    required this.tindakan,
    required this.ditekan,
    required this.tutup,
  });

  final String teks;
  final JenisPesan jenis;
  final String tindakan;
  final VoidCallback ditekan;
  final VoidCallback tutup;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: ColoredBox(
      color: jenis.latar,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
        child: Row(
          spacing: 8,
          children: [
            Expanded(
              child: Text(teks, style: Huruf.label.copyWith(color: jenis.teks)),
            ),
            Tombol(
              tindakan,
              jenis: JenisTombol.garis,
              penuh: false,
              ditekan: ditekan,
            ),
            IconButton(
              onPressed: tutup,
              tooltip: 'Ingatkan nanti',
              icon: Icon(Icons.close, size: 20, color: jenis.teks),
            ),
          ],
        ),
      ),
    ),
  );
}

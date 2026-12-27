import 'package:material_ui/material_ui.dart';

import 'tema.dart';
import 'warna.dart';

/// Baris pengaturan yang dinyalakan atau dimatikan.
class BarisSaklar extends StatelessWidget {
  const BarisSaklar(
    this.judul, {
    super.key,
    this.keterangan,
    required this.nyala,
    required this.diubah,
  });

  final String judul;
  final String? keterangan;
  final bool nyala;

  /// Kosong berarti sedang tidak bisa diubah.
  final ValueChanged<bool>? diubah;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: diubah == null ? null : () => diubah!(!nyala),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(judul, style: Huruf.baris),
                    if (keterangan != null)
                      Text(keterangan!, style: Huruf.keterangan),
                  ],
                ),
              ),
              Switch(
                value: nyala,
                onChanged: diubah,
                activeTrackColor: Warna.utama,
                inactiveTrackColor: Warna.mati,
                inactiveThumbColor: Warna.teksKedua,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

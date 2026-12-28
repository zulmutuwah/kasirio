import 'package:material_ui/material_ui.dart';

import 'penyaring_angka.dart';
import 'tema.dart';
import 'warna.dart';

/// Papan angka untuk isian uang, supaya papan ketik perangkat tidak menutupi
/// layar. Yang sedang dipilih di [pengendali] diganti, selain itu angkanya
/// ditambahkan di belakang.
class PapanAngka extends StatelessWidget {
  const PapanAngka({
    super.key,
    required this.pengendali,
    required this.berubah,
  });

  final TextEditingController pengendali;
  final VoidCallback berubah;

  void _ganti(String Function(String isi) ganti) {
    final lama = pengendali.value;
    final dipilih = lama.selection.isValid && !lama.selection.isCollapsed;
    pengendali.value = const PenyaringRupiah().formatEditUpdate(
      lama,
      TextEditingValue(text: ganti(dipilih ? '' : lama.text)),
    );
    berubah();
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: 8,
    children: [
      for (final deret in const [
        ['1', '2', '3'],
        ['4', '5', '6'],
        ['7', '8', '9'],
        ['000', '0'],
      ])
        Row(
          spacing: 8,
          children: [
            for (final angka in deret)
              Expanded(
                child: TombolAngka(
                  tinggi: 48,
                  ditekan: () => _ganti((isi) => '$isi$angka'),
                  child: Text(angka, style: Huruf.tombolPin),
                ),
              ),
            if (deret.length == 2)
              Expanded(
                child: TombolAngka(
                  tinggi: 48,
                  ditekan: () => _ganti(
                    (isi) =>
                        isi.isEmpty ? '' : isi.substring(0, isi.length - 1),
                  ),
                  child: Text('Hapus', style: Huruf.label),
                ),
              ),
          ],
        ),
    ],
  );
}

/// Satu tombol di papan angka.
class TombolAngka extends StatelessWidget {
  const TombolAngka({
    super.key,
    required this.ditekan,
    required this.child,
    this.tinggi = 56,
  });

  final VoidCallback? ditekan;
  final Widget child;
  final double tinggi;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: ditekan != null,
      child: Material(
        color: ditekan == null ? Warna.latar : Warna.permukaan,
        shape: const RoundedRectangleBorder(
          borderRadius: sudutTombol,
          side: BorderSide(color: Warna.garisKontrol),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: ditekan,
          highlightColor: Warna.sekunder,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: tinggi),
            child: Center(
              heightFactor: 1,
              child: Opacity(opacity: ditekan == null ? 0.5 : 1, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

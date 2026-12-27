import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../perangkat/esc_pos.dart';
import '../../tampilan/tampilan.dart';

/// Huruf mesin ketik milik perangkat, supaya kolomnya lurus seperti di kertas.
const _gaya = TextStyle(
  fontFamily: 'monospace',
  fontFamilyFallback: ['Consolas', 'Menlo', 'Courier New'],
  fontSize: 13,
  height: 1.35,
  color: Colors.black,
);

TextSpan _isi(List<BarisCetak> baris) => TextSpan(
  style: _gaya,
  children: [
    for (final (i, b) in baris.indexed)
      TextSpan(
        text: '${i == 0 ? '' : '\n'}${b.teks}',
        style: b.tebal ? const TextStyle(fontWeight: FontWeight.w700) : null,
      ),
  ],
);

/// Struk di atas kertas putih. Isinya sama persis dengan yang dicetak.
class LembarStruk extends StatelessWidget {
  const LembarStruk(this.baris, {super.key});

  final List<BarisCetak> baris;

  @override
  Widget build(BuildContext context) => Semantics(
    label: [
      for (final b in baris)
        if (b.teks.trim() case final teks
            when teks.contains(RegExp('[A-Za-z0-9]')))
          teks.replaceAll(RegExp(' +'), ' '),
    ].join('\n'),
    child: ExcludeSemantics(
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
          decoration: BoxDecoration(
            color: Warna.permukaan,
            border: Border.all(color: Warna.garisKontrol),
          ),
          // Struk 80 mm dikecilkan di HP, tidak dilipat, supaya susunannya
          // tetap seperti di kertas.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(
              _isi(baris),
              softWrap: false,
              textScaler: TextScaler.noScaling,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Struk sebagai gambar PNG, untuk dibagikan ke pembeli.
Future<Uint8List> gambarStruk(List<BarisCetak> baris) async {
  const tepi = 20.0;
  const skala = 3.0;
  final teks = TextPainter(text: _isi(baris), textDirection: TextDirection.ltr)
    ..layout();
  final lebar = teks.width + tepi * 2;
  final tinggi = teks.height + tepi * 2;
  final perekam = ui.PictureRecorder();
  final kanvas = Canvas(perekam)
    ..scale(skala)
    ..drawRect(
      Rect.fromLTWH(0, 0, lebar, tinggi),
      Paint()..color = Colors.white,
    );
  teks.paint(kanvas, const Offset(tepi, tepi));
  teks.dispose();
  final lukisan = perekam.endRecording();
  final gambar = await lukisan.toImage(
    (lebar * skala).ceil(),
    (tinggi * skala).ceil(),
  );
  lukisan.dispose();
  try {
    final isi = await gambar.toByteData(format: ui.ImageByteFormat.png);
    return isi!.buffer.asUint8List();
  } finally {
    gambar.dispose();
  }
}

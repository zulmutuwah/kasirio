import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'tema.dart';
import 'warna.dart';

/// Satu batang. Nilainya boleh minus.
typedef Batang = ({String nama, int nilai});

/// Grafik batang untuk satu macam angka. Batangnya bisa ditekan atau disapu
/// untuk melihat angkanya. Kalau belum, yang tampil adalah yang tertinggi.
class GrafikBatang extends StatefulWidget {
  const GrafikBatang({
    super.key,
    required this.nama,
    required this.batang,
    required this.tulis,
  });

  /// Yang digambar, misalnya "Omzet".
  final String nama;
  final List<Batang> batang;
  final String Function(int nilai) tulis;

  @override
  State<GrafikBatang> createState() => _GrafikBatangState();
}

class _GrafikBatangState extends State<GrafikBatang> {
  int? _dipilih;

  @override
  void didUpdateWidget(GrafikBatang lama) {
    super.didUpdateWidget(lama);
    if (lama.batang.length != widget.batang.length ||
        lama.batang.firstOrNull?.nama != widget.batang.firstOrNull?.nama) {
      _dipilih = null;
    }
  }

  void _pilih(double x, double lebar) {
    final i = (x / lebar * widget.batang.length).floor();
    setState(() => _dipilih = i.clamp(0, widget.batang.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final semua = widget.batang;
    if (semua.isEmpty) return const SizedBox.shrink();
    var tertinggi = 0;
    for (var i = 1; i < semua.length; i++) {
      if (semua[i].nilai > semua[tertinggi].nilai) tertinggi = i;
    }
    final i = _dipilih ?? tertinggi;
    String baca(Batang b) => '${b.nama}: ${widget.tulis(b.nilai)}';
    final skala = MediaQuery.textScalerOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Text(
          _dipilih == null ? 'Tertinggi ${baca(semua[i])}' : baca(semua[i]),
          style: Huruf.label,
        ),
        Semantics(
          image: true,
          label:
              'Grafik ${widget.nama}. '
              '${[for (final b in semua)
                if (b.nilai != 0) baca(b)].join(', ')}',
          child: LayoutBuilder(
            builder: (context, batas) => GestureDetector(
              excludeFromSemantics: true,
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _pilih(d.localPosition.dx, batas.maxWidth),
              onHorizontalDragUpdate: (d) =>
                  _pilih(d.localPosition.dx, batas.maxWidth),
              child: CustomPaint(
                size: Size(batas.maxWidth, 140 + skala.scale(18)),
                painter: _Pelukis(semua, i, skala),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Pelukis extends CustomPainter {
  const _Pelukis(this.batang, this.dipilih, this.skala);

  final List<Batang> batang;
  final int dipilih;
  final TextScaler skala;

  static const _celah = 2.0;

  @override
  void paint(Canvas canvas, Size size) {
    final gaya = Huruf.keterangan.copyWith(fontSize: 12);
    final tulisan = [
      for (final b in batang)
        TextPainter(
          text: TextSpan(text: b.nama, style: gaya),
          textDirection: TextDirection.ltr,
          textScaler: skala,
        )..layout(),
    ];
    final tinggi = size.height - skala.scale(18);
    final atas = batang.fold(0, (a, b) => max(a, b.nilai));
    final bawah = batang.fold(0, (a, b) => min(a, b.nilai));
    final skalaNilai = atas == bawah ? 0.0 : tinggi / (atas - bawah);
    final nol = atas == bawah ? tinggi : atas * skalaNilai;
    final kolom = size.width / batang.length;
    final lebar = min(28.0, max(1.0, kolom - _celah));

    for (final (i, b) in batang.indexed) {
      if (b.nilai == 0) continue;
      // Yang kecil tetap terlihat.
      final panjang = max(2.0, b.nilai.abs() * skalaNilai);
      final kiri = kolom * i + (kolom - lebar) / 2;
      final sudut = Radius.circular(min(4, lebar / 2));
      final kotak = b.nilai > 0
          ? RRect.fromLTRBAndCorners(
              kiri,
              nol - panjang,
              kiri + lebar,
              nol,
              topLeft: sudut,
              topRight: sudut,
            )
          : RRect.fromLTRBAndCorners(
              kiri,
              nol,
              kiri + lebar,
              nol + panjang,
              bottomLeft: sudut,
              bottomRight: sudut,
            );
      canvas.drawRRect(
        kotak,
        Paint()..color = i == dipilih ? Warna.utama : Warna.fokus,
      );
    }
    canvas.drawLine(
      Offset(0, nol),
      Offset(size.width, nol),
      Paint()
        ..color = Warna.garisKontrol
        ..strokeWidth = 1,
    );

    // Tulisan secukupnya, supaya tidak bertumpuk.
    final terlebar = tulisan.fold(0.0, (a, t) => max(a, t.width)) + 8;
    final setiap = max(1, (terlebar / kolom).ceil());
    for (var i = 0; i < batang.length; i += setiap) {
      final t = tulisan[i];
      final x = max(
        0.0,
        min(kolom * (i + 0.5) - t.width / 2, size.width - t.width),
      );
      t.paint(canvas, Offset(x, tinggi + 4));
    }
    for (final t in tulisan) {
      t.dispose();
    }
  }

  @override
  bool shouldRepaint(_Pelukis lama) =>
      lama.batang != batang || lama.dipilih != dipilih || lama.skala != skala;
}

import 'package:material_ui/material_ui.dart';

import 'tema.dart';
import 'warna.dart';

enum JenisTombol {
  /// Tindakan utama. Paling banyak satu di setiap layar.
  utama,
  sekunder,
  garis,
  bahaya,

  /// Tindakan kecil tanpa latar, misalnya "Lupa PIN".
  tautan,
}

class Tombol extends StatelessWidget {
  const Tombol(
    this.teks, {
    super.key,
    required this.ditekan,
    this.jenis = JenisTombol.utama,
    this.penuh = true,
  });

  final String teks;

  /// Kosong berarti tombol belum bisa ditekan.
  final VoidCallback? ditekan;
  final JenisTombol jenis;

  /// Selebar tempatnya. Kalau tidak, selebar tulisannya.
  final bool penuh;

  @override
  Widget build(BuildContext context) {
    final (latar, latarDitekan, tulisan) = switch (jenis) {
      JenisTombol.utama => (Warna.utama, Warna.utamaDitekan, Colors.white),
      JenisTombol.sekunder => (
        Warna.sekunder,
        Warna.sekunderDitekan,
        Warna.utamaDitekan,
      ),
      JenisTombol.garis => (Warna.permukaan, Warna.garis, Warna.teks),
      JenisTombol.bahaya => (
        Warna.bahayaLatar,
        const Color(0xFFFECACA),
        Warna.bahaya,
      ),
      JenisTombol.tautan => (
        Colors.transparent,
        Warna.sekunder,
        Warna.utamaDitekan,
      ),
    };
    final tautan = jenis == JenisTombol.tautan;

    return TextButton(
      onPressed: ditekan,
      style: ButtonStyle(
        minimumSize: WidgetStatePropertyAll(
          Size(penuh ? double.infinity : 44, tautan ? 44 : 48),
        ),
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: tautan ? 8 : 18, vertical: 8),
        ),
        textStyle: WidgetStatePropertyAll(tautan ? Huruf.label : Huruf.tombol),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled) ? Warna.teksPudar : tulisan,
        ),
        backgroundColor: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.disabled)) {
            return tautan ? Colors.transparent : Warna.mati;
          }
          final aktif =
              s.contains(WidgetState.pressed) ||
              s.contains(WidgetState.hovered);
          return aktif ? latarDitekan : latar;
        }),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        side: WidgetStateProperty.resolveWith((s) {
          if (s.contains(WidgetState.focused)) {
            return const BorderSide(color: Warna.fokus, width: 3);
          }
          return jenis == JenisTombol.garis && !s.contains(WidgetState.disabled)
              ? const BorderSide(color: Warna.garisKontrol)
              : BorderSide.none;
        }),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: sudutTombol),
        ),
      ),
      child: Text(teks, textAlign: TextAlign.center),
    );
  }
}

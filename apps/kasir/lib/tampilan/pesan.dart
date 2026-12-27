import 'package:material_ui/material_ui.dart';

import 'tema.dart';
import 'tombol.dart';
import 'warna.dart';

enum JenisPesan {
  bahaya(Warna.bahayaLatar, Warna.bahayaTeks, Icons.error_outline),
  peringatan(
    Warna.peringatanLatar,
    Warna.peringatanTeks,
    Icons.warning_amber_rounded,
  ),
  berhasil(Warna.berhasilLatar, Warna.berhasilTeks, Icons.check_circle_outline);

  const JenisPesan(this.latar, this.teks, this.ikon);

  final Color latar;
  final Color teks;
  final IconData ikon;
}

/// Pesan di dalam halaman. Isinya memberi tahu langkah berikutnya.
class Pesan extends StatelessWidget {
  const Pesan(
    this.teks, {
    super.key,
    this.jenis = JenisPesan.bahaya,
    this.tindakan,
    this.ditekan,
  }) : assert((tindakan == null) == (ditekan == null));

  final String teks;
  final JenisPesan jenis;
  final String? tindakan;
  final VoidCallback? ditekan;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: jenis.latar,
          borderRadius: sudutTombol,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                Icon(jenis.ikon, size: 20, color: jenis.teks),
                Expanded(
                  child: Text(
                    teks,
                    style: Huruf.label.copyWith(color: jenis.teks),
                  ),
                ),
              ],
            ),
            if (tindakan != null)
              Tombol(
                tindakan!,
                jenis: JenisTombol.garis,
                penuh: false,
                ditekan: ditekan,
              ),
          ],
        ),
      ),
    );
  }
}

/// Kabar singkat di bawah layar, dengan Urungkan kalau bisa dibatalkan.
///
/// Di layar lebar tempatnya di kiri bawah, supaya tidak menutupi tombol Bayar.
void kabari(BuildContext context, String teks, {VoidCallback? urungkan}) {
  final lebar = MediaQuery.sizeOf(context).width;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(teks, style: Huruf.label.copyWith(color: Colors.white)),
        backgroundColor: Warna.navy,
        behavior: SnackBarBehavior.floating,
        margin: layarHp(context)
            ? null
            : EdgeInsets.fromLTRB(16, 0, lebar - 16 - lebarSatuTugas, 16),
        elevation: 0,
        shape: const RoundedRectangleBorder(borderRadius: sudutTombol),
        duration: const Duration(seconds: 5),
        persist: false,
        action: urungkan == null
            ? null
            : SnackBarAction(
                label: 'Urungkan',
                textColor: Warna.sekunderDitekan,
                onPressed: urungkan,
              ),
      ),
    );
}

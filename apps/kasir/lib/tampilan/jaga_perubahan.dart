import 'package:material_ui/material_ui.dart';

import 'dialog.dart';
import 'tema.dart';
import 'tombol.dart';

/// Bertanya dulu kalau halaman ditutup sebelum isiannya disimpan.
class JagaPerubahan extends StatelessWidget {
  const JagaPerubahan({
    super.key,
    required this.berubah,
    required this.menyimpan,
    required this.child,
  });

  final bool berubah;

  /// Selama menyimpan, halamannya tidak bisa ditutup.
  final bool menyimpan;
  final Widget child;

  Future<void> _tanya(BuildContext context) async {
    final buang = await bukaDialog<bool>(
      context,
      judul: 'Perubahan belum disimpan',
      isi: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text('Kalau keluar sekarang, perubahannya hilang.', style: Huruf.isi),
          Tombol('Lanjut mengisi', ditekan: () => Navigator.of(context).pop()),
          Tombol(
            'Buang perubahan',
            jenis: JenisTombol.bahaya,
            ditekan: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (buang == true && context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !berubah && !menyimpan,
    onPopInvokedWithResult: (sudah, _) {
      if (!sudah && !menyimpan) _tanya(context);
    },
    child: child,
  );
}

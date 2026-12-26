import 'package:material_ui/material_ui.dart';

import 'tema.dart';
import 'warna.dart';

/// Membuka dialog: dari bawah di HP, di tengah di layar lebar.
Future<T?> bukaDialog<T>(
  BuildContext context, {
  required String judul,
  required WidgetBuilder isi,
}) {
  if (layarHp(context)) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Warna.permukaan,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: _IsiDialog(judul: judul, isi: isi),
      ),
    );
  }
  return showDialog<T>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Warna.permukaan,
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: lebarSatuTugas),
        child: _IsiDialog(judul: judul, isi: isi),
      ),
    ),
  );
}

class _IsiDialog extends StatelessWidget {
  const _IsiDialog({required this.judul, required this.isi});

  final String judul;
  final WidgetBuilder isi;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(judul, style: Huruf.judulBilah),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                tooltip: 'Tutup',
                icon: const Icon(Icons.close, color: Warna.teksKedua),
              ),
            ],
          ),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Builder(builder: isi),
          ),
        ),
      ],
    );
  }
}

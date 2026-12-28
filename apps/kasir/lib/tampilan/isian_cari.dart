import 'package:material_ui/material_ui.dart';

import 'tema.dart';
import 'warna.dart';

/// Kolom cari di atas daftar, dengan tombol untuk mengosongkannya.
class IsianCari extends StatefulWidget {
  const IsianCari({super.key, required this.petunjuk, required this.berubah});

  /// Yang bisa dicari, misalnya "Cari nama atau kode".
  final String petunjuk;
  final ValueChanged<String> berubah;

  @override
  State<IsianCari> createState() => _IsianCariState();
}

class _IsianCariState extends State<IsianCari> {
  final _pengendali = TextEditingController();

  @override
  void dispose() {
    _pengendali.dispose();
    super.dispose();
  }

  void _berubah(String teks) {
    setState(() {});
    widget.berubah(teks);
  }

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder garis(Color warna, double tebal) => OutlineInputBorder(
      borderRadius: sudutTombol,
      borderSide: BorderSide(color: warna, width: tebal),
    );
    return Semantics(
      label: widget.petunjuk,
      child: TextField(
        controller: _pengendali,
        style: Huruf.isian,
        autocorrect: false,
        textInputAction: TextInputAction.search,
        onChanged: _berubah,
        decoration: InputDecoration(
          hintText: widget.petunjuk,
          hintStyle: Huruf.isian.copyWith(color: Warna.teksPudar),
          filled: true,
          fillColor: Warna.permukaan,
          constraints: const BoxConstraints(minHeight: 48),
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
          enabledBorder: garis(Warna.garisIsian, 1),
          focusedBorder: garis(Warna.utama, 2),
          prefixIcon: const Icon(Icons.search, color: Warna.teksKedua),
          suffixIcon: _pengendali.text.isEmpty
              ? null
              : IconButton(
                  onPressed: () {
                    _pengendali.clear();
                    _berubah('');
                  },
                  tooltip: 'Hapus pencarian',
                  icon: const Icon(Icons.close, color: Warna.teksKedua),
                ),
        ),
      ),
    );
  }
}

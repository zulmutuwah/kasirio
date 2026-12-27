import 'package:material_ui/material_ui.dart';

import 'tema.dart';
import 'warna.dart';

/// Pilih satu dari beberapa, misalnya jenis usaha atau kategori.
class Pilihan<T> extends StatelessWidget {
  const Pilihan({
    super.key,
    required this.daftar,
    required this.terpilih,
    required this.dipilih,
    this.sebaris = false,
  });

  final Map<T, String> daftar;
  final T? terpilih;
  final ValueChanged<T> dipilih;

  /// Satu baris yang bisa digeser di HP, untuk saringan yang daftarnya bisa
  /// panjang.
  final bool sebaris;

  @override
  Widget build(BuildContext context) {
    final butir = [
      for (final MapEntry(key: nilai, value: teks) in daftar.entries)
        _Butir(
          teks: teks,
          aktif: nilai == terpilih,
          ditekan: () => dipilih(nilai),
        ),
    ];
    if (sebaris && layarHp(context)) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(spacing: 8, children: butir),
      );
    }
    return Wrap(spacing: 8, runSpacing: 8, children: butir);
  }
}

class _Butir extends StatelessWidget {
  const _Butir({
    required this.teks,
    required this.aktif,
    required this.ditekan,
  });

  final String teks;
  final bool aktif;
  final VoidCallback ditekan;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: aktif,
      child: Material(
        color: aktif ? Warna.navy : Warna.permukaan,
        shape: RoundedRectangleBorder(
          borderRadius: sudutTombol,
          side: BorderSide(color: aktif ? Warna.navy : Warna.garisKontrol),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: ditekan,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  teks,
                  style: Huruf.label.copyWith(
                    color: aktif ? Colors.white : Warna.teks,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

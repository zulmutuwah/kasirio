import 'package:material_ui/material_ui.dart';

import 'tema.dart';
import 'warna.dart';

/// Pilih satu dari daftar yang terbuka di bawah isiannya. Dipakai kalau
/// pilihannya lebih dari 4. Yang sedikit memakai `Pilihan`.
class IsianDropdown<T> extends StatefulWidget {
  const IsianDropdown({
    super.key,
    required this.label,
    required this.contoh,
    required this.daftar,
    required this.terpilih,
    required this.dipilih,
  });

  final String label;

  /// Tulisan saat belum ada yang dipilih.
  final String contoh;

  /// Kunci kosong berarti pilihan untuk melewati, misalnya "Lewati dulu".
  final Map<T, String> daftar;
  final T? terpilih;
  final ValueChanged<T> dipilih;

  @override
  State<IsianDropdown<T>> createState() => _IsianDropdownState<T>();
}

class _IsianDropdownState<T> extends State<IsianDropdown<T>> {
  final _kunciDaftar = GlobalKey();
  bool _terbuka = false;

  void _bukaTutup() {
    setState(() => _terbuka = !_terbuka);
    if (!_terbuka) return;
    // Papan ketik ditutup, supaya tidak menutupi daftarnya.
    FocusManager.instance.primaryFocus?.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final daftar = _kunciDaftar.currentContext;
      if (daftar == null) return;
      Scrollable.ensureVisible(
        daftar,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: const Duration(milliseconds: 150),
      );
    });
  }

  void _pilih(T nilai) {
    setState(() => _terbuka = false);
    widget.dipilih(nilai);
  }

  @override
  Widget build(BuildContext context) {
    final terpilih = widget.terpilih;
    final teks = terpilih == null ? null : widget.daftar[terpilih];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(child: Text(widget.label, style: Huruf.label)),
        const SizedBox(height: 6),
        Semantics(
          button: true,
          expanded: _terbuka,
          label: '${widget.label}, ${teks ?? 'belum dipilih'}',
          excludeSemantics: true,
          onTap: _bukaTutup,
          child: Material(
            color: Warna.permukaan,
            shape: RoundedRectangleBorder(
              borderRadius: sudutTombol,
              side: BorderSide(
                color: _terbuka ? Warna.utama : Warna.garisIsian,
                width: _terbuka ? 2 : 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _bukaTutup,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          teks ?? widget.contoh,
                          style: Huruf.isian.copyWith(
                            color: teks == null ? Warna.teksPudar : null,
                          ),
                        ),
                      ),
                      Icon(
                        _terbuka ? Icons.expand_less : Icons.expand_more,
                        color: Warna.teksKedua,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_terbuka)
          Padding(
            key: _kunciDaftar,
            padding: const EdgeInsets.only(top: 6),
            child: Material(
              color: Warna.permukaan,
              shape: const RoundedRectangleBorder(
                borderRadius: sudutTombol,
                side: BorderSide(color: Warna.garisKontrol),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final MapEntry(key: nilai, value: nama)
                      in widget.daftar.entries)
                    _Butir(
                      nama,
                      aktif: nilai != null && nilai == terpilih,
                      ditekan: () => _pilih(nilai),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Butir extends StatelessWidget {
  const _Butir(this.nama, {required this.aktif, required this.ditekan});

  final String nama;
  final bool aktif;
  final VoidCallback ditekan;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: aktif,
        child: InkWell(
          onTap: ditekan,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            color: aktif ? Warna.sekunder : null,
            child: Row(
              children: [
                Expanded(
                  child: Text(nama, style: aktif ? Huruf.baris : Huruf.isian),
                ),
                if (aktif)
                  const Icon(Icons.check, size: 20, color: Warna.utamaDitekan),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

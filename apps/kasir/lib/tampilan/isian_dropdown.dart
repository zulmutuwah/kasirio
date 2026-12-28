import 'package:material_ui/material_ui.dart';

import 'isian_cari.dart';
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
    this.salah,
    this.tambah,
  });

  final String label;

  /// Tulisan saat belum ada yang dipilih.
  final String contoh;

  /// Kunci kosong berarti pilihan untuk melewati, misalnya "Lewati dulu".
  final Map<T, String> daftar;
  final T? terpilih;
  final ValueChanged<T> dipilih;
  final String? salah;

  /// Tulisan dan tindakan di bawah daftarnya, misalnya "Kategori baru".
  final (String, VoidCallback)? tambah;

  @override
  State<IsianDropdown<T>> createState() => _IsianDropdownState<T>();
}

class _IsianDropdownState<T> extends State<IsianDropdown<T>> {
  final _kunciDaftar = GlobalKey();
  bool _terbuka = false;
  String _cari = '';

  /// Menurut docs/DESAIN.md, lebih dari 8 pilihan diberi kolom cari.
  bool get _panjang => widget.daftar.length > 8;

  void _bukaTutup() {
    setState(() {
      _terbuka = !_terbuka;
      _cari = '';
    });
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
                color: _terbuka
                    ? Warna.utama
                    : widget.salah != null
                    ? Warna.bahaya
                    : Warna.garisIsian,
                width: _terbuka || widget.salah != null ? 2 : 1,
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
                  if (_panjang)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: IsianCari(
                        petunjuk: 'Cari',
                        berubah: (teks) => setState(() => _cari = teks),
                      ),
                    ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: _panjang ? 280 : double.infinity,
                    ),
                    child: SingleChildScrollView(
                      primary: false,
                      physics: _panjang
                          ? null
                          : const NeverScrollableScrollPhysics(),
                      child: _butir(terpilih),
                    ),
                  ),
                  if (widget.tambah case (final teks, final tindakan)) ...[
                    const Divider(),
                    _Butir(
                      teks,
                      aktif: false,
                      ikon: Icons.add,
                      ditekan: () {
                        setState(() => _terbuka = false);
                        tindakan();
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        if (widget.salah case final salah?) ...[
          const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            child: Text(
              salah,
              style: Huruf.label.copyWith(fontSize: 13, color: Warna.bahaya),
            ),
          ),
        ],
      ],
    );
  }

  Widget _butir(T? terpilih) {
    final cari = _cari.trim().toLowerCase();
    final cocok = [
      for (final e in widget.daftar.entries)
        if (cari.isEmpty || e.value.toLowerCase().contains(cari)) e,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cocok.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
            child: Text('Tidak ada yang cocok.', style: Huruf.keterangan),
          ),
        for (final MapEntry(key: nilai, value: nama) in cocok)
          _Butir(
            nama,
            aktif: nilai != null && nilai == terpilih,
            ditekan: () => _pilih(nilai),
          ),
      ],
    );
  }
}

class _Butir extends StatelessWidget {
  const _Butir(
    this.nama, {
    required this.aktif,
    required this.ditekan,
    this.ikon,
  });

  final String nama;
  final bool aktif;
  final VoidCallback ditekan;
  final IconData? ikon;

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
                if (ikon != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Icon(ikon, size: 20, color: Warna.utamaDitekan),
                  ),
                Expanded(
                  child: Text(
                    nama,
                    style: ikon != null
                        ? Huruf.baris.copyWith(color: Warna.utamaDitekan)
                        : aktif
                        ? Huruf.baris
                        : Huruf.isian,
                  ),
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

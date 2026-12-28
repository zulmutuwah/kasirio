import 'package:material_ui/material_ui.dart';

import 'tema.dart';
import 'warna.dart';

/// Kotak putih berisi beberapa [Baris], dengan judul kalau perlu.
class Kartu extends StatelessWidget {
  const Kartu({super.key, this.judul, required this.isi});

  final String? judul;
  final List<Widget> isi;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Warna.permukaan,
      shape: const RoundedRectangleBorder(
        borderRadius: sudutKartu,
        side: BorderSide(color: Warna.garis),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (judul != null) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Semantics(
                header: true,
                child: Text(judul!, style: Huruf.judulKartu),
              ),
            ),
            const Divider(),
          ],
          for (final (i, w) in isi.indexed) ...[if (i > 0) const Divider(), w],
        ],
      ),
    );
  }
}

/// Satu baris di daftar. Punya panah kalau [ditekan] diisi.
class Baris extends StatelessWidget {
  const Baris(
    this.judul, {
    super.key,
    this.keterangan,
    this.awal,
    this.akhir,
    this.terpilih = false,
    this.panah = true,
    this.ditekan,
  });

  final String judul;
  final String? keterangan;
  final Widget? awal;
  final Widget? akhir;

  /// Pilihan yang sedang aktif di daftar.
  final bool terpilih;

  /// Dimatikan untuk pilihan bercentang yang tidak membuka halaman lain.
  final bool panah;
  final VoidCallback? ditekan;

  @override
  Widget build(BuildContext context) {
    final isi = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          spacing: 12,
          children: [
            ?awal,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(judul, style: Huruf.baris),
                  if (keterangan != null)
                    Text(keterangan!, style: Huruf.keterangan),
                ],
              ),
            ),
            ?akhir,
            if (ditekan != null && panah)
              const Icon(Icons.chevron_right, size: 22, color: Warna.teksPudar),
          ],
        ),
      ),
    );
    if (ditekan == null) return MergeSemantics(child: isi);
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: terpilih ? true : null,
        child: InkWell(
          onTap: ditekan,
          child: terpilih ? ColoredBox(color: Warna.sekunder, child: isi) : isi,
        ),
      ),
    );
  }
}

/// Huruf awal nama, pengganti foto.
class Inisial extends StatelessWidget {
  const Inisial(this.nama, {super.key});

  final String nama;

  static String huruf(String nama) {
    final kata = nama.trim().split(RegExp(r'\s+')).where((k) => k.isNotEmpty);
    if (kata.isEmpty) return '?';
    return kata.take(2).map((k) => k.characters.first.toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: Warna.mati,
          borderRadius: sudutTombol,
        ),
        child: Text(
          huruf(nama),
          textScaler: TextScaler.noScaling,
          style: Huruf.label.copyWith(fontSize: 13, color: Warna.teksKedua),
        ),
      ),
    );
  }
}

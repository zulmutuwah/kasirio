import 'package:material_ui/material_ui.dart';

import 'tema.dart';
import 'warna.dart';

/// Satu angka penting beserta namanya.
class Angka {
  const Angka(this.nama, this.nilai, {this.keterangan, this.warna});

  final String nama;
  final String nilai;
  final String? keterangan;
  final Color? warna;
}

/// Beberapa [Angka] dalam kotak yang sama lebar: dua di HP, sampai empat di
/// layar lebar.
class KotakAngka extends StatelessWidget {
  const KotakAngka(this.angka, {super.key});

  final List<Angka> angka;

  @override
  Widget build(BuildContext context) {
    final lebar = layarHp(context) ? 2 : 4;
    final kolom = angka.length < lebar ? angka.length : lebar;
    return Column(
      spacing: 10,
      children: [
        for (var i = 0; i < angka.length; i += kolom)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                for (var j = i; j < i + kolom; j++)
                  Expanded(
                    child: j < angka.length
                        ? _Kotak(angka[j])
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Kotak extends StatelessWidget {
  const _Kotak(this.angka);

  final Angka angka;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Warna.permukaan,
        borderRadius: sudutKartu,
        border: Border.all(color: Warna.garis),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(angka.nama, style: Huruf.keterangan),
          Text(
            angka.nilai,
            style: Huruf.judulBilah.copyWith(color: angka.warna, height: 1.4),
          ),
          if (angka.keterangan case final teks?)
            Text(teks, style: Huruf.keterangan),
        ],
      ),
    ),
  );
}

/// Nama di kiri dan isinya di kanan, untuk rincian.
class BarisNilai extends StatelessWidget {
  const BarisNilai(this.nama, this.nilai, {super.key});

  final String nama;
  final String nilai;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Expanded(
            child: Text(
              nama,
              style: Huruf.label.copyWith(
                fontWeight: FontWeight.w400,
                fontVariations: const [FontVariation.weight(400)],
                color: Warna.teksKedua,
              ),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.5,
            ),
            child: Text(nilai, textAlign: TextAlign.end, style: Huruf.label),
          ),
        ],
      ),
    ),
  );
}

/// Status pendek di samping nama, misalnya "Habis".
class Lencana extends StatelessWidget {
  const Lencana(this.teks, {super.key, this.bahaya = false});

  final String teks;
  final bool bahaya;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: bahaya ? Warna.bahayaLatar : Warna.peringatanLatar,
      borderRadius: const BorderRadius.all(Radius.circular(6)),
    ),
    child: Text(
      teks,
      style: Huruf.label.copyWith(
        fontSize: 12,
        color: bahaya ? Warna.bahayaTeks : Warna.peringatanTeks,
      ),
    ),
  );
}

/// Ukuran file atau penyimpanan, misalnya "240 MB" dan "1,5 GB".
String tulisUkuran(int byte) {
  const kb = 1024;
  const mb = kb * 1024;
  const gb = mb * 1024;
  String satuan(int isi, String nama) {
    // Dibulatkan ke bawah, supaya sisa ruang tidak terlihat lebih banyak.
    final persepuluh = byte * 10 ~/ isi;
    final utuh = persepuluh ~/ 10;
    final koma = persepuluh % 10;
    return utuh >= 10 || koma == 0 ? '$utuh $nama' : '$utuh,$koma $nama';
  }

  if (byte >= gb) return satuan(gb, 'GB');
  if (byte >= mb) return satuan(mb, 'MB');
  return satuan(kb, 'KB');
}

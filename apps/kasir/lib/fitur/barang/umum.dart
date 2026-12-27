import 'package:inti_dart/inti_dart.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/data_kasirio.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';

/// Misalnya "2,5 Kg".
String tulisStok(int perseribu, String satuan) =>
    '${tulisJumlah(perseribu)} $satuan';

/// Habis didahulukan, karena stok yang habis biasanya juga menipis.
Lencana? lencanaStok(Barang barang, int stok) => !barang.stokDihitung
    ? null
    : stok <= 0
    ? const Lencana('Habis', bahaya: true)
    : stok < (barang.stokMinimum ?? 0)
    ? const Lencana('Menipis')
    : null;

/// Pesan untuk simpanan yang gagal.
String pesanGagal(Exception e) => switch (e) {
  TidakBisaDisimpan(:final pesan) => pesan,
  _ => 'Belum tersimpan. Coba lagi.',
};

/// Satu barang di daftar: harga di Barang dan Jasa, stok di Manajemen Stok.
class BarisBarang extends StatelessWidget {
  const BarisBarang({
    super.key,
    required this.barang,
    required this.stok,
    required this.keterangan,
    required this.utama,
    this.kedua,
    required this.ditekan,
  });

  final Barang barang;
  final int stok;
  final String keterangan;

  /// Angka di kanan, dan tulisan kecil di bawahnya.
  final String utama;
  final String? kedua;
  final VoidCallback ditekan;

  @override
  Widget build(BuildContext context) {
    final lencana = lencanaStok(barang, stok);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: ditekan,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(barang.nama, style: Huruf.baris),
                      Text(keterangan, style: Huruf.keterangan),
                    ],
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.42,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(utama, style: Huruf.baris, textAlign: TextAlign.end),
                      if (kedua != null)
                        Text(
                          kedua!,
                          style: Huruf.keterangan,
                          textAlign: TextAlign.end,
                        ),
                      if (lencana != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: lencana,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tulisan di tempat daftar yang masih kosong, dengan langkah berikutnya.
class DaftarKosong extends StatelessWidget {
  const DaftarKosong(this.judul, this.penjelasan, {super.key});

  final String judul;
  final String penjelasan;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
    child: Column(
      spacing: 6,
      children: [
        Text(judul, style: Huruf.judulKartu, textAlign: TextAlign.center),
        Text(penjelasan, style: Huruf.isi, textAlign: TextAlign.center),
      ],
    ),
  );
}

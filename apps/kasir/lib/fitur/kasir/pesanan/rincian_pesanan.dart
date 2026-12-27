import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../../aplikasi/penyedia_kasir.dart';
import '../../../aplikasi/penyedia_pesanan.dart';
import '../../../data/hitungan_keranjang.dart';
import '../../../data/simpanan/simpanan_barang.dart';
import '../../../data/simpanan/simpanan_kasir.dart';
import '../../../data/simpanan/simpanan_keranjang.dart';
import '../../../data/simpanan/simpanan_pesanan.dart';
import '../../../tampilan/tampilan.dart';
import '../bagian/rincian_total.dart';
import '../kendali_keranjang.dart';
import 'umum.dart';

enum PilihanPesanan { buka, pisah, gabung, hapus, pulihkan }

/// Isi dialog satu pesanan. Mengembalikan [PilihanPesanan] yang ditekan.
class RincianPesanan extends ConsumerWidget {
  const RincianPesanan(this.pesanan, {super.key});

  final PesananLengkap pesanan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = pesanan.pesanan;
    final isi = pesanan.isi;
    final pilihan =
        ref.watch(penyediaPilihanKasir).value ?? const PilihanKasir();
    final barang =
        ref
            .watch(
              penyediaBarangPesanan(
                {for (final b in isi.baris) ?b.barangId}.join(' '),
              ),
            )
            .value ??
        const {};
    final keranjang = ref.watch(penyediaKeranjang).value?.isi;
    final total = isi.total(kelipatan: pilihan.pembulatan);
    final diArsip = p.diarsipkanPada != null;
    final sedangDibuka = keranjang?.keranjang.pesananId == p.id;
    final adaIsiLain =
        !diArsip && !sedangDibuka && !(keranjang?.kosong ?? true);

    Widget tombol(
      String teks,
      PilihanPesanan pilih, [
      JenisTombol jenis = JenisTombol.garis,
    ]) => Tombol(
      teks,
      jenis: jenis,
      ditekan: () => Navigator.of(context).pop(pilih),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          [
            if (p.meja != null) 'Meja ${p.meja}',
            if (pesanan.pelanggan case final nama?) 'Pelanggan $nama',
            'Ditahan ${tulisWaktu(p.dibuatPada)} oleh ${pesanan.pembuat}',
            if (p.catatan != null) 'Catatan: ${p.catatan}',
          ].join('\n'),
          style: Huruf.isi,
        ),
        for (final teks in peringatanPesanan(isi, barang, pilihan))
          Pesan(teks, jenis: JenisPesan.peringatan),
        Kartu(
          isi: [
            for (final b in isi.baris)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: BarisUang(
                  [
                    '${tulisJumlah(b.jumlah)} ${b.satuan ?? 'x'} ${b.nama}',
                    if (b.catatan != null) 'Catatan: ${b.catatan}',
                  ].join('\n'),
                  tulisRupiah(b.hitungan.subtotal),
                ),
              ),
          ],
        ),
        RincianTotal(isi, total: total),
        MergeSemantics(
          child: Row(
            spacing: 12,
            children: [
              Text('Total', style: Huruf.judulKartu),
              Expanded(
                child: Text(
                  tulisRupiah(total.total),
                  textAlign: TextAlign.end,
                  style: Huruf.judulHalaman,
                ),
              ),
            ],
          ),
        ),
        if (diArsip)
          tombol('Pulihkan', PilihanPesanan.pulihkan, JenisTombol.utama)
        else if (sedangDibuka)
          tombol('Kembali ke keranjang', PilihanPesanan.buka, JenisTombol.utama)
        else ...[
          if (adaIsiLain)
            Text(
              'Isi keranjang yang sekarang ikut ditahan saat pesanan ini '
              'dibuka.',
              style: Huruf.keterangan,
            ),
          tombol('Buka pesanan', PilihanPesanan.buka, JenisTombol.utama),
          if (bisaDipisah(isi)) tombol('Pisah nota', PilihanPesanan.pisah),
          tombol('Gabung dengan pesanan lain', PilihanPesanan.gabung),
          tombol('Hapus pesanan', PilihanPesanan.hapus, JenisTombol.bahaya),
        ],
      ],
    );
  }
}

/// Yang berubah sejak pesanannya ditahan. Tidak ada yang menghalangi jualan.
List<String> peringatanPesanan(
  IsiKeranjang isi,
  Map<String, BarangStok> barang,
  PilihanKasir pilihan,
) {
  final kurang = periksaKeranjang(
    isi,
    barang: barang,
    stokModal: const {},
    pilihan: pilihan,
    batasDiskon: null,
  ).stokKurang;
  final berubah = {
    for (final b in isi.baris)
      if (barang[b.barangId] case final asal?
          when asal.barang.hargaJual != b.hargaNormal)
        '${b.nama} (sekarang ${tulisRupiah(asal.barang.hargaJual)})',
  };
  return [
    if (kurang.isNotEmpty)
      'Stok kurang: ${kurang.map((b) => '${b.barang.nama} '
              '(stok ${tulisJumlah(b.stok)} ${b.barang.satuan})').join(', ')}. '
          'Tetap bisa dijual.',
    if (berubah.isNotEmpty)
      'Harga berubah sejak ditahan: ${berubah.join(', ')}. Pesanan ini tetap '
          'memakai harga lama.',
  ];
}

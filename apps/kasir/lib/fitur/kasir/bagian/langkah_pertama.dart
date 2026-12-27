import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../aplikasi/penyedia.dart';
import '../../../aplikasi/penyedia_kasir.dart';
import '../../../aplikasi/sambungan.dart';
import '../../../data/data_kasirio.dart';
import '../../../data/izin.dart';
import '../../../data/simpanan/umum.dart';
import '../../../tampilan/tampilan.dart';

/// Panduan untuk toko baru. Hilang sendiri setelah semua langkahnya selesai,
/// dan langkah yang halamannya belum tersambung tidak tampil.
class LangkahPertama extends ConsumerWidget {
  const LangkahPertama({super.key, required this.petugas, this.jarakBawah = 0});

  final Staf petugas;
  final double jarakBawah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sambungan = ref.watch(penyediaSambunganKasir);
    final toko = ref.watch(penyediaLangkahToko).value;
    final ditutup = ref.watch(penyediaPilihanKasir).value?.panduanDitutup;
    if (toko == null || ditutup != false) return const SizedBox();

    final langkah = [
      if (sambungan.tambahBarang case final buka?
          when petugas.peran.bolehUbahBarang)
        (
          'Tambah barang pertama',
          toko.adaBarang,
          () => unawaited(buka(context)),
        ),
      if (sambungan.bayar != null) ('Coba satu penjualan', toko.adaNota, null),
      if (sambungan.aturPrinter case final buka?
          when petugas.peran.bolehUbahToko)
        (
          'Hubungkan printer struk',
          toko.adaPrinter,
          () => unawaited(buka(context)),
        ),
    ];
    if (langkah.every((l) => l.$2)) return const SizedBox();

    return Padding(
      padding: EdgeInsets.only(bottom: jarakBawah),
      child: Stack(
        children: [
          Kartu(
            judul: 'Langkah pertama',
            isi: [
              for (final (judul, selesai, buka) in langkah)
                Baris(
                  judul,
                  keterangan: selesai ? 'Sudah' : null,
                  awal: Icon(
                    selesai ? Icons.check_circle : Icons.circle_outlined,
                    color: selesai ? Warna.berhasil : Warna.teksPudar,
                  ),
                  ditekan: selesai ? null : buka,
                ),
            ],
          ),
          Positioned(
            top: 0,
            right: 2,
            child: IconButton(
              onPressed: () => unawaited(_tutup(context, ref)),
              tooltip: 'Tutup panduan',
              icon: const Icon(Icons.close, size: 20, color: Warna.teksKedua),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _tutup(BuildContext context, WidgetRef ref) async {
    try {
      await ref
          .read(penyediaSimpananKasir)
          .aturPanduan(
            ref.read(penyediaTempat).requireValue!,
            Pelaku(petugas.id),
            ditutup: true,
          );
    } on Exception {
      if (context.mounted) kabari(context, 'Belum bisa ditutup. Coba lagi.');
    }
  }
}

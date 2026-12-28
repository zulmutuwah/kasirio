import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../perangkat/berkas.dart';
import '../../tampilan/tampilan.dart';

/// Layar pertama di perangkat yang belum punya toko. Tombol akun menyusul
/// bersama servernya di tahap 5.
class LayarPembuka extends ConsumerWidget {
  const LayarPembuka({
    super.key,
    required this.tokoBaru,
    required this.kembalikan,
  });

  final VoidCallback tokoBaru;
  final VoidCallback kembalikan;

  @override
  Widget build(BuildContext context, WidgetRef ref) => LayarSatuTugas(
    isi: [
      Align(
        alignment: Alignment.centerLeft,
        child: ExcludeSemantics(
          child: SvgPicture.asset(
            'assets/logo/ikon-aplikasi.svg',
            width: 64,
            height: 64,
          ),
        ),
      ),
      Semantics(
        header: true,
        child: Text('Selamat datang di Kasirio', style: Huruf.judulHalaman),
      ),
      Text(
        'Kasir untuk toko Anda. Bisa dipakai jualan walaupun tidak ada '
        'internet.',
        style: Huruf.isi,
      ),
      Tombol('Mulai toko baru', ditekan: tokoBaru),
      if (ref.watch(penyediaJendelaBerkas) != null) ...[
        Tombol(
          'Kembalikan dari cadangan',
          jenis: JenisTombol.sekunder,
          ditekan: kembalikan,
        ),
        Text(
          'Pilih ini kalau Anda pindah perangkat dan punya file cadangannya.',
          style: Huruf.keterangan,
        ),
      ],
    ],
  );
}

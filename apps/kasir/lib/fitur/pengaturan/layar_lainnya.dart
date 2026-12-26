import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/versi.dart';
import '../../contoh/halaman_contoh.dart';
import '../../tampilan/tampilan.dart';

/// Versi aplikasi. Hapus data menyusul bersama cadangan, dan keluar bersama
/// akun.
class LayarLainnya extends StatelessWidget {
  const LayarLainnya({super.key});

  @override
  Widget build(BuildContext context) => Halaman(
    judul: 'Lainnya',
    isi: [
      Kartu(
        judul: 'Aplikasi',
        isi: [
          const Baris('Versi aplikasi', keterangan: versiAplikasi),
          Baris(
            'Lisensi',
            keterangan: 'Perangkat lunak yang dipakai Kasirio',
            ditekan: () => showLicensePage(
              context: context,
              applicationName: 'Kasirio',
              applicationVersion: versiAplikasi,
            ),
          ),
          if (kDebugMode)
            Baris(
              'Contoh tampilan',
              keterangan: 'Hanya ada di versi percobaan',
              ditekan: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const HalamanContoh()),
              ),
            ),
        ],
      ),
    ],
  );
}

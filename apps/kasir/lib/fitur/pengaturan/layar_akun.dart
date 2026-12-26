import 'package:material_ui/material_ui.dart';

import '../../tampilan/tampilan.dart';

/// Paket yang dipakai. Tombol akun menyusul di tahap 5.
class LayarAkun extends StatelessWidget {
  const LayarAkun({super.key, this.menu});

  final Widget? menu;

  @override
  Widget build(BuildContext context) => Halaman(
    judul: 'Status Akun',
    menu: menu,
    isi: const [
      Kartu(
        judul: 'Paket',
        isi: [
          Baris('Gratis', keterangan: 'Semua fitur aktif'),
          Baris('Batas barang', keterangan: 'Tidak ada'),
          Baris('Batas nota', keterangan: 'Tidak ada'),
        ],
      ),
      Kartu(
        judul: 'Data toko',
        isi: [
          Baris(
            'Hanya di perangkat ini',
            keterangan:
                'Jangan menghapus aplikasi Kasirio, karena data toko ikut '
                'terhapus.',
          ),
        ],
      ),
    ],
  );
}

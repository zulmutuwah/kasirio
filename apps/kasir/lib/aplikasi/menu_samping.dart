import 'package:material_ui/material_ui.dart';

import '../data/data_kasirio.dart';
import '../data/izin.dart';
import '../tampilan/tampilan.dart';
import 'versi.dart';

/// Halaman yang dibuka dari menu samping. Yang belum jadi tidak didaftarkan.
enum HalamanMenu {
  kasir('Transaksi Kasir', Icons.point_of_sale_outlined),
  pengaturan('Pengaturan', Icons.settings_outlined),
  bantuan('Pusat Bantuan', Icons.help_outline),
  akun('Status Akun', Icons.verified_user_outlined);

  const HalamanMenu(this.judul, this.ikon);

  final String judul;
  final IconData ikon;
}

class MenuSamping extends StatelessWidget {
  const MenuSamping({
    super.key,
    required this.petugas,
    required this.toko,
    required this.aktif,
    required this.dipilih,
    required this.bukaProfil,
  });

  final Staf petugas;
  final String? toko;
  final HalamanMenu aktif;
  final ValueChanged<HalamanMenu> dipilih;
  final VoidCallback bukaProfil;

  @override
  Widget build(BuildContext context) {
    void tutupLalu(VoidCallback tindakan) {
      Scaffold.of(context).closeDrawer();
      tindakan();
    }

    return Drawer(
      width: 300,
      backgroundColor: Warna.permukaan,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              color: Colors.transparent,
              child: Baris(
                petugas.nama,
                keterangan: [petugas.peran.nama, ?toko].join(', '),
                awal: Inisial(petugas.nama),
                ditekan: () => tutupLalu(bukaProfil),
              ),
            ),
            const Divider(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (petugas.peran.bolehJualan)
                      Tombol(
                        HalamanMenu.kasir.judul,
                        ditekan: () =>
                            tutupLalu(() => dipilih(HalamanMenu.kasir)),
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                      child: Semantics(
                        header: true,
                        child: Text(
                          'Akun dan Bantuan',
                          style: Huruf.label.copyWith(
                            fontSize: 13,
                            color: Warna.teksKedua,
                          ),
                        ),
                      ),
                    ),
                    for (final h in HalamanMenu.values)
                      if (h != HalamanMenu.kasir)
                        _Butir(
                          h,
                          aktif: h == aktif,
                          ditekan: () => tutupLalu(() => dipilih(h)),
                        ),
                  ],
                ),
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
              child: Text(
                'Kasirio versi $versiAplikasi',
                style: Huruf.keterangan,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Butir extends StatelessWidget {
  const _Butir(this.halaman, {required this.aktif, required this.ditekan});

  final HalamanMenu halaman;
  final bool aktif;
  final VoidCallback ditekan;

  @override
  Widget build(BuildContext context) {
    final warna = aktif ? Warna.utamaDitekan : Warna.teks;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: aktif,
        child: Material(
          color: aktif ? Warna.sekunder : Colors.transparent,
          borderRadius: sudutTombol,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: ditekan,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  spacing: 12,
                  children: [
                    Icon(halaman.ikon, size: 22, color: warna),
                    Expanded(
                      child: Text(
                        halaman.judul,
                        style: Huruf.baris.copyWith(color: warna),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

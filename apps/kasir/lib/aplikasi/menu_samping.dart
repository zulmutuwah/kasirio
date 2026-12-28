import 'package:material_ui/material_ui.dart';

import '../data/data_kasirio.dart';
import '../data/izin.dart';
import '../data/tabel/staf.dart';
import '../tampilan/tampilan.dart';
import 'versi.dart';

/// Halaman yang dibuka dari menu samping. Yang belum jadi tidak didaftarkan.
enum HalamanMenu {
  kasir('Kasir', 'Transaksi Kasir', Icons.point_of_sale_outlined),
  manajemen('Kelola Toko', 'Manajemen', Icons.widgets_outlined),
  laporan('Operasional', 'Laporan', Icons.bar_chart_outlined),
  shift('Operasional', 'Shift Kasir', Icons.savings_outlined),
  nota('Operasional', 'Daftar Nota', Icons.receipt_long_outlined),
  pengaturan('Akun dan Bantuan', 'Pengaturan', Icons.settings_outlined),
  bantuan('Akun dan Bantuan', 'Pusat Bantuan', Icons.help_outline),
  akun('Akun dan Bantuan', 'Status Akun', Icons.verified_user_outlined);

  const HalamanMenu(this.kelompok, this.judul, this.ikon);

  /// Yang sekelompok ditulis berurutan.
  final String kelompok;
  final String judul;
  final IconData ikon;

  /// Yang tidak diizinkan tidak tampil di menu.
  bool boleh(Peran peran) => switch (this) {
    kasir || shift || nota => peran.bolehJualan,
    laporan => peran.bolehLihatLaporan,
    _ => true,
  };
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

    final butir = [
      for (final h in HalamanMenu.values)
        if (h != HalamanMenu.kasir && h.boleh(petugas.peran)) h,
    ];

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
                    if (HalamanMenu.kasir.boleh(petugas.peran))
                      Tombol(
                        HalamanMenu.kasir.judul,
                        ditekan: () =>
                            tutupLalu(() => dipilih(HalamanMenu.kasir)),
                      ),
                    for (final (i, h) in butir.indexed) ...[
                      if (i == 0 || butir[i - 1].kelompok != h.kelompok)
                        _JudulKelompok(h.kelompok),
                      _Butir(
                        h,
                        aktif: h == aktif,
                        ditekan: () => tutupLalu(() => dipilih(h)),
                      ),
                    ],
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

class _JudulKelompok extends StatelessWidget {
  const _JudulKelompok(this.teks);

  final String teks;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
    child: Semantics(
      header: true,
      child: Text(
        teks,
        style: Huruf.label.copyWith(fontSize: 13, color: Warna.teksKedua),
      ),
    ),
  );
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

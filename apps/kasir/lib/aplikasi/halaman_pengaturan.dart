import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/data_kasirio.dart';
import '../data/izin.dart';
import '../data/simpanan/umum.dart';
import '../fitur/barang/layar_metode_modal.dart';
import '../fitur/cadangan/layar_cadangan.dart';
import '../fitur/pengaturan/layar_lainnya.dart';
import '../fitur/pengaturan/layar_pembayaran.dart';
import '../fitur/pengaturan/layar_profil.dart';
import '../fitur/pengaturan/layar_toko.dart';
import '../fitur/pengaturan/layar_transaksi.dart';
import '../fitur/ruang/layar_penyimpanan.dart';
import '../fitur/shift/layar_atur_shift.dart';
import '../fitur/staf/layar_staf.dart';
import '../fitur/struk/layar_printer.dart';
import '../tampilan/tampilan.dart';
import 'penyedia.dart';
import 'penyedia_barang.dart';

/// Daftar pengaturan. Yang tidak diizinkan untuk [petugas] tidak ditampilkan.
class HalamanPengaturan extends ConsumerWidget {
  const HalamanPengaturan({
    super.key,
    required this.tempat,
    required this.petugas,
    required this.menu,
  });

  final Tempat tempat;
  final Staf petugas;
  final Widget menu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toko = ref.watch(penyediaToko).value?.nama;
    final aktif = ref
        .watch(penyediaDaftarStaf)
        .value
        ?.where((s) => s.aktif)
        .length;
    final pelaku = Pelaku(petugas.id);

    Widget baris(
      String judul,
      IconData ikon,
      String? keterangan,
      Widget halaman,
    ) => Baris(
      judul,
      keterangan: keterangan,
      awal: Icon(ikon, color: Warna.teksKedua),
      ditekan: () =>
          Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => halaman)),
    );

    return Halaman(
      judul: 'Pengaturan',
      menu: menu,
      isi: [
        Kartu(
          judul: 'Toko',
          isi: [
            if (petugas.peran.bolehUbahToko)
              baris(
                'Toko',
                Icons.storefront_outlined,
                toko,
                LayarToko(tempat: tempat, pelaku: pelaku),
              ),
            if (petugas.peran.bolehUbahToko)
              baris(
                'Metode Modal',
                Icons.calculate_outlined,
                ref.watch(penyediaMetodeModal).value?.nama,
                LayarMetodeModal(tempat: tempat, petugas: petugas),
              ),
            baris(
              'Profil dan PIN',
              Icons.person_outline,
              'Ganti kasir${petugas.peran.bolehAturStaf ? ', PIN pemilik' : ''}',
              LayarProfil(tempat: tempat),
            ),
            if (petugas.peran.bolehAturStaf)
              baris(
                'Staf',
                Icons.group_outlined,
                aktif == null ? null : '$aktif orang',
                LayarStaf(tempat: tempat, pelaku: pelaku),
              ),
            if (petugas.peran.bolehUbahToko)
              baris(
                'Shift',
                Icons.savings_outlined,
                'Laci dan cara menutup shift',
                LayarAturShift(tempat: tempat, pelaku: pelaku),
              ),
          ],
        ),
        Kartu(
          judul: 'Aplikasi',
          isi: [
            if (petugas.peran.bolehUbahToko)
              baris(
                'Transaksi',
                Icons.receipt_long_outlined,
                'Tampilan kasir dan pengaman harga',
                LayarTransaksi(tempat: tempat, petugas: petugas),
              ),
            if (petugas.peran.bolehUbahToko)
              baris(
                'Pembayaran',
                Icons.payments_outlined,
                'Cara bayar, kasbon, layanan, dan pembulatan',
                LayarPembayaran(tempat: tempat, petugas: petugas),
              ),
            if (petugas.peran.bolehCetakStruk)
              baris(
                'Printer',
                Icons.print_outlined,
                petugas.peran.bolehAturPrinter
                    ? 'Printer dan isi struk'
                    : 'Periksa printer dan struk',
                LayarPrinter(tempat: tempat, petugas: petugas),
              ),
            if (petugas.peran.bolehSimpanCadangan)
              baris(
                'Cadangan',
                Icons.save_outlined,
                'Simpan data toko ke file',
                LayarCadangan(tempat: tempat, petugas: petugas),
              ),
            baris(
              'Penyimpanan',
              Icons.sd_storage_outlined,
              'Sisa ruang di perangkat ini',
              LayarPenyimpanan(petugas: petugas),
            ),
            baris(
              'Lainnya',
              Icons.info_outline,
              'Versi aplikasi',
              const LayarLainnya(),
            ),
          ],
        ),
      ],
    );
  }
}

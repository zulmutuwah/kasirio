import 'package:material_ui/material_ui.dart';

import '../data/data_kasirio.dart';
import '../data/simpanan/umum.dart';
import '../fitur/laporan/layar_laporan_penjualan.dart';
import '../fitur/laporan/layar_laporan_transaksi.dart';
import '../fitur/laporan/layar_ringkasan_harian.dart';
import '../fitur/shift/layar_laporan_shift.dart';
import '../tampilan/tampilan.dart';

/// Pintu ke semua laporan. Hanya yang sudah jadi yang ditulis di sini.
class HalamanLaporan extends StatelessWidget {
  const HalamanLaporan({
    super.key,
    required this.tempat,
    required this.petugas,
    required this.menu,
  });

  final Tempat tempat;
  final Staf petugas;
  final Widget menu;

  @override
  Widget build(BuildContext context) {
    Widget baris(
      String judul,
      IconData ikon,
      String keterangan,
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
      judul: 'Laporan',
      menu: menu,
      isi: [
        Kartu(
          judul: 'Ringkasan',
          isi: [
            baris(
              'Ringkasan Harian',
              Icons.today_outlined,
              'Omzet, barang terlaris, dan jam ramai satu hari',
              LayarRingkasanHarian(petugas: petugas),
            ),
          ],
        ),
        Kartu(
          judul: 'Penjualan',
          isi: [
            baris(
              'Laporan Penjualan',
              Icons.bar_chart_outlined,
              'Grafik, cara bayar, dan riwayat nota',
              LayarLaporanPenjualan(petugas: petugas),
            ),
            baris(
              'Laporan Transaksi',
              Icons.receipt_long_outlined,
              'Cari nota, atau buka per tahun, bulan, dan tanggal',
              LayarLaporanTransaksi(petugas: petugas),
            ),
          ],
        ),
        Kartu(
          judul: 'Keuangan',
          isi: [
            baris(
              'Laporan Shift',
              Icons.savings_outlined,
              'Uang laci yang kurang atau lebih',
              LayarLaporanShift(tempat: tempat, petugas: petugas),
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/data_kasirio.dart';
import '../data/izin.dart';
import '../data/simpanan/umum.dart';
import '../data/tabel/staf.dart';
import '../fitur/barang/layar_barang.dart';
import '../fitur/barang/layar_kategori.dart';
import '../fitur/barang/layar_stok.dart';
import '../fitur/pelanggan/layar_pelanggan.dart';
import '../fitur/potongan/layar_potongan.dart';
import '../tampilan/tampilan.dart';
import 'penyedia_barang.dart';

/// Satu pintu di halaman Manajemen.
class ButirManajemen {
  const ButirManajemen(
    this.judul,
    this.ikon,
    this.halaman, {
    this.keterangan,
    this.peringatan,
    this.boleh,
  });

  final String judul;
  final IconData ikon;
  final Widget Function(Tempat tempat, Staf petugas) halaman;

  /// Keterangan dan peringatan yang ikut berubah bersama datanya. Kosong
  /// selama datanya belum terbaca.
  final String? Function(WidgetRef ref)? keterangan;
  final String? Function(WidgetRef ref)? peringatan;

  /// Kosong berarti semua peran.
  final bool Function(Peran peran)? boleh;
}

/// Hanya halaman yang sudah jadi. Halaman baru cukup ditambahkan di sini,
/// dengan urutan bagian menurut docs/PRODUK.md: Barang, Stok, Orang, Uang,
/// Penjualan.
final bagianManajemen = <String, List<ButirManajemen>>{
  'Barang': [
    ButirManajemen(
      'Barang dan Jasa',
      Icons.inventory_2_outlined,
      (tempat, petugas) => LayarBarang(tempat: tempat, petugas: petugas),
      keterangan: (ref) => switch (ref.watch(penyediaRingkasanStok).value) {
        final r? => r.semua == 0 ? 'Belum ada barang' : '${r.semua} barang',
        null => null,
      },
    ),
    ButirManajemen(
      'Kategori Barang',
      Icons.category_outlined,
      (tempat, petugas) => LayarKategori(tempat: tempat, petugas: petugas),
      keterangan: (ref) => switch (ref.watch(penyediaKategori).value) {
        final k? => k.isEmpty ? 'Belum ada kategori' : '${k.length} kategori',
        null => null,
      },
    ),
  ],
  'Stok': [
    ButirManajemen(
      'Manajemen Stok',
      Icons.swap_vert,
      (tempat, petugas) => LayarStok(tempat: tempat, petugas: petugas),
      keterangan: (_) => 'Tambah, kurangi, dan samakan stok',
      peringatan: (ref) => switch (ref.watch(penyediaRingkasanStok).value) {
        final r? when r.menipisAtauHabis > 0 =>
          '${r.menipisAtauHabis} perlu diisi',
        _ => null,
      },
    ),
  ],
  'Orang': [
    ButirManajemen(
      'Pelanggan',
      Icons.people_outline,
      (tempat, petugas) =>
          LayarPelanggan(tempat: tempat, pelaku: Pelaku(petugas.id)),
      boleh: (peran) => peran.bolehJualan,
    ),
  ],
  'Uang': [
    ButirManajemen(
      'Diskon, Pajak, Biaya',
      Icons.percent,
      (tempat, petugas) =>
          LayarPotongan(tempat: tempat, pelaku: Pelaku(petugas.id)),
      boleh: (peran) => peran.bolehAturPotongan,
    ),
  ],
};

class HalamanManajemen extends ConsumerWidget {
  const HalamanManajemen({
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
    return Halaman(
      judul: 'Manajemen',
      menu: menu,
      isi: [
        for (final MapEntry(key: bagian, value: semua)
            in bagianManajemen.entries)
          if ([
                for (final b in semua)
                  if (b.boleh?.call(petugas.peran) ?? true) b,
              ]
              case final boleh when boleh.isNotEmpty)
            Kartu(
              judul: bagian,
              isi: [
                for (final b in boleh)
                  Baris(
                    b.judul,
                    keterangan: b.keterangan?.call(ref),
                    awal: Icon(b.ikon, color: Warna.teksKedua),
                    akhir: switch (b.peringatan?.call(ref)) {
                      final teks? => Lencana(teks),
                      null => null,
                    },
                    ditekan: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => b.halaman(tempat, petugas),
                      ),
                    ),
                  ),
              ],
            ),
      ],
    );
  }
}

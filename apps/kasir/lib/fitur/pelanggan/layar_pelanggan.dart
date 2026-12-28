import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_kasir.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'isian_pelanggan.dart';

const _palingBanyak = 100;

/// Daftar pelanggan. Belanja dan kasbonnya menyusul.
class LayarPelanggan extends ConsumerStatefulWidget {
  const LayarPelanggan({
    super.key,
    required this.tempat,
    required this.pelaku,
    this.menu,
  });

  final Tempat tempat;
  final Pelaku pelaku;
  final Widget? menu;

  @override
  ConsumerState<LayarPelanggan> createState() => _LayarPelangganState();
}

class _LayarPelangganState extends ConsumerState<LayarPelanggan> {
  String _cari = '';

  void _buka([Pelanggan? pelanggan]) => bukaDialog<void>(
    context,
    judul: pelanggan == null ? 'Tambah pelanggan' : 'Ubah pelanggan',
    isi: (dialog) => IsianPelanggan(
      tempat: widget.tempat,
      pelaku: widget.pelaku,
      pelanggan: pelanggan,
      disimpan: (_) {
        kabari(context, 'Pelanggan disimpan.');
        Navigator.of(dialog).pop();
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final daftar = ref.watch(penyediaPelanggan(_cari.trim())).value;
    return Halaman(
      judul: 'Pelanggan',
      menu: widget.menu,
      bawah: Tombol('Tambah pelanggan', ditekan: _buka),
      isi: [
        Isian(
          label: 'Cari nama atau nomor HP',
          berubah: (v) => setState(() => _cari = v),
        ),
        if (daftar != null && daftar.isEmpty)
          Text(
            _cari.trim().isEmpty
                ? 'Belum ada pelanggan. Tambahkan yang sering belanja di sini.'
                : 'Tidak ditemukan. Coba kata lain.',
            style: Huruf.isi,
          )
        else if (daftar != null)
          Kartu(
            isi: [
              for (final p in daftar)
                Baris(
                  p.nama,
                  keterangan: bolehKosong([?p.telepon, ?p.alamat].join(', ')),
                  awal: Inisial(p.nama),
                  ditekan: () => _buka(p),
                ),
            ],
          ),
        if (daftar?.length == _palingBanyak)
          Text(
            'Menampilkan $_palingBanyak nama pertama. Ketik namanya untuk '
            'mencari yang lain.',
            style: Huruf.isi,
          ),
      ],
    );
  }
}

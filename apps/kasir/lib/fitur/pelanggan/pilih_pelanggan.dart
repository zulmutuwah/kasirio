import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_kasir.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'isian_pelanggan.dart';

/// Isi dialog untuk memilih pelanggan, atau menambah yang belum ada.
class PilihPelanggan extends ConsumerStatefulWidget {
  const PilihPelanggan({
    super.key,
    required this.tempat,
    required this.pelaku,
    required this.terpilih,
    required this.dipilih,
  });

  final Tempat tempat;
  final Pelaku pelaku;
  final String? terpilih;

  /// Kosong berarti tanpa pelanggan.
  final ValueChanged<String?> dipilih;

  @override
  ConsumerState<PilihPelanggan> createState() => _PilihPelangganState();
}

class _PilihPelangganState extends ConsumerState<PilihPelanggan> {
  String _cari = '';
  bool _baru = false;

  void _pilih(String? id) {
    widget.dipilih(id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    if (_baru) {
      final angka = RegExp(r'^[0-9+ -]+$').hasMatch(_cari);
      return IsianPelanggan(
        tempat: widget.tempat,
        pelaku: widget.pelaku,
        nama: angka ? null : _cari.trim(),
        disimpan: (p) => _pilih(p.id),
      );
    }
    final daftar = ref.watch(penyediaPelanggan(_cari.trim())).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Isian(
          label: 'Cari nama atau nomor HP',
          berubah: (v) => setState(() => _cari = v),
        ),
        Tombol(
          'Tambah pelanggan',
          jenis: JenisTombol.sekunder,
          ditekan: () => setState(() => _baru = true),
        ),
        if (widget.terpilih != null)
          Tombol(
            'Tanpa pelanggan',
            jenis: JenisTombol.garis,
            ditekan: () => _pilih(null),
          ),
        if (daftar != null && daftar.isEmpty)
          Text(
            _cari.trim().isEmpty
                ? 'Belum ada pelanggan.'
                : 'Tidak ditemukan. Tambahkan sebagai pelanggan baru.',
            style: Huruf.isi,
          )
        else if (daftar != null)
          Kartu(
            isi: [
              for (final p in daftar.take(30))
                Baris(
                  p.nama,
                  keterangan: p.telepon,
                  awal: Inisial(p.nama),
                  akhir: p.id == widget.terpilih
                      ? const Icon(Icons.check, color: Warna.utamaDitekan)
                      : null,
                  ditekan: () => _pilih(p.id),
                ),
            ],
          ),
        if ((daftar?.length ?? 0) > 30)
          Text('Ketik namanya untuk mencari yang lain.', style: Huruf.isi),
      ],
    );
  }
}

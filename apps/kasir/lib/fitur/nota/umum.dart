import 'package:material_ui/material_ui.dart';

import '../../data/simpanan/umum.dart';
import '../../data/tabel/nota.dart';
import '../../tampilan/tampilan.dart';

/// Pesan untuk simpanan yang gagal.
String pesanGagalNota(Object e) => switch (e) {
  TidakBisaDisimpan(:final pesan) => pesan,
  _ => 'Belum tersimpan. Coba lagi.',
};

/// Alasan batal atau retur, beserta keterangannya.
class IsianAlasan extends StatelessWidget {
  const IsianAlasan({
    super.key,
    required this.terpilih,
    required this.dipilih,
    required this.keterangan,
    required this.berubah,
    this.salah,
  });

  final AlasanRetur? terpilih;
  final ValueChanged<AlasanRetur> dipilih;
  final TextEditingController keterangan;
  final VoidCallback berubah;

  /// Salahnya isian keterangan.
  final String? salah;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      Text('Alasan', style: Huruf.label),
      Pilihan(
        daftar: {for (final a in AlasanRetur.values) a: a.nama},
        terpilih: terpilih,
        dipilih: dipilih,
      ),
      if (terpilih == AlasanRetur.barangRusak)
        Text(
          'Stoknya tetap bertambah. Kalau barangnya tidak bisa dijual lagi, '
          'kurangi stoknya di Manajemen Stok.',
          style: Huruf.keterangan,
        ),
      if (terpilih != null)
        Isian(
          label: terpilih == AlasanRetur.lain
              ? 'Tulis alasannya'
              : 'Keterangan (boleh kosong)',
          contoh: 'Contoh: salah pilih ukuran',
          pengendali: keterangan,
          salah: salah,
          berubah: (_) => berubah(),
        ),
    ],
  );
}

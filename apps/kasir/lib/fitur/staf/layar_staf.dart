import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/minta_pin.dart';
import '../../aplikasi/penyedia.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/umum.dart';
import '../../data/tabel/staf.dart';
import '../../tampilan/tampilan.dart';
import 'isian_staf.dart';

/// Daftar staf. Hanya dibuka pemilik.
class LayarStaf extends ConsumerWidget {
  const LayarStaf({super.key, required this.tempat, required this.pelaku});

  final Tempat tempat;
  final Pelaku pelaku;

  Future<void> _tambah(BuildContext context, WidgetRef ref) async {
    final pemilik = await ref.read(penyediaSimpananPin).pemilik(tempat);
    if (!context.mounted) return;
    if (pemilik.pinHash == null) {
      final bukti = await mintaPinPemilik(
        context,
        ref,
        tempat,
        untuk: 'menambah staf',
      );
      if (bukti == null || !context.mounted) return;
    }
    await _buka(context, null);
  }

  Future<void> _buka(BuildContext context, Staf? staf) => bukaDialog<void>(
    context,
    judul: staf == null ? 'Tambah staf' : 'Ubah staf',
    isi: (_) => IsianStaf(tempat: tempat, pelaku: pelaku, staf: staf),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(penyediaDaftarStaf);
    final semua = data.value ?? const [];
    return Halaman(
      judul: 'Staf',
      isi: [
        if (data.hasError)
          Pesan(
            'Daftar staf belum bisa dibaca. Datanya tidak diubah.',
            tindakan: 'Coba lagi',
            ditekan: () => ref.invalidate(penyediaDaftarStaf),
          ),
        if (semua.isNotEmpty)
          Kartu(
            isi: [
              for (final s in semua)
                Baris(
                  s.nama,
                  keterangan: s.peran == Peran.pemilik
                      ? 'Pemilik, selalu bisa membuka semuanya'
                      : '${s.peran.nama}, '
                            '${s.pinHash == null ? 'belum' : 'sudah'} '
                            'punya PIN',
                  awal: Inisial(s.nama),
                  akhir: s.aktif
                      ? null
                      : Text('Nonaktif', style: Huruf.keterangan),
                  ditekan: s.peran == Peran.pemilik
                      ? null
                      : () => _buka(context, s),
                ),
            ],
          ),
        Text(
          'Staf yang dinonaktifkan tidak bisa masuk, tetapi catatan lamanya '
          'tetap ada.',
          style: Huruf.keterangan,
        ),
      ],
      bawah: Tombol('Tambah staf', ditekan: () => _tambah(context, ref)),
    );
  }
}

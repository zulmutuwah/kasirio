import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/minta_pin.dart';
import '../../aplikasi/penyedia_cadangan.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/umum.dart';
import '../../perangkat/berkas.dart';
import '../../tampilan/tampilan.dart';
import 'simpan_cadangan.dart';

/// Cadangan data toko. Khusus pemilik.
class LayarCadangan extends ConsumerWidget {
  const LayarCadangan({super.key, required this.tempat, required this.petugas});

  final Tempat tempat;
  final Staf petugas;

  Future<void> _bagikan(
    BuildContext context,
    WidgetRef ref,
    CadanganOtomatis cadangan,
  ) async {
    final izin = await mintaIzinPemilik(
      context,
      ref,
      tempat,
      petugas: petugas,
      untuk: 'menyimpan cadangan',
    );
    if (izin == null || !context.mounted) return;
    try {
      await ref.read(penyediaBagikanFile)(cadangan.jalur);
    } on Object {
      if (context.mounted) {
        kabari(context, 'Cadangannya belum bisa dibagikan. Coba lagi.');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(penyediaCadanganTerakhir);
    final terakhir = data.value;
    final otomatis =
        ref.watch(penyediaCadanganOtomatis).value ?? const <CadanganOtomatis>[];
    return Halaman(
      judul: 'Cadangan',
      isi: [
        const Pesan(
          'Data toko hanya ada di perangkat ini. Kalau perangkat hilang atau '
          'rusak, datanya ikut hilang. Simpan cadangan, lalu pindahkan ke '
          'tempat lain.',
          jenis: JenisPesan.peringatan,
        ),
        if (data.hasError)
          Pesan(
            'Catatan cadangan belum bisa dibaca. Cadangannya tetap ada.',
            tindakan: 'Coba lagi',
            ditekan: () => ref.invalidate(penyediaCadanganTerakhir),
          )
        else
          Kartu(
            isi: [
              Baris(
                'Terakhir disimpan',
                keterangan: data.isLoading
                    ? null
                    : terakhir == null
                    ? 'Belum pernah'
                    : tulisWaktu(terakhir),
              ),
            ],
          ),
        if (otomatis.isNotEmpty)
          Kartu(
            judul: 'Cadangan otomatis',
            isi: [
              for (final c in otomatis)
                Baris(
                  tulisWaktu(c.waktu),
                  keterangan:
                      'Dibuat sebelum versi baru, ${tulisUkuran(c.ukuran)}. '
                      'Tidak dikunci kata sandi.',
                  akhir: Tombol(
                    'Bagikan',
                    jenis: JenisTombol.garis,
                    penuh: false,
                    ditekan: () => unawaited(_bagikan(context, ref, c)),
                  ),
                ),
            ],
          ),
        Text(
          'Untuk memakainya di perangkat lain, pasang Kasirio di sana, lalu '
          'pilih Kembalikan dari cadangan di layar pertama.',
          style: Huruf.keterangan,
        ),
      ],
      bawah: ref.watch(penyediaJendelaBerkas) == null
          ? null
          : Tombol(
              'Simpan cadangan',
              ditekan: () => unawaited(
                bukaSimpanCadangan(
                  context,
                  ref,
                  tempat: tempat,
                  petugas: petugas,
                ),
              ),
            ),
    );
  }
}

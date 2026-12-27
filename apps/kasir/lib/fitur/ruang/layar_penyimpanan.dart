import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia.dart';
import '../../aplikasi/penyedia_cadangan.dart';
import '../../data/data_kasirio.dart';
import '../../data/izin.dart';
import '../../perangkat/penyimpanan.dart';
import '../../tampilan/tampilan.dart';

/// Sisa penyimpanan perangkat, dan apa yang bisa dikosongkan.
class LayarPenyimpanan extends ConsumerWidget {
  const LayarPenyimpanan({super.key, required this.petugas});

  final Staf petugas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(penyediaRuang);
    final ruang = data.value;
    final pakai = ref.watch(penyediaPakaiRuang).value;
    final otomatis =
        ref.watch(penyediaCadanganOtomatis).value ?? const <CadanganOtomatis>[];
    final lama = otomatis.skip(1).toList();
    return Halaman(
      judul: 'Penyimpanan',
      isi: [
        if (ruang != null) ...[
          _keadaan(keadaanRuang(ruang.bebas), khusus: (pakai?.khusus ?? 0) > 0),
          _Sisa(ruang),
        ] else if (!data.isLoading)
          Pesan(
            'Sisa penyimpanan belum bisa dibaca. Jualan tetap jalan.',
            jenis: JenisPesan.peringatan,
            tindakan: 'Coba lagi',
            ditekan: () => ref.invalidate(penyediaRuang),
          ),
        Kartu(
          judul: 'Dipakai Kasirio',
          isi: [
            Baris(
              'Nota dan data toko',
              keterangan: [
                if (pakai != null) '${tulisUkuran(pakai.data)}.',
                'Tidak pernah dihapus otomatis.',
              ].join(' '),
            ),
            if (pakai != null)
              Baris(
                'Ruang khusus nota',
                keterangan: pakai.khusus == 0
                    ? 'Belum disisihkan. Kosongkan sebagian penyimpanan dulu.'
                    : '${tulisUkuran(pakai.khusus)}. Dipakai kalau '
                          'penyimpanannya habis, supaya nota tetap tersimpan.',
              ),
            Baris(
              'Cadangan otomatis lama',
              keterangan: lama.isEmpty
                  ? 'Tidak ada. Cadangan terbaru tetap disimpan.'
                  : '${lama.length} file, '
                        '${tulisUkuran(lama.fold(0, (j, c) => j + c.ukuran))}',
              akhir: lama.isEmpty || !petugas.peran.bolehUbahToko
                  ? null
                  : Tombol(
                      'Hapus',
                      jenis: JenisTombol.garis,
                      penuh: false,
                      ditekan: () => _tanyaHapus(context, ref, lama),
                    ),
            ),
          ],
        ),
        Kartu(
          judul: 'Di luar Kasirio',
          isi: [
            Baris(
              'Foto, video, dan aplikasi lain',
              keterangan: 'Biasanya ini yang paling banyak memakai ruang',
              akhir: Tombol(
                'Buka',
                jenis: JenisTombol.garis,
                penuh: false,
                ditekan: () async {
                  final bisa = await bukaPengaturanPenyimpanan();
                  if (!bisa && context.mounted) {
                    kabari(
                      context,
                      'Buka pengaturan perangkat ini, lalu pilih Penyimpanan.',
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  static Widget _keadaan(
    KeadaanRuang keadaan, {
    required bool khusus,
  }) => switch (keadaan) {
    KeadaanRuang.genting => Pesan(
      khusus
          ? 'Penyimpanan hampir habis. Jualan tetap jalan, karena Kasirio '
                'menyisihkan ruang khusus untuk nota. Kosongkan sebagian '
                'secepatnya.'
          : 'Penyimpanan hampir habis. Kosongkan sebagian sekarang, supaya '
                'nota tetap bisa disimpan.',
    ),
    KeadaanRuang.sedikit => const Pesan(
      'Penyimpanan perangkat hampir penuh. Kosongkan sebagian supaya aplikasi '
      'tetap lancar.',
      jenis: JenisPesan.peringatan,
    ),
    KeadaanRuang.cukup => const Pesan(
      'Penyimpanan masih cukup.',
      jenis: JenisPesan.berhasil,
    ),
  };

  Future<void> _tanyaHapus(
    BuildContext context,
    WidgetRef ref,
    List<CadanganOtomatis> lama,
  ) async {
    final banyak = lama.length;
    final hapus = await bukaDialog<bool>(
      context,
      judul: 'Hapus cadangan lama?',
      isi: (dialog) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            '$banyak file cadangan otomatis dihapus dari perangkat ini. Tidak '
            'bisa dikembalikan. Cadangan otomatis terbaru dan data toko tetap '
            'ada.',
            style: Huruf.isi,
          ),
          Tombol(
            'Hapus $banyak file',
            jenis: JenisTombol.bahaya,
            ditekan: () => Navigator.of(dialog).pop(true),
          ),
          Tombol(
            'Tidak jadi',
            jenis: JenisTombol.sekunder,
            ditekan: () => Navigator.of(dialog).pop(),
          ),
        ],
      ),
    );
    if (hapus != true) return;
    String kabar;
    try {
      await (await ref.read(penyediaTempatCadangan.future)).hapusOtomatisLama();
      kabar = 'Cadangan lama dihapus.';
    } on Exception {
      kabar = 'Cadangan lama belum terhapus. Coba lagi.';
    }
    if (!context.mounted) return;
    ref
      ..invalidate(penyediaCadanganOtomatis)
      ..invalidate(penyediaRuang);
    kabari(context, kabar);
  }
}

class _Sisa extends StatelessWidget {
  const _Sisa(this.ruang);

  final Ruang ruang;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      ExcludeSemantics(
        child: ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(5)),
          child: LinearProgressIndicator(
            value: (1 - ruang.bebas / ruang.semua).clamp(0, 1).toDouble(),
            minHeight: 10,
            color: keadaanRuang(ruang.bebas) == KeadaanRuang.cukup
                ? Warna.navy
                : Warna.peringatan,
            backgroundColor: Warna.mati,
          ),
        ),
      ),
      Text(
        'Sisa ${tulisUkuran(ruang.bebas)} dari ${tulisUkuran(ruang.semua)}',
        style: Huruf.label,
      ),
    ],
  );
}

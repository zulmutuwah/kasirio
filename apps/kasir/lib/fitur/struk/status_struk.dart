import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia.dart';
import '../../aplikasi/struk/pencetak.dart';
import '../../aplikasi/struk/penyedia_struk.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'cetak.dart';
import 'layar_periksa_printer.dart';

/// Keadaan struk satu nota sejak aplikasi dibuka: sedang dicetak, sudah
/// dikirim, atau gagal beserta langkah berikutnya. Kosong kalau belum dicetak.
class StatusStruk extends ConsumerStatefulWidget {
  const StatusStruk(this.notaId, {super.key, this.otomatis = false});

  final String notaId;

  /// Mencetak sendiri saat pertama tampil, kalau printer utamanya diatur
  /// begitu.
  final bool otomatis;

  @override
  ConsumerState<StatusStruk> createState() => _StatusStrukState();
}

class _StatusStrukState extends ConsumerState<StatusStruk> {
  @override
  void initState() {
    super.initState();
    if (!widget.otomatis) return;
    final petugas = ref.read(penyediaPetugas).value;
    if (petugas == null) return;
    final tempat = ref.read(penyediaTempat).requireValue!;
    final pencetak = ref.read(penyediaPencetak.notifier);
    // Setelah layarnya jadi. Tetap berjalan walaupun kasir sudah pindah.
    unawaited(
      Future(
        () => pencetak.cetakOtomatis(tempat, Pelaku(petugas.id), widget.notaId),
      ).catchError((Object _) {}),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kerja = ref.watch(
      penyediaPencetak.select((semua) => semua[widget.notaId]),
    );
    if (kerja == null) return const SizedBox();
    final p = kerja.printer;
    void ulangi() => unawaited(
      mulaiCetak(context, widget.notaId, printer: p, lembar: kerja.lembar),
    );

    return switch (kerja.tahap) {
      TahapCetak.jalan => Kartu(
        isi: [
          Baris(
            'Mencetak struk',
            keterangan: p.nama,
            akhir: Text('Sebentar', style: Huruf.keterangan),
          ),
        ],
      ),
      TahapCetak.terkirim => Kartu(
        isi: [
          Baris(
            'Struk dikirim ke ${p.nama}',
            keterangan: 'Tidak keluar atau terpotong?',
            akhir: Tombol(
              'Cetak lagi',
              jenis: JenisTombol.tautan,
              penuh: false,
              ditekan: ulangi,
            ),
          ),
        ],
      ),
      TahapCetak.gagal => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Pesan(
            '${kerja.ulang ? 'Cetak ulang gagal.' : 'Struk belum tercetak, tetapi notanya sudah tersimpan.'} '
            '${tulisSebab(p, kerja.sebab!)}',
            jenis: JenisPesan.peringatan,
          ),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: Tombol(
                  'Coba lagi',
                  jenis: JenisTombol.sekunder,
                  ditekan: ulangi,
                ),
              ),
              if ((ref.watch(penyediaPrinter).value?.length ?? 0) > 1)
                Expanded(
                  child: Tombol(
                    'Printer lain',
                    jenis: JenisTombol.sekunder,
                    ditekan: () => unawaited(
                      pakaiPrinterLain(
                        context,
                        widget.notaId,
                        lembar: kerja.lembar,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Tombol(
            'Cara memperbaiki',
            jenis: JenisTombol.tautan,
            ditekan: () => unawaited(bukaPeriksaPrinter(context, p)),
          ),
        ],
      ),
    };
  }
}

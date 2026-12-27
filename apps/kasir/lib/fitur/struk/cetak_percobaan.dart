import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/struk/penulis_struk.dart';
import '../../aplikasi/struk/penyedia_struk.dart';
import '../../data/data_kasirio.dart';
import '../../data/tabel/printer.dart';
import '../../perangkat/esc_pos.dart';
import '../../perangkat/printer.dart';
import '../../tampilan/tampilan.dart';
import 'cetak.dart';

String tulisSambungan(Printer p) => [
  p.sambungan.nama,
  // Alamat Bluetooth dan USB tidak berarti apa-apa untuk kasir.
  if (p.sambungan == Sambungan.jaringan && p.alamat != p.nama) p.alamat,
  '${p.lebarKertas} mm',
].join(', ');

/// Kedua ujung garisnya terlihat kalau huruf per barisnya pas.
List<BarisCetak> cetakanPercobaan(Printer p) =>
    (PenulisStruk(p.hurufPerBaris)
          ..tengah('CETAK PERCOBAAN', tebal: true)
          ..tengah(p.nama)
          ..kiri('<${'-' * (p.hurufPerBaris - 2)}>')
          ..kiri(
            'Kalau garis di atas utuh dalam satu baris, ukurannya sudah pas. '
            'Kalau terlipat, kurangi huruf per barisnya.',
          )
          ..dua('Kertas', '${p.lebarKertas} mm')
          ..dua('Huruf per baris', '${p.hurufPerBaris}'))
        .baris;

class TombolCetakPercobaan extends ConsumerStatefulWidget {
  const TombolCetakPercobaan(
    this.printer, {
    super.key,
    this.jenis = JenisTombol.sekunder,
    this.isi,
  });

  final Printer printer;
  final JenisTombol jenis;

  /// Kosong berarti [cetakanPercobaan].
  final List<BarisCetak>? isi;

  @override
  ConsumerState<TombolCetakPercobaan> createState() =>
      _TombolCetakPercobaanState();
}

class _TombolCetakPercobaanState extends ConsumerState<TombolCetakPercobaan> {
  bool _sibuk = false;

  Future<void> _cetak() async {
    setState(() => _sibuk = true);
    final p = widget.printer;
    String kabar;
    try {
      await ref
          .read(penyediaPencetak.notifier)
          .cetakBaris(p, widget.isi ?? cetakanPercobaan(p));
      kabar = 'Kertas percobaan dikirim ke ${p.nama}.';
    } on GagalCetak catch (e) {
      kabar = tulisSebab(p, e.sebab);
    } on Exception {
      kabar = 'Belum bisa mencetak. Coba lagi.';
    }
    if (!mounted) return;
    setState(() => _sibuk = false);
    kabari(context, kabar);
  }

  @override
  Widget build(BuildContext context) => Tombol(
    _sibuk ? 'Mencetak...' : 'Cetak percobaan',
    jenis: widget.jenis,
    ditekan: _sibuk ? null : () => unawaited(_cetak()),
  );
}

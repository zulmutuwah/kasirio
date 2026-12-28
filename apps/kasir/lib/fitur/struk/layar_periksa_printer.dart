import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/struk/penyedia_struk.dart';
import '../../data/data_kasirio.dart';
import '../../data/tabel/printer.dart';
import '../../perangkat/printer.dart';
import '../../tampilan/tampilan.dart';
import 'cetak_percobaan.dart';
import 'layar_belum_tercetak.dart';

Future<void> bukaPeriksaPrinter(BuildContext context, Printer printer) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => LayarPeriksaPrinter(printer)),
    );

/// Memeriksa satu printer dan memberi tahu langkah memperbaikinya.
class LayarPeriksaPrinter extends ConsumerStatefulWidget {
  const LayarPeriksaPrinter(this.printer, {super.key});

  final Printer printer;

  @override
  ConsumerState<LayarPeriksaPrinter> createState() =>
      _LayarPeriksaPrinterState();
}

class _LayarPeriksaPrinterState extends ConsumerState<LayarPeriksaPrinter> {
  bool _memeriksa = true;
  SebabGagalCetak? _sebab;

  @override
  void initState() {
    super.initState();
    unawaited(_periksa());
  }

  Future<void> _periksa() async {
    SebabGagalCetak? sebab;
    try {
      await ref.read(penyediaPencetak.notifier).periksa(widget.printer);
    } on GagalCetak catch (e) {
      sebab = e.sebab;
    } on Exception {
      sebab = SebabGagalCetak.lain;
    }
    if (!mounted) return;
    setState(() {
      _memeriksa = false;
      _sebab = sebab;
    });
  }

  void _lagi() {
    setState(() => _memeriksa = true);
    unawaited(_periksa());
  }

  List<(String, String)> get _langkah => switch (_sebab) {
    null => const [],
    SebabGagalCetak.kertasHabis => const [
      ('Buka tutup printer', 'Lepas gulungan yang lama'),
      (
        'Pasang gulungan baru',
        'Kalau hasil cetaknya kosong, balik arah kertasnya',
      ),
      ('Tutup sampai rapat', 'Lampu merah biasanya padam'),
    ],
    SebabGagalCetak.bluetoothMati => const [
      ('Nyalakan Bluetooth', 'Di pengaturan perangkat ini'),
      ('Tekan Periksa lagi', 'Printernya tersambung sendiri'),
    ],
    SebabGagalCetak.izinDitolak => [
      ('Tekan Periksa lagi', 'Lalu pilih izinkan kalau perangkat bertanya'),
      if (widget.printer.sambungan == Sambungan.bluetooth)
        (
          'Kalau tidak bertanya',
          'Buka pengaturan aplikasi, bagian izin, lalu izinkan perangkat di '
              'sekitar',
        ),
    ],
    _ => switch (widget.printer.sambungan) {
      Sambungan.bluetooth => const [
        ('Printer menyala', 'Lampunya hidup dan baterainya terisi'),
        ('Dekat dengan perangkat ini', 'Kurang dari 5 meter'),
        (
          'Tidak dipakai perangkat lain',
          'Printer Bluetooth biasanya hanya melayani satu perangkat',
        ),
      ],
      Sambungan.usb => const [
        ('Printer menyala', 'Lampunya hidup'),
        ('Kabelnya terpasang', 'Cabut, lalu pasang lagi di kedua ujungnya'),
        ('Izinkan sambungannya', 'Kalau perangkat ini bertanya'),
      ],
      Sambungan.jaringan => const [
        ('Printer menyala', 'Lampunya hidup'),
        (
          'Satu jaringan',
          'Printer dan perangkat ini memakai WiFi atau router yang sama',
        ),
        (
          'Alamatnya tidak berubah',
          'Cek di Atur Printer kalau router pernah diganti',
        ),
      ],
    },
  };

  @override
  Widget build(BuildContext context) {
    final p = widget.printer;
    final belum = ref.watch(penyediaStrukBelum).value?.length ?? 0;
    final siap = !_memeriksa && _sebab == null;
    return Halaman(
      judul: p.nama,
      isi: [
        if (_memeriksa)
          Kartu(
            isi: [Baris('Memeriksa printer', keterangan: tulisSambungan(p))],
          )
        else
          Pesan(switch (_sebab) {
            null => 'Printer siap dipakai.',
            SebabGagalCetak.kertasHabis => 'Kertas habis.',
            SebabGagalCetak.bluetoothMati => 'Bluetooth perangkat ini mati.',
            SebabGagalCetak.izinDitolak =>
              'Kasirio belum diizinkan memakai printer ini.',
            _ => 'Printer tidak tersambung. Jualan tetap bisa jalan.',
          }, jenis: siap ? JenisPesan.berhasil : JenisPesan.peringatan),
        if (!_memeriksa && _langkah.isNotEmpty)
          Kartu(
            judul: 'Periksa ini dulu',
            isi: [
              for (final (i, (judul, isi)) in _langkah.indexed)
                Baris('${i + 1}. $judul', keterangan: isi),
            ],
          ),
        if (siap) ...[
          TombolCetakPercobaan(p, jenis: JenisTombol.utama),
          Text(
            'Kalau tulisannya tidak keluar, balik arah kertasnya.',
            style: Huruf.keterangan,
          ),
        ] else
          Tombol(
            _memeriksa ? 'Memeriksa...' : 'Periksa lagi',
            ditekan: _memeriksa ? null : _lagi,
          ),
        if (!_memeriksa &&
            p.sambungan == Sambungan.bluetooth &&
            (_sebab == SebabGagalCetak.izinDitolak ||
                _sebab == SebabGagalCetak.bluetoothMati))
          TombolPengaturanPrinter(p.sambungan, _sebab),
        if (belum > 0)
          Tombol(
            'Lihat $belum struk belum tercetak',
            jenis: JenisTombol.sekunder,
            ditekan: () => unawaited(bukaStrukBelum(context)),
          ),
      ],
    );
  }
}

/// Jalan pintas ke pengaturan perangkat, kalau penyebabnya memang di sana.
class TombolPengaturanPrinter extends ConsumerWidget {
  const TombolPengaturanPrinter(this.sambungan, this.sebab, {super.key});

  final Sambungan sambungan;
  final SebabGagalCetak? sebab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jalur = ref.watch(penyediaJalurPrinter)[sambungan];
    final izin = sebab == SebabGagalCetak.izinDitolak;
    if (jalur is! PencariPrinter ||
        sambungan != Sambungan.bluetooth ||
        !izin && sebab != SebabGagalCetak.bluetoothMati) {
      return const SizedBox.shrink();
    }
    return Tombol(
      izin ? 'Buka pengaturan aplikasi' : 'Buka pengaturan Bluetooth',
      jenis: JenisTombol.sekunder,
      ditekan: () =>
          (jalur as PencariPrinter).bukaPengaturan(izin: izin).ignore(),
    );
  }
}

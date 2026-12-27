import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../tampilan/tampilan.dart';
import 'scan_kamera.dart';

/// Scan dengan kamera HP. Bekerja tanpa internet.
class KameraPonsel implements ScanKamera {
  const KameraPonsel();

  @override
  Future<void> buka(
    BuildContext context, {
    required Future<String?> Function(String kode) terbaca,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => LayarKamera(terbaca: terbaca)),
  );
}

/// Memilih satu kode dari semua yang terlihat, atau kosong kalau meragukan.
///
/// Barcode garis didahulukan, karena kode QR di kemasan biasanya berisi
/// alamat situs.
String? pilihKode(Iterable<Barcode> terlihat) {
  final garis = <String>{};
  final kotak = <String>{};
  for (final b in terlihat) {
    final kode = b.rawValue?.trim() ?? '';
    if (kode.isEmpty) continue;
    final jenis = switch (b.format) {
      BarcodeFormat.qrCode ||
      BarcodeFormat.dataMatrix ||
      BarcodeFormat.aztec ||
      BarcodeFormat.pdf417 => kotak,
      _ => garis,
    };
    jenis.add(kode);
  }
  final pilihan = garis.isEmpty ? kotak : garis;
  return pilihan.length == 1 ? pilihan.single : null;
}

/// Kamera tetap menyala untuk barang berikutnya.
class LayarKamera extends StatefulWidget {
  const LayarKamera({
    super.key,
    required this.terbaca,
    this.jam = DateTime.now,
  });

  final Future<String?> Function(String kode) terbaca;
  final DateTime Function() jam;

  @override
  State<LayarKamera> createState() => _LayarKameraState();
}

class _LayarKameraState extends State<LayarKamera> {
  /// Kode yang sama baru dihitung lagi setelah hilang selama ini dari kamera.
  static const _jeda = Duration(milliseconds: 1200);

  final _kamera = MobileScannerController();
  late final AppLifecycleListener _siklus;
  String? _kode;
  DateTime? _terlihat;
  String? _hasil;
  bool _sibuk = false;
  bool _dariLuar = false;

  @override
  void initState() {
    super.initState();
    _siklus = AppLifecycleListener(
      onInactive: () => unawaited(_kamera.stop()),
      onHide: () => _dariLuar = true,
      onResume: () {
        // Pertanyaan izin juga membuat aplikasi berhenti sebentar. Yang
        // ditolak tidak langsung ditanyakan lagi, kecuali setelah kembali
        // dari pengaturan HP.
        final ditolak =
            _kamera.value.error?.errorCode ==
            MobileScannerErrorCode.permissionDenied;
        if (!ditolak || _dariLuar) unawaited(_nyalakan());
        _dariLuar = false;
      },
    );
  }

  @override
  void dispose() {
    _siklus.dispose();
    unawaited(_kamera.dispose());
    super.dispose();
  }

  Future<void> _nyalakan() async {
    if (!mounted || _kamera.value.isStarting) return;
    try {
      await _kamera.start();
    } on Exception {
      // Kesalahannya tampil lewat keadaan kamera.
    }
  }

  Future<void> _baca(BarcodeCapture tangkapan) async {
    final kode = pilihKode(tangkapan.barcodes);
    if (kode == null) return;
    final sekarang = widget.jam();
    final masihSama =
        kode == _kode &&
        _terlihat != null &&
        sekarang.difference(_terlihat!) < _jeda;
    if (kode == _kode) _terlihat = sekarang;
    // Dialog atau halaman lain sedang di depan kamera.
    final tertutup = !(ModalRoute.of(context)?.isCurrent ?? false);
    if (masihSama || _sibuk || tertutup) return;

    _kode = kode;
    _terlihat = sekarang;
    _sibuk = true;
    unawaited(HapticFeedback.mediumImpact());
    try {
      final hasil = await widget.terbaca(kode);
      if (mounted) setState(() => _hasil = hasil);
    } on Exception {
      if (mounted) kabari(context, 'Belum berhasil. Coba lagi.');
    } finally {
      _sibuk = false;
      // Kode yang sama masih di depan kamera saat dialognya ditutup.
      _terlihat = widget.jam();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan dengan kamera'),
        actions: [
          ValueListenableBuilder(
            valueListenable: _kamera,
            builder: (_, keadaan, _) {
              if (!keadaan.isRunning ||
                  keadaan.torchState == TorchState.unavailable) {
                return const SizedBox();
              }
              final nyala = keadaan.torchState == TorchState.on;
              return IconButton(
                onPressed: () => unawaited(_kamera.toggleTorch()),
                tooltip: nyala ? 'Matikan senter' : 'Nyalakan senter',
                icon: Icon(nyala ? Icons.flash_on : Icons.flash_off),
              );
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: MobileScanner(
              controller: _kamera,
              onDetect: (t) => unawaited(_baca(t)),
              onDetectError: (_, _) {},
              tapToFocus: true,
              errorBuilder: (_, e) => _TidakBisa(
                ditolak: e.errorCode == MobileScannerErrorCode.permissionDenied,
                cobaLagi: () => unawaited(_nyalakan()),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _hasil ??
                          'Arahkan kamera ke barcode. Kamera tetap menyala '
                              'untuk barang berikutnya.',
                      textAlign: TextAlign.center,
                      style: _hasil == null ? null : Huruf.judulKartu,
                    ),
                  ),
                  Tombol('Selesai', ditekan: () => Navigator.of(context).pop()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TidakBisa extends StatelessWidget {
  const _TidakBisa({required this.ditolak, required this.cobaLagi});

  final bool ditolak;
  final VoidCallback cobaLagi;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Text(
              ditolak ? 'Kamera belum diizinkan' : 'Kamera tidak bisa dibuka',
              style: Huruf.judulKartu,
              textAlign: TextAlign.center,
            ),
            Text(
              ditolak
                  ? 'Izinkan kamera untuk Kasirio di pengaturan HP, atau '
                        'ketik kodenya di kolom cari.'
                  : 'Tutup aplikasi lain yang memakai kamera, atau ketik '
                        'kodenya di kolom cari.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Tombol(
              'Coba lagi',
              jenis: JenisTombol.sekunder,
              penuh: false,
              ditekan: cobaLagi,
            ),
          ],
        ),
      ),
    );
  }
}

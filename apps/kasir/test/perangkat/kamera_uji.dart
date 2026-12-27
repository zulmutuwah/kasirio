import 'dart:async';

import 'package:kasir/tampilan/tampilan.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Kamera pura-pura. Pasang di `MobileScannerPlatform.instance`.
class KameraUji extends MobileScannerPlatform {
  final _kode = StreamController<BarcodeCapture?>.broadcast();
  final _senter = StreamController<TorchState>.broadcast();
  var ditolak = false;
  var menyala = false;
  var dinyalakan = 0;

  void lihat(List<Barcode> kode) => _kode.add(BarcodeCapture(barcodes: kode));

  @override
  Stream<BarcodeCapture?> get barcodesStream => _kode.stream;

  @override
  Stream<TorchState> get torchStateStream => _senter.stream;

  @override
  Stream<double> get zoomScaleStateStream => const Stream.empty();

  @override
  Widget buildCameraView() => const ColoredBox(color: Warna.teksKedua);

  @override
  Future<MobileScannerViewAttributes> start(StartOptions startOptions) async {
    dinyalakan++;
    if (ditolak) {
      throw const MobileScannerException(
        errorCode: MobileScannerErrorCode.permissionDenied,
      );
    }
    menyala = true;
    return const MobileScannerViewAttributes(
      cameraDirection: CameraFacing.back,
      currentTorchMode: TorchState.off,
      size: Size(480, 640),
    );
  }

  @override
  Future<void> stop() async => menyala = false;

  @override
  Future<void> toggleTorch() async => _senter.add(TorchState.on);

  @override
  Future<void> updateScanWindow(Rect? window) async {}

  @override
  Future<void> dispose() async => menyala = false;
}

Barcode barcode(String isi, [BarcodeFormat jenis = BarcodeFormat.ean13]) =>
    Barcode(rawValue: isi, format: jenis);

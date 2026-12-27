import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:kasir/data/tabel/printer.dart';
import 'package:kasir/perangkat/printer.dart';

/// Printer karangan. Isinya disimpan, dan keadaannya bisa diganti.
class PrinterUji implements JalurPrinter {
  SebabGagalCetak? sebab;

  /// Kalau terisi, printernya baru selesai setelah ini selesai.
  Completer<void>? tahan;
  final kiriman = <(String, String)>[];

  String get terakhir => kiriman.last.$2;

  @override
  Future<void> kirim(String alamat, List<int> isi) async {
    await tahan?.future;
    if (sebab case final sebab?) throw GagalCetak(sebab);
    kiriman.add((alamat, latin1.decode(isi)));
  }

  @override
  Future<void> periksa(String alamat) async {
    await tahan?.future;
    if (sebab case final sebab?) throw GagalCetak(sebab);
  }
}

/// Printer jaringan karangan di komputer ini.
class SoketUji {
  SoketUji._(this._server);

  final ServerSocket _server;
  final terima = <int>[];
  final _semua = <Socket>[];

  String get alamat => '127.0.0.1:${_server.port}';

  /// [jawab] adalah keadaan kertas setiap kali ditanya, atau kosong kalau
  /// printernya diam saja. Putus setelah menerima [putusSetelah] byte.
  static Future<SoketUji> buka({
    int? Function(int tanyaKe)? jawab,
    int? putusSetelah,
    bool macet = false,
  }) async {
    final uji = SoketUji._(
      await ServerSocket.bind(InternetAddress.loopbackIPv4, 0),
    );
    uji._server.listen((soket) {
      uji._semua.add(soket);
      soket.done.ignore();
      var tanya = 0;
      final langganan = soket.listen(
        (isi) {
          uji.terima.addAll(isi);
          if (putusSetelah != null && uji.terima.length >= putusSetelah) {
            soket.destroy();
            return;
          }
          for (var i = 0; i + 2 < isi.length; i++) {
            if (isi[i] == 0x10 && isi[i + 1] == 4 && isi[i + 2] == 4) {
              final jawaban = jawab?.call(tanya++);
              if (jawaban != null) soket.add([jawaban]);
            }
          }
        },
        onError: (Object _) {},
        onDone: soket.destroy,
      );
      if (macet) langganan.pause();
    });
    return uji;
  }

  Future<void> tutup() async {
    for (final s in _semua) {
      s.destroy();
    }
    await _server.close();
  }
}

/// Printer karangan yang dipilih dari daftar, seperti Bluetooth dan USB.
class PrinterCariUji extends PrinterUji implements PencariPrinter {
  List<PrinterDitemukan> ditemukan = [];
  SebabGagalCetak? halangan;

  /// Pengaturan perangkat yang dibuka: "izin" atau "bluetooth".
  final dibuka = <String>[];

  @override
  Future<List<PrinterDitemukan>> cari() async {
    if (halangan case final sebab?) throw GagalCetak(sebab);
    return ditemukan;
  }

  @override
  Future<void> bukaPengaturan({required bool izin}) async =>
      dibuka.add(izin ? 'izin' : 'bluetooth');
}

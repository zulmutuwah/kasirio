import 'dart:async';
import 'dart:io';
import 'dart:math';

import '../data/tabel/printer.dart';
import 'esc_pos.dart' as esc_pos;
import 'printer.dart';

/// Printer di WiFi atau kabel LAN yang sama.
class PrinterJaringan implements JalurPrinter {
  const PrinterJaringan({
    this.batasSambung = const Duration(seconds: 5),
    this.batasJawab = const Duration(milliseconds: 700),
    this.batasMacet = const Duration(seconds: 15),
    this.batasPastikan = const Duration(seconds: 5),
  });

  static const porta = 9100;

  final Duration batasSambung;

  /// Menunggu keadaan kertas. Banyak printer tidak pernah menjawabnya.
  final Duration batasJawab;

  /// Printer yang tidak menerima apa pun selama ini dianggap putus.
  final Duration batasMacet;

  /// Menunggu printer yang bisa menjawab memastikan semuanya diterima.
  final Duration batasPastikan;

  /// Alamat IP, boleh dengan porta. Kosong kalau salah tulis.
  static (String, int)? baca(String alamat) {
    final cocok = RegExp(r'^(\d{1,3}(?:\.\d{1,3}){3})(?::(\d{1,5}))?$')
        .firstMatch(alamat.trim());
    if (cocok == null) return null;
    final angka = cocok[1]!.split('.').map(int.parse).toList();
    final port = int.parse(cocok[2] ?? '$porta');
    if (angka.any((a) => a > 255) || port < 1 || port > 65535) return null;
    return (angka.join('.'), port);
  }

  @override
  Future<void> periksa(String alamat) => _pakai(alamat, (s) async {
    if (await s.kertasHabis(batasJawab) ?? false) {
      throw const GagalCetak(SebabGagalCetak.kertasHabis);
    }
  });

  @override
  Future<void> kirim(String alamat, List<int> isi) => _pakai(alamat, (s) async {
    final awal = await s.kertasHabis(batasJawab);
    if (awal ?? false) throw const GagalCetak(SebabGagalCetak.kertasHabis);
    // Sepotong demi sepotong, supaya struk panjang di printer lambat tidak
    // dianggap macet.
    for (var i = 0; i < isi.length; i += 1024) {
      await s
          .tulis(isi.sublist(i, min(i + 1024, isi.length)))
          .timeout(batasMacet);
    }
    if (awal != null && (await s.kertasHabis(batasPastikan) ?? false)) {
      throw const GagalCetak(SebabGagalCetak.kertasHabis);
    }
  });

  Future<void> _pakai(
    String alamat,
    Future<void> Function(_Saluran saluran) tugas,
  ) async {
    final tujuan = baca(alamat);
    if (tujuan == null) {
      throw const GagalCetak(SebabGagalCetak.tidakTersambung);
    }
    Socket? soket;
    try {
      soket = await Socket.connect(tujuan.$1, tujuan.$2, timeout: batasSambung);
      await tugas(_Saluran(soket));
      await soket.close().timeout(batasSambung);
    } on IOException {
      throw const GagalCetak(SebabGagalCetak.tidakTersambung);
    } on TimeoutException {
      throw const GagalCetak(SebabGagalCetak.tidakTersambung);
    } finally {
      soket?.destroy();
    }
  }
}

class _Saluran {
  _Saluran(this._soket) {
    _soket.listen(
      (isi) {
        for (final byte in isi) {
          final habis = esc_pos.kertasHabis(byte);
          if (habis != null && !(_menunggu?.isCompleted ?? true)) {
            _menunggu!.complete(habis);
          }
        }
      },
      onError: (Object _) => _putus(),
      onDone: _putus,
    );
    // Kesalahannya sudah diterima lewat [tulis].
    _soket.done.ignore();
  }

  final Socket _soket;
  Completer<bool>? _menunggu;
  bool _terputus = false;

  void _putus() {
    _terputus = true;
    if (!(_menunggu?.isCompleted ?? true)) {
      _menunggu!.completeError(const SocketException.closed());
    }
  }

  Future<void> tulis(List<int> isi) async {
    if (_terputus) throw const SocketException.closed();
    _soket.add(isi);
    await _soket.flush();
    if (_terputus) throw const SocketException.closed();
  }

  /// Kosong kalau printernya tidak menjawab dalam [batas].
  Future<bool?> kertasHabis(Duration batas) async {
    final jawaban = (_menunggu = Completer<bool>()).future;
    jawaban.ignore();
    await tulis(esc_pos.tanyaKertas).timeout(batas * 3);
    return jawaban
        .then<bool?>((habis) => habis)
        .timeout(batas, onTimeout: () => null);
  }
}

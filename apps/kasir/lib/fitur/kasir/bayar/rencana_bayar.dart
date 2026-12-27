import 'package:inti_dart/inti_dart.dart' hide Diskon;

import '../../../data/data_kasirio.dart';
import '../../../data/simpanan/simpanan_cara_bayar.dart';
import '../../../data/simpanan/simpanan_nota.dart';

enum CaraMelunasi { satu, dua, kasbon }

/// Pembayaran yang sedang diisi kasir, dan apa yang masih kurang.
class RencanaBayar {
  RencanaBayar({
    required this.total,
    required this.melunasi,
    required this.isi,
    this.adaPelanggan = false,
    this.tempoSah = true,
  });

  final int total;
  final CaraMelunasi melunasi;

  /// Menurut urutan di layar. Untuk kasbon, uang mukanya.
  final List<(CaraBayar, int)> isi;
  final bool adaPelanggan;
  final bool tempoSah;

  bool get kasbon => melunasi == CaraMelunasi.kasbon;

  /// Uang muka yang kosong tidak ikut disimpan.
  late final List<(CaraBayar, int)> _dipakai = total == 0
      ? const []
      : [
          for (final (cara, jumlah) in isi)
            if (!kasbon || jumlah > 0) (cara, jumlah),
        ];

  List<UangMasuk> get bayar => [
    for (final (cara, jumlah) in _dipakai)
      (caraBayarId: cara.id, jumlah: jumlah),
  ];

  int get _masuk => _dipakai.fold(0, (a, b) => a + b.$2);

  int get sisa => sisaTagihan(total, _masuk);
  int get kembalian => kembalianDari(total, _masuk);

  /// Kosong kalau notanya sudah bisa diselesaikan.
  late final String? masalah = _masalah();

  String? _masalah() {
    if (total == 0) return null;
    if (isi.isEmpty && !kasbon) return 'Pilih cara bayarnya dulu.';
    if (kasbon && !adaPelanggan) return 'Pilih pelanggan yang berhutang dulu.';
    if (!tempoSah) return 'Isi jatuh temponya, paling lama $tempoTerlama hari.';
    final masalah = periksaBayar(
      total: total,
      bayar: [for (final (cara, jumlah) in _dipakai) cara.menerima(jumlah)],
      kasbon: kasbon,
    );
    if (masalah == MasalahBayar.kurang) {
      return _masuk == 0
          ? 'Isi uang yang diterima dulu.'
          : 'Uangnya masih kurang ${tulisRupiah(sisa)}.';
    }
    return masalah?.pesan;
  }
}

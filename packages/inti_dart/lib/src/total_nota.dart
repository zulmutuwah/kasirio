import 'bulat.dart';
import 'persen.dart';

/// Potongan harga, untuk satu baris (per satuan) atau untuk seluruh nota.
sealed class Diskon {
  const Diskon();

  /// Potongan dari [harga] dalam rupiah, paling banyak sebesar [harga].
  int dari(int harga) {
    final nilai = _nilai(harga);
    tidakMinus(nilai, 'diskon');
    return nilai > harga ? harga : nilai;
  }

  int _nilai(int harga);
}

class DiskonPersen extends Diskon {
  const DiskonPersen(this.persen);

  final Persen persen;

  @override
  int _nilai(int harga) => persen.dari(harga);
}

class DiskonRupiah extends Diskon {
  const DiskonRupiah(this.rupiah);

  final int rupiah;

  @override
  int _nilai(int harga) => rupiah;
}

/// Semua bagian total nota, dalam rupiah bulat.
class TotalNota {
  /// Untuk membaca nota yang sudah tersimpan. Nota baru memakai
  /// [hitungTotalNota].
  const TotalNota({
    required this.subtotal,
    required this.diskon,
    required this.layanan,
    required this.pajak,
    required this.biayaLain,
    required this.pembulatan,
  });

  final int subtotal;
  final int diskon;
  final int layanan;
  final int pajak;
  final int biayaLain;
  final int pembulatan;

  int get total => subtotal - diskon + layanan + pajak + biayaLain + pembulatan;
}

/// Menghitung total nota menurut urutan di docs/ATURAN-BISNIS.md, bagian
/// "Total nota".
///
/// [kelipatan] nol berarti tanpa pembulatan.
TotalNota hitungTotalNota({
  required int subtotal,
  Diskon? diskon,
  Persen layanan = Persen.nol,
  Persen pajak = Persen.nol,
  int biayaLain = 0,
  int kelipatan = 0,
}) {
  tidakMinus(subtotal, 'subtotal');
  tidakMinus(biayaLain, 'biayaLain');
  tidakMinus(kelipatan, 'kelipatan');

  final nilaiDiskon = diskon?.dari(subtotal) ?? 0;
  final setelahDiskon = subtotal - nilaiDiskon;
  final nilaiLayanan = layanan.dari(setelahDiskon);
  final nilaiPajak = pajak.dari(setelahDiskon + nilaiLayanan);
  final sebelumPembulatan =
      setelahDiskon + nilaiLayanan + nilaiPajak + biayaLain;

  // Selalu ke atas. Sisa bagi nol berarti total sudah pas.
  final sisa = kelipatan == 0 ? 0 : sebelumPembulatan % kelipatan;

  return TotalNota(
    subtotal: subtotal,
    diskon: nilaiDiskon,
    layanan: nilaiLayanan,
    pajak: nilaiPajak,
    biayaLain: biayaLain,
    pembulatan: sisa == 0 ? 0 : kelipatan - sisa,
  );
}

import 'persen.dart';

/// Diskon untuk seluruh nota. Satu nota hanya punya satu.
sealed class DiskonNota {
  const DiskonNota();

  int _nilai(int subtotal);
}

class DiskonPersen extends DiskonNota {
  const DiskonPersen(this.persen);

  final Persen persen;

  @override
  int _nilai(int subtotal) => persen.dari(subtotal);
}

class DiskonRupiah extends DiskonNota {
  const DiskonRupiah(this.rupiah);

  final int rupiah;

  @override
  int _nilai(int subtotal) => rupiah;
}

/// Semua bagian total nota, dalam rupiah bulat.
class TotalNota {
  const TotalNota._({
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
  DiskonNota? diskon,
  Persen layanan = Persen.nol,
  Persen pajak = Persen.nol,
  int biayaLain = 0,
  int kelipatan = 0,
}) {
  _tidakMinus(subtotal, 'subtotal');
  _tidakMinus(biayaLain, 'biayaLain');
  _tidakMinus(kelipatan, 'kelipatan');

  var nilaiDiskon = diskon?._nilai(subtotal) ?? 0;
  _tidakMinus(nilaiDiskon, 'diskon');
  if (nilaiDiskon > subtotal) nilaiDiskon = subtotal;

  final setelahDiskon = subtotal - nilaiDiskon;
  final nilaiLayanan = layanan.dari(setelahDiskon);
  final nilaiPajak = pajak.dari(setelahDiskon + nilaiLayanan);
  final sebelumPembulatan =
      setelahDiskon + nilaiLayanan + nilaiPajak + biayaLain;

  // Selalu ke atas. Sisa bagi nol berarti total sudah pas.
  final sisa = kelipatan == 0 ? 0 : sebelumPembulatan % kelipatan;

  return TotalNota._(
    subtotal: subtotal,
    diskon: nilaiDiskon,
    layanan: nilaiLayanan,
    pajak: nilaiPajak,
    biayaLain: biayaLain,
    pembulatan: sisa == 0 ? 0 : kelipatan - sisa,
  );
}

void _tidakMinus(int nilai, String nama) {
  if (nilai < 0) throw ArgumentError.value(nilai, nama, 'tidak boleh minus');
}

import 'bulat.dart';
import 'jumlah.dart';
import 'total_nota.dart';

/// Harga satu baris nota.
class HargaBaris {
  const HargaBaris._({
    required this.harga,
    required this.diskon,
    required this.jumlah,
    required this.subtotalBarang,
    required this.tambahan,
  });

  /// Harga per satuan sebelum diskon.
  final int harga;

  /// Diskon per satuan, dalam rupiah.
  final int diskon;
  final Jumlah jumlah;

  /// Subtotal tanpa tambahan.
  final int subtotalBarang;
  final int tambahan;

  int get hargaSetelahDiskon => harga - diskon;
  int get subtotal => subtotalBarang + tambahan;
}

/// Menghitung satu baris: (harga − diskon) × jumlah + tambahan.
///
/// [diskon] berlaku per satuan dan paling banyak sebesar [harga]. [tambahan]
/// adalah jumlah subtotal semua tambahan, dan tidak ikut didiskon.
HargaBaris hitungBaris({
  required int harga,
  required Jumlah jumlah,
  Diskon? diskon,
  int tambahan = 0,
}) {
  tidakMinus(harga, 'harga');
  tidakMinus(tambahan, 'tambahan');
  final nilaiDiskon = diskon?.dari(harga) ?? 0;
  return HargaBaris._(
    harga: harga,
    diskon: nilaiDiskon,
    jumlah: jumlah,
    subtotalBarang: jumlah.kali(harga - nilaiDiskon),
    tambahan: tambahan,
  );
}

/// Jual menurut nominal: jumlahnya dihitung dari uang yang diketik, dan yang
/// ditagih tetap tepat sebesar [nominal].
HargaBaris hitungBarisNominal({required int harga, required int nominal}) {
  if (harga <= 0) throw ArgumentError.value(harga, 'harga', 'harus diisi');
  if (nominal <= 0) {
    throw ArgumentError.value(nominal, 'nominal', 'harus diisi');
  }
  final perseribu = bagian(nominal, 1000, harga);
  return HargaBaris._(
    harga: harga,
    diskon: 0,
    jumlah: Jumlah(perseribu == 0 ? 1 : perseribu),
    subtotalBarang: nominal,
    tambahan: 0,
  );
}

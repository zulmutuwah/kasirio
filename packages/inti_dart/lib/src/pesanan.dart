import 'jumlah.dart';
import 'total_nota.dart';

/// Satu baris di pesanan tertahan.
class BarisPesanan {
  const BarisPesanan({
    required this.barang,
    required this.jumlah,
    this.diskon,
    this.hargaSementara,
    this.nominal,
    this.catatan,
  });

  /// Penanda barang yang sama. Baris dengan penanda sama digabung.
  final String barang;
  final Jumlah jumlah;
  final Diskon? diskon;
  final int? hargaSementara;

  /// Diisi kalau dijual menurut nominal.
  final int? nominal;
  final String? catatan;
}

/// Memisah barang yang dibayar sekarang dari pesanan.
///
/// [dibayar] diisi per baris, urut seperti [pesanan]. Diskon baris di nota yang
/// dipisah dikosongkan, dan sisa pesanan tidak berubah. Yang memanggil
/// mengosongkan diskon nota, layanan, dan biaya di nota yang dipisah, serta
/// mengembalikan pajaknya ke bawaan.
({List<BarisPesanan> dipisah, List<BarisPesanan> sisa}) pisahNota(
  List<BarisPesanan> pesanan,
  List<Jumlah> dibayar,
) {
  if (dibayar.length != pesanan.length) {
    throw ArgumentError('Isi dibayar harus sebanyak baris pesanan.');
  }
  final dipisah = <BarisPesanan>[];
  final sisa = <BarisPesanan>[];
  for (final (i, b) in pesanan.indexed) {
    final ambil = dibayar[i];
    if (ambil > b.jumlah) {
      throw ArgumentError.value(ambil, 'dibayar', 'melebihi isi pesanan');
    }
    // Harga nominal hanya berlaku untuk jumlah utuhnya.
    BarisPesanan salin(Jumlah jumlah, Diskon? diskon) => BarisPesanan(
      barang: b.barang,
      jumlah: jumlah,
      diskon: diskon,
      hargaSementara: b.hargaSementara,
      nominal: jumlah == b.jumlah ? b.nominal : null,
      catatan: b.catatan,
    );
    if (ambil > Jumlah.nol) dipisah.add(salin(ambil, null));
    if (ambil < b.jumlah) sisa.add(salin(b.jumlah - ambil, b.diskon));
  }
  return (dipisah: dipisah, sisa: sisa);
}

/// Menggabungkan beberapa pesanan. Barang yang sama dijumlahkan.
///
/// Barang di `kembaliBawaan` kehilangan diskon, harga sementara, dan
/// catatannya. Yang memanggil mengisi lagi diskon bawaan barangnya, dan
/// mengembalikan diskon nota, layanan, pajak, dan biaya ke bawaan.
({List<BarisPesanan> baris, Set<String> kembaliBawaan}) gabungPesanan(
  List<List<BarisPesanan>> pesanan,
) {
  final hasil = <String, BarisPesanan>{};
  final kembali = <String>{};
  for (final b in pesanan.expand((p) => p)) {
    final lama = hasil[b.barang];
    if (lama == null) {
      hasil[b.barang] = b;
    } else {
      kembali.add(b.barang);
      hasil[b.barang] = BarisPesanan(
        barang: b.barang,
        jumlah: lama.jumlah + b.jumlah,
      );
    }
  }
  return (baris: [...hasil.values], kembaliBawaan: kembali);
}

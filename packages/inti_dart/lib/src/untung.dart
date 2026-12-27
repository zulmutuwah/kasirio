import 'bulat.dart';
import 'jumlah.dart';
import 'modal.dart';
import 'total_nota.dart';

/// Satu baris nota yang sudah dihitung harga dan modalnya.
class BarisTerjual {
  const BarisTerjual({
    required this.jumlah,
    required this.subtotal,
    required this.modal,
    this.modalTambahan = 0,
  });

  final Jumlah jumlah;

  /// Subtotal baris, termasuk tambahan.
  final int subtotal;

  /// Modal barang utamanya. Kosong (null) kalau modalnya tidak diketahui,
  /// yaitu penjualan lewat "Ketik harga saja".
  final List<BagianModal>? modal;
  final int modalTambahan;

  bool get modalDiketahui => modal != null;

  /// Kosong kalau modalnya tidak diketahui.
  int? get untung => switch (modal) {
    null => null,
    final m => subtotal - jumlahModal(m) - modalTambahan,
  };
}

/// Untung nota sebelum MDR dan komisi. Pajak dan biaya lain tidak ikut.
///
/// Baris yang modalnya tidak diketahui tidak dihitung, begitu juga bagiannya
/// dari diskon nota, layanan, dan pembulatan.
int untungNota(TotalNota total, List<BarisTerjual> baris) {
  periksaSubtotal(total, baris);
  var untung = 0;
  var subtotal = 0;
  for (final b in baris) {
    untung += b.untung ?? 0;
    if (b.modalDiketahui) subtotal += b.subtotal;
  }
  return untung +
      untungBagianNota(
        total,
        subtotal,
        habis: baris.any((b) => b.modalDiketahui),
      );
}

/// Untung yang dipakai laporan.
int untungBersih({required int untungNota, int mdr = 0, int komisi = 0}) {
  tidakMinus(mdr, 'mdr');
  tidakMinus(komisi, 'komisi');
  return untungNota - mdr - komisi;
}

/// Layanan dan pembulatan dikurangi diskon nota, untuk barang seharga
/// [subtotal]. Dipakai juga oleh retur.
int untungBagianNota(TotalNota total, int subtotal, {required bool habis}) {
  int b(int nilai) => bagianNota(nilai, total, subtotal, habis: habis);
  return b(total.layanan) + b(total.pembulatan) - b(total.diskon);
}

/// Bagian [nilai] untuk barang seharga [subtotal]. Kalau semua barang gratis,
/// tidak ada dasar pembagiannya, jadi seluruhnya ikut saat [habis].
int bagianNota(
  int nilai,
  TotalNota total,
  int subtotal, {
  required bool habis,
}) => total.subtotal == 0
    ? (habis ? nilai : 0)
    : bagian(nilai, subtotal, total.subtotal);

void periksaSubtotal(TotalNota total, List<BarisTerjual> baris) {
  final jumlah = baris.fold(0, (a, b) => a + b.subtotal);
  if (jumlah != total.subtotal) {
    throw ArgumentError.value(jumlah, 'baris', 'berbeda dari subtotal nota');
  }
}

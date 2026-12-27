import 'bulat.dart';

/// Jumlah dari banyak nota. Nota batal dan retur bernilai minus, jadi cukup
/// ikut dijumlahkan.
class AngkaPenjualan {
  const AngkaPenjualan({
    required this.transaksi,
    required this.omzet,
    this.pajak = 0,
    this.biayaLain = 0,
    this.modal = 0,
    this.untungNota = 0,
    this.mdr = 0,
  });

  /// Nota penjualan saja, tanpa batal dan retur.
  final int transaksi;
  final int omzet;
  final int pajak;
  final int biayaLain;

  /// Hanya barang yang modalnya diketahui.
  final int modal;

  /// Sebelum dikurangi [mdr].
  final int untungNota;
  final int mdr;

  /// Untung bersih. Komisi menyusul.
  int get untung => untungNota - mdr;

  /// Penjualan yang untungnya tidak dihitung karena modalnya tidak diketahui,
  /// sesudah bagiannya dari diskon nota, layanan, dan pembulatan.
  int get tanpaModal => omzet - pajak - biayaLain - modal - untungNota;

  int get rataRata => bagian(omzet, 1, transaksi);
}

/// Naik atau turunnya dalam persen bulat. Kosong kalau sebelumnya nol atau
/// minus, karena tidak ada dasar perbandingannya.
int? persenBerubah(int kini, int lalu) =>
    lalu <= 0 ? null : bagian(kini - lalu, 100, lalu);

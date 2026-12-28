import 'package:inti_dart/inti_dart.dart' hide Diskon;

import 'rincian_shift.dart';

/// Nilai saringan cara bayar untuk bagian yang dikasbonkan.
const caraKasbon = 'kasbon';

/// [masa] kosong berarti sejak nota pertama. [cara] adalah ID cara bayar atau
/// [caraKasbon].
typedef MintaLaporan = ({
  Masa? masa,
  String? stafId,
  String? cara,

  /// Kosong berarti tidak dipecah.
  PecahanMasa? pecah,

  /// Banyaknya barang terlaris.
  int barang,

  /// Dibandingkan dengan masa sebelumnya. Hanya kalau [masa] terisi.
  bool banding,
});

/// Jumlah semua nota di satu masa, sesuai yang boleh dilihat pembacanya.
class AngkaLaporan {
  const AngkaLaporan(
    this._angka, {
    required this.dibatalkan,
    required this.diretur,
    required this.bermodalNol,
    required this._lihatModal,
  });

  final AngkaPenjualan _angka;
  final bool _lihatModal;

  /// Banyaknya nota batal dan nota retur.
  final int dibatalkan;
  final int diretur;

  /// Penjualan barang yang harga belinya Rp 0. Untungnya tetap dihitung,
  /// karena barangnya bisa memang gratis.
  final int bermodalNol;

  int get transaksi => _angka.transaksi;
  int get omzet => _angka.omzet;
  int get pajak => _angka.pajak;
  int get biayaLain => _angka.biayaLain;
  int get rataRata => _angka.rataRata;

  /// Kosong tanpa izin melihat modal.
  AngkaPenjualan? get laba => _lihatModal ? _angka : null;
}

typedef CaraLaporan = ({String id, String nama, int jumlah, int banyak});

/// [jumlah] per seribu satuan terkecil. [omzet] sebelum diskon nota, layanan,
/// dan pajak.
typedef BarangTerjual = ({
  String nama,
  String? satuan,
  int jumlah,
  int omzet,
  bool tanpaModal,
});

/// [nota] menghitung semua jenis nota, termasuk batal dan retur.
typedef AngkaMasa = ({
  Masa masa,
  int nota,
  int transaksi,
  int omzet,
  int? untung,
});

class LaporanPenjualan {
  const LaporanPenjualan({
    required this.masa,
    required this.angka,
    required this.lalu,
    required this.perCara,
    required this.barang,
    required this.perMasa,
    required this.adaTersembunyi,
  });

  /// Kosong kalau diminta sejak nota pertama, dan notanya belum ada.
  final Masa? masa;
  final AngkaLaporan angka;
  final ({Masa masa, AngkaLaporan angka})? lalu;

  /// Jumlah semuanya sama dengan omzet.
  final List<CaraLaporan> perCara;

  /// Dari yang paling banyak terjual.
  final List<BarangTerjual> barang;

  /// Termasuk yang tidak ada notanya.
  final List<AngkaMasa> perMasa;

  /// Ada nota di shift yang masih berjalan yang tidak ikut dihitung, karena
  /// hitungan lacinya disembunyikan dari pembacanya.
  final bool adaTersembunyi;

  int get kasbonBaru => perCara
      .where((c) => c.id == caraKasbon)
      .fold(0, (jumlah, c) => jumlah + c.jumlah);
}

/// Sisa kasbon satu nota.
typedef KasbonDekat = ({
  String notaId,
  String pelanggan,
  int sisa,
  DateTime? jatuhTempo,
});

typedef PilihanSaring = ({Map<String, String> staf, Map<String, String> cara});

class LaporanShift {
  const LaporanShift({
    required this.banyak,
    required this.kurang,
    required this.lebih,
    required this.penjualanTunai,
    required this.daftar,
  });

  final int banyak;

  /// Dipisah, supaya yang kurang tidak tertutup oleh yang lebih. Keduanya
  /// positif.
  final int kurang;
  final int lebih;
  final int penjualanTunai;
  final List<RingkasShift> daftar;
}

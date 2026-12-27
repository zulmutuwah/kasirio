import 'dart:math';

import 'bulat.dart';
import 'persen.dart';

/// Uang yang diterima lewat satu cara bayar.
class Bayar {
  const Bayar.tunai(this.jumlah)
    : tunai = true,
      mdrPersen = Persen.nol,
      mdrRupiah = 0;

  const Bayar.selainTunai(
    this.jumlah, {
    this.mdrPersen = Persen.nol,
    this.mdrRupiah = 0,
  }) : tunai = false;

  final int jumlah;
  final bool tunai;
  final Persen mdrPersen;
  final int mdrRupiah;

  bool get berMdr => mdrPersen != Persen.nol || mdrRupiah > 0;
}

/// Alasan pembayaran belum bisa diselesaikan.
enum MasalahBayar {
  kurang,

  /// Bayaran selain tunai lebih besar daripada yang harus dibayar.
  melebihiTotal,

  /// Cara ber-MDR harus tepat sebesar sisa tagihannya.
  mdrHarusPas,

  /// Bagi dua: keduanya harus diisi.
  adaYangNol,

  /// Bagi dua: yang pertama harus kurang dari total.
  pertamaHarusKurang,
  uangMukaHarusKurang,
  kasbonTanpaMdr,
}

class HasilBayar {
  const HasilBayar._({
    required this.diterima,
    required this.mdr,
    required this.kembalian,
    required this.sisaKasbon,
    required this.tunaiMasuk,
  });

  /// Per cara bayar, sudah dikurangi kembalian. Jumlahnya ditambah
  /// [sisaKasbon] sama dengan total nota.
  final List<int> diterima;

  /// Potongan per cara bayar.
  final List<int> mdr;
  final int kembalian;
  final int sisaKasbon;

  /// Yang masuk hitungan laci.
  final int tunaiMasuk;

  int get totalMdr => mdr.fold(0, (a, b) => a + b);
}

/// Kosong kalau pembayarannya sudah benar.
///
/// [bayar] berisi satu atau dua cara, menurut urutan di layar. Untuk [kasbon],
/// isinya uang muka dan boleh kosong.
MasalahBayar? periksaBayar({
  required int total,
  required List<Bayar> bayar,
  bool kasbon = false,
}) {
  tidakMinus(total, 'total');
  if (bayar.length > 2) {
    throw ArgumentError.value(bayar.length, 'bayar', 'paling banyak dua');
  }
  for (final b in bayar) {
    tidakMinus(b.jumlah, 'jumlah');
    tidakMinus(b.mdrRupiah, 'mdrRupiah');
  }
  final masuk = _jumlah(bayar);

  if (kasbon && bayar.any((b) => b.berMdr)) return MasalahBayar.kasbonTanpaMdr;
  if (bayar.length == 2 && bayar.any((b) => b.jumlah == 0)) {
    return MasalahBayar.adaYangNol;
  }
  if (kasbon) return masuk < total ? null : MasalahBayar.uangMukaHarusKurang;
  if (bayar.length == 2 && bayar.first.jumlah >= total) {
    return MasalahBayar.pertamaHarusKurang;
  }
  if (masuk < total) return MasalahBayar.kurang;

  final kembalian = masuk - total;
  if (kembalian == 0) return null;
  if (bayar.length == 2 && bayar.last.berMdr) return MasalahBayar.mdrHarusPas;
  // Kembalian hanya dari tunai, dan tunainya tidak boleh kembali semua.
  final tunai = _jumlah(bayar.where((b) => b.tunai));
  if (tunai == 0 || (bayar.length == 2 && tunai <= kembalian)) {
    return MasalahBayar.melebihiTotal;
  }
  return null;
}

/// Kembalian, MDR, dan sisa kasbon. Panggil [periksaBayar] lebih dulu, karena
/// pembayaran yang salah ditolak di sini.
HasilBayar hitungBayar({
  required int total,
  required List<Bayar> bayar,
  bool kasbon = false,
}) {
  final masalah = periksaBayar(total: total, bayar: bayar, kasbon: kasbon);
  if (masalah != null) {
    throw ArgumentError.value(masalah, 'bayar', 'belum benar');
  }
  final kembalian = max(0, _jumlah(bayar) - total);

  final diterima = [for (final b in bayar) b.jumlah];
  var sisa = kembalian;
  for (var i = bayar.length - 1; i >= 0; i--) {
    if (!bayar[i].tunai) continue;
    final ambil = min(sisa, diterima[i]);
    diterima[i] -= ambil;
    sisa -= ambil;
  }

  var tunaiMasuk = 0;
  final mdr = <int>[];
  for (final (i, b) in bayar.indexed) {
    if (b.tunai) tunaiMasuk += diterima[i];
    mdr.add(diterima[i] == 0 ? 0 : b.mdrPersen.dari(diterima[i]) + b.mdrRupiah);
  }
  return HasilBayar._(
    diterima: diterima,
    mdr: mdr,
    kembalian: kembalian,
    sisaKasbon: kasbon ? total - _jumlah(bayar) : 0,
    tunaiMasuk: tunaiMasuk,
  );
}

int _jumlah(Iterable<Bayar> bayar) => bayar.fold(0, (a, b) => a + b.jumlah);

/// Yang masih harus dibayar setelah menerima [diterima]. Tidak pernah minus.
int sisaTagihan(int total, int diterima) => max(0, total - diterima);

/// Kembalian dari [diterima], untuk ditampilkan selama kasir mengetik.
int kembalianDari(int total, int diterima) => max(0, diterima - total);

/// Uang yang mungkin diserahkan pembeli, paling banyak empat pilihan: [total]
/// dibulatkan ke atas ke lembar uang. Tidak termasuk uang pas.
List<int> uangCepat(int total) {
  tidakMinus(total, 'total');
  if (total == 0) return const [];
  final pilihan = {
    for (final lembar in const [5000, 10000, 20000, 50000, 100000])
      (total + lembar - 1) ~/ lembar * lembar,
  }..remove(total);
  return (pilihan.toList()..sort()).take(4).toList();
}

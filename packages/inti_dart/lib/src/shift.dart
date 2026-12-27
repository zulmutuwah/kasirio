import 'bulat.dart';

enum JenisGerakan {
  uangAwal(menambah: true),

  /// Hanya bagian tunai, sudah dikurangi kembalian. Termasuk uang muka kasbon.
  penjualan(menambah: true),

  /// Pembayaran kasbon lama dengan tunai.
  kasbon(menambah: true),
  kasMasuk(menambah: true),
  kasKeluar(menambah: false),

  /// Uang tunai yang dikembalikan karena batal atau retur.
  pengembalian(menambah: false),

  /// Pembelian tunai yang diambil dari laci.
  pembelian(menambah: false);

  const JenisGerakan({required this.menambah});

  final bool menambah;
}

/// Satu gerakan uang laci. [jumlah] selalu ditulis positif.
typedef GerakanLaci = ({JenisGerakan jenis, int jumlah});

/// Saldo laci setelah setiap gerakan.
List<int> saldoLaci(List<GerakanLaci> gerakan) {
  final hasil = <int>[];
  var saldo = 0;
  for (final g in gerakan) {
    tidakMinus(g.jumlah, 'jumlah');
    saldo += g.jenis.menambah ? g.jumlah : -g.jumlah;
    hasil.add(saldo);
  }
  return hasil;
}

/// Uang yang seharusnya ada di laci.
int isiLaci(List<GerakanLaci> gerakan) => saldoLaci(gerakan).lastOrNull ?? 0;

/// Jumlah uang tiap jenis gerakan, selalu positif. Jenis yang tidak ada
/// gerakannya tidak ikut.
Map<JenisGerakan, int> jumlahPerJenis(List<GerakanLaci> gerakan) {
  final hasil = <JenisGerakan, int>{};
  for (final g in gerakan) {
    tidakMinus(g.jumlah, 'jumlah');
    hasil[g.jenis] = (hasil[g.jenis] ?? 0) + g.jumlah;
  }
  return hasil;
}

/// Menutup shift. `selisih` minus berarti uangnya kurang. `diambil` adalah
/// uang yang tidak ditinggal untuk shift berikutnya.
({int seharusnya, int selisih, int diambil}) hitungTutupShift({
  required List<GerakanLaci> gerakan,
  required int terhitung,
  required int ditinggal,
}) {
  tidakMinus(terhitung, 'terhitung');
  tidakMinus(ditinggal, 'ditinggal');
  if (ditinggal > terhitung) {
    throw ArgumentError.value(ditinggal, 'ditinggal', 'melebihi isi laci');
  }
  final seharusnya = isiLaci(gerakan);
  return (
    seharusnya: seharusnya,
    selisih: terhitung - seharusnya,
    diambil: terhitung - ditinggal,
  );
}

/// Jumlah uang dari banyaknya lembar atau koin tiap pecahan.
int hitungLembar(Map<int, int> lembar) {
  var total = 0;
  for (final MapEntry(key: pecahan, value: banyak) in lembar.entries) {
    tidakMinus(pecahan, 'pecahan');
    tidakMinus(banyak, 'banyak');
    total += pecahan * banyak;
  }
  return total;
}

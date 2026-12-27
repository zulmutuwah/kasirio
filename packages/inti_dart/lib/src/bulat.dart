/// Bagian dari [nilai] sebesar [ambil] per [jumlah], dibulatkan ke rupiah
/// terdekat. Pecahan tepat setengah dibulatkan ke atas.
///
/// Memakai BigInt karena rupiah dikali rupiah bisa melewati batas int.
int bagian(int nilai, int ambil, int jumlah) {
  if (jumlah == 0) return 0;
  final dua = BigInt.two;
  final penyebut = BigInt.from(jumlah);
  final pembilang = BigInt.from(nilai) * BigInt.from(ambil);
  // `~/` memotong ke arah nol. Untuk nilai minus, misalnya pembulatan ke bawah,
  // hasilnya harus ke bawah.
  final atas = pembilang * dua + penyebut;
  final bawah = penyebut * dua;
  return ((atas - atas % bawah) ~/ bawah).toInt();
}

/// Membagi [nilai] menurut [jumlah] masing-masing. Hasilnya selalu berjumlah
/// persis [nilai], kecuali semua jumlahnya nol.
List<int> sebar(int nilai, List<int> jumlah) {
  final semua = jumlah.fold(0, (a, b) => a + b);
  final hasil = <int>[];
  var sampai = 0;
  var terbagi = 0;
  for (final j in jumlah) {
    sampai += j;
    final kumulatif = bagian(nilai, sampai, semua);
    hasil.add(kumulatif - terbagi);
    terbagi = kumulatif;
  }
  return hasil;
}

void tidakMinus(int nilai, String nama) {
  if (nilai < 0) throw ArgumentError.value(nilai, nama, 'tidak boleh minus');
}

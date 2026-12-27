import 'package:inti_dart/inti_dart.dart';

const _bulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

String _pendek(int bulan) => _bulan[bulan - 1].substring(0, 3);

/// Tanggal di jam perangkat, misalnya "26 Des 2026".
String tulisTanggal(DateTime waktu) {
  final w = waktu.toLocal();
  return '${tulisHari(w)} ${w.year}';
}

/// Tanpa tahun, misalnya "26 Des".
String tulisHari(DateTime waktu) {
  final w = waktu.toLocal();
  return '${w.day} ${_pendek(w.month)}';
}

/// Misalnya "Desember 2026".
String tulisBulan(DateTime waktu) {
  final w = waktu.toLocal();
  return '${_bulan[w.month - 1]} ${w.year}';
}

/// Misalnya "15.04".
String tulisJam(DateTime waktu) {
  final w = waktu.toLocal();
  String dua(int angka) => '$angka'.padLeft(2, '0');
  return '${dua(w.hour)}.${dua(w.minute)}';
}

/// Tanggal dan jam, misalnya "26 Des 2026, 15.04".
String tulisWaktu(DateTime waktu) =>
    '${tulisTanggal(waktu)}, ${tulisJam(waktu)}';

/// Satu tanggal, atau "20 Des sampai 26 Des 2026".
String tulisMasa(Masa masa) {
  final awal = masa.mulai;
  final akhir = masa.hariTerakhir;
  if (masa.banyakHari <= 1) return tulisTanggal(awal);
  final mulai = awal.year == akhir.year ? tulisHari(awal) : tulisTanggal(awal);
  return '$mulai sampai ${tulisTanggal(akhir)}';
}

/// Nama singkat satu potongan masa, untuk grafik.
String tulisPotongan(Masa masa, PecahanMasa pecahan) => switch (pecahan) {
  PecahanMasa.jam => tulisJam(masa.mulai),
  PecahanMasa.hari => tulisHari(masa.mulai),
  PecahanMasa.bulan => '${_pendek(masa.mulai.month)} ${masa.mulai.year}',
  PecahanMasa.tahun => '${masa.mulai.year}',
};

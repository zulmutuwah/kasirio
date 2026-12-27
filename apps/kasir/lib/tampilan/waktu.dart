const _bulan = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Tanggal di jam perangkat, misalnya "26 Des 2026".
String tulisTanggal(DateTime waktu) {
  final w = waktu.toLocal();
  return '${w.day} ${_bulan[w.month - 1]} ${w.year}';
}

/// Tanggal dan jam, misalnya "26 Des 2026, 15.04".
String tulisWaktu(DateTime waktu) {
  final w = waktu.toLocal();
  String dua(int angka) => '$angka'.padLeft(2, '0');
  return '${tulisTanggal(w)}, ${dua(w.hour)}.${dua(w.minute)}';
}

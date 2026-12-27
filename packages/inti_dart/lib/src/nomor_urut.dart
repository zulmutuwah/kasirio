/// Kapan nomor urut struk mulai lagi dari 1.
enum UlangNomor { harian, mingguan, bulanan, tahunan, tidakPernah }

/// Nomor urut struk berikutnya. Waktunya memakai jam setempat.
///
/// [terakhir] dan [waktuTerakhir] kosong kalau belum ada nota, atau kalau
/// nomornya baru saja dimulai lagi dari 1 oleh kasir.
int nomorUrutBerikutnya({
  required UlangNomor ulang,
  required DateTime sekarang,
  int? terakhir,
  DateTime? waktuTerakhir,
}) {
  if (terakhir == null || waktuTerakhir == null) return 1;
  final sama = _awal(ulang, waktuTerakhir) == _awal(ulang, sekarang);
  return sama ? terakhir + 1 : 1;
}

/// Tanggal pertama dari masa yang memuat [waktu]. Memakai UTC hanya sebagai
/// penanda tanggal, supaya pergantian jam setempat tidak berpengaruh.
DateTime? _awal(UlangNomor ulang, DateTime waktu) => switch (ulang) {
  UlangNomor.harian => DateTime.utc(waktu.year, waktu.month, waktu.day),
  UlangNomor.mingguan => DateTime.utc(
    waktu.year,
    waktu.month,
    waktu.day - (waktu.weekday - DateTime.monday),
  ),
  UlangNomor.bulanan => DateTime.utc(waktu.year, waktu.month),
  UlangNomor.tahunan => DateTime.utc(waktu.year),
  UlangNomor.tidakPernah => null,
};

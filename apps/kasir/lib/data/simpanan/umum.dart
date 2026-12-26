/// Simpanan ditolak karena melanggar aturan. [pesan] boleh ditampilkan.
class TidakBisaDisimpan implements Exception {
  const TidakBisaDisimpan(this.pesan);

  final String pesan;

  @override
  String toString() => 'TidakBisaDisimpan: $pesan';
}

/// Perangkat ini milik toko mana.
class Tempat {
  const Tempat({
    required this.usahaId,
    required this.tokoId,
    required this.perangkatId,
  });

  final String usahaId;
  final String tokoId;
  final String perangkatId;
}

/// Siapa yang melakukan, dan siapa yang menyetujui dengan PIN kalau perlu.
class Pelaku {
  const Pelaku(this.stafId, {this.disetujuiOleh});

  final String stafId;
  final String? disetujuiOleh;
}

String wajibDiisi(String teks, String pesan) {
  final rapi = teks.trim();
  if (rapi.isEmpty) throw TidakBisaDisimpan(pesan);
  return rapi;
}

/// Isian yang hanya berisi spasi dianggap kosong.
String? bolehKosong(String? teks) {
  final rapi = teks?.trim() ?? '';
  return rapi.isEmpty ? null : rapi;
}

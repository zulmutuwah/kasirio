enum PecahanMasa { jam, hari, bulan, tahun }

/// Rentang waktu laporan, menurut jam setempat di toko.
class Masa {
  /// [sampai] tidak termasuk.
  Masa(this.mulai, this.sampai) {
    if (mulai.isUtc || sampai.isUtc) {
      throw ArgumentError('Masa memakai jam setempat, bukan UTC.');
    }
    if (sampai.isBefore(mulai)) {
      throw ArgumentError.value(sampai, 'sampai', 'lebih awal dari mulai');
    }
  }

  factory Masa.hari(DateTime hari) => Masa.antara(hari, hari);

  /// Dari tanggal [awal] sampai tanggal [akhir], keduanya termasuk.
  factory Masa.antara(DateTime awal, DateTime akhir) => Masa(
    DateTime(awal.year, awal.month, awal.day),
    DateTime(akhir.year, akhir.month, akhir.day + 1),
  );

  factory Masa.bulan(int tahun, int bulan) =>
      Masa(DateTime(tahun, bulan), DateTime(tahun, bulan + 1));

  factory Masa.tahun(int tahun) => Masa(DateTime(tahun), DateTime(tahun + 1));

  final DateTime mulai;
  final DateTime sampai;

  /// Tanggal terakhir yang termasuk.
  DateTime get hariTerakhir =>
      DateTime(mulai.year, mulai.month, mulai.day + banyakHari - 1);

  /// Hari yang baru terisi sebagian tetap dihitung satu.
  int get banyakHari => _banyakHari(sampai);

  int _banyakHari(DateTime akhir) {
    final utuh = _tanggal(akhir).difference(_tanggal(mulai)).inDays;
    final tepat = akhir == DateTime(akhir.year, akhir.month, akhir.day);
    return tepat ? utuh : utuh + 1;
  }

  /// Potongan yang berurutan, termasuk yang tidak ada isinya.
  List<Masa> pecah(PecahanMasa pecahan) {
    final hasil = <Masa>[];
    var awal = mulai;
    for (var i = 1; awal.isBefore(sampai); i++) {
      var akhir = switch (pecahan) {
        PecahanMasa.jam => DateTime(mulai.year, mulai.month, mulai.day, i),
        PecahanMasa.hari => DateTime(mulai.year, mulai.month, mulai.day + i),
        PecahanMasa.bulan => DateTime(mulai.year, mulai.month + i),
        PecahanMasa.tahun => DateTime(mulai.year + i),
      };
      if (akhir.isAfter(sampai)) akhir = sampai;
      if (!akhir.isAfter(awal)) continue;
      hasil.add(Masa(awal, akhir));
      awal = akhir;
    }
    return hasil;
  }

  /// Masa sebelumnya yang sama panjang. Kalau masa ini masih berjalan,
  /// pembandingnya juga hanya sampai jam yang sama.
  Masa sebelumnya(DateTime kini) {
    final berjalan = kini.isAfter(mulai) && kini.isBefore(sampai);
    final akhir = berjalan ? kini : sampai;
    final mundur = _banyakHari(akhir);
    DateTime geser(DateTime w) => DateTime(
      w.year,
      w.month,
      w.day - mundur,
      w.hour,
      w.minute,
      w.second,
      w.millisecond,
    );
    return Masa(geser(mulai), geser(akhir));
  }

  @override
  bool operator ==(Object other) =>
      other is Masa && other.mulai == mulai && other.sampai == sampai;

  @override
  int get hashCode => Object.hash(mulai, sampai);

  @override
  String toString() => '$mulai sampai $sampai';
}

/// UTC hanya sebagai penanda tanggal, supaya setiap hari 24 jam.
DateTime _tanggal(DateTime w) => DateTime.utc(w.year, w.month, w.day);

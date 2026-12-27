import 'package:inti_dart/inti_dart.dart' hide Diskon;

import '../data_kasirio.dart';
import '../tabel/shift.dart';

/// Angka yang baru ada setelah shift ditutup. Kosong selama masih berjalan.
extension HasilShift on Shift {
  bool get berjalan => ditutupPada == null;

  /// Minus berarti uangnya kurang.
  int? get selisih => berjalan ? null : terhitung! - seharusnya!;

  /// Uang yang tidak ditinggal untuk shift berikutnya.
  int? get diambil => berjalan ? null : terhitung! - ditinggal!;
}

extension GerakanShiftKas on ShiftKas {
  /// Untuk hitungan di `inti_dart`, yang jumlahnya selalu positif.
  GerakanLaci get gerakan {
    final asal = switch (jenis) {
      JenisKas.uangAwal => JenisGerakan.uangAwal,
      JenisKas.penjualan => JenisGerakan.penjualan,
      JenisKas.kasMasuk => JenisGerakan.kasMasuk,
      JenisKas.kasKeluar => JenisGerakan.kasKeluar,
      JenisKas.pengembalian => JenisGerakan.pengembalian,
    };
    // Jenis dari aplikasi yang lebih baru terbaca sebagai kas masuk. Arahnya
    // tetap dari tandanya, supaya jumlahnya benar.
    final masuk = jumlah >= 0;
    return (
      jenis: jumlah == 0 || asal.menambah == masuk
          ? asal
          : masuk
          ? JenisGerakan.kasMasuk
          : JenisGerakan.kasKeluar,
      jumlah: jumlah.abs(),
    );
  }
}

/// Satu gerakan uang laci untuk ditampilkan.
class BarisLaci {
  const BarisLaci({
    required this.waktu,
    required this.jenis,
    required this.jumlah,
    required this.saldo,
    required this.staf,
    this.keterangan,
    this.nomorNota,
  });

  final DateTime waktu;
  final JenisKas jenis;

  /// Minus berarti keluar dari laci.
  final int jumlah;

  /// Isi laci setelah gerakan ini. Kosong kalau hitungannya disembunyikan.
  final int? saldo;
  final String staf;
  final String? keterangan;
  final String? nomorNota;
}

/// Angka dari catatan aplikasi, bukan dari uang yang dihitung kasir.
class HitunganLaci {
  HitunganLaci(this.gerakan, {required this.selainTunai})
    : perJenis = jumlahPerJenis(gerakan),
      isi = isiLaci(gerakan);

  final List<GerakanLaci> gerakan;
  final Map<JenisGerakan, int> perJenis;

  /// Yang seharusnya ada di laci.
  final int isi;

  /// Jumlah tiap cara bayar yang uangnya tidak masuk laci, termasuk kasbon.
  final List<({String nama, int jumlah})> selainTunai;
}

/// Satu shift beserta isinya, sesuai yang boleh dilihat pembacanya.
class RincianShift {
  const RincianShift({
    required this.shift,
    required this.laci,
    required this.kasir,
    required this.banyakNota,
    required this.gerakan,
    required this.hitungan,
    required this.milikSendiri,
    required this.bolehTutup,
  });

  final Shift shift;
  final String laci;
  final String kasir;
  final int banyakNota;

  /// Dari yang paling lama. Kalau [hitungan] disembunyikan, hanya uang awal
  /// serta kas masuk dan keluar.
  final List<BarisLaci> gerakan;

  /// Kosong kalau disembunyikan dari pembacanya sampai shift ditutup.
  final HitunganLaci? hitungan;
  final bool milikSendiri;
  final bool bolehTutup;
}

/// Satu laci, dan siapa yang sedang memakainya.
class KeadaanLaci {
  const KeadaanLaci(this.laci, {this.pemakai, this.ditinggal});

  final Laci laci;

  /// Nama staf yang shiftnya berjalan di laci ini.
  final String? pemakai;

  /// Uang yang ditinggal shift terakhir. Kosong kalau belum pernah dipakai.
  final int? ditinggal;

  bool get dipakai => pemakai != null;
}

/// Satu baris riwayat.
class RingkasShift {
  const RingkasShift(this.shift, {required this.laci, required this.kasir});

  final Shift shift;
  final String laci;
  final String kasir;
}

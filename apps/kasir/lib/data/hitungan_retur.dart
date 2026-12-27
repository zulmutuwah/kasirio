import 'package:inti_dart/inti_dart.dart';

import 'data_kasirio.dart';
import 'simpanan/pembaca_nota.dart';
import 'tabel/pembayaran.dart';

/// Uang yang kembali lewat satu cara bayar. Ditulis positif.
typedef UangKembali = ({
  JenisBayar jenis,
  String caraBayarId,
  String nama,
  int jumlah,
});

/// Hasil hitungan satu batal atau retur. Dipakai layarnya dan simpanannya,
/// jadi yang dilihat kasir sama dengan yang disimpan.
class RencanaRetur {
  const RencanaRetur({
    required this.nilai,
    required this.potongKasbon,
    required this.uang,
  });

  final NilaiRetur nilai;
  final int potongKasbon;
  final List<UangKembali> uang;

  int get uangKembali => uang.fold(0, (a, u) => a + u.jumlah);

  /// Yang keluar dari laci.
  int get tunai => uang
      .where((u) => u.jenis == JenisBayar.tunai)
      .fold(0, (a, u) => a + u.jumlah);
}

/// Menghitung batal nota kalau [kembali] kosong (null), atau retur sejumlah
/// [kembali] per baris nota.
///
/// Uangnya kembali lewat [lewat]. Kalau kosong, seperti saat notanya dibayar.
/// [tunai] dipakai untuk pelunasan kasbon yang masuk setelah notanya selesai.
RencanaRetur rencanakanRetur(
  NotaLengkap nota,
  KeadaanNota keadaan, {
  required CaraBayar tunai,
  List<int>? kembali,
  CaraBayar? lewat,
}) {
  final baris = [for (final b in nota.baris) b.terjual];
  List<Jumlah> terkecil(List<int> jumlah) => [
    for (final (i, b) in nota.baris.indexed) Jumlah(jumlah[i] * b.baris.isi),
  ];
  final nilai = kembali == null
      ? hitungPembatalan(total: nota.total, baris: baris, mdr: nota.nota.mdr)
      : hitungRetur(
          total: nota.total,
          baris: baris,
          kembali: terkecil(kembali),
          sudahKembali: terkecil(keadaan.sudahKembali),
          mdr: nota.nota.mdr,
        );
  final bagi = bagiUangRetur(
    nilai: nilai.total,
    sisaKasbon: keadaan.sisaKasbon,
  );
  UangKembali lewatCara(CaraBayar c, int jumlah) =>
      (jenis: c.jenis, caraBayarId: c.id, nama: c.nama, jumlah: jumlah);

  final List<UangKembali> uang;
  if (lewat != null) {
    uang = [lewatCara(lewat, bagi.uangKembali)];
  } else {
    final asal = [
      for (final b in nota.bayar)
        if (b.caraBayarId != null) b,
    ];
    final cara = bagiCaraKembali(
      uang: bagi.uangKembali,
      dibayar: [for (final b in asal) b.jumlah],
      sudahKembali: [
        for (final b in asal) keadaan.uangSudahKembali[b.caraBayarId] ?? 0,
      ],
    );
    final sampaiTunai = asal.any((b) => b.caraBayarId == tunai.id);
    uang = [
      for (final (i, b) in asal.indexed)
        (
          jenis: b.jenis,
          caraBayarId: b.caraBayarId!,
          nama: b.nama,
          jumlah:
              cara.perCara[i] + (b.caraBayarId == tunai.id ? cara.diLuar : 0),
        ),
      if (!sampaiTunai) lewatCara(tunai, cara.diLuar),
    ];
  }
  return RencanaRetur(
    nilai: nilai,
    potongKasbon: bagi.potongKasbon,
    uang: [
      for (final u in uang)
        if (u.jumlah > 0) u,
    ],
  );
}

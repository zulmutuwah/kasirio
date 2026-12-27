import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/hitungan_retur.dart';
import 'package:kasir/data/simpanan/pembaca_nota.dart';
import 'package:kasir/data/simpanan/simpanan_pin.dart';
import 'package:kasir/data/simpanan/simpanan_retur.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/nota.dart';
import 'package:kasir/data/tabel/pembayaran.dart';
import 'package:kasir/data/tabel/umum.dart';

import 'alat_data.dart';
import 'alat_jualan.dart';

/// Batal dan retur lewat jalan yang sama dengan layarnya.
extension ReturUji on TokoUji {
  PembacaNota get pembaca => PembacaNota(data);

  Future<KeadaanNota> keadaan(NotaLengkap nota) =>
      pembaca.keadaan(tempat, nota);

  Future<PermintaanRetur> mintaRetur(
    NotaLengkap nota,
    List<int>? kembali, {
    String? id,
    AlasanRetur alasan = AlasanRetur.salahInput,
    String? keterangan,
    JenisBayar? lewat,
  }) async {
    final cara = lewat == null ? null : await caraBayar(lewat);
    final rencana = rencanakanRetur(
      nota,
      await keadaan(nota),
      tunai: await caraBayar(JenisBayar.tunai),
      kembali: kembali,
      lewat: cara,
    );
    return kembali == null
        ? PermintaanRetur.batal(
            id: id ?? idBaru(),
            notaId: nota.nota.id,
            alasan: alasan,
            keterangan: keterangan,
            caraBayarId: cara?.id,
            nilai: rencana.nilai.total,
            uangKembali: rencana.uangKembali,
          )
        : PermintaanRetur(
            id: id ?? idBaru(),
            notaId: nota.nota.id,
            kembali: kembali,
            alasan: alasan,
            keterangan: keterangan,
            caraBayarId: cara?.id,
            nilai: rencana.nilai.total,
            uangKembali: rencana.uangKembali,
          );
  }

  Future<NotaLengkap> simpanRetur(
    PermintaanRetur minta, {
    Pelaku? pelaku,
    BuktiPemilik? bukti,
  }) =>
      SimpananRetur(data)
          .simpan(tempat, pelaku ?? pemilik, minta, bukti: bukti);

  Future<NotaLengkap> retur(
    NotaLengkap nota,
    List<int> kembali, {
    JenisBayar? lewat,
  }) async => simpanRetur(await mintaRetur(nota, kembali, lewat: lewat));

  Future<NotaLengkap> batalkan(NotaLengkap nota) async =>
      simpanRetur(await mintaRetur(nota, null));

  /// Jumlah satu kolom di semua nota batal dan retur dari [nota].
  Future<int> jumlahKembali(
    NotaLengkap nota,
    int Function(Nota n) kolom,
  ) async {
    final k = await keadaan(nota);
    return [?k.batal, ...k.retur].fold<int>(0, (a, n) => a + kolom(n));
  }

  Future<List<int>> gerakanLaci() async => [
    for (final k in await data.select(data.tabelShiftKas).get()) k.jumlah,
  ];

  Future<List<int>> kasbon() async => [
    for (final k in await data.select(data.tabelKasbonCatatan).get()) k.jumlah,
  ];
}

/// Cara bayar dan jumlahnya di satu nota.
List<(JenisBayar, int)> uangNota(NotaLengkap n) => [
  for (final b in n.bayar) (b.jenis, b.jumlah),
];

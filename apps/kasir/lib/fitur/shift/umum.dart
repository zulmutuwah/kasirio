import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../data/simpanan/rincian_shift.dart';
import '../../data/simpanan/umum.dart';
import '../../data/tabel/shift.dart';
import '../../tampilan/tampilan.dart';

/// Pesan untuk simpanan yang gagal.
String pesanGagal(Exception e) => switch (e) {
  TidakBisaDisimpan(:final pesan) => pesan,
  _ => 'Belum tersimpan. Coba lagi.',
};

/// Tanggalnya ditulis sekali kalau mulai dan selesai di hari yang sama.
String tulisRentang(DateTime mulai, DateTime selesai) {
  final akhir = tulisWaktu(selesai);
  return '${tulisWaktu(mulai)} sampai '
      '${tulisTanggal(mulai) == tulisTanggal(selesai) ? akhir.split(', ').last : akhir}';
}

/// Misalnya "Kurang Rp 5.000", atau "Cocok".
String tulisSelisih(int selisih) => selisih == 0
    ? 'Cocok'
    : '${selisih < 0 ? 'Kurang' : 'Lebih'} ${tulisRupiah(selisih.abs())}';

Color warnaSelisih(int selisih) => selisih == 0
    ? Warna.berhasil
    : selisih < 0
    ? Warna.bahaya
    : Warna.peringatan;

/// Susunan isi laci. Yang keluar ditulis minus. Pengembalian dan yang lain
/// hanya ditulis kalau ada.
List<(String, int)> barisHitungan(HitunganLaci hitungan) => [
  for (final j in JenisGerakan.values)
    if (hitungan.perJenis[j] ?? (_selaluAda.contains(j) ? 0 : null)
        case final jumlah?)
      (_nama(j), j.menambah ? jumlah : -jumlah),
];

const _selaluAda = {
  JenisGerakan.uangAwal,
  JenisGerakan.penjualan,
  JenisGerakan.kasMasuk,
  JenisGerakan.kasKeluar,
};

String _nama(JenisGerakan jenis) => switch (jenis) {
  JenisGerakan.uangAwal => JenisKas.uangAwal.nama,
  JenisGerakan.penjualan => JenisKas.penjualan.nama,
  JenisGerakan.kasbon => 'Pembayaran kasbon',
  JenisGerakan.kasMasuk => JenisKas.kasMasuk.nama,
  JenisGerakan.kasKeluar => JenisKas.kasKeluar.nama,
  JenisGerakan.pengembalian => JenisKas.pengembalian.nama,
  JenisGerakan.pembelian => 'Pembelian dari laci',
};

/// Uang awal, penjualan, dan kas, lalu yang seharusnya ada di laci.
class KartuHitungan extends StatelessWidget {
  const KartuHitungan(this.hitungan, {super.key});

  final HitunganLaci hitungan;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Kartu(
        judul: 'Hitungan laci',
        isi: [
          for (final (nama, jumlah) in barisHitungan(hitungan))
            BarisNilai(nama, tulisRupiah(jumlah)),
          BarisNilai('Seharusnya di laci', tulisRupiah(hitungan.isi)),
        ],
      ),
      if (hitungan.selainTunai.isNotEmpty)
        Kartu(
          judul: 'Tidak masuk laci',
          isi: [
            for (final b in hitungan.selainTunai)
              BarisNilai(b.nama, tulisRupiah(b.jumlah)),
          ],
        ),
    ],
  );
}

/// Satu gerakan uang laci.
class BarisGerakan extends StatelessWidget {
  const BarisGerakan(this.gerakan, {super.key});

  final BarisLaci gerakan;

  @override
  Widget build(BuildContext context) {
    final g = gerakan;
    final masuk = g.jumlah >= 0;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(g.keterangan ?? g.jenis.nama, style: Huruf.baris),
                  Text(
                    [
                      if (g.keterangan != null) g.jenis.nama,
                      tulisWaktu(g.waktu),
                      g.staf,
                    ].join(', '),
                    style: Huruf.keterangan,
                  ),
                  if (g.nomorNota case final nomor?)
                    Text(nomor, style: Huruf.keterangan),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.42,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${masuk ? '+' : ''}${tulisRupiah(g.jumlah)}',
                    textAlign: TextAlign.end,
                    style: Huruf.baris.copyWith(
                      color: masuk ? Warna.berhasil : null,
                    ),
                  ),
                  if (g.saldo case final saldo?)
                    Text(
                      'Isi laci ${tulisRupiah(saldo)}',
                      textAlign: TextAlign.end,
                      style: Huruf.keterangan,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

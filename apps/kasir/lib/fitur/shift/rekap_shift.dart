import 'package:inti_dart/inti_dart.dart' hide Diskon;

import '../../data/simpanan/rincian_shift.dart';
import '../../data/tabel/shift.dart';
import '../../tampilan/waktu.dart';
import 'umum.dart';

/// Rekap satu shift sebagai baris teks, siap dicetak atau dibagikan.
class RekapShift {
  RekapShift(this.rincian, {required this.toko})
    : assert(!rincian.shift.berjalan);

  final RincianShift rincian;
  final String toko;

  /// Paling panjang [lebar] huruf setiap baris: 32 untuk kertas 58 mm, dan 48
  /// untuk 80 mm. Hanya memakai huruf yang ada di semua printer struk.
  List<String> baris(int lebar) {
    final s = rincian.shift;
    final hitungan = rincian.hitungan!;
    final garis = '-' * lebar;
    final kas = [
      for (final g in rincian.gerakan)
        if (g.jenis == JenisKas.kasMasuk || g.jenis == JenisKas.kasKeluar) g,
    ];
    return [
      ..._tengah(toko, lebar),
      ..._tengah('REKAP SHIFT', lebar),
      garis,
      ..._pasang('Kasir', rincian.kasir, lebar),
      ..._pasang('Laci', rincian.laci, lebar),
      ..._pasang('Mulai', tulisWaktu(s.dibukaPada), lebar),
      ..._pasang('Selesai', tulisWaktu(s.ditutupPada!), lebar),
      ..._pasang('Nota', '${rincian.banyakNota}', lebar),
      garis,
      for (final (nama, jumlah) in barisHitungan(hitungan))
        ..._pasang(nama, tulisRupiah(jumlah), lebar),
      garis,
      ..._pasang('Seharusnya', tulisRupiah(s.seharusnya!), lebar),
      ..._pasang('Uang di laci', tulisRupiah(s.terhitung!), lebar),
      ..._pasang('Selisih', tulisSelisih(s.selisih!), lebar),
      ..._pasang('Ditinggal', tulisRupiah(s.ditinggal!), lebar),
      ..._pasang('Diambil', tulisRupiah(s.diambil!), lebar),
      if (hitungan.selainTunai.isNotEmpty) ...[
        garis,
        ..._bungkus('Tidak masuk laci', lebar),
        for (final b in hitungan.selainTunai)
          ..._pasang(b.nama, tulisRupiah(b.jumlah), lebar),
      ],
      if (kas.isNotEmpty) ...[
        garis,
        ..._bungkus('Kas masuk dan keluar', lebar),
        for (final g in kas)
          ..._pasang(
            g.keterangan ?? g.jenis.nama,
            tulisRupiah(g.jumlah),
            lebar,
          ),
      ],
      if (s.catatan case final catatan?) ...[
        garis,
        ..._bungkus('Catatan: $catatan', lebar),
      ],
      garis,
    ];
  }

  /// Untuk pesan. Tanpa perataan, karena hurufnya tidak sama lebar di sana.
  String get pesan {
    final s = rincian.shift;
    final hitungan = rincian.hitungan!;
    return [
      'Rekap shift $toko',
      '${rincian.kasir}, ${rincian.laci}',
      tulisRentang(s.dibukaPada, s.ditutupPada!),
      'Nota: ${rincian.banyakNota}',
      '',
      for (final (nama, jumlah) in barisHitungan(hitungan))
        '$nama: ${tulisRupiah(jumlah)}',
      'Seharusnya: ${tulisRupiah(s.seharusnya!)}',
      'Uang di laci: ${tulisRupiah(s.terhitung!)}',
      'Selisih: ${tulisSelisih(s.selisih!)}',
      'Ditinggal: ${tulisRupiah(s.ditinggal!)}',
      'Diambil: ${tulisRupiah(s.diambil!)}',
      if (hitungan.selainTunai.isNotEmpty) ...[
        '',
        'Tidak masuk laci',
        for (final b in hitungan.selainTunai)
          '${b.nama}: ${tulisRupiah(b.jumlah)}',
      ],
      if (s.catatan case final catatan?) ...['', 'Catatan: $catatan'],
    ].join('\n').replaceAll('\u00a0', ' ');
  }
}

/// Huruf di luar ASCII sering tercetak sebagai simbol acak.
String _bersih(String teks) => teks
    .replaceAll(RegExp(r'\s'), ' ')
    .replaceAll(RegExp('[\u2018\u2019]'), "'")
    .replaceAll(RegExp('[\u201c\u201d]'), '"')
    .replaceAll(RegExp('[\u2212\u2013\u2014]'), '-')
    .replaceAll(RegExp(r'[^\x20-\x7e]', unicode: true), '?')
    .trim();

/// Memotong di spasi. Kata yang lebih panjang dari [lebar] dipotong paksa.
List<String> _bungkus(String teks, int lebar) {
  final hasil = <String>[];
  var baris = '';
  for (var kata in _bersih(teks).split(RegExp(' +'))) {
    if (baris.isNotEmpty && baris.length + 1 + kata.length > lebar) {
      hasil.add(baris);
      baris = '';
    }
    while (kata.length > lebar) {
      hasil.add(kata.substring(0, lebar));
      kata = kata.substring(lebar);
    }
    baris = baris.isEmpty ? kata : '$baris $kata';
  }
  return [...hasil, if (baris.isNotEmpty) baris];
}

List<String> _tengah(String teks, int lebar) => [
  for (final b in _bungkus(teks, lebar)) '${' ' * ((lebar - b.length) ~/ 2)}$b',
];

/// Nama di kiri dan nilai di kanan. Kalau tidak muat, nilainya turun baris.
List<String> _pasang(String nama, String nilai, int lebar) {
  final kiri = _bungkus(nama, lebar);
  final kanan = _bungkus(nilai, lebar);
  if (kiri.isEmpty) kiri.add('');
  if (kanan.length == 1 &&
      kiri.last.length + 1 + kanan.single.length <= lebar) {
    final terakhir = kiri.removeLast();
    return [...kiri, terakhir + kanan.single.padLeft(lebar - terakhir.length)];
  }
  return [...kiri, for (final b in kanan) b.padLeft(lebar)];
}

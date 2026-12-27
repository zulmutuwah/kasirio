import 'dart:convert';
import 'dart:io';

import 'package:inti_dart/inti_dart.dart';

typedef Soal = Map<String, dynamic>;

Soal bacaContoh(String nama) =>
    jsonDecode(File('../contoh_hitungan/$nama.json').readAsStringSync())
        as Soal;

List<Soal> daftar(Object? isi) => (isi! as List<dynamic>).cast<Soal>();

/// `harga_terakhir` menjadi `hargaTerakhir`, seperti nama enum di Dart.
String namaDart(String nama) => nama.replaceAllMapped(
  RegExp('_([a-z])'),
  (cocok) => cocok[1]!.toUpperCase(),
);

Diskon? bacaDiskon(Soal soal) => switch (soal) {
  {'diskon_persen': final int p} => DiskonPersen(Persen(p)),
  {'diskon_rupiah': final int r} => DiskonRupiah(r),
  _ => null,
};

TotalNota bacaTotal(Soal soal) => hitungTotalNota(
  subtotal: soal['subtotal'] as int,
  diskon: bacaDiskon(soal),
  layanan: Persen(soal['layanan_persen'] as int? ?? 0),
  pajak: Persen(soal['pajak_persen'] as int? ?? 0),
  biayaLain: soal['biaya_lain'] as int? ?? 0,
  kelipatan: soal['kelipatan'] as int? ?? 0,
);

List<BagianModal> bacaModal(Object? isi) => [
  for (final m in (isi! as List<dynamic>).cast<List<dynamic>>())
    BagianModal(
      lapisanId: m[0] as String?,
      jumlah: Jumlah(m[1] as int),
      nilai: m[2] as int,
    ),
];

List<List<Object?>> tulisModal(List<BagianModal> modal) => [
  for (final m in modal) [m.lapisanId, m.jumlah.perseribu, m.nilai],
];

import 'dart:io';

import 'package:kasir/data/cadangan/ruang_nota.dart';
import 'package:kasir/data/cadangan/salinan_data.dart';
import 'package:kasir/data/cadangan/tempat_cadangan.dart';
import 'package:kasir/perangkat/berkas.dart';

/// File yang hanya punya ukuran. Test layar tidak bisa menunggu file
/// sungguhan.
class FileUji implements File {
  const FileUji(this.path);

  @override
  final String path;

  @override
  Future<int> length() async => 1500000;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class TempatUji extends TempatCadangan {
  TempatUji() : super('tidak-ada');

  final dibuat = <({String nama, String? kataSandi})>[];
  var dibuang = 0;
  var dibersihkan = 0;
  Object? gagalBuat;

  /// Jawaban [periksa]: isi cadangan, atau kesalahan yang dilempar.
  Object Function(String? kataSandi) hasilPeriksa = (_) => contohIsi;
  Object? gagalPakai;
  var dipakai = 0;

  /// Cadangan otomatis yang ada, terbaru lebih dulu.
  List<DateTime> daftarOtomatis = [];

  @override
  Future<int> ukuranData() async => 3400000;

  @override
  Future<void> bersihkan() async => dibersihkan++;

  @override
  Future<CadanganJadi?> buat({
    required String nama,
    required DateTime waktu,
    String? kataSandi,
  }) async {
    if (gagalBuat case final salah?) throw salah;
    dibuat.add((nama: nama, kataSandi: kataSandi));
    return (file: FileUji('tidak-ada/$nama'), waktu: waktu);
  }

  @override
  Future<void> buangSementara() async => dibuang++;

  @override
  Future<List<({File file, DateTime waktu, int ukuran})>> otomatis() async => [
    for (final w in daftarOtomatis)
      (
        file: FileUji('tidak-ada/sebelum-${w.year}.kasirio'),
        waktu: w,
        ukuran: 2 * 1024 * 1024,
      ),
  ];

  @override
  Future<void> hapusOtomatisLama() async =>
      daftarOtomatis = daftarOtomatis.take(1).toList();

  @override
  Future<File> tempatPilihan() async => const FileUji('dipilih.kasirio');

  @override
  Future<IsiCadangan> periksa(
    File file, {
    required int versiTabel,
    String? kataSandi,
  }) async => switch (hasilPeriksa(kataSandi)) {
    final IsiCadangan isi => isi,
    final salah => throw salah,
  };

  @override
  Future<void> pakai({
    required Future<void> Function() tutupData,
    DateTime Function()? jam,
    Object? acak,
  }) async {
    dipakai++;
    if (gagalPakai case final salah?) throw salah;
    await tutupData();
  }
}

final contohIsi = IsiCadangan(
  toko: 'Toko Kenanga',
  waktu: DateTime(2026, 12, 24, 20, 15),
  barang: 128,
  pelanggan: 34,
  nota: 2415,
);

class RuangUji extends RuangNota {
  RuangUji() : super('tidak-ada');

  int isi = 0;

  @override
  Future<int> tersisih() async => isi;

  @override
  Future<void> sisihkan(int bebas) async {
    if (bebas > batasRuangGenting + ukuran) isi = ukuran;
  }
}

class JendelaUji implements JendelaBerkas {
  final disimpan = <String>[];
  var dipilih = 0;

  /// Yang dijawab jendelanya. `false` berarti dibatalkan.
  bool jawab = true;
  Object? gagal;

  /// Menyalin file yang seolah dipilih.
  Future<void> Function(File tujuan)? isi;

  @override
  Future<bool> pilih(File tujuan) async {
    dipilih++;
    if (gagal case final salah?) throw salah;
    if (jawab) await isi?.call(tujuan);
    return jawab;
  }

  @override
  Future<bool> simpan(File asal, {required String nama}) async {
    if (gagal case final salah?) throw salah;
    if (jawab) disimpan.add(nama);
    return jawab;
  }
}

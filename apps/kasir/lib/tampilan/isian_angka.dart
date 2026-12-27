import 'package:flutter/services.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:material_ui/material_ui.dart';

import 'isian.dart';

/// Membaca isi [IsianRupiah]. Kosong kalau belum diisi.
int? bacaRupiah(String teks) => int.tryParse(teks.replaceAll('.', ''));

/// Kebalikan [bacaRupiah], untuk mengisi pengendalinya.
String isianRupiah(int? rupiah) =>
    rupiah == null ? '' : tulisJumlah(rupiah * 1000);

/// Membaca [IsianPersen] sebagai perseratus persen: 2,5 menjadi 250.
int? bacaPersen(String teks) {
  final jumlah = bacaJumlah(teks);
  return jumlah == null ? null : jumlah.perseribu ~/ 10;
}

/// Kebalikan [bacaPersen].
String isianPersen(int? perseratus) =>
    perseratus == null ? '' : isianJumlah(perseratus * 10);

/// Mengisi pengendali [IsianJumlah], tanpa titik ribuan.
String isianJumlah(int? perseribu) =>
    perseribu == null ? '' : tulisJumlah(perseribu).replaceAll('.', '');

/// Isian uang. Titik ribuannya muncul sendiri.
class IsianRupiah extends StatelessWidget {
  const IsianRupiah({
    super.key,
    required this.label,
    required this.pengendali,
    this.keterangan,
    this.salah,
    this.berubah,
  });

  final String label;
  final TextEditingController pengendali;
  final String? keterangan;
  final String? salah;
  final ValueChanged<String>? berubah;

  @override
  Widget build(BuildContext context) => Isian(
    label: label,
    pengendali: pengendali,
    awalan: 'Rp',
    contoh: '0',
    keterangan: keterangan,
    salah: salah,
    papanKetik: TextInputType.number,
    penyaring: const [_TitikRibuan()],
    berubah: berubah,
  );
}

/// Isian jumlah barang, misalnya 2 atau 2,5.
class IsianJumlah extends StatelessWidget {
  const IsianJumlah({
    super.key,
    required this.label,
    required this.pengendali,
    this.satuan,
    this.keterangan,
    this.salah,
    this.berubah,
  });

  final String label;
  final TextEditingController pengendali;
  final String? satuan;
  final String? keterangan;
  final String? salah;
  final ValueChanged<String>? berubah;

  @override
  Widget build(BuildContext context) => Isian(
    label: label,
    pengendali: pengendali,
    akhiran: satuan,
    contoh: '0',
    keterangan: keterangan,
    salah: salah,
    papanKetik: const TextInputType.numberWithOptions(decimal: true),
    penyaring: [_Pecahan(r'^\d{0,7}(,\d{0,3})?$')],
    berubah: berubah,
  );
}

/// Isian persen, paling banyak dua angka di belakang koma.
class IsianPersen extends StatelessWidget {
  const IsianPersen({
    super.key,
    required this.label,
    required this.pengendali,
    this.keterangan,
    this.salah,
    this.berubah,
  });

  final String label;
  final TextEditingController pengendali;
  final String? keterangan;
  final String? salah;
  final ValueChanged<String>? berubah;

  @override
  Widget build(BuildContext context) => Isian(
    label: label,
    pengendali: pengendali,
    akhiran: '%',
    contoh: '0',
    keterangan: keterangan,
    salah: salah,
    papanKetik: const TextInputType.numberWithOptions(decimal: true),
    penyaring: [_Pecahan(r'^\d{0,4}(,\d{0,2})?$')],
    berubah: berubah,
  );
}

class _TitikRibuan extends TextInputFormatter {
  const _TitikRibuan();

  /// Paling besar Rp 9.999.999.999.
  static const _terpanjang = 10;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue lama,
    TextEditingValue baru,
  ) {
    final angka = baru.text.replaceAll(RegExp('[^0-9]'), '');
    if (angka.length > _terpanjang) return lama;
    final teks = angka.isEmpty ? '' : isianRupiah(int.parse(angka));
    // Kursor tetap di belakang angka yang sama.
    final akhir = baru.selection.end.clamp(0, baru.text.length);
    var sisa = baru.text
        .substring(akhir)
        .replaceAll(RegExp('[^0-9]'), '')
        .length;
    var letak = teks.length;
    while (letak > 0 && sisa > 0) {
      letak--;
      if (teks[letak] != '.') sisa--;
    }
    // Di depan titiknya, supaya tombol hapus menghapus angka.
    if (letak > 0 && teks[letak - 1] == '.') letak--;
    return TextEditingValue(
      text: teks,
      selection: TextSelection.collapsed(offset: letak),
    );
  }
}

/// Titik dijadikan koma, karena sebagian papan angka hanya punya titik.
class _Pecahan extends TextInputFormatter {
  _Pecahan(String pola) : _pola = RegExp(pola);

  final RegExp _pola;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue lama,
    TextEditingValue baru,
  ) {
    final teks = baru.text.replaceAll('.', ',');
    return _pola.hasMatch(teks) ? baru.copyWith(text: teks) : lama;
  }
}

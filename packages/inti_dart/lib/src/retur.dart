import 'dart:math';

import 'bulat.dart';
import 'jumlah.dart';
import 'modal.dart';
import 'total_nota.dart';
import 'untung.dart';

/// Nilai yang kembali. Semua angkanya ditulis positif, kecuali [untung] yang
/// bisa minus kalau barangnya dulu dijual rugi.
class NilaiRetur {
  const NilaiRetur._({
    required this.nilai,
    required this.subtotalBaris,
    required this.modal,
    required this.mdr,
    required this.untung,
  });

  /// Setiap bagian total yang kembali.
  final TotalNota nilai;

  /// Subtotal yang kembali per baris nota. Jumlahnya sama dengan subtotal
  /// [nilai].
  final List<int> subtotalBaris;

  /// Modal yang kembali per baris nota, untuk `barangKembali`.
  final List<List<BagianModal>> modal;

  /// MDR yang tidak lagi ditanggung toko.
  final int mdr;

  /// Untung nota yang hilang, sebelum MDR dan komisi.
  final int untung;

  int get total => nilai.total;
}

/// Menghitung satu retur dari nota [total] yang berisi [baris].
///
/// [kembali] dan [sudahKembali] diisi per baris, urut seperti [baris].
/// [sudahKembali] adalah jumlah dari semua retur sebelumnya. Biaya lain tidak
/// ikut kembali.
NilaiRetur hitungRetur({
  required TotalNota total,
  required List<BarisTerjual> baris,
  required List<Jumlah> kembali,
  List<Jumlah>? sudahKembali,
  int mdr = 0,
}) {
  tidakMinus(mdr, 'mdr');
  periksaSubtotal(total, baris);
  final sudah = sudahKembali ?? List.filled(baris.length, Jumlah.nol);
  if (kembali.length != baris.length || sudah.length != baris.length) {
    throw ArgumentError('Isi kembali harus sebanyak baris nota.');
  }
  final sampai = [for (var i = 0; i < baris.length; i++) sudah[i] + kembali[i]];
  for (final (i, b) in baris.indexed) {
    if (sampai[i] > b.jumlah) {
      throw ArgumentError.value(kembali[i], 'kembali', 'melebihi isi nota');
    }
  }

  // Dihitung dari semua yang sudah kembali, lalu dikurangi hitungan retur
  // sebelumnya. Retur terakhir otomatis memakai sisa nilainya.
  final awal = _Kumulatif(total, baris, sudah);
  final akhir = _Kumulatif(total, baris, sampai);
  int mdrSampai(_Kumulatif k) => bagian(mdr, k.nilai.total, total.total);

  return NilaiRetur._(
    nilai: TotalNota(
      subtotal: akhir.nilai.subtotal - awal.nilai.subtotal,
      diskon: akhir.nilai.diskon - awal.nilai.diskon,
      layanan: akhir.nilai.layanan - awal.nilai.layanan,
      pajak: akhir.nilai.pajak - awal.nilai.pajak,
      biayaLain: 0,
      pembulatan: akhir.nilai.pembulatan - awal.nilai.pembulatan,
    ),
    subtotalBaris: [
      for (var i = 0; i < baris.length; i++)
        akhir.subtotalBaris[i] - awal.subtotalBaris[i],
    ],
    modal: [
      for (final (i, b) in baris.indexed)
        modalKembali(
          b.modal ?? const [],
          sudahKembali: b.modalDiketahui ? sudah[i] : Jumlah.nol,
          kembali: b.modalDiketahui ? kembali[i] : Jumlah.nol,
        ),
    ],
    mdr: mdrSampai(akhir) - mdrSampai(awal),
    untung: akhir.untung - awal.untung,
  );
}

/// Membatalkan seluruh nota, termasuk biaya lain dan MDR. Hanya untuk nota
/// yang belum pernah diretur.
NilaiRetur hitungPembatalan({
  required TotalNota total,
  required List<BarisTerjual> baris,
  int mdr = 0,
}) {
  tidakMinus(mdr, 'mdr');
  return NilaiRetur._(
    nilai: total,
    subtotalBaris: [for (final b in baris) b.subtotal],
    modal: [
      for (final b in baris)
        modalKembali(
          b.modal ?? const [],
          sudahKembali: Jumlah.nol,
          kembali: b.modalDiketahui ? b.jumlah : Jumlah.nol,
        ),
    ],
    mdr: mdr,
    untung: untungNota(total, baris),
  );
}

/// Membagi uang retur: [sisaKasbon] pelanggan di nota itu berkurang dulu, baru
/// sisanya dikembalikan sebagai uang.
({int potongKasbon, int uangKembali}) bagiUangRetur({
  required int nilai,
  required int sisaKasbon,
}) {
  tidakMinus(nilai, 'nilai');
  tidakMinus(sisaKasbon, 'sisaKasbon');
  final potong = min(nilai, sisaKasbon);
  return (potongKasbon: potong, uangKembali: nilai - potong);
}

/// Membagi [uang] yang kembali seperti saat notanya dibayar: cara pertama
/// dulu, paling banyak sebesar sisa yang belum dikembalikan lewat cara itu.
///
/// [dibayar] dan [sudahKembali] diisi per cara bayar, tanpa kasbon. `diLuar`
/// adalah uang yang masuk setelah notanya selesai, misalnya pelunasan kasbon.
({List<int> perCara, int diLuar}) bagiCaraKembali({
  required int uang,
  required List<int> dibayar,
  List<int>? sudahKembali,
}) {
  tidakMinus(uang, 'uang');
  final sudah = sudahKembali ?? List.filled(dibayar.length, 0);
  if (sudah.length != dibayar.length) {
    throw ArgumentError('Isi sudahKembali harus sebanyak cara bayarnya.');
  }
  var sisa = uang;
  final perCara = <int>[];
  for (final (i, d) in dibayar.indexed) {
    tidakMinus(d, 'dibayar');
    tidakMinus(sudah[i], 'sudahKembali');
    final jumlah = min(sisa, max(d - sudah[i], 0));
    perCara.add(jumlah);
    sisa -= jumlah;
  }
  return (perCara: perCara, diLuar: sisa);
}

/// Nilai semua barang yang sudah kembali sampai satu titik.
class _Kumulatif {
  _Kumulatif(TotalNota total, List<BarisTerjual> baris, List<Jumlah> kembali) {
    var subtotal = 0;
    var subtotalBermodal = 0;
    var modal = 0;
    var habis = true;
    var bermodalHabis = baris.any((b) => b.modalDiketahui);
    for (final (i, b) in baris.indexed) {
      final jumlah = kembali[i];
      int sebagian(int nilai) =>
          bagian(nilai, jumlah.perseribu, b.jumlah.perseribu);
      final nilai = sebagian(b.subtotal);
      subtotalBaris.add(nilai);
      subtotal += nilai;
      if (jumlah < b.jumlah) habis = false;
      if (b.modal case final m?) {
        subtotalBermodal += nilai;
        modal += sebagian(b.modalTambahan);
        modal += jumlahModal(
          modalKembali(m, sudahKembali: Jumlah.nol, kembali: jumlah),
        );
        if (jumlah < b.jumlah) bermodalHabis = false;
      }
    }
    int bagi(int nilai) => bagianNota(nilai, total, subtotal, habis: habis);
    final diskon = bagi(total.diskon);
    final layanan = bagi(total.layanan);
    final pajak = bagi(total.pajak);
    // Setiap bagian dibulatkan sendiri, jadi jumlahnya bisa meleset satu dua
    // rupiah. Yang kembali tidak boleh minus atau melebihi total notanya.
    final sebelum = subtotal - diskon + layanan + pajak;
    final batas = max(total.total - total.biayaLain, 0);
    final semua = min(max(sebelum + bagi(total.pembulatan), 0), batas);
    nilai = TotalNota(
      subtotal: subtotal,
      diskon: diskon,
      layanan: layanan,
      pajak: pajak,
      biayaLain: 0,
      pembulatan: semua - sebelum,
    );
    untung =
        subtotalBermodal -
        modal +
        untungBagianNota(total, subtotalBermodal, habis: bermodalHabis);
  }

  final subtotalBaris = <int>[];
  late final TotalNota nilai;
  late final int untung;
}

import 'package:inti_dart/inti_dart.dart';

import '../../data/data_kasirio.dart' hide Diskon;
import '../../data/simpanan/simpanan_barang.dart';
import '../../data/simpanan/simpanan_kasir.dart';
import '../../data/simpanan/simpanan_keranjang.dart';

/// Isi satu baris. Semua angkanya dihitung `inti_dart`.
extension HitunganBaris on KeranjangBaris {
  HargaBaris get hitungan => switch (nominal) {
    final n? => hitungBarisNominal(harga: harga, nominal: n),
    null => hitungBaris(harga: harga, jumlah: Jumlah(jumlah), diskon: diskon),
  };

  Diskon? get diskon => _diskon(diskonPersen, diskonRupiah);

  /// Harga sebelum diganti kasir.
  int get hargaNormal => hargaAsal ?? harga;
}

extension HitunganKeranjang on IsiKeranjang {
  bool get kosong => baris.isEmpty;

  TotalNota total({required int kelipatan}) => hitungTotalNota(
    subtotal: baris.fold(0, (a, b) => a + b.hitungan.subtotal),
    diskon: _diskon(keranjang.diskonPersen, keranjang.diskonRupiah),
    layanan: Persen(keranjang.layananPersen),
    pajak: Persen(keranjang.pajakPersen),
    biayaLain: biaya.fold(0, (a, b) => a + b.jumlah),
    kelipatan: kelipatan,
  );
}

Diskon? _diskon(int? persen, int? rupiah) => persen != null
    ? DiskonPersen(Persen(persen))
    : rupiah != null
    ? DiskonRupiah(rupiah)
    : null;

/// Potongan bawaan barang per satuan, dalam rupiah.
int diskonBawaan(Barang barang, int harga) =>
    _diskon(barang.diskonPersen, barang.diskonRupiah)?.dari(harga) ?? 0;

/// Yang perlu diketahui kasir sebelum menerima uang.
class PeriksaKeranjang {
  const PeriksaKeranjang({
    this.stokKurang = const [],
    this.lewatDiskon = const {},
    this.lewatModal = const {},
    this.untung = 0,
    this.adaTanpaModal = false,
  });

  /// Hanya peringatan. Tidak pernah menghalangi jualan.
  final List<BarangStok> stokKurang;

  /// Tanda tiap potongan yang melebihi batas. Isinya berubah kalau baris atau
  /// diskonnya berubah, supaya persetujuan lama tidak terpakai untuk yang baru.
  final Set<String> lewatDiskon;

  /// Tanda tiap baris yang dijual di bawah modal.
  final Set<String> lewatModal;

  /// Perkiraan. Yang pasti dihitung saat nota disimpan.
  final int untung;

  /// Ada "Ketik harga saja", yang untungnya tidak diketahui.
  final bool adaTanpaModal;

  Set<String> get perluPin => {...lewatDiskon, ...lewatModal};
}

/// Memeriksa stok, batas potongan, dan modal seluruh keranjang.
///
/// [batasDiskon] kosong berarti tidak dibatasi, yaitu untuk pemilik.
PeriksaKeranjang periksaKeranjang(
  IsiKeranjang isi, {
  required Map<String, BarangStok> barang,
  required Map<String, StokBarang> stokModal,
  required PilihanKasir pilihan,
  required Persen? batasDiskon,
}) {
  final total = isi.total(kelipatan: pilihan.pembulatan);
  final modal = _modal(isi, barang, stokModal, pilihan);
  final hitungan = [for (final b in isi.baris) b.hitungan];

  final diskon = batasDiskon == null
      ? null
      : periksaBatasDiskon(
          batas: batasDiskon,
          diskonNota: total.diskon,
          baris: [
            for (final (i, b) in isi.baris.indexed)
              HargaDiperiksa(
                hargaNormal: b.hargaNormal,
                hargaJual: hitungan[i].hargaSetelahDiskon,
                jumlah: hitungan[i].jumlah,
                diskonBawaan: switch (barang[b.barangId]) {
                  final x? => diskonBawaan(x.barang, b.hargaNormal),
                  null => 0,
                },
              ),
          ],
        );
  final bawahModal = batasDiskon == null || !pilihan.pinBawahModal
      ? null
      : periksaBatasModal(
          diskonNota: total.diskon,
          baris: [
            for (final (i, h) in hitungan.indexed)
              (
                subtotal: h.subtotal,
                modal: switch (modal[i]) {
                  final m? => jumlahModal(m),
                  null => null,
                },
              ),
          ],
        );

  return PeriksaKeranjang(
    stokKurang: _stokKurang(isi, barang),
    lewatDiskon: _tanda('diskon', diskon, isi, total),
    lewatModal: _tanda('modal', bawahModal, isi, total),
    untung: untungNota(total, [
      for (final (i, h) in hitungan.indexed)
        BarisTerjual(jumlah: h.jumlah, subtotal: h.subtotal, modal: modal[i]),
    ]),
    adaTanpaModal: modal.contains(null),
  );
}

/// Barang yang sama di beberapa baris memakai sisa stok baris sebelumnya.
List<List<BagianModal>?> _modal(
  IsiKeranjang isi,
  Map<String, BarangStok> barang,
  Map<String, StokBarang> stokModal,
  PilihanKasir pilihan,
) {
  final stok = {...stokModal};
  final hasil = <List<BagianModal>?>[];
  for (final b in isi.baris) {
    final asal = barang[b.barangId]?.barang;
    if (asal == null) {
      hasil.add(null);
      continue;
    }
    final jumlah = Jumlah(b.hitungan.jumlah.perseribu * b.isi);
    if (!asal.stokDihitung) {
      hasil.add([modalTanpaStok(jumlah: jumlah, hargaBeli: asal.hargaBeli)]);
      continue;
    }
    final keluar = barangKeluar(
      stok[asal.id] ?? const StokBarang(),
      metode: pilihan.modal.metode,
      jumlah: jumlah,
      hargaBeli: asal.hargaBeli,
    );
    stok[asal.id] = keluar.stok;
    hasil.add(keluar.modal);
  }
  return hasil;
}

List<BarangStok> _stokKurang(IsiKeranjang isi, Map<String, BarangStok> barang) {
  final diminta = <String, int>{};
  for (final b in isi.baris) {
    final id = b.barangId;
    if (id == null) continue;
    diminta[id] = (diminta[id] ?? 0) + b.hitungan.jumlah.perseribu * b.isi;
  }
  return [
    for (final MapEntry(key: id, value: jumlah) in diminta.entries)
      if (barang[id] case final b? when b.barang.stokDihitung)
        if (jumlah > b.stok) b,
  ];
}

Set<String> _tanda(
  String jenis,
  LewatBatas? lewat,
  IsiKeranjang isi,
  TotalNota total,
) {
  if (lewat == null || !lewat.perluPin) return const {};
  String baris(KeranjangBaris b) =>
      '${b.barangId}|${b.nama}|${b.hargaNormal}|'
      '${b.hitungan.hargaSetelahDiskon}|${b.jumlah}|${b.nominal}';
  return {
    for (final i in lewat.baris) '$jenis:${baris(isi.baris[i])}',
    if (lewat.nota) '$jenis:${total.diskon}:${isi.baris.map(baris).join(';')}',
  };
}

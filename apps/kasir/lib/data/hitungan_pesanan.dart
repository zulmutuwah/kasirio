import 'package:drift/drift.dart' show Value;
import 'package:inti_dart/inti_dart.dart' hide Diskon;

import 'data_kasirio.dart';
import 'hitungan_keranjang.dart';
import 'simpanan/simpanan_barang.dart';
import 'simpanan/simpanan_keranjang.dart';
import 'simpanan/simpanan_potongan.dart';
import 'tabel/pesanan.dart';

/// Keranjang kosong dengan pajak, layanan, dan biaya bawaan toko.
IsiKeranjang keranjangBaru(String perangkatId, BawaanNota bawaan) =>
    IsiKeranjang(
      Keranjang(
        perangkatId: perangkatId,
        jenis: JenisPesanan.umum,
        layananPersen: bawaan.layanan,
        namaPajak: bawaan.pajak?.nama,
        pajakPersen: bawaan.pajak?.persen ?? 0,
      ),
      biaya: [
        for (final (i, b) in bawaan.biaya.indexed)
          KeranjangBiaya(
            perangkatId: perangkatId,
            urutan: i,
            nama: b.nama,
            jumlah: b.rupiah,
          ),
      ],
    );

/// Pisah nota: [dibayar] adalah jumlah per seribu yang dibayar sekarang, urut
/// seperti barisnya.
({IsiKeranjang dipisah, IsiKeranjang sisa}) bagiKeranjang(
  IsiKeranjang isi,
  List<int> dibayar, {
  required BawaanNota bawaan,
}) {
  // Setiap baris punya penanda sendiri, karena barang yang sama bisa ada di
  // dua baris dengan harga berbeda.
  final hasil = pisahNota(
    [for (final (i, b) in isi.baris.indexed) _pesanan(b, '$i')],
    [for (final j in dibayar) Jumlah(j)],
  );
  List<KeranjangBaris> baca(List<BarisPesanan> baris) => [
    for (final (i, b) in baris.indexed)
      _tulis(isi.baris[int.parse(b.barang)], b, i),
  ];
  return (
    dipisah: IsiKeranjang(
      _tanpaDiskon(isi.keranjang).copyWith(
        layananPersen: 0,
        namaPajak: Value(bawaan.pajak?.nama),
        pajakPersen: bawaan.pajak?.persen ?? 0,
      ),
      baris: baca(hasil.dipisah),
    ),
    sisa: IsiKeranjang(
      isi.keranjang,
      baris: baca(hasil.sisa),
      biaya: isi.biaya,
    ),
  );
}

class HasilGabung {
  const HasilGabung(this.isi, this.kembaliBawaan);

  final IsiKeranjang isi;

  /// Nama barang yang diskon, harga sementara, dan catatannya hilang.
  final List<String> kembaliBawaan;
}

/// Menggabungkan [semua] ke pesanan yang pertama. [barang] memberi harga dan
/// diskon bawaan untuk barang yang dijumlahkan.
HasilGabung gabungKeranjang(
  List<IsiKeranjang> semua, {
  required Map<String, BarangStok> barang,
  required BawaanNota bawaan,
}) {
  final asal = <String, KeranjangBaris>{};
  final hasil = gabungPesanan([
    for (final (i, isi) in semua.indexed)
      [
        for (final b in isi.baris)
          () {
            // "Ketik harga saja" tidak pernah dianggap barang yang sama.
            final tanda = b.barangId == null
                ? '$i.${b.urutan}'
                : '${b.barangId} ${b.isi}';
            asal.putIfAbsent(tanda, () => b);
            return _pesanan(b, tanda);
          }(),
      ],
  ]);
  final baris = [
    for (final (i, b) in hasil.baris.indexed)
      _tulis(
        hasil.kembaliBawaan.contains(b.barang)
            ? _bawaan(asal[b.barang]!, barang[asal[b.barang]!.barangId]?.barang)
            : asal[b.barang]!,
        b,
        i,
        jagaDiskon: hasil.kembaliBawaan.contains(b.barang),
      ),
  ];

  final pertama = semua.first.keranjang;
  final baru = keranjangBaru(pertama.perangkatId, bawaan);
  final nota = [for (final s in semua) s.keranjang];
  String? satukan(Iterable<String?> teks, String pemisah) {
    final ada = teks.nonNulls.toSet();
    return ada.isEmpty ? null : ada.join(pemisah);
  }

  final meja = nota.map((k) => k.meja).nonNulls.firstOrNull;
  return HasilGabung(
    IsiKeranjang(
      _tanpaDiskon(pertama).copyWith(
        jenis: meja == null ? pertama.jenis : JenisPesanan.meja,
        nama: Value(satukan(nota.map((k) => k.nama), ' + ')),
        meja: Value(meja),
        catatan: Value(satukan(nota.map((k) => k.catatan), ', ')),
        pelangganId: Value(nota.map((k) => k.pelangganId).nonNulls.firstOrNull),
        layananPersen: baru.keranjang.layananPersen,
        namaPajak: Value(baru.keranjang.namaPajak),
        pajakPersen: baru.keranjang.pajakPersen,
      ),
      baris: baris,
      biaya: baru.biaya,
    ),
    [for (final t in hasil.kembaliBawaan) asal[t]!.nama],
  );
}

Keranjang _tanpaDiskon(Keranjang k) => k.copyWith(
  namaDiskon: const Value(null),
  diskonPersen: const Value(null),
  diskonRupiah: const Value(null),
);

BarisPesanan _pesanan(KeranjangBaris b, String tanda) => BarisPesanan(
  barang: tanda,
  jumlah: Jumlah(b.jumlah),
  diskon: b.diskon,
  hargaSementara: b.hargaAsal == null ? null : b.harga,
  nominal: b.nominal,
  catatan: b.catatan,
);

KeranjangBaris _tulis(
  KeranjangBaris asal,
  BarisPesanan b,
  int urutan, {
  bool jagaDiskon = false,
}) => asal.copyWith(
  urutan: urutan,
  jumlah: b.jumlah.perseribu,
  nominal: Value(b.nominal),
  diskonPersen: b.diskon == null && !jagaDiskon
      ? const Value(null)
      : const Value.absent(),
  diskonRupiah: b.diskon == null && !jagaDiskon
      ? const Value(null)
      : const Value.absent(),
);

/// Harga dan diskon barang yang sekarang, tanpa catatan.
KeranjangBaris _bawaan(KeranjangBaris b, Barang? barang) => b.copyWith(
  nama: barang?.nama,
  harga: barang == null ? b.hargaNormal : barang.hargaJual * b.isi,
  hargaAsal: const Value(null),
  diskonPersen: Value(barang?.diskonPersen),
  diskonRupiah: Value(barang?.diskonRupiah),
  catatan: const Value(null),
);

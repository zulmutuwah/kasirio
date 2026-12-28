import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import 'umum.dart';

/// Keranjang beserta isinya, urut seperti di layar.
class IsiKeranjang {
  const IsiKeranjang(
    this.keranjang, {
    this.baris = const [],
    this.biaya = const [],
    this.tukar,
  });

  final Keranjang keranjang;
  final List<KeranjangBaris> baris;
  final List<KeranjangBiaya> biaya;

  /// Retur yang dilanjutkan nota ini. Hanya diingat selama aplikasi terbuka.
  /// Kalau hilang, uangnya tetap benar. Notanya hanya tidak lagi terhubung ke
  /// returnya.
  final TukarBarang? tukar;

  /// Tidak berisi barang, dan bukan pesanan yang sedang dibuka.
  bool get lepas => baris.isEmpty && keranjang.pesananId == null;

  /// Mengganti sebagian isinya. Tukar barangnya tetap terbawa.
  IsiKeranjang dengan({
    Keranjang? keranjang,
    List<KeranjangBaris>? baris,
    List<KeranjangBiaya>? biaya,
  }) => IsiKeranjang(
    keranjang ?? this.keranjang,
    baris: baris ?? this.baris,
    biaya: biaya ?? this.biaya,
    tukar: tukar,
  );

  IsiKeranjang untukTukar(TukarBarang? tukar) =>
      IsiKeranjang(keranjang, baris: baris, biaya: biaya, tukar: tukar);
}

/// Retur yang dilanjutkan dengan nota baru.
class TukarBarang {
  const TukarBarang({
    required this.notaReturId,
    required this.nomor,
    required this.uangKembali,
  });

  final String notaReturId;
  final String nomor;

  /// Uang retur yang belum diserahkan ke pembeli.
  final int uangKembali;
}

/// Keranjang yang sedang diisi di perangkat ini.
class SimpananKeranjang {
  SimpananKeranjang(this._data);

  final DataKasirio _data;

  /// Mengganti seluruh keranjang perangkat itu.
  Future<void> simpan(IsiKeranjang isi) => _data.transaction(() async {
    await _hapus(isi.keranjang.perangkatId);
    await _data.into(_data.tabelKeranjang).insert(isi.keranjang);
    await _data.batch((b) {
      b.insertAll(_data.tabelKeranjangBaris, isi.baris);
      b.insertAll(_data.tabelKeranjangBiaya, isi.biaya);
    });
  });

  /// Kosong (null) kalau tidak ada yang sedang diisi.
  Future<IsiKeranjang?> ambil(Tempat tempat) => _data.transaction(() async {
    final id = tempat.perangkatId;
    final keranjang = await (_data.select(
      _data.tabelKeranjang,
    )..where((t) => t.perangkatId.equals(id))).getSingleOrNull();
    if (keranjang == null) return null;
    return IsiKeranjang(
      keranjang,
      baris:
          await (_data.select(_data.tabelKeranjangBaris)
                ..where((t) => t.perangkatId.equals(id))
                ..orderBy([(t) => OrderingTerm.asc(t.urutan)]))
              .get(),
      biaya:
          await (_data.select(_data.tabelKeranjangBiaya)
                ..where((t) => t.perangkatId.equals(id))
                ..orderBy([(t) => OrderingTerm.asc(t.urutan)]))
              .get(),
    );
  });

  /// Panggil di transaksi yang sama dengan penyimpanan nota atau pesanannya.
  /// Kalau terpisah, keranjang yang sudah dibayar bisa muncul lagi.
  Future<void> kosongkan(Tempat tempat) => _hapus(tempat.perangkatId);

  /// Baris dan biayanya ikut terhapus oleh database.
  Future<void> _hapus(String perangkatId) => (_data.delete(
    _data.tabelKeranjang,
  )..where((t) => t.perangkatId.equals(perangkatId))).go();
}

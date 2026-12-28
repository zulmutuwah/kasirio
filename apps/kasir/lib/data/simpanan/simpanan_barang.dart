import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import 'umum.dart';

/// Barang beserta stoknya di satu toko.
class BarangStok {
  const BarangStok(this.barang, this.stok);

  final Barang barang;

  /// Per seribu satuan. Boleh minus.
  final int stok;
}

class SimpananBarang {
  SimpananBarang(this._data);

  final DataKasirio _data;

  /// Barang yang nama atau kodenya memuat semua kata di [teks], urut nama.
  Future<List<BarangStok>> cari(
    Tempat tempat, {
    String teks = '',
    String? kategoriId,
    int paling = 100,
  }) {
    final b = _data.tabelBarang;
    final kata = teks.trim().split(RegExp(r'\s+')).where((k) => k.isNotEmpty);
    return (_denganStok(tempat)
          ..where(
            Expression.and([
              if (kategoriId != null) b.kategoriId.equals(kategoriId),
              for (final k in kata) _memuat(b.nama, k) | _memuat(b.kode, k),
            ], ifEmpty: const Constant(true)),
          )
          ..orderBy([OrderingTerm.asc(b.nama.collate(Collate.noCase))])
          ..limit(paling))
        .map(_baca)
        .get();
  }

  /// Untuk hasil scan. Huruf besar dan kecil dianggap sama.
  Future<BarangStok?> denganKode(Tempat tempat, String kode) =>
      (_denganStok(tempat)..where(
            _data.tabelBarang.kode.collate(Collate.noCase).equals(kode.trim()),
          ))
          .map(_baca)
          .getSingleOrNull();

  JoinedSelectStatement<HasResultSet, dynamic> _denganStok(Tempat tempat) {
    final b = _data.tabelBarang;
    final s = _data.tabelStok;
    return _data.select(b).join([
      leftOuterJoin(
        s,
        s.barangId.equalsExp(b.id) & s.tokoId.equals(tempat.tokoId),
      ),
    ])..where(b.usahaId.equals(tempat.usahaId) & b.dihapusPada.isNull());
  }

  BarangStok _baca(TypedResult baris) => BarangStok(
    baris.readTable(_data.tabelBarang),
    baris.readTableOrNull(_data.tabelStok)?.jumlah ?? 0,
  );

  /// Tidak memakai LIKE, supaya `%` dan `_` yang diketik kasir dicari apa
  /// adanya.
  Expression<bool> _memuat(Expression<String> kolom, String kata) =>
      FunctionCallExpression<int>('instr', [
        kolom.lower(),
        Variable(kata).lower(),
      ]).isBiggerThanValue(0);
}

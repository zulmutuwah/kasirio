import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import '../izin.dart';
import '../tabel/umum.dart';
import 'pemeriksa_izin.dart';
import 'simpanan_aktivitas.dart';
import 'umum.dart';

class KategoriBarang {
  const KategoriBarang(this.kategori, this.banyakBarang);

  final Kategori kategori;
  final int banyakBarang;
}

class SimpananKategori {
  SimpananKategori(this._data) : _aktivitas = SimpananAktivitas(_data);

  final DataKasirio _data;
  final SimpananAktivitas _aktivitas;

  /// Urut nama, beserta banyak barangnya.
  Stream<List<KategoriBarang>> pantau(Tempat tempat) {
    final k = _data.tabelKategori;
    final b = _data.tabelBarang;
    final banyak = b.id.count();
    return (_data.select(k).join([
            leftOuterJoin(
              b,
              b.kategoriId.equalsExp(k.id) & b.dihapusPada.isNull(),
              useColumns: false,
            ),
          ])
          ..addColumns([banyak])
          ..where(k.usahaId.equals(tempat.usahaId) & k.dihapusPada.isNull())
          ..groupBy([k.id])
          ..orderBy([OrderingTerm.asc(k.nama.collate(Collate.noCase))]))
        .watch()
        .map(
          (baris) => [
            for (final r in baris)
              KategoriBarang(r.readTable(k), r.read(banyak)!),
          ],
        );
  }

  Future<String> tambah(Tempat tempat, Pelaku pelaku, String nama) async {
    final rapi = wajibDiisi(nama, 'Isi nama kategori dulu.');
    return _data.transaction(() async {
      await _pastikanIzin(tempat, pelaku);
      await _pastikanBelumDipakai(tempat, rapi);
      final id = idBaru();
      final waktu = _data.sekarang();
      await _data
          .into(_data.tabelKategori)
          .insert(
            TabelKategoriCompanion.insert(
              id: id,
              usahaId: tempat.usahaId,
              nama: rapi,
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
      await _aktivitas.catat(
        tempat,
        pelaku,
        Tindakan.kategoriDitambah,
        keterangan: rapi,
      );
      return id;
    });
  }

  Future<void> gantiNama(
    Tempat tempat,
    Pelaku pelaku,
    String id,
    String nama,
  ) async {
    final rapi = wajibDiisi(nama, 'Isi nama kategori dulu.');
    await _data.transaction(() async {
      await _pastikanIzin(tempat, pelaku);
      final lama = await _kategori(tempat, id);
      if (lama.nama == rapi) return;
      await _pastikanBelumDipakai(tempat, rapi, kecuali: id);
      await _tulis(id, TabelKategoriCompanion(nama: Value(rapi)));
      await _aktivitas.catat(
        tempat,
        pelaku,
        Tindakan.kategoriDiubah,
        keterangan: '${lama.nama} menjadi $rapi',
      );
    });
  }

  /// Barangnya pindah ke [pindahKe]. Kosong berarti menjadi tanpa kategori.
  Future<void> hapus(
    Tempat tempat,
    Pelaku pelaku,
    String id, {
    String? pindahKe,
  }) => _data.transaction(() async {
    await _pastikanIzin(tempat, pelaku);
    final lama = await _kategori(tempat, id);
    final tujuan = pindahKe == null ? null : await _kategori(tempat, pindahKe);
    if (tujuan?.id == id) {
      throw const TidakBisaDisimpan('Pilih kategori lain untuk barangnya.');
    }
    final waktu = _data.sekarang();
    // Barang yang sudah dihapus ikut, karena masih bisa dipulihkan.
    await (_data.update(
      _data.tabelBarang,
    )..where((t) => t.kategoriId.equals(id))).write(
      TabelBarangCompanion(
        kategoriId: Value(tujuan?.id),
        diubahPada: Value(waktu),
      ),
    );
    await _tulis(id, TabelKategoriCompanion(dihapusPada: Value(waktu)));
    await _aktivitas.catat(
      tempat,
      pelaku,
      Tindakan.kategoriDihapus,
      keterangan: tujuan == null
          ? lama.nama
          : '${lama.nama}, barangnya pindah ke ${tujuan.nama}',
    );
  });

  Future<void> _pastikanIzin(Tempat tempat, Pelaku pelaku) => pastikanIzin(
    _data,
    tempat,
    pelaku,
    (p) => p.bolehUbahBarang,
    untuk: 'mengubah kategori',
  );

  Future<void> _pastikanBelumDipakai(
    Tempat tempat,
    String nama, {
    String? kecuali,
  }) async {
    final k = _data.tabelKategori;
    final sama =
        await (_data.select(k)..where(
              (t) =>
                  t.usahaId.equals(tempat.usahaId) &
                  t.dihapusPada.isNull() &
                  t.nama.collate(Collate.noCase).equals(nama),
            ))
            .getSingleOrNull();
    if (sama != null && sama.id != kecuali) {
      throw const TidakBisaDisimpan('Kategori ini sudah ada.');
    }
  }

  Future<Kategori> _kategori(Tempat tempat, String id) async {
    final kategori =
        await (_data.select(_data.tabelKategori)..where(
              (t) =>
                  t.id.equals(id) &
                  t.usahaId.equals(tempat.usahaId) &
                  t.dihapusPada.isNull(),
            ))
            .getSingleOrNull();
    if (kategori == null) {
      throw const TidakBisaDisimpan('Kategori tidak ditemukan.');
    }
    return kategori;
  }

  Future<void> _tulis(String id, TabelKategoriCompanion isi) =>
      (_data.update(_data.tabelKategori)..where((t) => t.id.equals(id))).write(
        isi.copyWith(diubahPada: Value(_data.sekarang())),
      );
}

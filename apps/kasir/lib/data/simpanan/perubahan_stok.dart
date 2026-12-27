part of 'simpanan_stok.dart';

/// Modal barang yang keluar, siap disimpan ke `nota_modal`.
class StokKeluar {
  const StokKeluar._(this.modal, this._hargaBeli);

  /// Urut menurut keluarnya. Simpan `urutan`-nya, karena dipakai saat retur.
  final List<BagianModal> modal;
  final int Function(String? lapisanId) _hargaBeli;

  int get nilai => jumlahModal(modal);

  /// Harga beli asli bagian itu, untuk `nota_modal.harga_beli`.
  int hargaBeli(BagianModal bagian) => _hargaBeli(bagian.lapisanId);
}

/// Perubahan stok yang sedang disusun di dalam [SimpananStok.ubah].
///
/// Hitungannya langsung berlaku untuk pemanggilan berikutnya, jadi dua baris
/// nota dengan barang yang sama tidak memakai stok yang sama. Datanya baru
/// ditulis setelah semuanya selesai.
class PerubahanStok {
  PerubahanStok._(this._data, this._tempat, this._pelaku, this.metode);

  final DataKasirio _data;
  final Tempat _tempat;
  final Pelaku _pelaku;
  final MetodeModal metode;
  final _buku = <String, _BukuStok>{};
  final _riwayat = <TabelStokRiwayatCompanion>[];

  /// Barang beserta stoknya sesudah perubahan sejauh ini. Barang yang sudah
  /// dihapus tetap bisa dibaca, karena mungkin masih ada di keranjang.
  Future<(Barang, StokBarang)> baca(String barangId) async {
    final buku = await _ambil(barangId);
    return (buku.barang, buku.stok);
  }

  /// Barang keluar. Tidak pernah menolak: kekurangannya menjadi stok minus.
  ///
  /// [jumlah] dalam satuan terkecil. [satuan] dan [isi] hanya untuk riwayat.
  /// Barang yang stoknya tidak dihitung hanya dicari modalnya.
  Future<StokKeluar> keluar(
    String barangId,
    Jumlah jumlah, {
    required AlasanStok alasan,
    String? notaBarisId,
    String? satuan,
    int isi = 1,
    String? catatan,
  }) async {
    final buku = await _ambil(barangId);
    final hargaBarang = buku.barang.hargaBeli;
    if (!buku.barang.stokDihitung) {
      return StokKeluar._([
        modalTanpaStok(jumlah: jumlah, hargaBeli: hargaBarang),
      ], (_) => hargaBarang);
    }
    final hasil = barangKeluar(
      buku.stok,
      metode: metode,
      jumlah: jumlah,
      hargaBeli: hargaBarang,
    );
    buku.stok = hasil.stok;
    _catat(
      buku,
      -jumlah.perseribu,
      alasan: alasan,
      notaBarisId: notaBarisId,
      satuan: satuan,
      isi: isi,
      catatan: catatan,
    );
    return StokKeluar._(
      hasil.modal,
      (id) => id == null ? hargaBarang : buku.lapisan[id]!.hargaBeli,
    );
  }

  /// Barang masuk sebagai lapisan baru. Stok minus ditutup dulu.
  ///
  /// Untuk [AlasanStok.barangDatang], [hargaBeli] juga menjadi harga beli di
  /// data barang, kecuali barangnya gratis.
  Future<void> masuk(
    String barangId,
    Jumlah jumlah, {
    required int hargaBeli,
    required AlasanStok alasan,
    String? satuan,
    int isi = 1,
    String? catatan,
  }) async {
    final buku = await _ambil(barangId);
    if (!buku.barang.stokDihitung) throw _tanpaStok;
    final id = idBaru();
    buku.stok = barangMasuk(
      buku.stok,
      id: id,
      jumlah: jumlah,
      hargaBeli: hargaBeli,
    ).stok;
    final riwayatId = _catat(
      buku,
      jumlah.perseribu,
      alasan: alasan,
      satuan: satuan,
      isi: isi,
      catatan: catatan,
    );
    _lapisanBaru(buku, id, riwayatId, jumlah, hargaBeli);
    if (alasan == AlasanStok.barangDatang && hargaBeli > 0) {
      buku.barang = buku.barang.copyWith(hargaBeli: hargaBeli);
    }
  }

  /// Barang kembali ke lapisan asalnya dengan modal di nota asal.
  ///
  /// [modal] dari `modalKembali` atau `hitungRetur`. Bagian yang dulu terjual
  /// saat stok minus masuk sebagai lapisan baru.
  Future<void> kembali(
    String barangId,
    List<BagianModal> modal, {
    AlasanStok alasan = AlasanStok.retur,
    String? notaBarisId,
    String? satuan,
    int isi = 1,
    String? catatan,
  }) async {
    final buku = await _ambil(barangId);
    if (!buku.barang.stokDihitung) return;
    await _sertakan(buku, {for (final m in modal) ?m.lapisanId});
    final id = idBaru();
    buku.stok = barangKembali(buku.stok, modal: modal, idLapisanBaru: id).stok;
    Jumlah semua(Iterable<BagianModal> isi) =>
        isi.fold(Jumlah.nol, (total, m) => total + m.jumlah);
    final riwayatId = _catat(
      buku,
      semua(modal).perseribu,
      alasan: alasan,
      notaBarisId: notaBarisId,
      satuan: satuan,
      isi: isi,
      catatan: catatan,
    );
    if (buku.stok.lapisan.any((l) => l.id == id)) {
      _lapisanBaru(
        buku,
        id,
        riwayatId,
        semua(modal.where((m) => m.lapisanId == null)),
        buku.barang.hargaBeli,
      );
    }
  }

  Future<_BukuStok> _ambil(String barangId) async =>
      _buku[barangId] ??= await _bacaBuku(barangId);

  Future<_BukuStok> _bacaBuku(String barangId) async {
    final barang =
        await (_data.select(_data.tabelBarang)..where(
              (t) => t.id.equals(barangId) & t.usahaId.equals(_tempat.usahaId),
            ))
            .getSingleOrNull();
    if (barang == null) {
      throw const TidakBisaDisimpan('Barang tidak ditemukan.');
    }
    final stok =
        await (_data.select(_data.tabelStok)..where(
              (t) =>
                  t.barangId.equals(barangId) & t.tokoId.equals(_tempat.tokoId),
            ))
            .getSingleOrNull();
    final lapisan = await _bacaLapisan(
      barangId,
      (t) => t.sisa.isBiggerThanValue(0),
    );
    final minus =
        lapisan.fold(0, (total, l) => total + l.sisa) - (stok?.jumlah ?? 0);
    return _BukuStok(barang, lapisan, Jumlah(minus < 0 ? 0 : minus));
  }

  /// Lapisan yang sudah habis tidak ikut dibaca, padahal bisa menjadi tempat
  /// barang kembali.
  Future<void> _sertakan(_BukuStok buku, Set<String> id) async {
    final kurang = id.difference(buku.lapisan.keys.toSet());
    if (kurang.isEmpty) return;
    for (final l in await _bacaLapisan(
      buku.barang.id,
      (t) => t.id.isIn(kurang),
    )) {
      buku.lapisan[l.id] = l;
      buku.asal[l.id] = l;
    }
    final sekarang = {for (final l in buku.stok.lapisan) l.id: l};
    buku.stok = StokBarang(
      lapisan: [
        for (final l in _urut(buku.lapisan.values)) sekarang[l.id] ?? _inti(l),
      ],
      minus: buku.stok.minus,
    );
  }

  Future<List<StokLapisan>> _bacaLapisan(
    String barangId,
    Expression<bool> Function($TabelStokLapisanTable t) saring,
  ) async => _urut(
    await (_data.select(_data.tabelStokLapisan)..where(
          (t) =>
              t.barangId.equals(barangId) &
              t.tokoId.equals(_tempat.tokoId) &
              t.dihapusPada.isNull() &
              saring(t),
        ))
        .get(),
  );

  String _catat(
    _BukuStok buku,
    int jumlah, {
    required AlasanStok alasan,
    required String? satuan,
    required int isi,
    required String? catatan,
    String? notaBarisId,
  }) {
    final id = idBaru();
    _riwayat.add(
      TabelStokRiwayatCompanion.insert(
        id: id,
        usahaId: _tempat.usahaId,
        tokoId: _tempat.tokoId,
        perangkatId: _tempat.perangkatId,
        stafId: _pelaku.stafId,
        barangId: buku.barang.id,
        jumlah: jumlah,
        satuan: satuan ?? buku.barang.satuan,
        isi: Value(isi),
        alasan: alasan,
        catatan: Value(bolehKosong(catatan)),
        notaBarisId: Value(notaBarisId),
        dibuatPada: _data.sekarang(),
      ),
    );
    return id;
  }

  void _lapisanBaru(
    _BukuStok buku,
    String id,
    String riwayatId,
    Jumlah jumlah,
    int hargaBeli,
  ) {
    final waktu = _data.sekarang();
    // Dua lapisan tidak boleh bertanggal persis sama, karena urutannya
    // menentukan modal.
    var masukPada = waktu;
    while (buku.lapisan.values.any(
      (l) => l.masukPada.isAtSameMomentAs(masukPada),
    )) {
      masukPada = masukPada.add(const Duration(milliseconds: 1));
    }
    final isi = buku.stok.lapisan.firstWhere((l) => l.id == id);
    buku.lapisan[id] = StokLapisan(
      id: id,
      usahaId: _tempat.usahaId,
      tokoId: _tempat.tokoId,
      barangId: buku.barang.id,
      riwayatId: riwayatId,
      masukPada: masukPada,
      jumlahAwal: jumlah.perseribu,
      sisa: isi.sisa.perseribu,
      hargaBeli: hargaBeli,
      nilaiSisa: isi.nilai,
      dibuatPada: waktu,
      diubahPada: waktu,
    );
  }

  Future<void> _simpan() async {
    final waktu = _data.sekarang();
    for (final r in _riwayat) {
      await _data.into(_data.tabelStokRiwayat).insert(r);
    }
    for (final buku in _buku.values) {
      for (final l in buku.stok.lapisan) {
        final lama = buku.asal[l.id];
        final baru = buku.lapisan[l.id]!.copyWith(
          sisa: l.sisa.perseribu,
          nilaiSisa: l.nilai,
        );
        if (lama == null) {
          await _data.into(_data.tabelStokLapisan).insert(baru);
        } else if (baru != lama) {
          await _data
              .update(_data.tabelStokLapisan)
              .replace(baru.copyWith(diubahPada: waktu));
        }
      }
      if (buku.barang.hargaBeli != buku.hargaBeliAsal) {
        await (_data.update(
          _data.tabelBarang,
        )..where((t) => t.id.equals(buku.barang.id))).write(
          TabelBarangCompanion(
            hargaBeli: Value(buku.barang.hargaBeli),
            diubahPada: Value(waktu),
          ),
        );
      }
    }
  }

  static const _tanpaStok = TidakBisaDisimpan(
    'Stok barang ini tidak dihitung.',
  );
}

/// Satu barang selama perubahan disusun.
class _BukuStok {
  _BukuStok(this.barang, List<StokLapisan> lapisan, Jumlah minus)
    : hargaBeliAsal = barang.hargaBeli,
      asal = {for (final l in lapisan) l.id: l},
      lapisan = {for (final l in lapisan) l.id: l},
      stok = StokBarang(
        lapisan: [for (final l in lapisan) _inti(l)],
        minus: minus,
      );

  Barang barang;
  final int hargaBeliAsal;
  StokBarang stok;

  /// Seperti di database, sebelum perubahan ini.
  final Map<String, StokLapisan> asal;

  /// Keterangan lapisan. Sisa dan nilainya yang terbaru ada di [stok].
  final Map<String, StokLapisan> lapisan;
}

Lapisan _inti(StokLapisan l) =>
    Lapisan(id: l.id, sisa: Jumlah(l.sisa), nilai: l.nilaiSisa);

/// Dari yang paling lama masuk.
List<StokLapisan> _urut(Iterable<StokLapisan> lapisan) =>
    [...lapisan]..sort((a, b) {
      final waktu = a.masukPada.compareTo(b.masukPada);
      return waktu != 0 ? waktu : a.id.compareTo(b.id);
    });

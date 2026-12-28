import 'package:drift/drift.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;

import '../data_kasirio.dart';
import '../izin.dart';
import '../tabel/pembayaran.dart';
import '../tabel/umum.dart';
import 'pemeriksa_izin.dart';
import 'simpanan_aktivitas.dart';
import 'umum.dart';

extension HitunganCaraBayar on CaraBayar {
  bool get tunai => jenis == JenisBayar.tunai;

  /// Ada potongan dari bank atau penyedia pembayaran.
  bool get berMdr => mdrPersen > 0 || mdrRupiah > 0;

  /// Untuk `periksaBayar` dan `hitungBayar`.
  Bayar menerima(int jumlah) => tunai
      ? Bayar.tunai(jumlah)
      : Bayar.selainTunai(
          jumlah,
          mdrPersen: Persen(mdrPersen),
          mdrRupiah: mdrRupiah,
        );
}

class SimpananCaraBayar {
  SimpananCaraBayar(this._data) : _aktivitas = SimpananAktivitas(_data);

  final DataKasirio _data;
  final SimpananAktivitas _aktivitas;

  /// Dipanggil sekali, di dalam transaksi yang membuat tokonya.
  Future<void> isiBawaan(Tempat tempat) async {
    final waktu = _data.sekarang();
    for (final (urutan, jenis) in JenisBayar.bawaan.indexed) {
      await _data
          .into(_data.tabelCaraBayar)
          .insert(
            TabelCaraBayarCompanion.insert(
              id: idBaru(),
              usahaId: tempat.usahaId,
              tokoId: tempat.tokoId,
              jenis: jenis,
              nama: jenis.nama,
              urutan: urutan,
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
    }
  }

  /// Cara bayar toko menurut urutannya, termasuk yang dimatikan.
  Stream<List<CaraBayar>> pantau(Tempat tempat) => _semua(tempat).watch();

  /// Menambah cara bayar lain, misalnya dompet digital.
  Future<void> tambah(
    Tempat tempat,
    Pelaku pelaku, {
    required String nama,
    int mdrPersen = 0,
    int mdrRupiah = 0,
  }) => _data.transaction(() async {
    await _pastikanBoleh(tempat, pelaku);
    final semua = await _semua(tempat).get();
    final rapi = _periksaNama(nama, semua);
    _periksaMdr(mdrPersen, mdrRupiah);
    final waktu = _data.sekarang();
    await _data
        .into(_data.tabelCaraBayar)
        .insert(
          TabelCaraBayarCompanion.insert(
            id: idBaru(),
            usahaId: tempat.usahaId,
            tokoId: tempat.tokoId,
            jenis: JenisBayar.lainnya,
            nama: rapi,
            urutan: semua.isEmpty ? 0 : semua.last.urutan + 1,
            mdrPersen: Value(mdrPersen),
            mdrRupiah: Value(mdrRupiah),
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
        );
    await _aktivitas.catat(
      tempat,
      pelaku,
      Tindakan.caraBayarDitambah,
      keterangan: rapi,
    );
  });

  /// Nama cara bayar bawaan tidak bisa diganti. Nota lama tidak ikut berubah.
  Future<void> ubah(
    Tempat tempat,
    Pelaku pelaku,
    String id, {
    String? nama,
    required bool aktif,
    int mdrPersen = 0,
    int mdrRupiah = 0,
  }) => _data.transaction(() async {
    await _pastikanBoleh(tempat, pelaku);
    final semua = await _semua(tempat).get();
    final lama = _cari(semua, id);
    if (lama.aktif && !aktif) _pastikanAdaLain(semua, id);
    if (lama.tunai) {
      mdrPersen = 0;
      mdrRupiah = 0;
    }
    _periksaMdr(mdrPersen, mdrRupiah);
    final baru = lama.copyWith(
      nama: nama != null && lama.jenis == JenisBayar.lainnya
          ? _periksaNama(nama, semua, kecuali: id)
          : null,
      aktif: aktif,
      mdrPersen: mdrPersen,
      mdrRupiah: mdrRupiah,
    );
    if (baru == lama) return;
    await _tulis(baru);
    await _aktivitas.catat(
      tempat,
      pelaku,
      Tindakan.caraBayarDiubah,
      keterangan: [
        lama.nama == baru.nama ? lama.nama : '${lama.nama} jadi ${baru.nama}',
        if (lama.aktif != aktif) aktif ? 'dinyalakan' : 'dimatikan',
        if (lama.mdrPersen != mdrPersen || lama.mdrRupiah != mdrRupiah)
          'potongan ${tulisJumlah(mdrPersen * 10)}% + '
              '${tulisRupiah(mdrRupiah)}',
      ].join(', '),
    );
  });

  /// Hanya untuk yang ditambahkan toko. Yang bawaan cukup dimatikan.
  Future<void> hapus(
    Tempat tempat,
    Pelaku pelaku,
    String id, {
    bool urungkan = false,
  }) => _data.transaction(() async {
    await _pastikanBoleh(tempat, pelaku);
    final semua = await _semua(tempat).get();
    final CaraBayar lama;
    if (urungkan) {
      lama = await (_data.select(
        _data.tabelCaraBayar,
      )..where((t) => t.id.equals(id))).getSingle();
      _periksaNama(lama.nama, semua, kecuali: id);
    } else {
      lama = _cari(semua, id);
      if (lama.jenis != JenisBayar.lainnya) {
        throw const TidakBisaDisimpan(
          'Cara bayar bawaan tidak bisa dihapus, tetapi bisa dimatikan.',
        );
      }
      if (lama.aktif) _pastikanAdaLain(semua, id);
    }
    await _tulis(
      lama.copyWith(dihapusPada: Value(urungkan ? null : _data.sekarang())),
    );
    await _aktivitas.catat(
      tempat,
      pelaku,
      urungkan ? Tindakan.caraBayarDitambah : Tindakan.caraBayarDihapus,
      keterangan: lama.nama,
    );
  });

  SimpleSelectStatement<$TabelCaraBayarTable, CaraBayar> _semua(
    Tempat tempat,
  ) => _data.select(_data.tabelCaraBayar)
    ..where((t) => t.tokoId.equals(tempat.tokoId) & t.dihapusPada.isNull())
    ..orderBy([(t) => OrderingTerm.asc(t.urutan)]);

  CaraBayar _cari(List<CaraBayar> semua, String id) =>
      semua.where((c) => c.id == id).firstOrNull ??
      (throw const TidakBisaDisimpan('Cara bayar tidak ditemukan.'));

  Future<void> _tulis(CaraBayar baru) => _data
      .update(_data.tabelCaraBayar)
      .replace(baru.copyWith(diubahPada: _data.sekarang()));

  void _pastikanAdaLain(List<CaraBayar> semua, String id) {
    if (!semua.any((c) => c.aktif && c.id != id)) {
      throw const TidakBisaDisimpan(
        'Paling sedikit satu cara bayar harus menyala.',
      );
    }
  }

  String _periksaNama(String nama, List<CaraBayar> semua, {String? kecuali}) {
    final rapi = wajibDiisi(nama, 'Isi namanya dulu.');
    final kecil = rapi.toLowerCase();
    if (kecil == JenisBayar.kasbon.nama.toLowerCase() ||
        semua.any((c) => c.id != kecuali && c.nama.toLowerCase() == kecil)) {
      throw const TidakBisaDisimpan('Nama ini sudah dipakai.');
    }
    return rapi;
  }

  void _periksaMdr(int persen, int rupiah) {
    if (persen < 0 || persen > 10000 || rupiah < 0) {
      throw const TidakBisaDisimpan('Potongannya paling banyak 100%.');
    }
  }

  Future<void> _pastikanBoleh(Tempat tempat, Pelaku pelaku) => pastikanIzin(
    _data,
    tempat,
    pelaku,
    (p) => p.bolehUbahToko,
    untuk: 'mengubah pengaturan toko',
  );
}

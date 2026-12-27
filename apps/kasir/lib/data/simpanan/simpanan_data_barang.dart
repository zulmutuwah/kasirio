import 'package:drift/drift.dart';
import 'package:inti_dart/inti_dart.dart';

import '../data_kasirio.dart';
import '../izin.dart';
import '../tabel/staf.dart';
import '../tabel/stok.dart';
import '../tabel/umum.dart';
import 'daftar_barang.dart';
import 'pemeriksa_izin.dart';
import 'simpanan_aktivitas.dart';
import 'simpanan_stok.dart';
import 'umum.dart';

/// Isian di Isi Data Barang.
class IsiBarang {
  const IsiBarang({
    required this.nama,
    required this.satuan,
    required this.hargaJual,
    this.kode = '',
    this.kategoriId,
    this.hargaBeli,
    this.stokDihitung = true,
    this.stokMinimum,
    this.diskonPersen,
    this.diskonRupiah,
    this.rak,
    this.beratGram,
    this.keterangan,
    this.tampilDiKasir = true,
  });

  final String nama;

  /// Kosong berarti dibuatkan aplikasi.
  final String kode;
  final String? kategoriId;
  final String satuan;

  /// Kosong berarti belum diketahui, atau harga lamanya tidak diubah.
  final int? hargaBeli;
  final int hargaJual;

  /// Hanya dibaca untuk barang baru. Jenis barang tidak bisa diganti.
  final bool stokDihitung;
  final int? stokMinimum;
  final int? diskonPersen;
  final int? diskonRupiah;
  final String? rak;
  final int? beratGram;
  final String? keterangan;
  final bool tampilDiKasir;
}

const kodeTerpanjang = 20;

/// Menambah, mengubah, dan menghapus barang.
class SimpananDataBarang {
  SimpananDataBarang(this._data)
    : _aktivitas = SimpananAktivitas(_data),
      _stok = SimpananStok(_data);

  final DataKasirio _data;
  final SimpananAktivitas _aktivitas;
  final SimpananStok _stok;

  /// [stokAwal] membuat lapisan pertama dengan harga beli di isian.
  Future<String> tambah(
    Tempat tempat,
    Pelaku pelaku,
    IsiBarang isi, {
    Jumlah stokAwal = Jumlah.nol,
  }) => _data.transaction(() async {
    await _pastikanIzin(tempat, pelaku);
    final rapi = await _rapikan(tempat, isi);
    if (stokAwal > Jumlah.nol) {
      if (!isi.stokDihitung) {
        throw const TidakBisaDisimpan('Stok barang ini tidak dihitung.');
      }
      if (isi.hargaBeli == null) {
        throw const TidakBisaDisimpan('Isi harga beli untuk stok yang ada.');
      }
    }
    final id = idBaru();
    final waktu = _data.sekarang();
    await _data
        .into(_data.tabelBarang)
        .insert(
          rapi.copyWith(
            id: Value(id),
            usahaId: Value(tempat.usahaId),
            hargaBeli: Value(isi.hargaBeli ?? 0),
            stokDihitung: Value(isi.stokDihitung),
            dibuatPada: Value(waktu),
            diubahPada: Value(waktu),
          ),
        );
    if (stokAwal > Jumlah.nol) {
      await _stok.ubah(
        tempat,
        pelaku,
        (stok) => stok.masuk(
          id,
          stokAwal,
          hargaBeli: isi.hargaBeli!,
          alasan: AlasanStok.stokAwal,
        ),
      );
    }
    await _aktivitas.catat(
      tempat,
      pelaku,
      Tindakan.barangDitambah,
      keterangan: rapi.nama.value,
    );
    return id;
  });

  Future<void> ubah(Tempat tempat, Pelaku pelaku, String id, IsiBarang isi) =>
      _data.transaction(() async {
        await _pastikanIzin(tempat, pelaku);
        final lama = await _barang(tempat, id);
        final rapi = await _rapikan(tempat, isi, lama: lama);
        final hargaBeli = isi.hargaBeli ?? lama.hargaBeli;
        if (hargaBeli != lama.hargaBeli) {
          await pastikanIzin(
            _data,
            tempat,
            pelaku,
            (p) => p.bolehLihatModal,
            untuk: 'mengubah harga beli',
          );
          final stok =
              await (_data.select(_data.tabelStok)..where(
                    (t) =>
                        t.barangId.equals(id) & t.tokoId.equals(tempat.tokoId),
                  ))
                  .getSingleOrNull();
          if (hargaBeliDikunci(
            lama,
            stok?.jumlah ?? 0,
            await _stok.metode(tempat),
          )) {
            throw const TidakBisaDisimpan(
              'Selama ada stok, harga beli berubah saat barang datang atau '
              'diperbaiki di Rincian Barang.',
            );
          }
        }
        final baru = lama.copyWithCompanion(
          rapi.copyWith(hargaBeli: Value(hargaBeli)),
        );
        if (baru == lama) return;
        await _data
            .update(_data.tabelBarang)
            .replace(baru.copyWith(diubahPada: _data.sekarang()));
        await _aktivitas.catat(
          tempat,
          pelaku,
          Tindakan.barangDiubah,
          keterangan: [
            if (lama.nama != baru.nama)
              '${lama.nama} menjadi ${baru.nama}'
            else
              lama.nama,
            if (lama.hargaJual != baru.hargaJual)
              'harga jual ${tulisRupiah(lama.hargaJual)} menjadi '
                  '${tulisRupiah(baru.hargaJual)}',
            if (lama.hargaBeli != baru.hargaBeli)
              'harga beli ${tulisRupiah(lama.hargaBeli)} menjadi '
                  '${tulisRupiah(baru.hargaBeli)}',
          ].join(', '),
        );
      });

  /// Barangnya hilang dari daftar, tetapi nota, stok, dan riwayatnya tetap.
  Future<void> hapus(Tempat tempat, Pelaku pelaku, String id) =>
      _data.transaction(() async {
        await _pastikanBolehHapus(tempat, pelaku);
        final lama = await _barang(tempat, id);
        final waktu = _data.sekarang();
        await _tulisHapus(id, waktu);
        await _aktivitas.catat(
          tempat,
          pelaku,
          Tindakan.barangDihapus,
          keterangan: lama.nama,
        );
      });

  /// Mengurungkan [hapus].
  Future<void> pulihkan(Tempat tempat, Pelaku pelaku, String id) =>
      _data.transaction(() async {
        await _pastikanBolehHapus(tempat, pelaku);
        final lama = await _barang(tempat, id, terhapus: true);
        await _pastikanBelumDipakai(tempat, lama.nama, lama.kode, kecuali: id);
        await _tulisHapus(id, null);
        await _aktivitas.catat(
          tempat,
          pelaku,
          Tindakan.barangDipulihkan,
          keterangan: lama.nama,
        );
      });

  /// Satuan yang sudah dipakai barang lain, urut nama.
  Future<List<String>> satuan(Tempat tempat) {
    final b = _data.tabelBarang;
    return (_data.selectOnly(b, distinct: true)
          ..addColumns([b.satuan])
          ..where(b.usahaId.equals(tempat.usahaId) & b.dihapusPada.isNull())
          ..orderBy([OrderingTerm.asc(b.satuan.collate(Collate.noCase))]))
        .map((r) => r.read(b.satuan)!)
        .get();
  }

  Future<TabelBarangCompanion> _rapikan(
    Tempat tempat,
    IsiBarang isi, {
    Barang? lama,
  }) async {
    final nama = wajibDiisi(isi.nama, 'Isi nama barang dulu.');
    final satuan = wajibDiisi(isi.satuan, 'Isi satuannya dulu.');
    if (isi.hargaJual <= 0) {
      throw const TidakBisaDisimpan('Isi harga jual dulu.');
    }
    if ((isi.diskonPersen ?? 0) > 10000 ||
        (isi.diskonRupiah ?? 0) > isi.hargaJual) {
      throw const TidakBisaDisimpan('Diskon tidak boleh melebihi harga jual.');
    }
    var kode = isi.kode.trim().toUpperCase();
    if (kode.isEmpty) kode = lama?.kode ?? await _kodeBaru(tempat);
    if (kode.length > kodeTerpanjang ||
        !RegExp(r'^[A-Z0-9-]+$').hasMatch(kode)) {
      throw const TidakBisaDisimpan(
        'Kode hanya huruf, angka, dan strip, paling panjang '
        '$kodeTerpanjang.',
      );
    }
    await _pastikanBelumDipakai(tempat, nama, kode, kecuali: lama?.id);
    return TabelBarangCompanion(
      nama: Value(nama),
      kode: Value(kode),
      kategoriId: Value(isi.kategoriId),
      satuan: Value(satuan),
      hargaJual: Value(isi.hargaJual),
      stokMinimum: Value(isi.stokMinimum),
      diskonPersen: Value(isi.diskonPersen),
      diskonRupiah: Value(isi.diskonRupiah),
      rak: Value(bolehKosong(isi.rak)),
      beratGram: Value(isi.beratGram),
      keterangan: Value(bolehKosong(isi.keterangan)),
      tampilDiKasir: Value(isi.tampilDiKasir),
    );
  }

  /// Memakai kode perangkat, misalnya A1-0001, supaya dua perangkat tanpa
  /// internet tidak membuat kode yang sama.
  Future<String> _kodeBaru(Tempat tempat) async {
    final perangkat = await (_data.select(
      _data.tabelPerangkat,
    )..where((t) => t.id.equals(tempat.perangkatId))).getSingle();
    final awal = '${perangkat.kode}-';
    // Yang sudah dihapus ikut dihitung, supaya kodenya tidak dipakai lagi.
    final terakhir = await _data
        .customSelect(
          'SELECT max(CAST(substr(kode, ?2) AS INTEGER)) AS nomor FROM barang '
          'WHERE usaha_id = ?1 AND substr(kode, 1, ?2 - 1) = ?3 COLLATE NOCASE '
          "AND length(kode) < ?2 + 9 AND substr(kode, ?2) NOT GLOB '*[^0-9]*'",
          variables: [
            Variable(tempat.usahaId),
            Variable(awal.length + 1),
            Variable(awal),
          ],
        )
        .getSingle();
    final nomor = (terakhir.readNullable<int>('nomor') ?? 0) + 1;
    return '$awal${'$nomor'.padLeft(4, '0')}';
  }

  Future<void> _pastikanBelumDipakai(
    Tempat tempat,
    String nama,
    String kode, {
    String? kecuali,
  }) async {
    final semua =
        await (_data.select(_data.tabelBarang)..where(
              (t) =>
                  t.usahaId.equals(tempat.usahaId) &
                  t.dihapusPada.isNull() &
                  (t.nama.collate(Collate.noCase).equals(nama) |
                      t.kode.collate(Collate.noCase).equals(kode)),
            ))
            .get();
    for (final b in semua) {
      if (b.id == kecuali) continue;
      throw TidakBisaDisimpan(
        b.kode.toUpperCase() == kode.toUpperCase()
            ? 'Kode ini sudah dipakai ${b.nama}.'
            : 'Barang dengan nama ini sudah ada.',
      );
    }
  }

  Future<void> _pastikanIzin(Tempat tempat, Pelaku pelaku) => pastikanIzin(
    _data,
    tempat,
    pelaku,
    (Peran p) => p.bolehUbahBarang,
    untuk: 'mengubah barang',
  );

  Future<void> _pastikanBolehHapus(Tempat tempat, Pelaku pelaku) =>
      pastikanIzin(
        _data,
        tempat,
        pelaku,
        (p) => p.bolehHapusBarang,
        untuk: 'menghapus barang',
      );

  Future<Barang> _barang(
    Tempat tempat,
    String id, {
    bool terhapus = false,
  }) async {
    final barang =
        await (_data.select(_data.tabelBarang)..where(
              (t) =>
                  t.id.equals(id) &
                  t.usahaId.equals(tempat.usahaId) &
                  (terhapus
                      ? t.dihapusPada.isNotNull()
                      : t.dihapusPada.isNull()),
            ))
            .getSingleOrNull();
    if (barang == null) {
      throw const TidakBisaDisimpan('Barang tidak ditemukan.');
    }
    return barang;
  }

  Future<void> _tulisHapus(String id, DateTime? dihapusPada) =>
      (_data.update(_data.tabelBarang)..where((t) => t.id.equals(id))).write(
        TabelBarangCompanion(
          dihapusPada: Value(dihapusPada),
          diubahPada: Value(_data.sekarang()),
        ),
      );
}

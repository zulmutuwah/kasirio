import 'package:drift/drift.dart';
import 'package:inti_dart/inti_dart.dart';

import '../data_kasirio.dart';
import '../izin.dart';
import '../metode_modal.dart';
import '../tabel/stok.dart';
import '../tabel/umum.dart';
import 'pemeriksa_izin.dart';
import 'simpanan_aktivitas.dart';
import 'simpanan_pengaturan.dart';
import 'simpanan_pin.dart';
import 'umum.dart';

part 'perubahan_stok.dart';

/// Satu catatan stok, beserta stok sesudahnya dan nama pencatatnya.
class CatatanStok {
  const CatatanStok(this.riwayat, {required this.sesudah, required this.oleh});

  final StokRiwayat riwayat;
  final int sesudah;
  final String oleh;
}

/// Satu-satunya jalan mengubah stok. Riwayat dan lapisannya selalu ditulis
/// bersama, jadi tidak mungkin berbeda.
class SimpananStok {
  SimpananStok(this._data)
    : _aktivitas = SimpananAktivitas(_data),
      _pengaturan = SimpananPengaturan(_data);

  final DataKasirio _data;
  final SimpananAktivitas _aktivitas;
  final SimpananPengaturan _pengaturan;

  /// Menjalankan [kerja], lalu menulis semua perubahan stoknya.
  ///
  /// Boleh dipanggil di dalam transaksi lain, misalnya penyimpanan nota. Baris
  /// nota dan notanya ditulis di dalam [kerja], karena riwayat stok merujuk
  /// ke sana. Kalau ada yang gagal, semuanya batal.
  ///
  /// Izinnya tidak diperiksa di sini, karena kasir boleh menjual tanpa izin
  /// Ubah stok.
  Future<T> ubah<T>(
    Tempat tempat,
    Pelaku pelaku,
    Future<T> Function(PerubahanStok stok) kerja,
  ) => _data.transaction(() async {
    final metode = await _pengaturan.ambil(tempat, setelanMetodeModal);
    final stok = PerubahanStok._(_data, tempat, pelaku, metode.metode);
    final hasil = await kerja(stok);
    await stok._simpan();
    return hasil;
  });

  /// Menambah stok. [hargaBeli] wajib untuk barang datang. Alasan lain
  /// memakai harga beli di data barang.
  Future<void> tambah(
    Tempat tempat,
    Pelaku pelaku,
    String barangId, {
    required Jumlah jumlah,
    required AlasanStok alasan,
    int? hargaBeli,
    String? catatan,
  }) => _ubahSendiri(tempat, pelaku, (stok) async {
    if (jumlah == Jumlah.nol) throw _jumlahKosong;
    final datang = alasan == AlasanStok.barangDatang;
    if (datang && hargaBeli == null) {
      throw const TidakBisaDisimpan('Isi harga beli barang yang datang.');
    }
    final (barang, _) = await stok.baca(barangId);
    await stok.masuk(
      barangId,
      jumlah,
      hargaBeli: datang ? hargaBeli! : barang.hargaBeli,
      alasan: alasan,
      catatan: catatan,
    );
  });

  /// Mengurangi stok. Berbeda dari penjualan, tidak boleh melebihi yang
  /// tercatat.
  Future<void> kurangi(
    Tempat tempat,
    Pelaku pelaku,
    String barangId, {
    required Jumlah jumlah,
    required AlasanStok alasan,
    String? catatan,
  }) => _ubahSendiri(tempat, pelaku, (stok) async {
    if (jumlah == Jumlah.nol) throw _jumlahKosong;
    final (barang, isi) = await stok.baca(barangId);
    if (!barang.stokDihitung) throw PerubahanStok._tanpaStok;
    if (jumlah.perseribu > isi.stok) {
      throw TidakBisaDisimpan(
        'Stok tercatat ${tulisJumlah(isi.stok)} ${barang.satuan}. Pakai '
        'Samakan kalau jumlahnya berbeda.',
      );
    }
    await stok.keluar(barangId, jumlah, alasan: alasan, catatan: catatan);
  });

  /// Menyamakan stok dengan [hitungan] di rak.
  ///
  /// [tercatat] adalah stok yang dilihat saat menghitung. Kalau sudah berubah,
  /// ditolak, supaya penjualan yang baru terjadi tidak hilang.
  Future<void> samakan(
    Tempat tempat,
    Pelaku pelaku,
    String barangId, {
    required Jumlah hitungan,
    required int tercatat,
    AlasanStok alasan = AlasanStok.koreksi,
    String? catatan,
  }) => _ubahSendiri(tempat, pelaku, (stok) async {
    final (barang, isi) = await stok.baca(barangId);
    if (!barang.stokDihitung) throw PerubahanStok._tanpaStok;
    if (isi.stok != tercatat) {
      throw TidakBisaDisimpan(
        'Stoknya baru berubah menjadi ${tulisJumlah(isi.stok)} '
        '${barang.satuan}. Periksa lagi hitungannya.',
      );
    }
    final beda = hitungan.perseribu - isi.stok;
    if (beda == 0) {
      throw const TidakBisaDisimpan('Jumlahnya sudah sama.');
    }
    if (beda > 0) {
      await stok.masuk(
        barangId,
        Jumlah(beda),
        hargaBeli: barang.hargaBeli,
        alasan: AlasanStok.koreksi,
        catatan: catatan,
      );
    } else {
      await stok.keluar(
        barangId,
        Jumlah(-beda),
        alasan: alasan,
        catatan: catatan,
      );
    }
  });

  /// Membetulkan harga beli satu lapisan yang belum terjual. Nota lama tidak
  /// berubah.
  ///
  /// Kalau lapisan itu yang terakhir datang, harga beli di data barang ikut
  /// dibetulkan.
  Future<void> perbaikiHarga(
    Tempat tempat,
    Pelaku pelaku,
    BuktiPemilik? bukti,
    String lapisanId, {
    required int hargaBeli,
  }) => _data.transaction(() async {
    await _pastikanPemilik(tempat, pelaku, bukti);
    final t = _data.tabelStokLapisan;
    final lama =
        await (_data.select(t)..where(
              (t) => t.id.equals(lapisanId) & t.tokoId.equals(tempat.tokoId),
            ))
            .getSingleOrNull();
    if (lama == null || lama.sisa == 0) {
      throw const TidakBisaDisimpan('Stok ini sudah habis terjual.');
    }
    if (lama.hargaBeli == hargaBeli) return;
    final terakhir =
        await (_data.select(t)
              ..where(
                (t) =>
                    t.barangId.equals(lama.barangId) &
                    t.tokoId.equals(tempat.tokoId),
              )
              ..orderBy([
                (t) => OrderingTerm.desc(t.masukPada),
                (t) => OrderingTerm.desc(t.id),
              ])
              ..limit(1))
            .getSingle();

    await ubah(tempat, pelaku, (stok) async {
      final buku = await stok._ambil(lama.barangId);
      buku.stok = perbaikiHargaBeli(
        buku.stok,
        id: lapisanId,
        metode: stok.metode,
        hargaLama: lama.hargaBeli,
        hargaBaru: hargaBeli,
      );
      buku.lapisan[lapisanId] = lama.copyWith(hargaBeli: hargaBeli);
      if (terakhir.id == lapisanId && buku.barang.hargaBeli == lama.hargaBeli) {
        buku.barang = buku.barang.copyWith(hargaBeli: hargaBeli);
      }
      await _aktivitas.catat(
        tempat,
        Pelaku(pelaku.stafId, disetujuiOleh: bukti?.stafId),
        Tindakan.hargaBeliDiperbaiki,
        keterangan:
            '${buku.barang.nama}, ${tulisJumlah(lama.sisa)} '
            '${buku.barang.satuan}: ${tulisRupiah(lama.hargaBeli)} menjadi '
            '${tulisRupiah(hargaBeli)}',
      );
    });
  });

  /// Hanya berlaku untuk nota berikutnya. Lapisan yang ada tidak diubah.
  Future<void> gantiMetode(
    Tempat tempat,
    Pelaku pelaku,
    BuktiPemilik? bukti,
    MetodeToko metode,
  ) => _data.transaction(() async {
    await _pastikanPemilik(tempat, pelaku, bukti);
    await _pengaturan.simpan(
      tempat,
      Pelaku(pelaku.stafId, disetujuiOleh: bukti?.stafId),
      setelanMetodeModal,
      metode,
    );
  });

  Future<MetodeToko> metode(Tempat tempat) =>
      _pengaturan.ambil(tempat, setelanMetodeModal);

  Stream<MetodeToko> pantauMetode(Tempat tempat) =>
      _pengaturan.pantau(tempat, setelanMetodeModal);

  /// Riwayat stok satu barang, yang terbaru lebih dulu.
  Stream<List<CatatanStok>> pantauRiwayat(
    Tempat tempat,
    String barangId, {
    bool? masuk,
    int paling = 100,
  }) {
    final r = _data.tabelStokRiwayat;
    return _data
        .customSelect(
          'SELECT * FROM ('
          'SELECT r.*, s.nama AS oleh, '
          'sum(r.jumlah) OVER (ORDER BY r.dibuat_pada, r.id) AS sesudah '
          'FROM stok_riwayat r INNER JOIN staf s ON s.id = r.staf_id '
          'WHERE r.barang_id = ?1 AND r.toko_id = ?2) '
          "WHERE ?3 = 'semua' OR (?3 = 'masuk') = (jumlah > 0) "
          'ORDER BY dibuat_pada DESC, id DESC LIMIT ?4',
          variables: [
            Variable(barangId),
            Variable(tempat.tokoId),
            Variable(switch (masuk) {
              null => 'semua',
              true => 'masuk',
              false => 'keluar',
            }),
            Variable(paling),
          ],
          readsFrom: {r, _data.tabelStaf},
        )
        .watch()
        .map(
          (baris) => [
            for (final b in baris)
              CatatanStok(
                r.map(b.data),
                sesudah: b.read('sesudah'),
                oleh: b.read('oleh'),
              ),
          ],
        );
  }

  Future<void> _ubahSendiri(
    Tempat tempat,
    Pelaku pelaku,
    Future<void> Function(PerubahanStok stok) kerja,
  ) => _data.transaction(() async {
    await pastikanIzin(
      _data,
      tempat,
      pelaku,
      (p) => p.bolehUbahStok,
      untuk: 'mengubah stok',
    );
    await ubah(tempat, pelaku, kerja);
  });

  /// Persetujuan pemilik tidak cukup. Yang bertugas harus pemilik sendiri,
  /// dan PIN-nya diisi kalau sudah dibuat.
  Future<void> _pastikanPemilik(
    Tempat tempat,
    Pelaku pelaku,
    BuktiPemilik? bukti,
  ) async {
    await pastikanIzin(
      _data,
      tempat,
      Pelaku(pelaku.stafId),
      (p) => p.bolehAturModal,
      untuk: 'mengatur modal',
    );
    await SimpananPin(_data).pastikanBukti(tempat, bukti);
  }

  static const _jumlahKosong = TidakBisaDisimpan('Isi jumlahnya dulu.');
}

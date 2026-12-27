import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:inti_dart/inti_dart.dart' hide Diskon;

import '../data_kasirio.dart';
import '../hitungan_keranjang.dart';
import '../hitungan_pesanan.dart';
import '../izin.dart';
import '../tabel/pesanan.dart';
import '../tabel/umum.dart';
import 'pemeriksa_izin.dart';
import 'simpanan_aktivitas.dart';
import 'simpanan_kasir.dart';
import 'simpanan_keranjang.dart';
import 'simpanan_potongan.dart';
import 'umum.dart';

/// Pesanan mana yang tampil di daftar.
typedef SaringPesanan = ({
  String teks,

  /// Kosong berarti semua jenis.
  JenisPesanan? jenis,
  bool arsip,
  int paling,
});

/// Pesanan beserta isinya. [isi] berbentuk keranjang, supaya hitungannya sama
/// dengan saat dibayar.
class PesananLengkap {
  const PesananLengkap(
    this.pesanan,
    this.isi, {
    required this.pembuat,
    this.pelanggan,
  });

  final PesananTertahan pesanan;
  final IsiKeranjang isi;
  final String pembuat;
  final String? pelanggan;

  String get id => pesanan.id;

  String get sebutan => sebutanPesanan(
    nama: pesanan.nama,
    pelanggan: pelanggan,
    meja: pesanan.meja,
  );
}

/// Nama pesanan. Tanpa nama, dipakai pelanggan atau mejanya.
String sebutanPesanan({String? nama, String? pelanggan, String? meja}) =>
    nama ??
    pelanggan ??
    (meja == null ? 'Pesanan tanpa nama' : 'Pesanan meja $meja');

/// Jenis yang sudah dipakai. Toko online dan QR meja menyusul di tahap 6.
const jenisPesananDipakai = [JenisPesanan.umum, JenisPesanan.meja];

/// Pesanan tertahan dengan mode Stok fisik: stoknya baru berkurang saat
/// dibayar. Setiap tindakan satu transaksi, termasuk keranjangnya.
class SimpananPesanan {
  SimpananPesanan(this._data)
    : _keranjang = SimpananKeranjang(_data),
      _kasir = SimpananKasir(_data),
      _potongan = SimpananPotongan(_data),
      _aktivitas = SimpananAktivitas(_data);

  final DataKasirio _data;
  final SimpananKeranjang _keranjang;
  final SimpananKasir _kasir;
  final SimpananPotongan _potongan;
  final SimpananAktivitas _aktivitas;

  $TabelPesananTertahanTable get _tabel => _data.tabelPesananTertahan;

  // Membaca

  /// Yang terakhir disimpan lebih dulu.
  Stream<List<PesananLengkap>> pantau(Tempat tempat, SaringPesanan saring) =>
      _data.setiapBerubah({
        _tabel,
        _data.tabelPesananBaris,
        _data.tabelPesananBiaya,
        _data.tabelPelanggan,
        _data.tabelStaf,
      }, () => cari(tempat, saring));

  Future<List<PesananLengkap>> cari(Tempat tempat, SaringPesanan saring) {
    final p = _data.tabelPelanggan;
    final b = _data.tabelPesananBaris;
    final kata = saring.teks
        .trim()
        .split(RegExp(r'\s+'))
        .where((k) => k.isNotEmpty);
    return _baca(
      tempat,
      _tampil(saring.arsip) &
          _tabel.jenis.isInValues(
            saring.jenis == null ? jenisPesananDipakai : [saring.jenis!],
          ) &
          Expression.and([
            const Constant(true),
            for (final k in kata)
              _memuat(_tabel.nama, k) |
                  _memuat(const Constant('meja ') + _tabel.meja, k) |
                  _memuat(p.nama, k) |
                  existsQuery(
                    _data.select(b)..where(
                      (t) =>
                          t.pesananId.equalsExp(_tabel.id) &
                          t.dihapusPada.isNull() &
                          _memuat(t.nama, k),
                    ),
                  ),
          ]),
      paling: saring.paling,
    );
  }

  /// Banyaknya pesanan yang belum dibayar, tanpa Arsip.
  Stream<int> pantauBanyak(Tempat tempat) {
    final banyak = _tabel.id.count();
    return (_data.selectOnly(_tabel)
          ..addColumns([banyak])
          ..where(
            _tabel.tokoId.equals(tempat.tokoId) &
                _tampil(false) &
                _tabel.jenis.isInValues(jenisPesananDipakai),
          ))
        .map((b) => b.read(banyak) ?? 0)
        .watchSingle();
  }

  /// Kosong kalau sudah dibayar, digabung, atau tidak ada.
  Future<PesananLengkap?> ambil(Tempat tempat, String id) async =>
      (await _baca(tempat, _tabel.id.equals(id) & _belumSelesai)).firstOrNull;

  Expression<bool> get _belumSelesai =>
      _tabel.selesaiPada.isNull() & _tabel.dihapusPada.isNull();

  Expression<bool> _tampil(bool arsip) =>
      _belumSelesai &
      (arsip
          ? _tabel.diarsipkanPada.isNotNull()
          : _tabel.diarsipkanPada.isNull());

  /// Tidak memakai LIKE, supaya `%` dan `_` dicari apa adanya.
  Expression<bool> _memuat(Expression<String> kolom, String kata) => coalesce([
    FunctionCallExpression<int>('instr', [
      kolom.lower(),
      Variable(kata).lower(),
    ]),
    const Constant(0),
  ]).isBiggerThanValue(0);

  Future<List<PesananLengkap>> _baca(
    Tempat tempat,
    Expression<bool> syarat, {
    int paling = 1000,
  }) => _data.transaction(() async {
    final p = _data.tabelPelanggan;
    final s = _data.tabelStaf;
    final semua =
        await (_data.select(_tabel).join([
                leftOuterJoin(p, p.id.equalsExp(_tabel.pelangganId)),
                innerJoin(s, s.id.equalsExp(_tabel.stafId)),
              ])
              ..where(_tabel.tokoId.equals(tempat.tokoId) & syarat)
              ..orderBy([
                OrderingTerm.desc(_tabel.diubahPada),
                OrderingTerm.desc(_tabel.id),
              ])
              ..limit(paling))
            .get();
    final id = [for (final b in semua) b.readTable(_tabel).id];
    final baris =
        await (_data.select(_data.tabelPesananBaris)
              ..where((t) => t.pesananId.isIn(id) & t.dihapusPada.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.urutan)]))
            .get();
    final biaya =
        await (_data.select(_data.tabelPesananBiaya)
              ..where((t) => t.pesananId.isIn(id) & t.dihapusPada.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.urutan)]))
            .get();
    return [
      for (final b in semua)
        _susun(
          tempat,
          b.readTable(_tabel),
          baris,
          biaya,
          pembuat: b.readTable(s).nama,
          pelanggan: b.readTableOrNull(p)?.nama,
        ),
    ];
  });

  PesananLengkap _susun(
    Tempat tempat,
    PesananTertahan p,
    List<PesananBaris> baris,
    List<PesananBiaya> biaya, {
    required String pembuat,
    required String? pelanggan,
  }) => PesananLengkap(
    p,
    IsiKeranjang(
      Keranjang(
        perangkatId: tempat.perangkatId,
        pesananId: p.id,
        jenis: p.jenis,
        nama: p.nama,
        meja: p.meja,
        catatan: p.catatan,
        pelangganId: p.pelangganId,
        namaDiskon: p.namaDiskon,
        diskonPersen: p.diskonPersen,
        diskonRupiah: p.diskonRupiah,
        layananPersen: p.layananPersen,
        namaPajak: p.namaPajak,
        pajakPersen: p.pajakPersen,
      ),
      baris: [
        for (final b in baris)
          if (b.pesananId == p.id)
            KeranjangBaris(
              perangkatId: tempat.perangkatId,
              urutan: b.urutan,
              barangId: b.barangId,
              nama: b.nama,
              satuan: b.satuan,
              isi: b.isi,
              jumlah: b.jumlah,
              harga: b.harga,
              hargaAsal: b.hargaAsal,
              nominal: b.nominal,
              diskonPersen: b.diskonPersen,
              diskonRupiah: b.diskonRupiah,
              catatan: b.catatan,
            ),
      ],
      biaya: [
        for (final b in biaya)
          if (b.pesananId == p.id)
            KeranjangBiaya(
              perangkatId: tempat.perangkatId,
              urutan: b.urutan,
              nama: b.nama,
              jumlah: b.jumlah,
            ),
      ],
    ),
    pembuat: pembuat,
    pelanggan: pelanggan,
  );

  // Menahan dan membuka

  /// Menyimpan [isi] keranjang menjadi pesanan, atau memperbarui pesanan
  /// asalnya, lalu mengosongkan keranjang. Mengembalikan ID pesanannya.
  Future<String> tahan(Tempat tempat, Pelaku pelaku, IsiKeranjang isi) =>
      _ubah(tempat, pelaku, () async {
        final id = await _simpan(tempat, pelaku, isi);
        await _keranjang.kosongkan(tempat);
        return id;
      });

  /// Memindahkan pesanan ke keranjang. Isi keranjang yang [sekarang] ditahan
  /// dulu, supaya tidak hilang. Pesanannya tidak berubah sampai ditahan lagi
  /// atau dibayar.
  Future<IsiKeranjang> buka(
    Tempat tempat,
    Pelaku pelaku,
    String id, {
    required IsiKeranjang sekarang,
  }) => _ubah(tempat, pelaku, () async {
    if (sekarang.keranjang.pesananId == id && !sekarang.kosong) return sekarang;
    if (!sekarang.kosong) await _simpan(tempat, pelaku, sekarang);
    final pesanan = await _wajibAda(tempat, id);
    if (pesanan.pesanan.diarsipkanPada != null) {
      throw const TidakBisaDisimpan(
        'Pesanan ini ada di Arsip. Pulihkan dulu sebelum dibuka.',
      );
    }
    await _keranjang.simpan(pesanan.isi);
    return pesanan.isi;
  });

  // Arsip

  Future<void> arsipkan(Tempat tempat, Pelaku pelaku, String id) =>
      _aturArsip(tempat, pelaku, id, arsip: true);

  Future<void> pulihkan(Tempat tempat, Pelaku pelaku, String id) =>
      _aturArsip(tempat, pelaku, id, arsip: false);

  Future<void> _aturArsip(
    Tempat tempat,
    Pelaku pelaku,
    String id, {
    required bool arsip,
  }) => _ubah(tempat, pelaku, () async {
    final pesanan = await _wajibAda(tempat, id);
    if ((pesanan.pesanan.diarsipkanPada != null) == arsip) return;
    if (arsip) await _pastikanTidakDibuka([id]);
    final waktu = _data.sekarang();
    await (_data.update(_tabel)..where((t) => t.id.equals(id))).write(
      TabelPesananTertahanCompanion(
        diarsipkanPada: Value(arsip ? waktu : null),
        diubahPada: Value(waktu),
      ),
    );
    await _catat(
      tempat,
      pelaku,
      arsip ? Tindakan.pesananDihapus : Tindakan.pesananDipulihkan,
      '${pesanan.sebutan}, ${_nilai(pesanan.isi)}',
    );
  });

  // Pisah dan gabung

  /// Pisah nota. Yang dibayar menjadi pesanan sendiri dan pindah ke keranjang,
  /// dan sisanya tetap di pesanan asal. Karena keduanya tersimpan, tidak ada
  /// yang hilang kalau pembayarannya batal.
  Future<IsiKeranjang> pisah(
    Tempat tempat,
    Pelaku pelaku,
    IsiKeranjang isi,
    List<int> dibayar,
  ) => _ubah(tempat, pelaku, () async {
    final (:dipisah, :sisa) = bagiKeranjang(
      isi,
      dibayar,
      bawaan: await _potongan.ambilBawaan(tempat),
    );
    if (dipisah.kosong) {
      throw const TidakBisaDisimpan('Pilih barang yang dibayar dulu.');
    }
    if (sisa.kosong) {
      throw const TidakBisaDisimpan(
        'Semua barang dipilih. Bayar langsung dari keranjang.',
      );
    }
    final asalId = await _simpan(tempat, pelaku, sisa, catat: false);
    final asal = await _wajibAda(tempat, asalId);
    final k = dipisah.keranjang;
    final id = await _simpan(
      tempat,
      pelaku,
      IsiKeranjang(
        k.copyWith(
          pesananId: const Value(null),
          nama: Value(
            k.nama == null || k.nama!.endsWith(_akhiranPisah)
                ? k.nama ?? '${asal.sebutan}$_akhiranPisah'
                : '${k.nama}$_akhiranPisah',
          ),
        ),
        baris: dipisah.baris,
      ),
      catat: false,
    );
    final baru = await _wajibAda(tempat, id);
    await _catat(
      tempat,
      pelaku,
      Tindakan.pesananDipisah,
      '${asal.sebutan}: ${_nilai(dipisah)} dipisah, sisanya ${_nilai(sisa)}',
    );
    await _keranjang.simpan(baru.isi);
    return baru.isi;
  });

  static const _akhiranPisah = ', dipisah';

  /// Hasil gabungan kalau disetujui. Tidak menyimpan apa pun.
  Future<HasilGabung> lihatGabung(Tempat tempat, List<String> id) =>
      _data.transaction(() async => (await _gabungkan(tempat, id)).$2);

  /// Menggabungkan pesanan ke yang pertama. [disetujui] adalah hasil yang
  /// dilihat kasir; kalau sudah berbeda, ditolak.
  Future<void> gabung(
    Tempat tempat,
    Pelaku pelaku,
    List<String> id, {
    required HasilGabung disetujui,
  }) => _ubah(tempat, pelaku, () async {
    await _pastikanTidakDibuka(id);
    final (asal, hasil) = await _gabungkan(tempat, id);
    if (!_sama(hasil.isi, disetujui.isi)) {
      throw const TidakBisaDisimpan(
        'Isi pesanannya baru saja berubah. Periksa lagi sebelum digabung.',
      );
    }
    await _simpan(tempat, pelaku, hasil.isi, catat: false);
    final waktu = _data.sekarang();
    // Tidak masuk Arsip, supaya isinya tidak bisa dijual dua kali.
    await (_data.update(_tabel)..where((t) => t.id.isIn(id.skip(1)))).write(
      TabelPesananTertahanCompanion(
        dihapusPada: Value(waktu),
        diubahPada: Value(waktu),
      ),
    );
    await _catat(
      tempat,
      pelaku,
      Tindakan.pesananDigabung,
      [for (final p in asal) '${p.sebutan} ${_nilai(p.isi)}'].join(' + '),
    );
  });

  Future<(List<PesananLengkap>, HasilGabung)> _gabungkan(
    Tempat tempat,
    List<String> id,
  ) async {
    if (id.toSet().length < 2 || id.toSet().length != id.length) {
      throw const TidakBisaDisimpan('Pilih pesanan lain yang digabung.');
    }
    final semua = [for (final i in id) await _wajibAda(tempat, i)];
    if (semua.any((p) => p.pesanan.diarsipkanPada != null)) {
      throw const TidakBisaDisimpan(
        'Pesanan di Arsip harus dipulihkan sebelum digabung.',
      );
    }
    return (
      semua,
      gabungKeranjang(
        [for (final p in semua) p.isi],
        barang: await _kasir.ambilIsi(tempat, {
          for (final p in semua)
            for (final b in p.isi.baris) ?b.barangId,
        }),
        bawaan: await _potongan.ambilBawaan(tempat),
      ),
    );
  }

  // Dibayar

  /// Menutup pesanan yang baru dibayar. Dipanggil di transaksi notanya. Kalau
  /// pesanannya sudah pernah dibayar, notanya ikut batal.
  Future<void> selesaikan(Tempat tempat, Nota nota) async {
    final id = nota.pesananId;
    if (id == null) return;
    final waktu = _data.sekarang();
    final ditutup =
        await (_data.update(_tabel)..where(
              (t) =>
                  t.id.equals(id) &
                  t.tokoId.equals(tempat.tokoId) &
                  _belumSelesai,
            ))
            .write(
              TabelPesananTertahanCompanion(
                selesaiPada: Value(waktu),
                diubahPada: Value(waktu),
              ),
            );
    if (ditutup == 0) {
      throw const TidakBisaDisimpan(
        'Pesanan ini sudah dibayar atau digabung. Kosongkan keranjangnya, '
        'supaya tidak terjual dua kali.',
      );
    }
  }

  // Bantuan

  Future<T> _ubah<T>(
    Tempat tempat,
    Pelaku pelaku,
    Future<T> Function() tulis,
  ) => _data.transaction(() async {
    await pastikanIzin(
      _data,
      tempat,
      pelaku,
      (p) => p.bolehJualan,
      untuk: 'mengubah pesanan',
    );
    return tulis();
  });

  Future<PesananLengkap> _wajibAda(Tempat tempat, String id) async =>
      await ambil(tempat, id) ??
      (throw const TidakBisaDisimpan(
        'Pesanan ini sudah dibayar atau digabung.',
      ));

  Future<void> _pastikanTidakDibuka(List<String> id) async {
    final dibuka = await (_data.select(
      _data.tabelKeranjang,
    )..where((t) => t.pesananId.isIn(id))).get();
    if (dibuka.isNotEmpty) {
      throw const TidakBisaDisimpan(
        'Pesanan ini sedang dibuka di keranjang. Tahan dulu.',
      );
    }
  }

  /// Memperbarui pesanan asalnya, atau membuat yang baru kalau belum ada atau
  /// sudah selesai.
  Future<String> _simpan(
    Tempat tempat,
    Pelaku pelaku,
    IsiKeranjang isi, {
    bool catat = true,
  }) async {
    if (isi.kosong) {
      throw const TidakBisaDisimpan('Keranjangnya masih kosong.');
    }
    final k = isi.keranjang;
    final lama = k.pesananId == null ? null : await ambil(tempat, k.pesananId!);
    if (lama != null && _sama(lama.isi, isi)) return lama.id;

    final id = lama?.id ?? idBaru();
    final waktu = _data.sekarang();
    final kolom = TabelPesananTertahanCompanion(
      jenis: Value(k.jenis),
      nama: Value(bolehKosong(k.nama)),
      meja: Value(bolehKosong(k.meja)),
      catatan: Value(k.catatan),
      pelangganId: Value(k.pelangganId),
      namaDiskon: Value(k.namaDiskon),
      diskonPersen: Value(k.diskonPersen),
      diskonRupiah: Value(k.diskonRupiah),
      layananPersen: Value(k.layananPersen),
      namaPajak: Value(k.namaPajak),
      pajakPersen: Value(k.pajakPersen),
      diarsipkanPada: const Value(null),
      diubahPada: Value(waktu),
    );
    if (lama == null) {
      await _data
          .into(_tabel)
          .insert(
            kolom.copyWith(
              id: Value(id),
              usahaId: Value(tempat.usahaId),
              tokoId: Value(tempat.tokoId),
              perangkatId: Value(tempat.perangkatId),
              stafId: Value(pelaku.stafId),
              dibuatPada: Value(waktu),
            ),
          );
    } else {
      await (_data.update(_tabel)..where((t) => t.id.equals(id))).write(kolom);
      await (_data.update(
        _data.tabelPesananBaris,
      )..where((t) => t.pesananId.equals(id) & t.dihapusPada.isNull())).write(
        TabelPesananBarisCompanion(
          dihapusPada: Value(waktu),
          diubahPada: Value(waktu),
        ),
      );
      await (_data.update(
        _data.tabelPesananBiaya,
      )..where((t) => t.pesananId.equals(id) & t.dihapusPada.isNull())).write(
        TabelPesananBiayaCompanion(
          dihapusPada: Value(waktu),
          diubahPada: Value(waktu),
        ),
      );
    }
    await _data.batch((tulis) {
      tulis.insertAll(_data.tabelPesananBaris, [
        for (final (i, b) in isi.baris.indexed)
          TabelPesananBarisCompanion.insert(
            id: idBaru(),
            usahaId: tempat.usahaId,
            tokoId: tempat.tokoId,
            pesananId: id,
            urutan: i,
            barangId: Value(b.barangId),
            nama: b.nama,
            satuan: Value(b.satuan),
            isi: Value(b.isi),
            jumlah: b.jumlah,
            harga: b.harga,
            hargaAsal: Value(b.hargaAsal),
            nominal: Value(b.nominal),
            diskonPersen: Value(b.diskonPersen),
            diskonRupiah: Value(b.diskonRupiah),
            catatan: Value(b.catatan),
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
      ]);
      tulis.insertAll(_data.tabelPesananBiaya, [
        for (final (i, b) in isi.biaya.indexed)
          TabelPesananBiayaCompanion.insert(
            id: idBaru(),
            usahaId: tempat.usahaId,
            tokoId: tempat.tokoId,
            pesananId: id,
            urutan: i,
            nama: b.nama,
            jumlah: b.jumlah,
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
      ]);
    });
    if (catat) {
      final baru = await _wajibAda(tempat, id);
      await _catat(
        tempat,
        pelaku,
        lama == null ? Tindakan.pesananDitahan : Tindakan.pesananDiubah,
        lama == null
            ? '${baru.sebutan}, ${_nilai(isi)}'
            : '${baru.sebutan}: ${_nilai(lama.isi)} menjadi ${_nilai(isi)}',
      );
    }
    return id;
  }

  Future<void> _catat(
    Tempat tempat,
    Pelaku pelaku,
    Tindakan tindakan,
    String keterangan,
  ) => _aktivitas.catat(tempat, pelaku, tindakan, keterangan: keterangan);

  /// Untuk catatan aktivitas, sebelum pembulatan.
  static String _nilai(IsiKeranjang isi) =>
      tulisRupiah(isi.total(kelipatan: 0).total);

  static bool _sama(IsiKeranjang a, IsiKeranjang b) =>
      a.keranjang == b.keranjang &&
      listEquals(a.baris, b.baris) &&
      listEquals(a.biaya, b.biaya);
}

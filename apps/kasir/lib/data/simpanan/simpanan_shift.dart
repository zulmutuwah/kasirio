import 'package:drift/drift.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;

import '../data_kasirio.dart';
import '../izin.dart';
import '../setelan_shift.dart';
import '../tabel/nota.dart';
import '../tabel/pembayaran.dart';
import '../tabel/shift.dart';
import '../tabel/staf.dart';
import '../tabel/umum.dart';
import 'pemeriksa_izin.dart';
import 'rincian_shift.dart';
import 'simpanan_aktivitas.dart';
import 'simpanan_pengaturan.dart';
import 'uang_laci.dart';
import 'umum.dart';

export 'rincian_shift.dart';

/// Shift dan laci. Uangnya sendiri hanya ditulis lewat [UangLaci].
class SimpananShift {
  SimpananShift(this._data)
    : _uang = UangLaci(_data),
      _aktivitas = SimpananAktivitas(_data),
      _pengaturan = SimpananPengaturan(_data);

  final DataKasirio _data;
  final UangLaci _uang;
  final SimpananAktivitas _aktivitas;
  final SimpananPengaturan _pengaturan;

  late final _tabel = <ResultSetImplementation<dynamic, dynamic>>{
    _data.tabelShift,
    _data.tabelShiftKas,
    _data.tabelLaci,
    _data.tabelStaf,
    _data.tabelNota,
    _data.tabelNotaBayar,
    _data.tabelPengaturan,
  };

  // Membaca. Yang tidak boleh dilihat pembacanya tidak ikut dikembalikan,
  // supaya tidak ada layar yang bisa menampilkannya.

  /// Shift yang menerima uang dari jualan staf itu. Kosong kalau tidak ada.
  Stream<RincianShift?> pantauBerjalan(Tempat tempat, String stafId) =>
      _data.setiapBerubah(
        _tabel,
        () => _data.transaction(() async {
          final shift = await _uang.shiftUntuk(tempat, stafId);
          return shift == null ? null : _rincian(tempat, stafId, shift);
        }),
      );

  /// Kosong kalau tidak ada, atau staf itu tidak boleh melihatnya.
  Stream<RincianShift?> pantauRincian(
    Tempat tempat,
    String stafId,
    String shiftId,
  ) => _data.setiapBerubah(_tabel, () => ambil(tempat, stafId, shiftId));

  /// Seperti [pantauRincian], tetapi sekali saja.
  Future<RincianShift?> ambil(Tempat tempat, String stafId, String shiftId) =>
      _data.transaction(() async {
        final shift = await _cari(tempat, shiftId);
        if (shift == null) return null;
        final boleh =
            shift.stafId == stafId ||
            (await _peran(stafId)).bolehKelolaShift ||
            (shift.berjalan &&
                (await _uang.shiftUntuk(tempat, stafId))?.id == shift.id);
        return boleh ? _rincian(tempat, stafId, shift) : null;
      });

  /// Shift staf lain yang masih berjalan di toko ini, untuk yang mengelolanya.
  Stream<List<RingkasShift>> pantauLainnya(Tempat tempat, String stafId) =>
      _data.setiapBerubah(
        {_data.tabelShift, _data.tabelLaci, _data.tabelStaf},
        () async {
          if (!(await _peran(stafId)).bolehKelolaShift) return const [];
          final dipakai = (await _uang.shiftUntuk(tempat, stafId))?.id;
          final semua = await _ringkas(
            tempat,
            (t) => t.ditutupPada.isNull(),
            paling: 100,
          );
          return [
            for (final r in semua)
              if (r.shift.id != dipakai) r,
          ];
        },
      );

  /// Shift yang sudah ditutup, dari yang terakhir. Tanpa izin mengelola, hanya
  /// shiftnya sendiri.
  Stream<List<RingkasShift>> pantauRiwayat(
    Tempat tempat,
    String stafId, {
    int paling = 50,
  }) => _data.setiapBerubah(
    {_data.tabelShift, _data.tabelLaci, _data.tabelStaf},
    () async {
      final semua = (await _peran(stafId)).bolehKelolaShift;
      return _ringkas(
        tempat,
        (t) =>
            t.ditutupPada.isNotNull() &
            (semua ? const Constant(true) : t.stafId.equals(stafId)),
        paling: paling,
      );
    },
  );

  /// Laci toko, urut nama.
  Stream<List<KeadaanLaci>> pantauLaci(Tempat tempat) => _data.setiapBerubah({
    _data.tabelLaci,
    _data.tabelShift,
    _data.tabelStaf,
  }, () => _data.transaction(() => _semuaLaci(tempat)));

  /// Pengingat di layar kasir perlu tampil.
  Stream<bool> pantauPerluBuka(Tempat tempat, String stafId) =>
      _data.setiapBerubah(
        {_data.tabelShift, _data.tabelPengaturan, _data.tabelStaf},
        () async =>
            await _pengaturan.ambil(tempat, SetelanShift.ingatkan) &&
            (await _peran(stafId)).bolehJualan &&
            await _uang.shiftUntuk(tempat, stafId) == null,
      );

  Stream<bool> pantauSetelan(Tempat tempat, Setelan<bool> setelan) =>
      _pengaturan.pantau(tempat, setelan);

  // Menulis.

  /// [uangAwal] adalah uang yang benar-benar ada di laci. Kalau berbeda dari
  /// yang ditinggal shift sebelumnya, bedanya ikut dicatat.
  Future<Shift> buka(
    Tempat tempat,
    Pelaku pelaku, {
    required String laciId,
    required int uangAwal,
  }) => _data.transaction(() async {
    await pastikanIzin(
      _data,
      tempat,
      Pelaku(pelaku.stafId),
      (p) => p.bolehJualan,
      untuk: 'membuka shift',
    );
    if (uangAwal < 0) {
      throw const TidakBisaDisimpan('Uang awalnya tidak boleh minus.');
    }
    final masih =
        await (_data.select(_data.tabelShift)..where(
              (t) =>
                  t.stafId.equals(pelaku.stafId) &
                  t.ditutupPada.isNull() &
                  t.dihapusPada.isNull(),
            ))
            .get();
    if (masih.isNotEmpty) {
      throw const TidakBisaDisimpan('Shift Anda masih berjalan.');
    }
    final laci = (await _semuaLaci(tempat))
        .where((l) => l.laci.id == laciId)
        .firstOrNull;
    if (laci == null) {
      throw const TidakBisaDisimpan('Laci ini sudah dihapus. Pilih laci lain.');
    }
    if (laci.pemakai case final nama?) {
      throw TidakBisaDisimpan('${laci.laci.nama} sedang dipakai $nama.');
    }

    final waktu = _data.sekarang();
    final shift = await _data
        .into(_data.tabelShift)
        .insertReturning(
          TabelShiftCompanion.insert(
            id: idBaru(),
            usahaId: tempat.usahaId,
            tokoId: tempat.tokoId,
            perangkatId: tempat.perangkatId,
            laciId: laciId,
            stafId: pelaku.stafId,
            dibukaPada: waktu,
            uangAwal: uangAwal,
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
        );
    await _uang.catat(
      tempat,
      pelaku,
      shift: shift,
      jenis: JenisKas.uangAwal,
      jumlah: uangAwal,
    );
    final ditinggal = laci.ditinggal;
    await _aktivitas.catat(
      tempat,
      pelaku,
      Tindakan.shiftDibuka,
      keterangan: [
        laci.laci.nama,
        'uang awal ${tulisRupiah(uangAwal)}',
        if (ditinggal != null && ditinggal != uangAwal)
          'yang ditinggal ${tulisRupiah(ditinggal)}',
      ].join(', '),
    );
    return shift;
  });

  /// Kas masuk kalau [masuk], kas keluar kalau tidak. Salah catat dibetulkan
  /// dengan catatan kebalikannya.
  Future<void> catatKas(
    Tempat tempat,
    Pelaku pelaku,
    String shiftId, {
    required bool masuk,
    required int jumlah,
    required String keterangan,
  }) => _data.transaction(() async {
    final shift = await _pastikanBerjalan(tempat, shiftId);
    final peran = await _peranAktif(tempat, pelaku);
    if (!peran.bolehKelolaShift &&
        !(peran.bolehJualan &&
            (await _uang.shiftUntuk(tempat, pelaku.stafId))?.id == shift.id)) {
      throw const TidakBisaDisimpan(
        'Anda belum punya izin mencatat uang di shift ini.',
      );
    }
    final ket = wajibDiisi(keterangan, 'Isi keterangannya dulu.');
    if (jumlah <= 0) throw const TidakBisaDisimpan('Isi jumlahnya dulu.');
    // Kalau hitungannya disembunyikan, penolakan ini membocorkan isi laci.
    if (!masuk && !await _tersembunyi(tempat, peran)) {
      final isi = await _uang.isi(shift.id);
      if (jumlah > isi) {
        throw TidakBisaDisimpan(
          'Isi laci tinggal ${tulisRupiah(isi)}. Periksa jumlahnya, atau '
          'catat kas masuk dulu.',
        );
      }
    }
    await _uang.catat(
      tempat,
      pelaku,
      shift: shift,
      jenis: masuk ? JenisKas.kasMasuk : JenisKas.kasKeluar,
      jumlah: masuk ? jumlah : -jumlah,
      keterangan: ket,
    );
  });

  /// Menutup shift. [ditinggal] kosong berarti semuanya ditinggal.
  ///
  /// [dilihat] adalah hitungan yang tampil di layar saat kasir menekan Tutup.
  /// Kalau sudah berbeda, ditolak supaya selisihnya diperiksa lagi.
  Future<Shift> tutup(
    Tempat tempat,
    Pelaku pelaku,
    String shiftId, {
    required int terhitung,
    int? ditinggal,
    String? catatan,
    int? dilihat,
  }) => _data.transaction(() async {
    final shift = await _pastikanBerjalan(tempat, shiftId);
    final peran = await _peranAktif(tempat, pelaku);
    if (shift.stafId != pelaku.stafId && !peran.bolehKelolaShift) {
      throw const TidakBisaDisimpan(
        'Shift ini hanya bisa ditutup kasirnya, pemilik, atau pengelola.',
      );
    }
    final sisa = ditinggal ?? terhitung;
    if (terhitung < 0 || sisa < 0) {
      throw const TidakBisaDisimpan('Uangnya tidak boleh minus.');
    }
    if (sisa > terhitung) {
      throw const TidakBisaDisimpan(
        'Uang yang ditinggal melebihi uang di laci.',
      );
    }
    final hasil = hitungTutupShift(
      gerakan: [for (final k in await _kas(shift.id)) k.gerakan],
      terhitung: terhitung,
      ditinggal: sisa,
    );
    if (dilihat != null &&
        dilihat != hasil.seharusnya &&
        !await _tersembunyi(tempat, peran)) {
      throw TidakBisaDisimpan(
        'Ada uang masuk atau keluar barusan. Seharusnya di laci sekarang '
        '${tulisRupiah(hasil.seharusnya)}. Periksa lagi, lalu tutup.',
      );
    }

    final waktu = _data.sekarang();
    final ditutup = shift.copyWith(
      ditutupPada: Value(waktu),
      seharusnya: Value(hasil.seharusnya),
      terhitung: Value(terhitung),
      ditinggal: Value(sisa),
      catatan: Value(bolehKosong(catatan)),
      diubahPada: waktu,
    );
    await _data.update(_data.tabelShift).replace(ditutup);

    final laci = (await _laci(shift.laciId)).nama;
    final kasir = (await _staf(shift.stafId)).nama;
    await _aktivitas.catat(
      tempat,
      pelaku,
      Tindakan.shiftDitutup,
      keterangan:
          '$kasir, $laci, uang di laci ${tulisRupiah(terhitung)}, '
          'ditinggal ${tulisRupiah(sisa)}',
    );
    if (hasil.selisih != 0) {
      await _aktivitas.catat(
        tempat,
        pelaku,
        Tindakan.shiftSelisih,
        keterangan: [
          '$kasir, $laci',
          '${hasil.selisih < 0 ? 'kurang' : 'lebih'} '
              '${tulisRupiah(hasil.selisih.abs())}',
          ?ditutup.catatan,
        ].join(', '),
      );
    }
    return ditutup;
  });

  Future<void> atur(
    Tempat tempat,
    Pelaku pelaku,
    Setelan<bool> setelan,
    bool nilai,
  ) => _data.transaction(() async {
    await _pastikanAturToko(tempat, pelaku);
    await _pengaturan.simpan(tempat, pelaku, setelan, nilai);
  });

  /// Menambah laci, atau mengganti nama laci [id].
  Future<void> simpanLaci(
    Tempat tempat,
    Pelaku pelaku, {
    String? id,
    required String nama,
  }) => _data.transaction(() async {
    await _pastikanAturToko(tempat, pelaku);
    final rapi = wajibDiisi(nama, 'Isi nama laci dulu.');
    final semua = [for (final l in await _semuaLaci(tempat)) l.laci];
    if (semua.any(
      (l) => l.id != id && l.nama.toLowerCase() == rapi.toLowerCase(),
    )) {
      throw const TidakBisaDisimpan('Nama laci ini sudah dipakai.');
    }
    final waktu = _data.sekarang();
    if (id == null) {
      await _data
          .into(_data.tabelLaci)
          .insert(
            TabelLaciCompanion.insert(
              id: idBaru(),
              usahaId: tempat.usahaId,
              tokoId: tempat.tokoId,
              nama: rapi,
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
      await _aktivitas.catat(
        tempat,
        pelaku,
        Tindakan.laciDitambah,
        keterangan: rapi,
      );
      return;
    }
    final lama = semua.where((l) => l.id == id).firstOrNull;
    if (lama == null) {
      throw const TidakBisaDisimpan('Laci ini sudah dihapus.');
    }
    if (lama.nama == rapi) return;
    await _data
        .update(_data.tabelLaci)
        .replace(lama.copyWith(nama: rapi, diubahPada: waktu));
    await _aktivitas.catat(
      tempat,
      pelaku,
      Tindakan.laciDiubah,
      keterangan: '${lama.nama} jadi $rapi',
    );
  });

  /// Riwayat shift di laci itu tetap ada.
  Future<void> hapusLaci(Tempat tempat, Pelaku pelaku, String id) =>
      _data.transaction(() async {
        await _pastikanAturToko(tempat, pelaku);
        final semua = await _semuaLaci(tempat);
        final laci = semua.where((l) => l.laci.id == id).firstOrNull;
        if (laci == null) return;
        if (laci.pemakai case final nama?) {
          throw TidakBisaDisimpan(
            '${laci.laci.nama} sedang dipakai $nama. Tutup shiftnya dulu.',
          );
        }
        if (semua.length == 1) {
          throw const TidakBisaDisimpan('Toko perlu paling sedikit satu laci.');
        }
        final waktu = _data.sekarang();
        await _data
            .update(_data.tabelLaci)
            .replace(
              laci.laci.copyWith(dihapusPada: Value(waktu), diubahPada: waktu),
            );
        await _aktivitas.catat(
          tempat,
          pelaku,
          Tindakan.laciDihapus,
          keterangan: laci.laci.nama,
        );
      });

  // Bersama.

  Future<void> _pastikanAturToko(Tempat tempat, Pelaku pelaku) => pastikanIzin(
    _data,
    tempat,
    pelaku,
    (p) => p.bolehUbahToko,
    untuk: 'mengubah pengaturan toko',
  );

  /// Peran yang berlaku untuk tindakan itu: yang menyetujui dengan PIN, atau
  /// pelakunya sendiri.
  Future<Peran> _peranAktif(Tempat tempat, Pelaku pelaku) async {
    final orang =
        await (_data.select(_data.tabelStaf)..where(
              (t) =>
                  t.usahaId.equals(tempat.usahaId) &
                  t.id.isIn([pelaku.stafId, ?pelaku.disetujuiOleh]) &
                  t.aktif.equals(true) &
                  t.dihapusPada.isNull(),
            ))
            .get();
    if (orang.where((s) => s.id == pelaku.stafId).firstOrNull
        case final Staf sendiri) {
      return orang.where((s) => s.peran.bolehKelolaShift).firstOrNull?.peran ??
          sendiri.peran;
    }
    throw const TidakBisaDisimpan('Staf ini sudah tidak aktif.');
  }

  Future<bool> _tersembunyi(Tempat tempat, Peran peran) async =>
      !peran.bolehKelolaShift &&
      await _pengaturan.ambil(tempat, SetelanShift.sembunyikan);

  Future<Shift?> _cari(Tempat tempat, String id) =>
      (_data.select(_data.tabelShift)..where(
            (t) =>
                t.id.equals(id) &
                t.tokoId.equals(tempat.tokoId) &
                t.dihapusPada.isNull(),
          ))
          .getSingleOrNull();

  Future<Shift> _pastikanBerjalan(Tempat tempat, String id) async {
    final shift = await _cari(tempat, id);
    if (shift == null || !shift.berjalan) throw const ShiftSudahDitutup();
    return shift;
  }

  Future<Staf> _staf(String id) => (_data.select(
    _data.tabelStaf,
  )..where((t) => t.id.equals(id))).getSingle();

  Future<Peran> _peran(String stafId) async => (await _staf(stafId)).peran;

  Future<Laci> _laci(String id) => (_data.select(
    _data.tabelLaci,
  )..where((t) => t.id.equals(id))).getSingle();

  /// Urut dari yang paling lama ditulis, walaupun jam perangkat dimundurkan.
  Future<List<ShiftKas>> _kas(String shiftId) =>
      (_data.select(_data.tabelShiftKas)
            ..where((t) => t.shiftId.equals(shiftId))
            ..orderBy([(t) => OrderingTerm.asc(t.rowId)]))
          .get();

  Future<RincianShift> _rincian(
    Tempat tempat,
    String stafId,
    Shift shift,
  ) async {
    final peran = await _peran(stafId);
    final sembunyi = shift.berjalan && await _tersembunyi(tempat, peran);
    final kas = await _kas(shift.id);
    final nota = await (_data.select(
      _data.tabelNota,
    )..where((t) => t.shiftId.equals(shift.id))).get();
    final nomor = {for (final n in nota) n.id: n.nomor};
    final nama = {
      for (final s in await (_data.select(
        _data.tabelStaf,
      )..where((t) => t.usahaId.equals(tempat.usahaId))).get())
        s.id: s.nama,
    };
    return RincianShift(
      shift: shift,
      laci: (await _laci(shift.laciId)).nama,
      kasir: nama[shift.stafId]!,
      banyakNota: nota.where((n) => n.jenis == JenisNota.jual).length,
      gerakan: [
        for (final k in kas)
          if (!sembunyi ||
              const {
                JenisKas.uangAwal,
                JenisKas.kasMasuk,
                JenisKas.kasKeluar,
              }.contains(k.jenis))
            BarisLaci(
              waktu: k.dibuatPada,
              jenis: k.jenis,
              jumlah: k.jumlah,
              saldo: sembunyi ? null : k.saldo,
              staf: nama[k.stafId]!,
              keterangan: k.keterangan,
              nomorNota: nomor[k.notaId],
            ),
      ],
      hitungan: sembunyi
          ? null
          : HitunganLaci([
              for (final k in kas) k.gerakan,
            ], selainTunai: await _selainTunai(shift.id)),
      milikSendiri: shift.stafId == stafId,
      bolehTutup:
          shift.berjalan && (shift.stafId == stafId || peran.bolehKelolaShift),
    );
  }

  /// Batal dan retur tercatat minus, jadi langsung mengurangi.
  Future<List<({String nama, int jumlah})>> _selainTunai(String shiftId) async {
    final b = _data.tabelNotaBayar;
    final n = _data.tabelNota;
    final jumlah = b.jumlah.sum();
    final baris =
        await (_data.selectOnly(b).join([
                innerJoin(n, n.id.equalsExp(b.notaId), useColumns: false),
              ])
              ..addColumns([b.nama, jumlah])
              ..where(
                n.shiftId.equals(shiftId) &
                    b.jenis.equalsValue(JenisBayar.tunai).not(),
              )
              ..groupBy([b.jenis, b.nama])
              ..orderBy([OrderingTerm.asc(b.nama)]))
            .get();
    return [
      for (final r in baris) (nama: r.read(b.nama)!, jumlah: r.read(jumlah)!),
    ];
  }

  Future<List<RingkasShift>> _ringkas(
    Tempat tempat,
    Expression<bool> Function($TabelShiftTable t) saring, {
    required int paling,
  }) async {
    final s = _data.tabelShift;
    final l = _data.tabelLaci;
    final o = _data.tabelStaf;
    return (_data.select(s).join([
            innerJoin(l, l.id.equalsExp(s.laciId)),
            innerJoin(o, o.id.equalsExp(s.stafId)),
          ])
          ..where(
            s.tokoId.equals(tempat.tokoId) & s.dihapusPada.isNull() & saring(s),
          )
          ..orderBy([OrderingTerm.desc(s.dibukaPada), OrderingTerm.desc(s.id)])
          ..limit(paling))
        .map(
          (b) => RingkasShift(
            b.readTable(s),
            laci: b.readTable(l).nama,
            kasir: b.readTable(o).nama,
          ),
        )
        .get();
  }

  Future<List<KeadaanLaci>> _semuaLaci(Tempat tempat) async {
    final laci =
        await (_data.select(_data.tabelLaci)
              ..where(
                (t) => t.tokoId.equals(tempat.tokoId) & t.dihapusPada.isNull(),
              )
              ..orderBy([
                (t) => OrderingTerm.asc(t.nama.collate(Collate.noCase)),
              ]))
            .get();
    final hasil = <KeadaanLaci>[];
    for (final l in laci) {
      final berjalan =
          await (_data.select(_data.tabelShift)..where(
                (t) =>
                    t.laciId.equals(l.id) &
                    t.ditutupPada.isNull() &
                    t.dihapusPada.isNull(),
              ))
              .getSingleOrNull();
      final terakhir =
          await (_data.select(_data.tabelShift)
                ..where(
                  (t) =>
                      t.laciId.equals(l.id) &
                      t.ditutupPada.isNotNull() &
                      t.dihapusPada.isNull(),
                )
                ..orderBy([
                  (t) => OrderingTerm.desc(t.ditutupPada),
                  (t) => OrderingTerm.desc(t.id),
                ])
                ..limit(1))
              .getSingleOrNull();
      hasil.add(
        KeadaanLaci(
          l,
          pemakai: berjalan == null
              ? null
              : (await _staf(berjalan.stafId)).nama,
          ditinggal: terakhir?.ditinggal,
        ),
      );
    }
    return hasil;
  }
}

import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import '../izin.dart';
import '../setelan_kasir.dart';
import '../tabel/umum.dart';
import 'pemeriksa_izin.dart';
import 'simpanan_aktivitas.dart';
import 'simpanan_pengaturan.dart';
import 'umum.dart';

/// Yang langsung dipakai di setiap nota baru.
class BawaanNota {
  const BawaanNota({this.layanan = 0, this.pajak, this.biaya = const []});

  /// Perseratus persen.
  final int layanan;
  final Pajak? pajak;
  final List<Biaya> biaya;
}

/// Pilihan cepat diskon, pajak, dan biaya toko.
class SimpananPotongan {
  SimpananPotongan(this._data)
    : _aktivitas = SimpananAktivitas(_data),
      _pengaturan = SimpananPengaturan(_data);

  final DataKasirio _data;
  final SimpananAktivitas _aktivitas;
  final SimpananPengaturan _pengaturan;

  Stream<List<Diskon>> pantauDiskon(Tempat tempat) =>
      (_data.select(_data.tabelDiskon)
            ..where(
              (t) => t.tokoId.equals(tempat.tokoId) & t.dihapusPada.isNull(),
            )
            ..orderBy([
              (t) => OrderingTerm.asc(t.nama.collate(Collate.noCase)),
            ]))
          .watch();

  Stream<List<Pajak>> pantauPajak(Tempat tempat) => _pajak(tempat).watch();

  Stream<List<Biaya>> pantauBiaya(Tempat tempat) => _biaya(tempat).watch();

  Stream<BawaanNota> pantauBawaan(Tempat tempat) => _data
      .customSelect(
        'SELECT 1',
        readsFrom: {_data.tabelPajak, _data.tabelBiaya, _data.tabelPengaturan},
      )
      .watch()
      .asyncMap((_) => ambilBawaan(tempat));

  Future<BawaanNota> ambilBawaan(Tempat tempat) async => BawaanNota(
    layanan: await _pengaturan.ambil(tempat, SetelanKasir.layanan),
    pajak: (await _pajak(tempat).get()).where((p) => p.bawaan).firstOrNull,
    biaya: [
      for (final b in await _biaya(tempat).get())
        if (b.otomatis) b,
    ],
  );

  /// Diskon baru kalau [id] kosong. Isi salah satu: [persen] atau [rupiah].
  Future<void> simpanDiskon(
    Tempat tempat,
    Pelaku pelaku, {
    String? id,
    required String nama,
    int? persen,
    int? rupiah,
  }) {
    final rapi = _nama(nama);
    if ((persen == null) == (rupiah == null)) {
      throw const TidakBisaDisimpan('Isi besar diskonnya dulu.');
    }
    _pastikanPersen(persen);
    return _ubah(tempat, pelaku, 'diskon $rapi', baru: id == null, () async {
      final waktu = _data.sekarang();
      if (id != null) {
        await (_data.update(
          _data.tabelDiskon,
        )..where((t) => _milik(t.id, t.tokoId, id, tempat))).write(
          TabelDiskonCompanion(
            nama: Value(rapi),
            persen: Value(persen),
            rupiah: Value(rupiah),
            diubahPada: Value(waktu),
          ),
        );
        return;
      }
      await _data
          .into(_data.tabelDiskon)
          .insert(
            TabelDiskonCompanion.insert(
              id: idBaru(),
              usahaId: tempat.usahaId,
              tokoId: tempat.tokoId,
              nama: rapi,
              persen: Value(persen),
              rupiah: Value(rupiah),
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
    });
  }

  Future<void> simpanPajak(
    Tempat tempat,
    Pelaku pelaku, {
    String? id,
    required String nama,
    required int persen,
    required bool bawaan,
  }) {
    final rapi = _nama(nama);
    _pastikanPersen(persen);
    return _ubah(tempat, pelaku, 'pajak $rapi', baru: id == null, () async {
      final waktu = _data.sekarang();
      if (bawaan) {
        // Yang lama dilepas dulu, karena bawaan paling banyak satu.
        await (_data.update(_data.tabelPajak)..where(
              (t) => t.tokoId.equals(tempat.tokoId) & t.bawaan.equals(true),
            ))
            .write(
              TabelPajakCompanion(
                bawaan: const Value(false),
                diubahPada: Value(waktu),
              ),
            );
      }
      if (id != null) {
        await (_data.update(
          _data.tabelPajak,
        )..where((t) => _milik(t.id, t.tokoId, id, tempat))).write(
          TabelPajakCompanion(
            nama: Value(rapi),
            persen: Value(persen),
            bawaan: Value(bawaan),
            diubahPada: Value(waktu),
          ),
        );
        return;
      }
      await _data
          .into(_data.tabelPajak)
          .insert(
            TabelPajakCompanion.insert(
              id: idBaru(),
              usahaId: tempat.usahaId,
              tokoId: tempat.tokoId,
              nama: rapi,
              persen: persen,
              bawaan: Value(bawaan),
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
    });
  }

  Future<void> simpanBiaya(
    Tempat tempat,
    Pelaku pelaku, {
    String? id,
    required String nama,
    required int rupiah,
    required bool otomatis,
  }) {
    final rapi = _nama(nama);
    return _ubah(tempat, pelaku, 'biaya $rapi', baru: id == null, () async {
      final kembar = (await _biaya(tempat).get()).any(
        (b) => b.id != id && b.nama.toLowerCase() == rapi.toLowerCase(),
      );
      if (kembar) throw const TidakBisaDisimpan('Nama biaya ini sudah ada.');
      final waktu = _data.sekarang();
      if (id != null) {
        await (_data.update(
          _data.tabelBiaya,
        )..where((t) => _milik(t.id, t.tokoId, id, tempat))).write(
          TabelBiayaCompanion(
            nama: Value(rapi),
            rupiah: Value(rupiah),
            otomatis: Value(otomatis),
            diubahPada: Value(waktu),
          ),
        );
        return;
      }
      await _data
          .into(_data.tabelBiaya)
          .insert(
            TabelBiayaCompanion.insert(
              id: idBaru(),
              usahaId: tempat.usahaId,
              tokoId: tempat.tokoId,
              nama: rapi,
              rupiah: rupiah,
              otomatis: Value(otomatis),
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
    });
  }

  Future<void> hapusDiskon(
    Tempat tempat,
    Pelaku pelaku,
    Diskon d, {
    bool urungkan = false,
  }) => _hapus(
    tempat,
    pelaku,
    _data.tabelDiskon,
    d.id,
    'diskon ${d.nama}',
    urungkan,
  );

  Future<void> hapusPajak(
    Tempat tempat,
    Pelaku pelaku,
    Pajak p, {
    bool urungkan = false,
  }) => _hapus(
    tempat,
    pelaku,
    _data.tabelPajak,
    p.id,
    'pajak ${p.nama}',
    urungkan,
  );

  Future<void> hapusBiaya(
    Tempat tempat,
    Pelaku pelaku,
    Biaya b, {
    bool urungkan = false,
  }) => _hapus(
    tempat,
    pelaku,
    _data.tabelBiaya,
    b.id,
    'biaya ${b.nama}',
    urungkan,
  );

  Future<void> _hapus(
    Tempat tempat,
    Pelaku pelaku,
    TableInfo<Table, dynamic> tabel,
    String id,
    String isi,
    bool urungkan,
  ) => _ubah(
    tempat,
    pelaku,
    isi,
    baru: urungkan,
    tindakan: urungkan ? null : Tindakan.potonganDihapus,
    () async {
      final waktu = _data.sekarang().millisecondsSinceEpoch;
      // Nama tabelnya dari kode, bukan dari isian.
      await _data.customUpdate(
        'UPDATE ${tabel.actualTableName} '
        'SET dihapus_pada = ?1, diubah_pada = ?2 '
        'WHERE id = ?3 AND toko_id = ?4',
        variables: [
          Variable<int>(urungkan ? null : waktu),
          Variable(waktu),
          Variable(id),
          Variable(tempat.tokoId),
        ],
        updates: {tabel},
      );
    },
  );

  Future<void> _ubah(
    Tempat tempat,
    Pelaku pelaku,
    String isi,
    Future<void> Function() tulis, {
    bool baru = false,
    Tindakan? tindakan,
  }) => _data.transaction(() async {
    await pastikanIzin(
      _data,
      tempat,
      pelaku,
      (p) => p.bolehAturPotongan,
      untuk: 'mengubah diskon, pajak, dan biaya',
    );
    await tulis();
    await _aktivitas.catat(
      tempat,
      pelaku,
      tindakan ?? (baru ? Tindakan.potonganDitambah : Tindakan.potonganDiubah),
      keterangan: isi,
    );
  });

  SimpleSelectStatement<$TabelPajakTable, Pajak> _pajak(Tempat tempat) =>
      _data.select(_data.tabelPajak)
        ..where((t) => t.tokoId.equals(tempat.tokoId) & t.dihapusPada.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.nama.collate(Collate.noCase))]);

  SimpleSelectStatement<$TabelBiayaTable, Biaya> _biaya(Tempat tempat) =>
      _data.select(_data.tabelBiaya)
        ..where((t) => t.tokoId.equals(tempat.tokoId) & t.dihapusPada.isNull())
        ..orderBy([(t) => OrderingTerm.asc(t.nama.collate(Collate.noCase))]);

  Expression<bool> _milik(
    Expression<String> id,
    Expression<String> tokoId,
    String dicari,
    Tempat tempat,
  ) => id.equals(dicari) & tokoId.equals(tempat.tokoId);

  static String _nama(String nama) => wajibDiisi(nama, 'Isi namanya dulu.');

  static void _pastikanPersen(int? persen) {
    if (persen != null && (persen < 0 || persen > 10000)) {
      throw const TidakBisaDisimpan('Persennya paling banyak 100.');
    }
  }
}

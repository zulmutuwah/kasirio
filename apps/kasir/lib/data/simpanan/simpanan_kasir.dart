import 'package:drift/drift.dart';
import 'package:inti_dart/inti_dart.dart';

import '../data_kasirio.dart';
import '../izin.dart';
import '../metode_modal.dart';
import '../setelan_kasir.dart';
import '../tabel/staf.dart';
import 'pemeriksa_izin.dart';
import 'simpanan_barang.dart';
import 'simpanan_pengaturan.dart';
import 'umum.dart';

/// Barang mana yang tampil di layar kasir.
typedef SaringBarang = ({
  String teks,
  String? kategoriId,
  bool tersedia,
  int paling,
});

/// Pengaturan yang dibaca layar kasir, diambil sekaligus.
class PilihanKasir {
  const PilihanKasir({
    this.tampilan = TampilanBarang.daftar,
    this.lihatRak = false,
    this.lihatDiskon = true,
    this.lihatHargaBeli = false,
    this.tabTersedia = true,
    this.nomorMeja = false,
    this.perkiraanUntung = false,
    this.jualNominal = false,
    this.pinBawahModal = true,
    this.layanan = 0,
    this.pembulatan = 0,
    this.kasbon = true,
    this.modal = MetodeToko.rataRata,
    this.panduanDitutup = false,
  });

  final TampilanBarang tampilan;
  final bool lihatRak;
  final bool lihatDiskon;
  final bool lihatHargaBeli;
  final bool tabTersedia;
  final bool nomorMeja;
  final bool perkiraanUntung;
  final bool jualNominal;
  final bool pinBawahModal;

  /// Perseratus persen, untuk nota baru.
  final int layanan;
  final int pembulatan;
  final bool kasbon;
  final MetodeToko modal;
  final bool panduanDitutup;
}

/// Yang sudah pernah dilakukan toko, untuk panduan Langkah pertama.
typedef LangkahToko = ({bool adaBarang, bool adaNota, bool adaPrinter});

/// Yang dibaca layar kasir.
class SimpananKasir {
  SimpananKasir(this._data) : _pengaturan = SimpananPengaturan(_data);

  final DataKasirio _data;
  final SimpananPengaturan _pengaturan;

  /// Barang yang dijual di kasir, urut nama. Dikirim lagi setiap barang atau
  /// stoknya berubah.
  Stream<List<BarangStok>> pantau(Tempat tempat, SaringBarang saring) =>
      _cari(tempat, saring).watch();

  /// Seperti [pantau], tetapi sekali saja.
  Future<List<BarangStok>> cari(Tempat tempat, SaringBarang saring) =>
      _cari(tempat, saring).get();

  Selectable<BarangStok> _cari(Tempat tempat, SaringBarang saring) {
    final b = _data.tabelBarang;
    final s = _data.tabelStok;
    final kata = saring.teks
        .trim()
        .split(RegExp(r'\s+'))
        .where((k) => k.isNotEmpty);
    return (_denganStok(tempat)
          ..where(
            Expression.and([
              b.tampilDiKasir.equals(true) & b.dihapusPada.isNull(),
              if (saring.kategoriId case final id?) b.kategoriId.equals(id),
              if (saring.tersedia)
                b.stokDihitung.equals(false) | s.jumlah.isBiggerThanValue(0),
              for (final k in kata) _memuat(b.nama, k) | _memuat(b.kode, k),
            ]),
          )
          ..orderBy([OrderingTerm.asc(b.nama.collate(Collate.noCase))])
          ..limit(saring.paling))
        .map(_baca);
  }

  /// Hasil scan. Huruf besar dan kecil dianggap sama.
  Future<BarangStok?> denganKode(Tempat tempat, String kode) {
    final b = _data.tabelBarang;
    return (_denganStok(tempat)..where(
          b.kode.collate(Collate.noCase).equals(kode.trim()) &
              b.tampilDiKasir.equals(true) &
              b.dihapusPada.isNull(),
        ))
        .map(_baca)
        .getSingleOrNull();
  }

  /// Kategori yang punya barang di kasir, urut nama.
  Stream<List<Kategori>> pantauKategori(Tempat tempat) {
    final k = _data.tabelKategori;
    final b = _data.tabelBarang;
    return (_data.select(k)
          ..where(
            (t) =>
                t.usahaId.equals(tempat.usahaId) &
                t.dihapusPada.isNull() &
                existsQuery(
                  _data.select(b)..where(
                    (t2) =>
                        t2.kategoriId.equalsExp(t.id) &
                        t2.tampilDiKasir.equals(true) &
                        t2.dihapusPada.isNull(),
                  ),
                ),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.nama.collate(Collate.noCase))]))
        .watch();
  }

  /// Barang di keranjang, termasuk yang baru saja dihapus.
  Stream<Map<String, BarangStok>> pantauIsi(Tempat tempat, Set<String> id) =>
      _isi(tempat, id).watch().map(_petakan);

  Future<Map<String, BarangStok>> ambilIsi(
    Tempat tempat,
    Set<String> id,
  ) async => _petakan(await _isi(tempat, id).get());

  Selectable<BarangStok> _isi(Tempat tempat, Set<String> id) =>
      (_denganStok(tempat)..where(_data.tabelBarang.id.isIn(id))).map(_baca);

  Map<String, BarangStok> _petakan(List<BarangStok> semua) => {
    for (final b in semua) b.barang.id: b,
  };

  /// Lapisan stok untuk mencari modal. Hanya dibaca.
  Future<Map<String, StokBarang>> stokModal(
    Tempat tempat,
    Iterable<BarangStok> barang,
  ) async {
    final l = _data.tabelStokLapisan;
    final semua =
        await (_data.select(l)
              ..where(
                (t) =>
                    t.tokoId.equals(tempat.tokoId) &
                    t.barangId.isIn([for (final b in barang) b.barang.id]) &
                    t.sisa.isBiggerThanValue(0) &
                    t.dihapusPada.isNull(),
              )
              ..orderBy([
                (t) => OrderingTerm.asc(t.masukPada),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get();
    return {
      for (final b in barang)
        b.barang.id: _stokBarang(b.stok, [
          for (final x in semua)
            if (x.barangId == b.barang.id)
              Lapisan(id: x.id, sisa: Jumlah(x.sisa), nilai: x.nilaiSisa),
        ]),
    };
  }

  StokBarang _stokBarang(int stok, List<Lapisan> lapisan) {
    final minus = lapisan.fold(0, (a, l) => a + l.sisa.perseribu) - stok;
    return StokBarang(lapisan: lapisan, minus: Jumlah(minus < 0 ? 0 : minus));
  }

  Stream<PilihanKasir> pantauPilihan(Tempat tempat) =>
      _data.setiapBerubah({_data.tabelPengaturan}, () => ambilPilihan(tempat));

  /// Dibaca sekaligus, karena dipakai setiap kali keranjang berubah.
  Future<PilihanKasir> ambilPilihan(Tempat tempat) async {
    final baris =
        await (_data.select(_data.tabelPengaturan)..where(
              (t) => t.pemilikId.isIn([tempat.tokoId, tempat.perangkatId]),
            ))
            .get();
    final nilai = {for (final b in baris) (b.lingkup, b.kunci): b.nilai};
    T baca<T>(Setelan<T> s) => s.baca(nilai[(s.lingkup, s.kunci)]);
    return PilihanKasir(
      tampilan: baca(SetelanKasir.tampilan),
      lihatRak: baca(SetelanKasir.lihatRak),
      lihatDiskon: baca(SetelanKasir.lihatDiskon),
      lihatHargaBeli: baca(SetelanKasir.lihatHargaBeli),
      tabTersedia: baca(SetelanKasir.tabTersedia),
      nomorMeja: baca(SetelanKasir.nomorMeja),
      perkiraanUntung: baca(SetelanKasir.perkiraanUntung),
      jualNominal: baca(SetelanKasir.jualNominal),
      pinBawahModal: baca(SetelanKasir.pinBawahModal),
      layanan: baca(SetelanKasir.layanan),
      pembulatan: baca(SetelanKasir.pembulatan),
      kasbon: baca(SetelanKasir.kasbon),
      modal: baca(setelanMetodeModal),
      panduanDitutup: baca(SetelanKasir.panduanDitutup),
    );
  }

  /// Menyimpan pengaturan toko. Izinnya diperiksa di sini.
  Future<void> aturPilihan<T>(
    Tempat tempat,
    Pelaku pelaku,
    Setelan<T> setelan,
    T nilai,
  ) => _data.transaction(() async {
    await pastikanIzin(
      _data,
      tempat,
      pelaku,
      // Staf tidak boleh melepas pengamannya sendiri.
      setelan.kunci == SetelanKasir.pinBawahModal.kunci
          ? (p) => p == Peran.pemilik
          : (p) => p.bolehUbahToko,
      untuk: 'mengubah pengaturan toko',
    );
    if (setelan.kunci == SetelanKasir.layanan.kunci &&
        nilai is int &&
        (nilai < 0 || nilai > 10000)) {
      throw const TidakBisaDisimpan('Biaya layanannya paling banyak 100%.');
    }
    if (setelan.kunci == SetelanKasir.pembulatan.kunci &&
        !SetelanKasir.pilihanPembulatan.contains(nilai)) {
      throw const TidakBisaDisimpan('Pilih pembulatannya lagi.');
    }
    await _pengaturan.simpan(tempat, pelaku, setelan, nilai);
  });

  /// Panduan Langkah pertama boleh ditutup siapa saja di perangkat ini.
  Future<void> aturPanduan(
    Tempat tempat,
    Pelaku pelaku, {
    required bool ditutup,
  }) =>
      _pengaturan.simpan(tempat, pelaku, SetelanKasir.panduanDitutup, ditutup);

  Stream<LangkahToko> pantauLangkah(Tempat tempat) => _data
      .customSelect(
        'SELECT '
        'EXISTS (SELECT 1 FROM barang WHERE usaha_id = ?1 '
        'AND dihapus_pada IS NULL) AS barang, '
        'EXISTS (SELECT 1 FROM nota WHERE toko_id = ?2) AS nota, '
        'EXISTS (SELECT 1 FROM printer WHERE toko_id = ?2 '
        'AND dihapus_pada IS NULL) AS printer',
        variables: [Variable(tempat.usahaId), Variable(tempat.tokoId)],
        readsFrom: {_data.tabelBarang, _data.tabelNota, _data.tabelPrinter},
      )
      .watchSingle()
      .map(
        (b) => (
          adaBarang: b.read<bool>('barang'),
          adaNota: b.read<bool>('nota'),
          adaPrinter: b.read<bool>('printer'),
        ),
      );

  JoinedSelectStatement<HasResultSet, dynamic> _denganStok(Tempat tempat) {
    final b = _data.tabelBarang;
    final s = _data.tabelStok;
    return _data.select(b).join([
      leftOuterJoin(
        s,
        s.barangId.equalsExp(b.id) & s.tokoId.equals(tempat.tokoId),
      ),
    ])..where(b.usahaId.equals(tempat.usahaId));
  }

  BarangStok _baca(TypedResult baris) => BarangStok(
    baris.readTable(_data.tabelBarang),
    baris.readTableOrNull(_data.tabelStok)?.jumlah ?? 0,
  );

  /// Tidak memakai LIKE, supaya `%` dan `_` dicari apa adanya.
  Expression<bool> _memuat(Expression<String> kolom, String kata) =>
      FunctionCallExpression<int>('instr', [
        kolom.lower(),
        Variable(kata).lower(),
      ]).isBiggerThanValue(0);
}

import 'package:drift/drift.dart';

import '../cadangan/tempat_cadangan.dart';
import '../data_kasirio.dart';
import '../tabel/cadangan.dart';
import '../tabel/pengaturan.dart';
import '../tabel/umum.dart';
import 'simpanan_aktivitas.dart';
import 'simpanan_pengaturan.dart';
import 'simpanan_pin.dart';
import 'simpanan_toko.dart';
import 'umum.dart';

/// Jarak antar pengingat cadangan.
const jedaPengingatCadangan = Duration(days: 7);

/// Catatan cadangan yang pernah dibuat, dan kapan harus diingatkan.
class SimpananCadangan {
  SimpananCadangan(this._data)
    : _aktivitas = SimpananAktivitas(_data),
      _pengaturan = SimpananPengaturan(_data);

  final DataKasirio _data;
  final SimpananAktivitas _aktivitas;
  final SimpananPengaturan _pengaturan;

  /// Kapan pengingatnya terakhir ditutup, dalam milidetik.
  static final _ditunda = Setelan.angka(
    'cadangan_ditunda',
    Lingkup.perangkat,
    bawaan: 0,
  );

  /// Isi cadangan termasuk harga modal dan data pelanggan, jadi hanya pemilik.
  /// [bukti] wajib kalau PIN pemilik sudah dibuat.
  Future<void> pastikanBoleh(
    Tempat tempat,
    Pelaku pelaku,
    BuktiPemilik? bukti,
  ) async {
    final pemilik = await SimpananPin(_data).pemilik(tempat);
    final boleh = pemilik.pinHash == null
        ? pelaku.stafId == pemilik.id
        : bukti?.stafId == pemilik.id;
    if (!boleh) {
      throw const TidakBisaDisimpan('Cadangan hanya bisa disimpan pemilik.');
    }
  }

  /// Dicatat setelah filenya sampai di tempat yang dipilih pemilik.
  Future<void> catatDisimpan(
    Tempat tempat,
    Pelaku pelaku,
    BuktiPemilik? bukti, {
    required DateTime waktu,
    required String namaFile,
    required int ukuran,
  }) => _data.transaction(() async {
    await pastikanBoleh(tempat, pelaku, bukti);
    await _catat(
      tempat,
      JenisCadangan.disimpan,
      stafId: pelaku.stafId,
      waktu: waktu,
      namaFile: namaFile,
      ukuran: ukuran,
    );
    await _aktivitas.catat(
      tempat,
      Pelaku(pelaku.stafId, disetujuiOleh: bukti?.stafId),
      Tindakan.cadanganDisimpan,
      keterangan: namaFile,
    );
  });

  Future<void> catatOtomatis(CadanganJadi cadangan) async {
    final tempat = await SimpananToko(_data).tempat();
    if (tempat == null) return;
    await _catat(
      tempat,
      JenisCadangan.otomatis,
      waktu: cadangan.waktu,
      namaFile: cadangan.file.uri.pathSegments.last,
      ukuran: await cadangan.file.length(),
    );
  }

  /// [waktu] saat datanya disalin, bukan saat filenya selesai disimpan. Nota
  /// di antaranya belum ikut.
  Future<void> _catat(
    Tempat tempat,
    JenisCadangan jenis, {
    required DateTime waktu,
    required String namaFile,
    required int ukuran,
    String? stafId,
  }) => _data
      .into(_data.tabelCadanganCatatan)
      .insert(
        TabelCadanganCatatanCompanion.insert(
          id: idBaru(),
          usahaId: tempat.usahaId,
          tokoId: tempat.tokoId,
          perangkatId: tempat.perangkatId,
          stafId: Value(stafId),
          jenis: jenis,
          namaFile: namaFile,
          ukuranByte: ukuran,
          dibuatPada: waktu,
        ),
      );

  /// Kapan pemilik terakhir menyimpan cadangan. Kosong kalau belum pernah.
  Stream<DateTime?> pantauTerakhir(Tempat tempat) =>
      _terakhir(tempat).watchSingleOrNull().map((c) => c?.dibuatPada);

  SimpleSelectStatement<$TabelCadanganCatatanTable, CadanganCatatan> _terakhir(
    Tempat tempat,
  ) => _data.select(_data.tabelCadanganCatatan)
    ..where(
      (t) =>
          t.tokoId.equals(tempat.tokoId) &
          t.jenis.equalsValue(JenisCadangan.disimpan),
    )
    ..orderBy([(t) => OrderingTerm.desc(t.dibuatPada)])
    ..limit(1);

  /// Ada penjualan yang belum dicadangkan, dan sudah waktunya diingatkan:
  /// setelah penjualan pertama, lalu seminggu setelah cadangan terakhir atau
  /// setelah pengingatnya ditutup.
  Stream<bool> pantauPengingat(Tempat tempat) => _data.setiapBerubah({
    _data.tabelNota,
    _data.tabelCadanganCatatan,
    _data.tabelPengaturan,
  }, () => _perluDiingatkan(tempat)).distinct();

  Future<bool> _perluDiingatkan(Tempat tempat) async {
    final sekarang = _data.sekarang();
    // Jam perangkat bisa dimundurkan, jadi selisihnya tidak bertanda.
    bool belumSeminggu(DateTime waktu) =>
        sekarang.difference(waktu).abs() < jedaPengingatCadangan;

    final ditunda = await _pengaturan.ambil(tempat, _ditunda);
    if (ditunda != 0 &&
        belumSeminggu(DateTime.fromMillisecondsSinceEpoch(ditunda))) {
      return false;
    }
    final terakhir = (await _terakhir(tempat).getSingleOrNull())?.dibuatPada;
    if (terakhir != null && belumSeminggu(terakhir)) return false;
    final nota =
        await (_data.select(_data.tabelNota)
              ..where((t) {
                final diToko = t.tokoId.equals(tempat.tokoId);
                return terakhir == null
                    ? diToko
                    : diToko &
                          t.dibuatPada.isBiggerThanValue(
                            terakhir.millisecondsSinceEpoch,
                          );
              })
              ..limit(1))
            .getSingleOrNull();
    return nota != null;
  }

  /// Ditutup dari layar kasir. Diingatkan lagi minggu depan.
  Future<void> tunda(Tempat tempat, Pelaku pelaku) => _pengaturan.simpan(
    tempat,
    pelaku,
    _ditunda,
    _data.sekarang().millisecondsSinceEpoch,
  );
}

import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import '../izin.dart';
import '../tabel/printer.dart';
import '../tabel/umum.dart';
import 'pemeriksa_izin.dart';
import 'simpanan_aktivitas.dart';
import 'umum.dart';

/// Printer yang tersambung ke perangkat ini.
class SimpananPrinter {
  SimpananPrinter(this._data) : _aktivitas = SimpananAktivitas(_data);

  final DataKasirio _data;
  final SimpananAktivitas _aktivitas;

  static const lebar58 = 58;
  static const lebar80 = 80;

  /// Huruf per baris yang biasa untuk lebar kertas itu.
  static int hurufUntuk(int lebarKertas) => lebarKertas >= lebar80 ? 48 : 32;

  static const batasHuruf = (24, 48);
  static const batasBarisKosong = (0, 10);
  static const batasLembar = (1, 5);

  /// Printer utama lebih dulu.
  Stream<List<Printer>> pantau(Tempat tempat) => _semua(tempat).watch();

  Future<List<Printer>> semua(Tempat tempat) => _semua(tempat).get();

  /// Printer pertama menjadi printer utama.
  Future<Printer> tambah(
    Tempat tempat,
    Pelaku pelaku, {
    required Sambungan sambungan,
    required String alamat,
    required String nama,
    int lebarKertas = lebar58,
  }) => _data.transaction(() async {
    await _pastikanBoleh(tempat, pelaku);
    final semua = await _semua(tempat).get();
    final rapi = wajibDiisi(alamat, 'Isi alamat printernya dulu.');
    _pastikanBelumAda(semua, sambungan, rapi);
    final waktu = _data.sekarang();
    final printer = await _data
        .into(_data.tabelPrinter)
        .insertReturning(
          TabelPrinterCompanion.insert(
            id: idBaru(),
            usahaId: tempat.usahaId,
            tokoId: tempat.tokoId,
            perangkatId: tempat.perangkatId,
            nama: wajibDiisi(nama, 'Isi nama printernya dulu.'),
            sambungan: sambungan,
            alamat: rapi,
            lebarKertas: Value(lebarKertas),
            hurufPerBaris: Value(hurufUntuk(lebarKertas)),
            utama: Value(semua.isEmpty),
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
        );
    await _aktivitas.catat(
      tempat,
      pelaku,
      Tindakan.printerDitambah,
      keterangan: '${printer.nama}, ${sambungan.nama}',
    );
    return printer;
  });

  /// Printer utama diganti dengan memilih printer lain, bukan mematikannya.
  Future<void> ubah(Tempat tempat, Pelaku pelaku, Printer baru) =>
      _data.transaction(() async {
        await _pastikanBoleh(tempat, pelaku);
        final semua = await _semua(tempat).get();
        final lama = semua.where((p) => p.id == baru.id).firstOrNull;
        if (lama == null) {
          throw const TidakBisaDisimpan('Printer ini sudah dihapus.');
        }
        final rapi = lama.copyWith(
          nama: wajibDiisi(baru.nama, 'Isi nama printernya dulu.'),
          alamat: wajibDiisi(baru.alamat, 'Isi alamat printernya dulu.'),
          lebarKertas: baru.lebarKertas,
          hurufPerBaris: _batasi(baru.hurufPerBaris, batasHuruf),
          barisKosong: _batasi(baru.barisKosong, batasBarisKosong),
          lembar: _batasi(baru.lembar, batasLembar),
          cetakOtomatis: baru.cetakOtomatis,
          utama: lama.utama || baru.utama,
        );
        if (rapi == lama) return;
        _pastikanBelumAda(
          semua.where((p) => p.id != lama.id),
          lama.sambungan,
          rapi.alamat,
        );
        if (rapi.utama && !lama.utama) await _lepasUtama(tempat);
        await _tulis(rapi);
        await _aktivitas.catat(
          tempat,
          pelaku,
          Tindakan.printerDiubah,
          keterangan: rapi.nama,
        );
      });

  /// Kalau printer utama dihapus, printer berikutnya menggantikannya.
  Future<void> hapus(
    Tempat tempat,
    Pelaku pelaku,
    String id, {
    bool urungkan = false,
  }) => _data.transaction(() async {
    await _pastikanBoleh(tempat, pelaku);
    final printer =
        await (_data.select(_data.tabelPrinter)..where(
              (t) => t.id.equals(id) & t.perangkatId.equals(tempat.perangkatId),
            ))
            .getSingleOrNull();
    if (printer == null || (printer.dihapusPada == null) == urungkan) return;
    if (urungkan) {
      _pastikanBelumAda(
        await _semua(tempat).get(),
        printer.sambungan,
        printer.alamat,
      );
      if (printer.utama) await _lepasUtama(tempat);
    }
    // Tanda utamanya dibiarkan, supaya kembali kalau diurungkan.
    await _tulis(
      printer.copyWith(dihapusPada: Value(urungkan ? null : _data.sekarang())),
    );
    if (!urungkan && printer.utama) {
      final lain = (await _semua(tempat).get()).firstOrNull;
      if (lain != null) await _tulis(lain.copyWith(utama: true));
    }
    await _aktivitas.catat(
      tempat,
      pelaku,
      urungkan ? Tindakan.printerDitambah : Tindakan.printerDihapus,
      keterangan: printer.nama,
    );
  });

  SimpleSelectStatement<$TabelPrinterTable, Printer> _semua(Tempat tempat) =>
      _data.select(_data.tabelPrinter)
        ..where(
          (t) =>
              t.perangkatId.equals(tempat.perangkatId) & t.dihapusPada.isNull(),
        )
        ..orderBy([
          (t) => OrderingTerm.desc(t.utama),
          (t) => OrderingTerm.asc(t.dibuatPada),
        ]);

  Future<void> _lepasUtama(Tempat tempat) =>
      (_data.update(_data.tabelPrinter)..where(
            (t) =>
                t.perangkatId.equals(tempat.perangkatId) &
                t.utama.equals(true) &
                t.dihapusPada.isNull(),
          ))
          .write(
            TabelPrinterCompanion(
              utama: const Value(false),
              diubahPada: Value(_data.sekarang()),
            ),
          );

  Future<void> _tulis(Printer baru) => _data
      .update(_data.tabelPrinter)
      .replace(baru.copyWith(diubahPada: _data.sekarang()));

  static int _batasi(int nilai, (int, int) batas) =>
      nilai.clamp(batas.$1, batas.$2);

  void _pastikanBelumAda(
    Iterable<Printer> semua,
    Sambungan sambungan,
    String alamat,
  ) {
    final sama = semua
        .where((p) => p.sambungan == sambungan && p.alamat == alamat)
        .firstOrNull;
    if (sama != null) {
      throw TidakBisaDisimpan('Printer ini sudah ada, namanya ${sama.nama}.');
    }
  }

  Future<void> _pastikanBoleh(Tempat tempat, Pelaku pelaku) => pastikanIzin(
    _data,
    tempat,
    pelaku,
    (p) => p.bolehAturPrinter,
    untuk: 'mengatur printer',
  );
}

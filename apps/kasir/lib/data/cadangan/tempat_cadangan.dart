import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart' show OpenMode, sqlite3;

import '../data_kasirio.dart';
import '../simpanan/simpanan_aktivitas.dart';
import '../simpanan/umum.dart';
import '../tabel/pengaturan.dart';
import '../tabel/staf.dart';
import '../tabel/umum.dart';
import 'berkas_cadangan.dart';
import 'salinan_data.dart';

/// Cadangan yang siap disimpan atau dibagikan.
typedef CadanganJadi = ({File file, DateTime waktu});

/// Semua urusan file cadangan di folder data aplikasi.
///
/// Pekerjaan beratnya di luar jalur layar, jadi kasir tetap bisa berjualan.
class TempatCadangan {
  TempatCadangan(this.folder);

  final String folder;

  File get database => File('$folder/kasirio.db');
  Directory get _sementara => Directory('$folder/cadangan-sementara');
  Directory get _pulih => Directory('$folder/pulih');
  Directory get _otomatis => Directory('$folder/cadangan-otomatis');

  /// Ukuran data toko di penyimpanan.
  Future<int> ukuranData() async {
    var jumlah = 0;
    for (final akhiran in ['', '-wal']) {
      final file = File('${database.path}$akhiran');
      if (await file.exists()) jumlah += await file.length();
    }
    return jumlah;
  }

  /// Membuang sisa pekerjaan yang terputus. Isinya data pelanggan, jadi tidak
  /// dibiarkan tertinggal.
  Future<void> bersihkan() async {
    for (final f in [_sementara, _pulih]) {
      await _hapus(f);
    }
  }

  /// Membuat file cadangan sementara. Kosong kalau belum ada toko.
  Future<CadanganJadi?> buat({
    required String nama,
    required DateTime waktu,
    String? kataSandi,
  }) => _tulis(File('${_sementara.path}/$nama'), waktu, kataSandi);

  Future<void> buangSementara() => _hapus(_sementara);

  /// Cadangan sebelum versi baru mengubah data, satu untuk setiap versi lama.
  /// Kosong kalau tabelnya tidak akan diubah, atau tokonya belum ada.
  Future<CadanganJadi?> sebelumDiubah({
    required int versiTabel,
    required DateTime waktu,
  }) async {
    if (!await database.exists()) return null;
    final jalur = database.path;
    final versi = await Isolate.run(() {
      final db = sqlite3.open(jalur, mode: OpenMode.readWrite);
      try {
        return db.userVersion;
      } finally {
        db.close();
      }
    });
    if (versi < 1 || versi >= versiTabel) return null;
    return _tulis(
      File('${_otomatis.path}/sebelum-versi-${versi + 1}$akhiranCadangan'),
      waktu,
      null,
    );
  }

  /// Cadangan otomatis yang masih ada, yang terbaru lebih dulu.
  Future<List<({File file, DateTime waktu, int ukuran})>> otomatis() async {
    if (!await _otomatis.exists()) return const [];
    final semua = [
      await for (final f in _otomatis.list())
        if (f is File && f.path.endsWith(akhiranCadangan))
          (file: f, waktu: await f.lastModified(), ukuran: await f.length()),
    ];
    return semua..sort((a, b) => b.waktu.compareTo(a.waktu));
  }

  /// Menghapus cadangan otomatis lama. Yang terbaru tetap ada.
  Future<void> hapusOtomatisLama() async {
    for (final f in (await otomatis()).skip(1)) {
      await f.file.delete();
    }
  }

  /// Ditulis dengan nama lain dulu, supaya yang setengah jadi tidak pernah
  /// terlihat seperti cadangan.
  Future<CadanganJadi?> _tulis(
    File tujuan,
    DateTime waktu,
    String? kataSandi,
  ) async {
    await tujuan.parent.create(recursive: true);
    final salinan = File('${tujuan.path}.db');
    final belum = File('${tujuan.path}.belum');
    final sumber = database;
    try {
      final ada = await Isolate.run(() async {
        if (!salinData(sumber, salinan, waktu)) return false;
        await bungkusCadangan(salinan, belum, kataSandi: kataSandi);
        return true;
      });
      if (!ada) return null;
      return (file: await belum.rename(tujuan.path), waktu: waktu);
    } finally {
      for (final f in [salinan, belum]) {
        if (await f.exists()) await f.delete();
      }
    }
  }

  /// Tempat menaruh file yang dipilih pemilik sebelum diperiksa.
  Future<File> tempatPilihan() async {
    await _hapus(_pulih);
    await _pulih.create(recursive: true);
    return File('${_pulih.path}/dipilih$akhiranCadangan');
  }

  File get _calon => File('${_pulih.path}/calon.db');

  /// Membuka dan memeriksa [file] tanpa menyentuh data di perangkat. Melempar
  /// [CadanganDitolak] kalau tidak bisa dipakai.
  Future<IsiCadangan> periksa(
    File file, {
    required int versiTabel,
    String? kataSandi,
  }) async {
    await _pulih.create(recursive: true);
    final calon = _calon;
    try {
      return await Isolate.run(() async {
        await bukaBungkus(file, calon, kataSandi: kataSandi);
        return periksaSalinan(calon, versiTabel: versiTabel);
      });
    } on Object {
      if (await calon.exists()) await calon.delete();
      rethrow;
    }
  }

  /// Memakai cadangan yang terakhir lolos [periksa].
  ///
  /// Semuanya disiapkan di file terpisah. Data di perangkat baru diganti di
  /// langkah terakhir, dengan satu kali ganti nama, jadi tidak pernah ada
  /// keadaan setengah jadi. [tutupData] menutup database yang sedang dibuka.
  Future<void> pakai({
    required Future<void> Function() tutupData,
    DateTime Function()? jam,
    Random? acak,
  }) async {
    final calon = _calon;
    final data = DataKasirio(bukaFile(calon), jam: jam);
    try {
      await siapkanPerangkatBaru(data, acak: acak);
    } finally {
      await data.close();
    }
    await tutupData();
    await _tukar(calon);
    await _hapus(_pulih);
  }

  Future<void> _tukar(File calon) async {
    final tujuan = database;
    await Isolate.run(() {
      if (tujuan.existsSync()) {
        final db = sqlite3.open(tujuan.path, mode: OpenMode.readWrite);
        try {
          final ada =
              db.userVersion > 0 &&
              db.select('SELECT 1 FROM toko LIMIT 1').isNotEmpty;
          if (ada) {
            throw const TidakBisaDisimpan(
              'Toko sudah ada di perangkat ini. Datanya tidak diubah.',
            );
          }
        } finally {
          db.close();
        }
      }
      final catatan = File('${calon.path}-wal');
      if (catatan.existsSync() && catatan.lengthSync() > 0) {
        throw StateError('Salinan belum selesai ditulis.');
      }
      // Catatan database lama yang tertinggal akan merusak database baru.
      // Dibuang selagi yang lama masih di tempatnya dan masih kosong.
      for (final akhiran in ['-wal', '-shm', '-journal']) {
        final sisa = File('${tujuan.path}$akhiran');
        if (sisa.existsSync()) sisa.deleteSync();
      }
      calon.renameSync(tujuan.path);
    });
  }
}

/// Huruf I dan O tidak dipakai, karena mirip angka 1 dan 0.
const _hurufKode = 'BCDEFGHJKLMNPQRSTUVWXYZ';

/// Menjadikan salinan sebagai data perangkat baru di toko yang sama.
///
/// Kode perangkatnya diacak, misalnya K47, bukan nomor berikutnya. Cadangan
/// yang sama bisa dikembalikan di dua perangkat, dan nomor berikutnya akan
/// sama di keduanya, sehingga nomor notanya kembar.
Future<void> siapkanPerangkatBaru(DataKasirio data, {Random? acak}) =>
    data.transaction(() async {
      final info = susunKeterangan({
        for (final b
            in await data
                .customSelect('SELECT kunci, nilai FROM $tabelKeterangan')
                .get())
          b.read<String>('kunci'): b.read<String>('nilai'),
      });
      await data.customStatement('DROP TABLE $tabelKeterangan');
      await _pastikanLengkap(data);

      final angka = acak ?? Random.secure();
      final terpakai = {
        for (final p in await data.select(data.tabelPerangkat).get()) p.kode,
      };
      String kode;
      do {
        kode =
            '${_hurufKode[angka.nextInt(_hurufKode.length)]}'
            '${10 + angka.nextInt(90)}';
      } while (terpakai.contains(kode));

      final waktu = data.sekarang();
      final baru = Tempat(
        usahaId: info.usahaId,
        tokoId: info.tokoId,
        perangkatId: idBaru(),
      );
      await data
          .into(data.tabelPerangkat)
          .insert(
            TabelPerangkatCompanion.insert(
              id: baru.perangkatId,
              usahaId: baru.usahaId,
              tokoId: baru.tokoId,
              kode: kode,
              nama: 'Perangkat $kode',
              dibuatPada: waktu,
              diubahPada: waktu,
            ),
          );
      // Pengaturan perangkat lama ikut dipakai. Printernya tidak, karena harus
      // dipasangkan lagi di perangkat ini.
      final setelan =
          await (data.select(data.tabelPengaturan)..where(
                (t) =>
                    t.lingkup.equalsValue(Lingkup.perangkat) &
                    t.pemilikId.equals(info.perangkatId),
              ))
              .get();
      for (final s in setelan) {
        await data
            .into(data.tabelPengaturan)
            .insert(
              s.copyWith(
                id: idBaru(),
                pemilikId: baru.perangkatId,
                dibuatPada: waktu,
                diubahPada: waktu,
              ),
            );
      }

      final pemilik =
          await (data.select(data.tabelStaf)
                ..where(
                  (t) =>
                      t.usahaId.equals(baru.usahaId) &
                      t.peran.equalsValue(Peran.pemilik) &
                      t.dihapusPada.isNull(),
                )
                ..limit(1))
              .getSingleOrNull();
      if (pemilik == null) throw const CadanganRusak();
      // Kalau pemilik punya PIN, perangkat ini mulai dalam keadaan terkunci.
      await data
          .into(data.tabelPerangkatIni)
          .insert(
            TabelPerangkatIniCompanion.insert(
              id: const Value(1),
              perangkatId: baru.perangkatId,
              stafId: Value(pemilik.pinHash == null ? pemilik.id : null),
            ),
          );
      await SimpananAktivitas(data).catat(
        baru,
        Pelaku(pemilik.id),
        Tindakan.cadanganDikembalikan,
        keterangan: kode,
      );
    });

/// Bagian database harus persis seperti yang dibuat aplikasi: tidak kurang, dan
/// tidak ada penjaga titipan.
Future<void> _pastikanLengkap(DataKasirio data) async {
  final ada = {
    for (final b
        in await data
            .customSelect(
              'SELECT name FROM sqlite_schema '
              "WHERE name NOT LIKE 'sqlite\\_%' ESCAPE '\\'",
            )
            .get())
      b.read<String>('name'),
  };
  final seharusnya = {for (final e in data.allSchemaEntities) e.entityName};
  if (ada.length != seharusnya.length || !ada.containsAll(seharusnya)) {
    throw const CadanganRusak();
  }
}

Future<void> _hapus(Directory folder) async {
  if (await folder.exists()) await folder.delete(recursive: true);
}

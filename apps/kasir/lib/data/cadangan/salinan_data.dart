import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

import 'berkas_cadangan.dart';

/// Hanya berlaku di perangkat asalnya: penunjuk perangkat, hitungan salah PIN,
/// dan keranjang yang sedang diisi. Anaknya ditulis lebih dulu.
const tabelTidakIkut = [
  'keranjang_baris',
  'keranjang_biaya',
  'keranjang',
  'percobaan_pin',
  'perangkat_ini',
];

/// Keterangan tentang cadangannya sendiri. Dibuang saat dikembalikan.
const tabelKeterangan = 'cadangan_info';

/// Isi cadangan yang diperlihatkan sebelum dipakai.
class IsiCadangan {
  const IsiCadangan({
    required this.toko,
    required this.waktu,
    required this.barang,
    required this.pelanggan,
    required this.nota,
  });

  final String toko;

  /// Saat datanya disalin.
  final DateTime waktu;
  final int barang;
  final int pelanggan;
  final int nota;
}

/// Menyalin database yang mungkin sedang dipakai ke file baru. Hasilnya utuh:
/// semua yang tersimpan saat penyalinan dimulai, tanpa yang setengah jalan.
///
/// Mengembalikan `false` kalau belum ada toko. [tujuan] tidak dibuat.
bool salinData(File sumber, File tujuan, DateTime waktu) {
  if (!sumber.existsSync()) return false;
  final asal = sqlite3.open(sumber.path, mode: OpenMode.readWrite);
  final Row tempat;
  try {
    asal.execute('PRAGMA busy_timeout = 5000');
    if (!_punyaTabel(asal, 'perangkat_ini')) return false;
    final baris = asal.select(
      'SELECT p.id, p.toko_id, p.usaha_id FROM perangkat_ini i '
      'JOIN perangkat p ON p.id = i.perangkat_id',
    );
    if (baris.isEmpty) return false;
    tempat = baris.single;
    if (tujuan.existsSync()) tujuan.deleteSync();
    asal.execute('VACUUM INTO ?', [tujuan.path]);
  } finally {
    asal.close();
  }

  final salinan = sqlite3.open(tujuan.path, mode: OpenMode.readWrite);
  try {
    salinan
      ..execute('PRAGMA foreign_keys = OFF')
      ..execute('PRAGMA secure_delete = ON')
      ..execute('BEGIN');
    for (final tabel in tabelTidakIkut) {
      if (_punyaTabel(salinan, tabel)) salinan.execute('DELETE FROM $tabel');
    }
    salinan
      ..execute(
        'CREATE TABLE $tabelKeterangan '
        '(kunci TEXT NOT NULL PRIMARY KEY, nilai TEXT NOT NULL) STRICT',
      )
      ..execute(
        'INSERT INTO $tabelKeterangan VALUES '
        "('waktu', ?), ('perangkat_id', ?), ('toko_id', ?), ('usaha_id', ?)",
        [
          '${waktu.millisecondsSinceEpoch}',
          tempat['id'],
          tempat['toko_id'],
          tempat['usaha_id'],
        ],
      )
      ..execute('COMMIT');
  } finally {
    salinan.close();
  }
  return true;
}

/// Memeriksa salinan yang sudah dibuka dari bungkusnya. Melempar
/// [CadanganDitolak] kalau tidak bisa dipakai aplikasi dengan [versiTabel].
IsiCadangan periksaSalinan(File file, {required int versiTabel}) {
  Database? db;
  try {
    db = sqlite3.open(file.path, mode: OpenMode.readOnly)
      // Isi file dari luar tidak boleh menjalankan apa pun.
      ..execute('PRAGMA trusted_schema = OFF');
    final versi = db.userVersion;
    if (versi > versiTabel) throw const CadanganLebihBaru();
    if (versi < 1 || !_punyaTabel(db, tabelKeterangan)) {
      throw const BukanCadangan();
    }
    if (db.select('PRAGMA integrity_check').first.values.single != 'ok' ||
        db.select('PRAGMA foreign_key_check').isNotEmpty) {
      throw const CadanganRusak();
    }
    final info = bacaKeterangan(db);
    final toko = db.select('SELECT nama FROM toko WHERE id = ?', [info.tokoId]);
    if (toko.isEmpty) throw const CadanganRusak();

    int hitung(String tabel, String saring) => _punyaTabel(db!, tabel)
        ? db
                  .select('SELECT count(*) FROM $tabel WHERE $saring')
                  .single
                  .values[0]!
              as int
        : 0;
    return IsiCadangan(
      toko: toko.single['nama'] as String,
      waktu: info.waktu,
      barang: hitung('barang', 'dihapus_pada IS NULL'),
      pelanggan: hitung('pelanggan', 'dihapus_pada IS NULL'),
      nota: hitung('nota', "jenis = 'jual'"),
    );
  } on SqliteException {
    throw const CadanganRusak();
  } finally {
    db?.close();
  }
}

typedef Keterangan = ({
  DateTime waktu,
  String perangkatId,
  String tokoId,
  String usahaId,
});

Keterangan bacaKeterangan(Database db) => susunKeterangan({
  for (final b in db.select('SELECT kunci, nilai FROM $tabelKeterangan'))
    b['kunci'] as String: b['nilai'] as String,
});

Keterangan susunKeterangan(Map<String, String> isi) {
  final waktu = int.tryParse(isi['waktu'] ?? '');
  if ((waktu, isi['perangkat_id'], isi['toko_id'], isi['usaha_id'])
      case (
        final int waktu,
        final String perangkatId,
        final String tokoId,
        final String usahaId,
      )
      when waktu.abs() < 8640000000000000) {
    return (
      waktu: DateTime.fromMillisecondsSinceEpoch(waktu, isUtc: true),
      perangkatId: perangkatId,
      tokoId: tokoId,
      usahaId: usahaId,
    );
  }
  throw const CadanganRusak();
}

bool _punyaTabel(Database db, String nama) => db.select(
  "SELECT 1 FROM sqlite_schema WHERE type = 'table' AND name = ?",
  [nama],
).isNotEmpty;

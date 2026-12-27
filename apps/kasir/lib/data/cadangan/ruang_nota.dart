import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
// Kesalahan dari jalur latar hanya bisa dikenali lewat jenis ini.
// ignore: experimental_member_use
import 'package:drift/remote.dart' show DriftRemoteException;

import '../simpanan/umum.dart';

const satuMb = 1024 * 1024;

/// Di bawah ini pengingat mulai muncul.
const batasRuangSedikit = 300 * satuMb;

/// Di bawah ini penyimpanan hampir habis.
const batasRuangGenting = 50 * satuMb;

/// Penyimpanan perangkat penuh, dan ruang khusus nota juga sudah habis.
class PenyimpananPenuh extends TidakBisaDisimpan {
  const PenyimpananPenuh()
    : super(
        'Penyimpanan perangkat habis. Hapus beberapa foto atau video, lalu '
        'coba lagi.',
      );
}

/// Ruang yang disisihkan supaya nota tetap bisa disimpan saat perangkat penuh.
///
/// Bentuknya satu file berisi nol. Kalau database gagal menulis karena penuh,
/// file ini dipendekkan sepotong demi sepotong, lalu simpanannya diulang.
/// Dilepas saat benar-benar dibutuhkan, bukan lebih awal, supaya tidak
/// dihabiskan aplikasi lain.
class RuangNota {
  RuangNota(
    String folder, {
    this.ukuran = ukuranBawaan,
    this.potongan = 4 * satuMb,
  }) : _file = File('$folder/ruang-nota.bin');

  /// Cukup untuk sekitar 5.000 nota. Hasil ukurnya ada di docs/ARSITEKTUR.md.
  static const ukuranBawaan = 40 * satuMb;

  final File _file;
  final int ukuran;

  /// Yang dilepas setiap kali.
  final int potongan;

  Future<int> tersisih() async =>
      await _file.exists() ? await _file.length() : 0;

  /// Menyisihkan ruang, atau mengisinya lagi setelah terpakai. Tidak dilakukan
  /// kalau akibatnya perangkat menjadi genting. Gagal di sini tidak
  /// menghalangi apa pun.
  Future<void> sisihkan(int bebas) async {
    try {
      final ada = await tersisih();
      final kurang = ukuran - ada;
      if (kurang <= 0 || bebas - kurang < batasRuangGenting) return;
      final tulis = await _file.open(mode: FileMode.append);
      try {
        final nol = Uint8List(256 * 1024);
        for (var sisa = kurang; sisa > 0; sisa -= nol.length) {
          await tulis.writeFrom(nol, 0, sisa < nol.length ? sisa : nol.length);
        }
        await tulis.flush();
      } finally {
        await tulis.close();
      }
    } on FileSystemException {
      // Dicoba lagi saat ruang diperiksa berikutnya.
    }
  }

  /// Melepas sepotong. `false` kalau sudah tidak ada yang bisa dilepas.
  Future<bool> bebaskan() async {
    try {
      final ada = await tersisih();
      if (ada == 0) return false;
      final tulis = await _file.open(mode: FileMode.append);
      try {
        await tulis.truncate(ada > potongan ? ada - potongan : 0);
        await tulis.flush();
      } finally {
        await tulis.close();
      }
      return true;
    } on FileSystemException {
      return false;
    }
  }
}

/// Gagal menulis karena penyimpanannya penuh.
bool karenaPenuh(Object? salah) => switch (salah) {
  DriftRemoteException(:final remoteCause) => karenaPenuh(remoteCause),
  // SQLite kadang sudah membatalkan transaksinya sendiri saat penuh.
  CouldNotRollBackException(:final cause) => karenaPenuh(cause),
  DriftWrappedException(:final cause) => karenaPenuh(cause),
  // Yang kedua: catatan bersama WAL tidak bisa dibesarkan.
  SqliteException(:final resultCode, :final extendedResultCode) =>
    resultCode == 13 || extendedResultCode == 4874,
  // 28 di Android, 39 dan 112 di Windows.
  FileSystemException(:final osError) => const {
    28,
    39,
    112,
  }.contains(osError?.errorCode),
  _ => false,
};

/// Mengulang [tindakan] selama gagal karena penuh dan [bebaskan] masih bisa
/// melepas ruang.
Future<T> ulangSaatPenuh<T>(
  Future<T> Function() tindakan,
  Future<bool> Function() bebaskan,
) async {
  while (true) {
    try {
      return await tindakan();
    } on Exception catch (salah) {
      if (!karenaPenuh(salah)) rethrow;
      if (!await bebaskan()) throw const PenyimpananPenuh();
    }
  }
}

/// Untuk simpanan di luar transaksi. Transaksi diulang seutuhnya oleh
/// `DataKasirio.transaction`.
class PenjagaRuang extends QueryInterceptor {
  PenjagaRuang(this._bebaskan);

  final Future<bool> Function() _bebaskan;

  Future<T> _jaga<T>(QueryExecutor e, Future<T> Function() tindakan) =>
      e is TransactionExecutor
      ? tindakan()
      : ulangSaatPenuh(tindakan, _bebaskan);

  @override
  Future<int> runInsert(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _jaga(executor, () => super.runInsert(executor, statement, args));

  @override
  Future<int> runUpdate(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _jaga(executor, () => super.runUpdate(executor, statement, args));

  @override
  Future<int> runDelete(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _jaga(executor, () => super.runDelete(executor, statement, args));

  @override
  Future<void> runCustom(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) => _jaga(executor, () => super.runCustom(executor, statement, args));

  @override
  Future<void> runBatched(
    QueryExecutor executor,
    BatchedStatements statements,
  ) => _jaga(executor, () => super.runBatched(executor, statements));
}

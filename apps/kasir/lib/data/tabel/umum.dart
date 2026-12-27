import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// ID dibuat di perangkat, supaya bisa dibuat tanpa internet.
String idBaru() => const Uuid().v7();

/// Waktu disimpan sebagai milidetik UTC.
class PengubahWaktu extends TypeConverter<DateTime, int> {
  const PengubahWaktu();

  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMillisecondsSinceEpoch(fromDb, isUtc: true);

  @override
  int toSql(DateTime value) => value.millisecondsSinceEpoch;
}

/// Pilihan yang disimpan sebagai kode, bukan urutannya. Kode tidak boleh
/// diganti setelah aplikasi dibagikan.
abstract interface class Berkode {
  String get kode;
}

/// Kode yang belum dikenal, misalnya dari perangkat berversi lebih baru,
/// dibaca sebagai [cadangan].
class PengubahKode<T extends Berkode> extends TypeConverter<T, String> {
  const PengubahKode(this.semua, {required this.cadangan});

  final List<T> semua;
  final T cadangan;

  @override
  T fromSql(String fromDb) =>
      semua.where((v) => v.kode == fromDb).firstOrNull ?? cadangan;

  @override
  String toSql(T value) => value.kode;
}

/// Kolom semua tabel yang isinya bisa diubah.
///
/// Data dihapus dengan mengisi [dihapusPada], tidak dibuang.
mixin KolomUmum on Table {
  late final id = text()();
  late final dibuatPada = integer().map(const PengubahWaktu())();
  late final diubahPada = integer().map(const PengubahWaktu())();
  late final dihapusPada = integer().map(const PengubahWaktu()).nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  bool get isStrict => true;
}

/// Kolom tabel yang hanya boleh ditambah. Larangan mengubah dan menghapusnya
/// ada di `aturan.drift`.
mixin KolomCatatan on Table {
  late final id = text()();
  late final dibuatPada = integer().map(const PengubahWaktu())();

  @override
  Set<Column> get primaryKey => {id};

  @override
  bool get isStrict => true;
}

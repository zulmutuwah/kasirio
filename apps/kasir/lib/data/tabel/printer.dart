import 'package:drift/drift.dart';

import 'barang.dart';
import 'nota.dart';
import 'staf.dart';
import 'umum.dart';
import 'usaha.dart';

enum Sambungan implements Berkode {
  bluetooth('bluetooth', 'Bluetooth'),
  usb('usb', 'USB'),
  jaringan('jaringan', 'Jaringan');

  const Sambungan(this.kode, this.nama);

  @override
  final String kode;
  final String nama;
}

/// Printer yang disambungkan ke satu perangkat.
@DataClassName('Printer')
@TableIndex(name: 'printer_perangkat', columns: {#perangkatId})
@TableIndex.sql(
  'CREATE UNIQUE INDEX printer_utama ON printer (perangkat_id) '
  'WHERE utama = 1 AND dihapus_pada IS NULL',
)
class TabelPrinter extends Table with KolomUmum, KolomToko {
  @override
  String get tableName => 'printer';

  late final perangkatId = text().references(TabelPerangkat, #id)();
  late final nama = text()();
  late final sambungan = text().map(
    const PengubahKode(Sambungan.values, cadangan: Sambungan.jaringan),
  )();

  /// Alamat Bluetooth, USB, atau IP, sesuai [sambungan].
  late final alamat = text()();
  late final lebarKertas = integer().withDefault(const Constant(58))();
  late final hurufPerBaris = integer().withDefault(const Constant(32))();
  late final barisKosong = integer().withDefault(const Constant(2))();
  late final lembar = integer().withDefault(const Constant(1))();
  late final utama = boolean().withDefault(const Constant(false))();
  late final cetakOtomatis = boolean().withDefault(const Constant(false))();
  late final strukPembeli = boolean().withDefault(const Constant(true))();
  late final strukDapur = boolean().withDefault(const Constant(false))();

  @override
  List<String> get customConstraints => const [
    'CHECK (lebar_kertas > 0 AND huruf_per_baris > 0)',
    'CHECK (baris_kosong >= 0 AND lembar >= 1)',
  ];
}

/// Kategori yang dicetak di struk dapur. Tanpa baris berarti semua kategori.
@DataClassName('PrinterKategori')
class TabelPrinterKategori extends Table with KolomToko {
  @override
  String get tableName => 'printer_kategori';

  late final printerId = text().references(TabelPrinter, #id)();
  late final kategoriId = text().references(TabelKategori, #id)();

  @override
  Set<Column> get primaryKey => {printerId, kategoriId};

  @override
  bool get isStrict => true;
}

enum HasilCetak implements Berkode {
  /// Sampai ke printer. Struk berikutnya diberi tulisan CETAK ULANG.
  terkirim('terkirim'),
  gagal('gagal'),

  /// Dikeluarkan kasir dari daftar Struk Belum Tercetak.
  dilewati('dilewati');

  const HasilCetak(this.kode);

  @override
  final String kode;
}

enum SebabGagalCetak implements Berkode {
  tidakTersambung('tidak_tersambung'),
  kertasHabis('kertas_habis'),
  bluetoothMati('bluetooth_mati'),

  /// Perangkatnya belum mengizinkan aplikasi memakai printer itu.
  izinDitolak('izin_ditolak'),
  lain('lain');

  const SebabGagalCetak(this.kode);

  @override
  final String kode;
}

/// Setiap percobaan mencetak struk. Hanya ditambah.
@DataClassName('CetakStruk')
@TableIndex(name: 'cetak_struk_nota', columns: {#notaId, #dibuatPada})
class TabelCetakStruk extends Table with KolomCatatan, KolomToko {
  @override
  String get tableName => 'cetak_struk';

  late final perangkatId = text().references(TabelPerangkat, #id)();
  late final stafId = text().references(TabelStaf, #id)();
  late final notaId = text().references(TabelNota, #id)();
  late final printerId = text().nullable().references(TabelPrinter, #id)();
  late final hasil = text().map(
    const PengubahKode(HasilCetak.values, cadangan: HasilCetak.gagal),
  )();
  late final sebab = text()
      .map(
        const PengubahKode(
          SebabGagalCetak.values,
          cadangan: SebabGagalCetak.lain,
        ),
      )
      .nullable()();
  late final lembar = integer().withDefault(const Constant(1))();

  @override
  List<String> get customConstraints => const [
    "CHECK ((hasil = 'gagal') = (sebab IS NOT NULL))",
    'CHECK (lembar >= 1)',
  ];
}

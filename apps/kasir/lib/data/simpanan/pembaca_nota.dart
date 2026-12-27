import 'package:drift/drift.dart';
import 'package:inti_dart/inti_dart.dart';

import '../data_kasirio.dart';
import '../tabel/nota.dart';
import '../tabel/pembayaran.dart';
import 'simpanan_kasbon.dart';
import 'umum.dart';

/// Satu baris nota beserta modal tiap lapisannya, urut menurut keluarnya.
class BarisNota {
  const BarisNota(this.baris, this.modal);

  final NotaBaris baris;
  final List<NotaModal> modal;

  /// Untuk `hitungRetur` dan `untungNota`. Pada nota batal dan retur angkanya
  /// minus, jadi hanya untuk nota jual.
  BarisTerjual get terjual => BarisTerjual(
    // Satuan terkecil, sama seperti modalnya.
    jumlah: Jumlah(baris.jumlah * baris.isi),
    subtotal: baris.subtotal,
    modal: baris.modal == null
        ? null
        : [
            for (final m in modal)
              BagianModal(
                lapisanId: m.lapisanId,
                jumlah: Jumlah(m.jumlah),
                nilai: m.nilai,
              ),
          ],
  );
}

/// Satu nota lengkap. Dipakai struk, batal, retur, dan laporan.
class NotaLengkap {
  const NotaLengkap({
    required this.nota,
    required this.baris,
    required this.bayar,
    required this.biaya,
    required this.kasir,
    this.penyetuju,
    this.pelanggan,
    this.jatuhTempo,
    this.nomorAsal,
  });

  final Nota nota;
  final List<BarisNota> baris;
  final List<NotaBayar> bayar;
  final List<NotaBiaya> biaya;

  /// Nama kasirnya.
  final String kasir;

  /// Nama pemilik yang menyetujui dengan PIN.
  final String? penyetuju;

  /// Data pelanggan yang sekarang. Nama saat nota dibuat ada di
  /// `nota.namaPelanggan`.
  final Pelanggan? pelanggan;

  /// Jatuh tempo kasbonnya. Tanggal saja.
  final DateTime? jatuhTempo;

  /// Nomor nota yang dibatalkan atau diretur. Pada nota jual hasil tukar
  /// barang, nomor nota returnya.
  final String? nomorAsal;

  TotalNota get total => TotalNota(
    subtotal: nota.subtotal,
    diskon: nota.diskon,
    layanan: nota.layanan,
    pajak: nota.pajak,
    biayaLain: nota.biayaLain,
    pembulatan: nota.pembulatan,
  );

  /// Uang tunai yang diserahkan dikurangi yang dipakai membayar.
  int get kembalian => bayar.fold(
    0,
    (a, b) => a + (b.diterima == null ? 0 : b.diterima! - b.jumlah),
  );

  /// Bagian yang dikasbonkan saat nota dibuat, bukan sisanya sekarang.
  int get kasbon => bayar
      .where((b) => b.jenis == JenisBayar.kasbon)
      .fold(0, (a, b) => a + b.jumlah);
}

enum StatusNota {
  selesai('Selesai'),
  direturSebagian('Diretur sebagian'),
  diretur('Diretur semua'),
  dibatalkan('Dibatalkan');

  const StatusNota(this.nama);

  final String nama;
}

/// Batal, retur, dan sisa satu nota. Notanya sendiri tidak pernah berubah.
class KeadaanNota {
  const KeadaanNota({
    required this.sudahKembali,
    required this.terjual,
    this.batal,
    this.retur = const [],
    this.uangSudahKembali = const {},
    this.sisaKasbon = 0,
    this.asal,
    this.tukar,
  });

  final Nota? batal;

  /// Dari yang paling lama.
  final List<Nota> retur;

  /// Per baris nota, per seribu, dalam satuan barisnya.
  final List<int> sudahKembali;
  final List<int> terjual;

  /// Per ID cara bayar.
  final Map<String, int> uangSudahKembali;

  /// Kasbon nota ini yang belum lunas.
  final int sisaKasbon;

  /// Nota yang dibatalkan atau diretur nota ini, atau retur yang dilanjutkannya.
  final Nota? asal;

  /// Pada nota retur, nota jual yang melanjutkannya.
  final Nota? tukar;

  List<int> get sisa => [
    for (final (i, t) in terjual.indexed) t - sudahKembali[i],
  ];

  StatusNota get status => switch (null) {
    _ when batal != null => StatusNota.dibatalkan,
    _ when retur.isEmpty => StatusNota.selesai,
    _ when sisa.any((s) => s > 0) => StatusNota.direturSebagian,
    _ => StatusNota.diretur,
  };

  bool get bisaDibatalkan => status == StatusNota.selesai;
  bool get bisaDiretur =>
      status == StatusNota.selesai || status == StatusNota.direturSebagian;
}

class PembacaNota {
  PembacaNota(this._data) : _kasbon = SimpananKasbon(_data);

  final DataKasirio _data;
  final SimpananKasbon _kasbon;

  /// Kosong kalau notanya tidak ada di toko itu.
  Future<NotaLengkap?> ambil(
    Tempat tempat,
    String id,
  ) => _data.transaction(() async {
    final d = _data;
    final nota =
        await (d.select(d.tabelNota)
              ..where((t) => t.id.equals(id) & t.tokoId.equals(tempat.tokoId)))
            .getSingleOrNull();
    if (nota == null) return null;

    final baris =
        await (d.select(d.tabelNotaBaris)
              ..where((t) => t.notaId.equals(id))
              ..orderBy([(t) => OrderingTerm.asc(t.urutan)]))
            .get();
    final modal =
        await (d.select(d.tabelNotaModal)
              ..where((t) => t.notaBarisId.isIn([for (final b in baris) b.id]))
              ..orderBy([(t) => OrderingTerm.asc(t.urutan)]))
            .get();
    final orang = {
      for (final s in await (d.select(
        d.tabelStaf,
      )..where((t) => t.id.isIn([nota.stafId, ?nota.disetujuiOleh]))).get())
        s.id: s.nama,
    };
    final kasbon =
        await (d.select(d.tabelKasbonCatatan)
              ..where((t) => t.notaId.equals(id) & t.notaReturId.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.rowId)])
              ..limit(1))
            .getSingleOrNull();
    return NotaLengkap(
      nota: nota,
      baris: [
        for (final b in baris)
          BarisNota(b, [
            for (final m in modal)
              if (m.notaBarisId == b.id) m,
          ]),
      ],
      bayar:
          await (d.select(d.tabelNotaBayar)
                ..where((t) => t.notaId.equals(id))
                ..orderBy([(t) => OrderingTerm.asc(t.urutan)]))
              .get(),
      biaya:
          await (d.select(d.tabelNotaBiaya)
                ..where((t) => t.notaId.equals(id))
                ..orderBy([(t) => OrderingTerm.asc(t.urutan)]))
              .get(),
      kasir: orang[nota.stafId]!,
      penyetuju: orang[nota.disetujuiOleh],
      pelanggan: nota.pelangganId == null
          ? null
          : await (d.select(
              d.tabelPelanggan,
            )..where((t) => t.id.equals(nota.pelangganId!))).getSingle(),
      jatuhTempo: kasbon?.jatuhTempo == null
          ? null
          : DateTime.parse(kasbon!.jatuhTempo!),
      nomorAsal: nota.notaAsalId == null
          ? null
          : (await (d.select(
              d.tabelNota,
            )..where((t) => t.id.equals(nota.notaAsalId!))).getSingle()).nomor,
    );
  });

  /// Yang sudah terjadi pada nota itu sampai sekarang.
  Future<KeadaanNota> keadaan(Tempat tempat, NotaLengkap n) =>
      _data.transaction(() async {
        final d = _data;
        Future<List<Nota>> cari(
          Expression<bool> Function($TabelNotaTable t) s,
        ) =>
            (d.select(d.tabelNota)
                  ..where((t) => t.tokoId.equals(tempat.tokoId) & s(t))
                  ..orderBy([(t) => OrderingTerm.asc(t.rowId)]))
                .get();
        final turunan = await cari((t) => t.notaAsalId.equals(n.nota.id));
        final kembali = [
          for (final t in turunan)
            if (t.jenis != JenisNota.jual) t,
        ];
        final asalId = n.nota.notaAsalId;

        final idKembali = [for (final k in kembali) k.id];
        final baris = await (d.select(
          d.tabelNotaBaris,
        )..where((t) => t.notaId.isIn(idKembali))).get();
        final bayar =
            await (d.select(d.tabelNotaBayar)..where(
                  (t) => t.notaId.isIn(idKembali) & t.caraBayarId.isNotNull(),
                ))
                .get();
        final perCara = <String, int>{};
        for (final b in bayar) {
          perCara.update(
            b.caraBayarId!,
            (a) => a - b.jumlah,
            ifAbsent: () => -b.jumlah,
          );
        }
        return KeadaanNota(
          batal: kembali.where((t) => t.jenis == JenisNota.batal).firstOrNull,
          retur: [
            for (final t in kembali)
              if (t.jenis == JenisNota.retur) t,
          ],
          sudahKembali: [
            for (final b in n.baris)
              baris
                  .where((k) => k.barisAsalId == b.baris.id)
                  .fold(0, (a, k) => a - k.jumlah),
          ],
          terjual: [for (final b in n.baris) b.baris.jumlah],
          uangSudahKembali: perCara,
          sisaKasbon: await _kasbon.sisaNota(tempat, n.nota.id),
          asal: asalId == null
              ? null
              : (await cari((t) => t.id.equals(asalId))).firstOrNull,
          tukar: turunan.where((t) => t.jenis == JenisNota.jual).firstOrNull,
        );
      });

  /// Seperti [keadaan], dan dibaca lagi setiap ada nota atau kasbon baru.
  Stream<KeadaanNota?> pantauKeadaan(Tempat tempat, String notaId) => _data
      .setiapBerubah({_data.tabelNota, _data.tabelKasbonCatatan}, () async {
        final nota = await ambil(tempat, notaId);
        return nota == null ? null : keadaan(tempat, nota);
      });
}

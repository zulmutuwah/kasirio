import 'package:drift/drift.dart';
import 'package:inti_dart/inti_dart.dart';

import '../data_kasirio.dart';
import '../tabel/pembayaran.dart';
import 'umum.dart';

/// Satu baris nota beserta modal tiap lapisannya, urut menurut keluarnya.
class BarisNota {
  const BarisNota(this.baris, this.modal);

  final NotaBaris baris;
  final List<NotaModal> modal;

  /// Untuk `hitungRetur` dan `untungNota`. Pada nota batal dan retur angkanya
  /// minus, jadi hanya untuk nota jual.
  BarisTerjual get terjual => BarisTerjual(
    jumlah: Jumlah(baris.jumlah),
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

class PembacaNota {
  PembacaNota(this._data);

  final DataKasirio _data;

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
    );
  });
}

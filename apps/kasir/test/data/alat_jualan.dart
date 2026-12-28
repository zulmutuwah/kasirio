import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/tabel/nota.dart';
import 'package:kasir/data/tabel/pembayaran.dart';
import 'package:kasir/data/tabel/stok.dart';
import 'package:kasir/data/tabel/umum.dart';

import 'alat_data.dart';

/// Satu baris nota karangan: 1 barang seharga 10.000, modalnya 6.000.
class BarisUji {
  const BarisUji({
    this.barangId,
    this.jumlah = 1000,
    this.isi = 1,
    this.subtotal = 10000,
    this.modal = const [(1000, 6000)],
  });

  final String? barangId;
  final int jumlah;
  final int isi;
  final int subtotal;

  /// Jumlah dan nilai tiap lapisan yang dipakai.
  final List<(int, int)> modal;
}

/// Menulis langsung ke tabel, supaya yang diuji adalah aturan tabelnya.
extension JualanUji on TokoUji {
  Future<String> barang(
    String nama, {
    String? kode,
    String? kategoriId,
    int hargaJual = 10000,
  }) async {
    final id = idBaru();
    final waktu = data.sekarang();
    await data
        .into(data.tabelBarang)
        .insert(
          TabelBarangCompanion.insert(
            id: id,
            usahaId: tempat.usahaId,
            kategoriId: Value(kategoriId),
            nama: nama,
            kode: kode ?? 'B-${id.substring(24)}',
            satuan: 'Pcs',
            hargaJual: hargaJual,
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
        );
    return id;
  }

  Future<String> stok(
    String barangId,
    int jumlah, [
    AlasanStok alasan = AlasanStok.stokAwal,
  ]) async {
    final id = idBaru();
    await data
        .into(data.tabelStokRiwayat)
        .insert(
          TabelStokRiwayatCompanion.insert(
            id: id,
            usahaId: tempat.usahaId,
            tokoId: tempat.tokoId,
            perangkatId: tempat.perangkatId,
            stafId: pemilik.stafId,
            barangId: barangId,
            jumlah: jumlah,
            satuan: 'Pcs',
            alasan: alasan,
            dibuatPada: data.sekarang(),
          ),
        );
    return id;
  }

  Future<CaraBayar> caraBayar(JenisBayar jenis) => (data.select(
    data.tabelCaraBayar,
  )..where((t) => t.jenis.equalsValue(jenis))).getSingle();

  /// Rincian dulu, lalu notanya, dalam satu transaksi.
  Future<String> nota({
    JenisNota jenis = JenisNota.jual,
    String? asal,
    List<BarisUji> baris = const [],
    int biaya = 0,
    int? subtotal,
    int? biayaLain,
    List<(JenisBayar, int)>? bayar,
    int mdr = 0,
    String? id,
  }) => data.transaction(() async {
    final notaId = id ?? idBaru();
    final waktu = data.sekarang();
    var jumlahBaris = 0;
    for (final (i, b) in baris.indexed) {
      final barisId = idBaru();
      jumlahBaris += b.subtotal;
      await data
          .into(data.tabelNotaBaris)
          .insert(
            TabelNotaBarisCompanion.insert(
              id: barisId,
              usahaId: tempat.usahaId,
              tokoId: tempat.tokoId,
              notaId: notaId,
              urutan: i,
              barangId: Value(b.barangId),
              nama: 'Barang uji',
              isi: Value(b.isi),
              stokDihitung: b.barangId != null,
              jumlah: b.jumlah,
              harga: 10000,
              subtotal: b.subtotal,
              dibuatPada: waktu,
            ),
          );
      if (b.barangId == null) continue;
      for (final (j, (jumlah, nilai)) in b.modal.indexed) {
        await modal(barisId, j, jumlah, nilai);
      }
    }
    if (biaya != 0) await rincianBiaya(notaId, biaya);
    final sub = subtotal ?? jumlahBaris;
    final lain = biayaLain ?? biaya;
    final total = sub + lain;
    final semuaBayar = bayar ?? [if (total != 0) (JenisBayar.tunai, total)];
    for (final (i, (cara, jumlah)) in semuaBayar.indexed) {
      await rincianBayar(notaId, i, cara, jumlah);
    }
    await data
        .into(data.tabelNota)
        .insert(
          TabelNotaCompanion.insert(
            id: notaId,
            usahaId: tempat.usahaId,
            tokoId: tempat.tokoId,
            perangkatId: tempat.perangkatId,
            stafId: pemilik.stafId,
            nomor: 'TRX-$notaId',
            nomorUrut: 1,
            jenis: jenis,
            notaAsalId: Value(asal),
            alasan: Value(asal == null ? null : AlasanRetur.salahInput),
            waktu: waktu,
            subtotal: sub,
            biayaLain: Value(lain),
            total: total,
            untung: 0,
            mdr: Value(mdr),
            dibuatPada: waktu,
          ),
        );
    return notaId;
  });

  Future<void> modal(String barisId, int urutan, int jumlah, int nilai) => data
      .into(data.tabelNotaModal)
      .insert(
        TabelNotaModalCompanion.insert(
          id: idBaru(),
          usahaId: tempat.usahaId,
          tokoId: tempat.tokoId,
          notaBarisId: barisId,
          urutan: urutan,
          jumlah: jumlah,
          hargaBeli: 6000,
          nilai: nilai,
          dibuatPada: data.sekarang(),
        ),
      );

  Future<void> rincianBiaya(String notaId, int jumlah, [int urutan = 0]) => data
      .into(data.tabelNotaBiaya)
      .insert(
        TabelNotaBiayaCompanion.insert(
          id: idBaru(),
          usahaId: tempat.usahaId,
          tokoId: tempat.tokoId,
          notaId: notaId,
          urutan: urutan,
          nama: 'Bungkus',
          jumlah: jumlah,
          dibuatPada: data.sekarang(),
        ),
      );

  Future<void> rincianBayar(
    String notaId,
    int urutan,
    JenisBayar jenis,
    int jumlah,
  ) async => data
      .into(data.tabelNotaBayar)
      .insert(
        TabelNotaBayarCompanion.insert(
          id: idBaru(),
          usahaId: tempat.usahaId,
          tokoId: tempat.tokoId,
          notaId: notaId,
          urutan: urutan,
          jenis: jenis,
          caraBayarId: Value(
            jenis == JenisBayar.kasbon ? null : (await caraBayar(jenis)).id,
          ),
          nama: jenis.nama,
          jumlah: jumlah,
          dibuatPada: data.sekarang(),
        ),
      );
}

Matcher ditolakTabel(String pesan) =>
    throwsA(predicate((e) => '$e'.contains(pesan), 'berisi "$pesan"'));

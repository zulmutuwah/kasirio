import 'package:drift/drift.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;

import '../data_kasirio.dart';
import '../hitungan_retur.dart';
import '../izin.dart';
import '../tabel/nota.dart';
import '../tabel/pembayaran.dart';
import '../tabel/shift.dart';
import '../tabel/staf.dart';
import '../tabel/umum.dart';
import 'nomor_nota.dart';
import 'pemeriksa_izin.dart';
import 'pembaca_nota.dart';
import 'simpanan_aktivitas.dart';
import 'simpanan_kasbon.dart';
import 'simpanan_pin.dart';
import 'simpanan_stok.dart';
import 'uang_laci.dart';
import 'umum.dart';

/// Yang harus diketahui untuk membatalkan atau meretur satu nota.
class PermintaanRetur {
  /// [kembali] per baris nota asal, per seribu.
  const PermintaanRetur({
    required this.id,
    required this.notaId,
    required List<int> this.kembali,
    required this.alasan,
    required this.nilai,
    required this.uangKembali,
    this.keterangan,
    this.caraBayarId,
  });

  /// Membatalkan seluruh nota, termasuk biaya lain.
  const PermintaanRetur.batal({
    required this.id,
    required this.notaId,
    required this.alasan,
    required this.nilai,
    required this.uangKembali,
    this.keterangan,
    this.caraBayarId,
  }) : kembali = null;

  /// ID nota barunya, dibuat sekali saat layarnya dibuka. Menyimpan ulang
  /// dengan ID yang sama tidak meretur dua kali.
  final String id;
  final String notaId;
  final List<int>? kembali;
  final AlasanRetur alasan;

  /// Wajib untuk [AlasanRetur.lain].
  final String? keterangan;

  /// Kosong berarti uangnya kembali seperti saat notanya dibayar.
  final String? caraBayarId;

  /// Yang dilihat kasir. Kalau hitungannya sudah berbeda, ditolak.
  final int nilai;
  final int uangKembali;

  bool get batal => kembali == null;
}

/// Batal nota dan retur. Keduanya nota baru yang semua jumlah dan rupiahnya
/// minus. Nota asalnya tidak disentuh.
class SimpananRetur {
  SimpananRetur(this._data)
    : _stok = SimpananStok(_data),
      _kasbon = SimpananKasbon(_data),
      _laci = UangLaci(_data),
      _nomor = NomorNota(_data),
      _pembaca = PembacaNota(_data),
      _aktivitas = SimpananAktivitas(_data);

  final DataKasirio _data;
  final SimpananStok _stok;
  final SimpananKasbon _kasbon;
  final UangLaci _laci;
  final NomorNota _nomor;
  final PembacaNota _pembaca;
  final SimpananAktivitas _aktivitas;

  /// Menyimpan nota batal atau retur, stok, modal, kasbon, dan uang laci dalam
  /// satu transaksi. Kalau ada yang gagal, tidak ada yang tersimpan.
  ///
  /// [bukti] wajib kalau pelakunya bukan pemilik.
  Future<NotaLengkap> simpan(
    Tempat tempat,
    Pelaku pelaku,
    PermintaanRetur minta, {
    BuktiPemilik? bukti,
  }) => _data.transaction(() async {
    final sudahAda = await _pembaca.ambil(tempat, minta.id);
    if (sudahAda != null) return sudahAda;

    final oleh = await _pastikanBoleh(tempat, pelaku, minta, bukti);
    final keterangan = bolehKosong(minta.keterangan);
    if (minta.alasan == AlasanRetur.lain && keterangan == null) {
      throw const TidakBisaDisimpan('Tulis alasannya dulu.');
    }
    final asal = await _pembaca.ambil(tempat, minta.notaId);
    if (asal == null || asal.nota.jenis != JenisNota.jual) {
      throw const TidakBisaDisimpan('Nota ini tidak bisa dikembalikan.');
    }
    final keadaan = await _pembaca.keadaan(tempat, asal);
    _periksa(minta, keadaan);
    final rencana = await _rencana(tempat, minta, asal, keadaan);
    if (rencana.nilai.total != minta.nilai ||
        rencana.uangKembali != minta.uangKembali) {
      throw TidakBisaDisimpan(
        'Hitungannya berubah. Uang yang dikembalikan sekarang '
        '${tulisRupiah(rencana.uangKembali)}. Periksa lagi.',
      );
    }
    final shift = await _laci.shiftUntuk(tempat, oleh.stafId);
    final nomor = await _nomor.berikutnya(tempat);

    await _stok.ubah(tempat, oleh, (stok) async {
      var urutan = 0;
      for (final (i, b) in asal.baris.indexed) {
        final jumlah = minta.kembali?[i] ?? b.baris.jumlah;
        if (jumlah == 0) continue;
        await _simpanBaris(
          tempat,
          minta.id,
          b,
          stok,
          urutan: urutan++,
          jumlah: jumlah,
          subtotal: rencana.nilai.subtotalBaris[i],
          modal: rencana.nilai.modal[i],
        );
      }
      await _simpanBayar(tempat, minta.id, rencana);
      if (minta.batal) await _simpanBiaya(tempat, minta.id, asal.biaya);
      // Paling akhir, karena database mencocokkan semua rinciannya di sini.
      await _simpanNota(
        tempat,
        oleh,
        minta,
        asal: asal.nota,
        nilai: rencana.nilai,
        keterangan: keterangan,
        nomor: nomor,
        shift: shift,
      );
    });

    if (rencana.potongKasbon > 0) {
      await _kasbon.kurangi(
        tempat,
        oleh,
        pelangganId: asal.nota.pelangganId!,
        notaId: asal.nota.id,
        notaReturId: minta.id,
        jumlah: rencana.potongKasbon,
      );
    }
    await _laci.catat(
      tempat,
      oleh,
      shift: shift,
      jenis: JenisKas.pengembalian,
      jumlah: -rencana.tunai,
      notaId: minta.id,
    );
    await _aktivitas.catat(
      tempat,
      oleh,
      minta.batal ? Tindakan.notaDibatalkan : Tindakan.notaDiretur,
      keterangan: [
        asal.nota.nomor,
        tulisRupiah(rencana.nilai.total),
        minta.alasan.nama,
        ?keterangan,
      ].join(', '),
    );
    return (await _pembaca.ambil(tempat, minta.id))!;
  });

  /// Izin pelakunya sendiri, lalu PIN pemilik.
  Future<Pelaku> _pastikanBoleh(
    Tempat tempat,
    Pelaku pelaku,
    PermintaanRetur minta,
    BuktiPemilik? bukti,
  ) async {
    await pastikanIzin(
      _data,
      tempat,
      Pelaku(pelaku.stafId),
      (p) => minta.batal ? p.bolehBatalNota : p.bolehRetur,
      untuk: minta.batal ? 'membatalkan nota' : 'meretur barang',
    );
    final sendiri = await (_data.select(
      _data.tabelStaf,
    )..where((t) => t.id.equals(pelaku.stafId))).getSingle();
    if (sendiri.peran == Peran.pemilik) return Pelaku(pelaku.stafId);
    if (bukti == null) {
      throw const TidakBisaDisimpan('Perlu PIN pemilik.');
    }
    await pastikanIzin(
      _data,
      tempat,
      Pelaku(bukti.stafId),
      (p) => p == Peran.pemilik,
      untuk: 'menyetujui ini',
    );
    return Pelaku(pelaku.stafId, disetujuiOleh: bukti.stafId);
  }

  void _periksa(PermintaanRetur minta, KeadaanNota keadaan) {
    if (keadaan.batal != null) {
      throw const TidakBisaDisimpan('Nota ini sudah dibatalkan.');
    }
    final kembali = minta.kembali;
    if (kembali == null) {
      if (keadaan.retur.isNotEmpty) {
        throw const TidakBisaDisimpan(
          'Nota ini sudah diretur sebagian. Retur saja sisanya.',
        );
      }
      return;
    }
    final sisa = keadaan.sisa;
    if (kembali.length != sisa.length || kembali.any((j) => j < 0)) {
      throw const TidakBisaDisimpan('Pilih lagi barang yang kembali.');
    }
    if (kembali.every((j) => j == 0)) {
      throw const TidakBisaDisimpan('Pilih barang yang kembali dulu.');
    }
    if (kembali.indexed.any((j) => j.$2 > sisa[j.$1])) {
      throw const TidakBisaDisimpan(
        'Jumlahnya melebihi yang belum dikembalikan. Periksa lagi.',
      );
    }
  }

  Future<RencanaRetur> _rencana(
    Tempat tempat,
    PermintaanRetur minta,
    NotaLengkap asal,
    KeadaanNota keadaan,
  ) async {
    final cara = await (_data.select(
      _data.tabelCaraBayar,
    )..where((t) => t.tokoId.equals(tempat.tokoId))).get();
    final lewat = minta.caraBayarId == null
        ? null
        : cara
              .where((c) => c.id == minta.caraBayarId && c.dihapusPada == null)
              .firstOrNull;
    if (minta.caraBayarId != null && lewat == null) {
      throw const TidakBisaDisimpan('Pilih lagi cara uangnya kembali.');
    }
    return rencanakanRetur(
      asal,
      keadaan,
      kembali: minta.kembali,
      lewat: lewat,
      tunai: cara.firstWhere((c) => c.jenis == JenisBayar.tunai),
    );
  }

  Future<void> _simpanBaris(
    Tempat tempat,
    String notaId,
    BarisNota asal,
    PerubahanStok stok, {
    required int urutan,
    required int jumlah,
    required int subtotal,
    required List<BagianModal> modal,
  }) async {
    final b = asal.baris;
    final barisId = idBaru();
    final waktu = _data.sekarang();
    await _data
        .into(_data.tabelNotaBaris)
        .insert(
          TabelNotaBarisCompanion.insert(
            id: barisId,
            usahaId: tempat.usahaId,
            tokoId: tempat.tokoId,
            notaId: notaId,
            urutan: urutan,
            barisAsalId: Value(b.id),
            barangId: Value(b.barangId),
            nama: b.nama,
            kode: Value(b.kode),
            satuan: Value(b.satuan),
            isi: Value(b.isi),
            stokDihitung: b.stokDihitung,
            jumlah: -jumlah,
            harga: b.harga,
            hargaAsal: Value(b.hargaAsal),
            diskonPersen: Value(b.diskonPersen),
            diskon: Value(b.diskon),
            subtotal: -subtotal,
            modal: Value(b.modal == null ? null : -jumlahModal(modal)),
            dibuatPada: waktu,
          ),
        );
    for (final (i, m) in modal.indexed) {
      await _data
          .into(_data.tabelNotaModal)
          .insert(
            TabelNotaModalCompanion.insert(
              id: idBaru(),
              usahaId: tempat.usahaId,
              tokoId: tempat.tokoId,
              notaBarisId: barisId,
              urutan: i,
              lapisanId: Value(m.lapisanId),
              jumlah: -m.jumlah.perseribu,
              hargaBeli: asal.modal
                  .firstWhere((x) => x.lapisanId == m.lapisanId)
                  .hargaBeli,
              nilai: -m.nilai,
              dibuatPada: waktu,
            ),
          );
    }
    // Yang dulu tidak mengurangi stok tidak menambahnya sekarang.
    if (b.stokDihitung) {
      await stok.kembali(
        b.barangId!,
        modal,
        notaBarisId: barisId,
        satuan: b.satuan,
        isi: b.isi,
      );
    }
  }

  Future<void> _simpanBayar(
    Tempat tempat,
    String notaId,
    RencanaRetur rencana,
  ) async {
    final baris = [
      if (rencana.potongKasbon > 0)
        (
          jenis: JenisBayar.kasbon,
          caraBayarId: null as String?,
          nama: JenisBayar.kasbon.nama,
          jumlah: rencana.potongKasbon,
        ),
      ...rencana.uang,
    ];
    for (final (i, b) in baris.indexed) {
      await _data
          .into(_data.tabelNotaBayar)
          .insert(
            TabelNotaBayarCompanion.insert(
              id: idBaru(),
              usahaId: tempat.usahaId,
              tokoId: tempat.tokoId,
              notaId: notaId,
              urutan: i,
              jenis: b.jenis,
              caraBayarId: Value(b.caraBayarId),
              nama: b.nama,
              jumlah: -b.jumlah,
              dibuatPada: _data.sekarang(),
            ),
          );
    }
  }

  Future<void> _simpanBiaya(
    Tempat tempat,
    String notaId,
    List<NotaBiaya> biaya,
  ) async {
    for (final b in biaya) {
      await _data
          .into(_data.tabelNotaBiaya)
          .insert(
            TabelNotaBiayaCompanion.insert(
              id: idBaru(),
              usahaId: tempat.usahaId,
              tokoId: tempat.tokoId,
              notaId: notaId,
              urutan: b.urutan,
              nama: b.nama,
              jumlah: -b.jumlah,
              dibuatPada: _data.sekarang(),
            ),
          );
    }
  }

  Future<void> _simpanNota(
    Tempat tempat,
    Pelaku pelaku,
    PermintaanRetur minta, {
    required Nota asal,
    required NilaiRetur nilai,
    required String? keterangan,
    required ({String nomor, int urut}) nomor,
    required Shift? shift,
  }) {
    final t = nilai.nilai;
    final waktu = _data.sekarang();
    return _data
        .into(_data.tabelNota)
        .insert(
          TabelNotaCompanion.insert(
            id: minta.id,
            usahaId: tempat.usahaId,
            tokoId: tempat.tokoId,
            perangkatId: tempat.perangkatId,
            nomor: nomor.nomor,
            nomorUrut: nomor.urut,
            jenis: minta.batal ? JenisNota.batal : JenisNota.retur,
            notaAsalId: Value(asal.id),
            alasan: Value(minta.alasan),
            keteranganAlasan: Value(keterangan),
            waktu: waktu,
            stafId: pelaku.stafId,
            disetujuiOleh: Value(pelaku.disetujuiOleh),
            shiftId: Value(shift?.id),
            pelangganId: Value(asal.pelangganId),
            namaPelanggan: Value(asal.namaPelanggan),
            subtotal: -t.subtotal,
            namaDiskon: Value(asal.namaDiskon),
            diskonPersen: Value(asal.diskonPersen),
            diskon: Value(-t.diskon),
            layananPersen: Value(asal.layananPersen),
            layanan: Value(-t.layanan),
            namaPajak: Value(asal.namaPajak),
            pajakPersen: Value(asal.pajakPersen),
            pajak: Value(-t.pajak),
            biayaLain: Value(-t.biayaLain),
            pembulatan: Value(-t.pembulatan),
            total: -t.total,
            untung: -nilai.untung,
            mdr: Value(-nilai.mdr),
            dibuatPada: waktu,
          ),
        );
  }
}

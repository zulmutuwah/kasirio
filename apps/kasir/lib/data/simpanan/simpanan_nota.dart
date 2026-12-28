import 'package:drift/drift.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;

import '../data_kasirio.dart';
import '../hitungan_keranjang.dart';
import '../izin.dart';
import '../tabel/nota.dart';
import '../tabel/pembayaran.dart';
import '../tabel/shift.dart';
import '../tabel/staf.dart';
import '../tabel/stok.dart';
import '../tabel/umum.dart';
import 'nomor_nota.dart';
import 'pemeriksa_izin.dart';
import 'pembaca_nota.dart';
import 'simpanan_aktivitas.dart';
import 'simpanan_cara_bayar.dart';
import 'simpanan_kasbon.dart';
import 'simpanan_kasir.dart';
import 'simpanan_keranjang.dart';
import 'simpanan_stok.dart';
import 'uang_laci.dart';
import 'umum.dart';

/// Uang yang diterima lewat satu cara bayar. Untuk tunai, sebesar yang
/// diserahkan pembeli.
typedef UangMasuk = ({String caraBayarId, int jumlah});

/// Yang harus diketahui untuk menyelesaikan satu nota.
class PermintaanNota {
  const PermintaanNota({
    required this.id,
    required this.isi,
    required this.total,
    required this.bayar,
    this.kasbon = false,
    this.tempoHari,
  });

  /// ID notanya, dibuat sekali saat pembayaran dibuka. Menyimpan ulang dengan
  /// ID yang sama tidak membuat nota kedua.
  final String id;
  final IsiKeranjang isi;

  /// Total yang dilihat kasir. Kalau hitungannya sudah berbeda, ditolak.
  final int total;

  /// Satu atau dua cara, menurut urutan di layar. Untuk [kasbon], uang
  /// mukanya, dan boleh kosong.
  final List<UangMasuk> bayar;
  final bool kasbon;

  /// Jatuh tempo kasbonnya, dihitung dari hari ini. Kosong berarti tanpa
  /// batas.
  final int? tempoHari;
}

/// Tempo kasbon paling lama, dalam hari.
const tempoTerlama = 999;

/// Dijalankan di transaksi yang sama, setelah notanya tersimpan. Kalau gagal,
/// notanya ikut batal.
typedef SekalianNota = Future<void> Function(NotaLengkap nota);

extension PesanMasalahBayar on MasalahBayar {
  String get pesan => switch (this) {
    MasalahBayar.kurang => 'Uangnya masih kurang.',
    MasalahBayar.melebihiTotal =>
      'Selain tunai tidak boleh melebihi yang harus dibayar.',
    MasalahBayar.mdrHarusPas =>
      'Cara bayar ini harus tepat sebesar sisa tagihannya.',
    MasalahBayar.adaYangNol => 'Isi jumlah untuk kedua cara bayar.',
    MasalahBayar.pertamaHarusKurang =>
      'Jumlah pertama harus kurang dari total. Kalau cukup satu cara, '
          'batalkan bagi dua.',
    MasalahBayar.uangMukaHarusKurang =>
      'Uang mukanya harus kurang dari total. Kalau lunas, pilih cara bayar '
          'lain.',
    MasalahBayar.kasbonTanpaMdr =>
      'Uang muka kasbon tidak bisa memakai cara bayar yang dipotong bank.',
  };
}

/// Menyelesaikan nota jual. Nomor, uang laci, kasbon, dan pembacaannya ada di
/// berkas masing-masing.
class SimpananNota {
  SimpananNota(this._data)
    : _stok = SimpananStok(_data),
      _kasir = SimpananKasir(_data),
      _keranjang = SimpananKeranjang(_data),
      _kasbon = SimpananKasbon(_data),
      _laci = UangLaci(_data),
      _nomor = NomorNota(_data),
      _pembaca = PembacaNota(_data),
      _aktivitas = SimpananAktivitas(_data);

  final DataKasirio _data;
  final SimpananStok _stok;
  final SimpananKasir _kasir;
  final SimpananKeranjang _keranjang;
  final SimpananKasbon _kasbon;
  final UangLaci _laci;
  final NomorNota _nomor;
  final PembacaNota _pembaca;
  final SimpananAktivitas _aktivitas;

  /// Menyimpan nota, stok, kasbon, dan uang laci, lalu mengosongkan keranjang,
  /// dalam satu transaksi. Kalau ada yang gagal, tidak ada yang tersimpan.
  Future<NotaLengkap> jual(
    Tempat tempat,
    Pelaku pelaku,
    PermintaanNota minta, {
    SekalianNota? sekalian,
  }) => _data.transaction(() async {
    final sudahAda = await _pembaca.ambil(tempat, minta.id);
    if (sudahAda != null) {
      await _keranjang.kosongkan(tempat);
      return sudahAda;
    }
    await pastikanIzin(
      _data,
      tempat,
      pelaku,
      (p) => p.bolehJualan,
      untuk: 'berjualan',
    );
    final isi = minta.isi;
    if (isi.kosong) {
      throw const TidakBisaDisimpan('Keranjangnya masih kosong.');
    }
    final pilihan = await _kasir.ambilPilihan(tempat);
    final total = isi.total(kelipatan: pilihan.pembulatan);
    if (total.total != minta.total) {
      throw TidakBisaDisimpan(
        'Totalnya berubah menjadi ${tulisRupiah(total.total)}. Periksa lagi '
        'uang yang diterima.',
      );
    }
    if (minta.kasbon && !pilihan.kasbon) {
      throw const TidakBisaDisimpan(
        'Kasbon sedang dimatikan. Pilih cara bayar lain.',
      );
    }
    final pelanggan = await _pelanggan(tempat, minta);
    final jatuhTempo = _jatuhTempo(minta);
    final bayar = await _hitungBayar(tempat, minta);
    final setuju = await _periksaBatas(tempat, pelaku, isi, pilihan);
    final shift = await _laci.shiftUntuk(tempat, pelaku.stafId);
    final nomor = await _nomor.berikutnya(tempat);

    await _stok.ubah(tempat, pelaku, (stok) async {
      final terjual = [
        for (final b in isi.baris)
          await _simpanBaris(tempat, minta.id, b, stok),
      ];
      await _simpanBayar(tempat, minta.id, bayar);
      for (final (i, b) in isi.biaya.indexed) {
        await _data
            .into(_data.tabelNotaBiaya)
            .insert(
              TabelNotaBiayaCompanion.insert(
                id: idBaru(),
                usahaId: tempat.usahaId,
                tokoId: tempat.tokoId,
                notaId: minta.id,
                urutan: i,
                nama: b.nama,
                jumlah: b.jumlah,
                dibuatPada: _data.sekarang(),
              ),
            );
      }
      // Paling akhir, karena database mencocokkan semua rinciannya di sini.
      final k = isi.keranjang;
      final waktu = _data.sekarang();
      await _data
          .into(_data.tabelNota)
          .insert(
            TabelNotaCompanion.insert(
              id: minta.id,
              usahaId: tempat.usahaId,
              tokoId: tempat.tokoId,
              perangkatId: tempat.perangkatId,
              nomor: nomor.nomor,
              nomorUrut: nomor.urut,
              jenis: JenisNota.jual,
              notaAsalId: Value(await _tukar(tempat, isi)),
              waktu: waktu,
              stafId: pelaku.stafId,
              disetujuiOleh: Value(pelaku.disetujuiOleh),
              shiftId: Value(shift?.id),
              pelangganId: Value(pelanggan?.id),
              namaPelanggan: Value(pelanggan?.nama),
              pesananId: Value(k.pesananId),
              meja: Value(k.meja),
              keterangan: Value(k.catatan),
              subtotal: total.subtotal,
              namaDiskon: Value(k.namaDiskon),
              diskonPersen: Value(k.diskonPersen),
              diskon: Value(total.diskon),
              layananPersen: Value(k.layananPersen),
              layanan: Value(total.layanan),
              namaPajak: Value(k.namaPajak),
              pajakPersen: Value(k.pajakPersen),
              pajak: Value(total.pajak),
              biayaLain: Value(total.biayaLain),
              pembulatan: Value(total.pembulatan),
              total: total.total,
              untung: untungNota(total, terjual),
              mdr: Value(bayar.hasil.totalMdr),
              dibuatPada: waktu,
            ),
          );
    });

    if (bayar.hasil.sisaKasbon > 0) {
      await _kasbon.tambah(
        tempat,
        pelaku,
        pelangganId: pelanggan!.id,
        notaId: minta.id,
        jumlah: bayar.hasil.sisaKasbon,
        jatuhTempo: jatuhTempo,
      );
    }
    await _laci.catat(
      tempat,
      pelaku,
      shift: shift,
      jenis: JenisKas.penjualan,
      jumlah: bayar.hasil.tunaiMasuk,
      notaId: minta.id,
    );
    if (setuju != null) {
      await _aktivitas.catat(
        tempat,
        pelaku,
        Tindakan.notaDisetujui,
        keterangan: '${nomor.nomor}: $setuju',
      );
    }
    final nota = (await _pembaca.ambil(tempat, minta.id))!;
    await sekalian?.call(nota);
    await _keranjang.kosongkan(tempat);
    return nota;
  });

  Future<Pelanggan?> _pelanggan(Tempat tempat, PermintaanNota minta) async {
    final id = minta.isi.keranjang.pelangganId;
    final pelanggan = id == null
        ? null
        : await (_data.select(_data.tabelPelanggan)..where(
                (t) => t.id.equals(id) & t.usahaId.equals(tempat.usahaId),
              ))
              .getSingleOrNull();
    if (minta.kasbon && (pelanggan == null || pelanggan.dihapusPada != null)) {
      throw const TidakBisaDisimpan('Pilih pelanggan yang berhutang dulu.');
    }
    return pelanggan;
  }

  /// Retur yang dilanjutkan nota ini. Kalau tidak cocok, jualannya tetap jalan
  /// tanpa tautan itu.
  Future<String?> _tukar(Tempat tempat, IsiKeranjang isi) async {
    final id = isi.tukar?.notaReturId;
    if (id == null) return null;
    final retur =
        await (_data.select(_data.tabelNota)..where(
              (t) =>
                  t.id.equals(id) &
                  t.tokoId.equals(tempat.tokoId) &
                  t.jenis.equalsValue(JenisNota.retur),
            ))
            .getSingleOrNull();
    return retur?.id;
  }

  DateTime? _jatuhTempo(PermintaanNota minta) {
    final hari = minta.tempoHari;
    if (!minta.kasbon || hari == null) return null;
    if (hari < 1 || hari > tempoTerlama) {
      throw const TidakBisaDisimpan(
        'Jatuh temponya antara 1 dan $tempoTerlama hari.',
      );
    }
    final kini = _data.sekarang().toLocal();
    return DateTime(kini.year, kini.month, kini.day + hari);
  }

  /// MDR dibaca lagi dari data, bukan dari layar.
  Future<_Bayaran> _hitungBayar(Tempat tempat, PermintaanNota minta) async {
    final id = [for (final b in minta.bayar) b.caraBayarId];
    if (id.length > 2 || id.toSet().length != id.length) {
      throw const TidakBisaDisimpan('Pilih dua cara bayar yang berbeda.');
    }
    final cara = {
      for (final c in await (_data.select(
        _data.tabelCaraBayar,
      )..where((t) => t.tokoId.equals(tempat.tokoId) & t.id.isIn(id))).get())
        c.id: c,
    };
    if (cara.length != id.length) {
      throw const TidakBisaDisimpan('Pilih cara bayarnya lagi.');
    }
    final dipakai = [for (final i in id) cara[i]!];
    final bayar = [
      for (final (i, c) in dipakai.indexed) c.menerima(minta.bayar[i].jumlah),
    ];
    final masalah = periksaBayar(
      total: minta.total,
      bayar: bayar,
      kasbon: minta.kasbon,
    );
    if (masalah != null) throw TidakBisaDisimpan(masalah.pesan);
    return (
      cara: dipakai,
      bayar: bayar,
      hasil: hitungBayar(
        total: minta.total,
        bayar: bayar,
        kasbon: minta.kasbon,
      ),
    );
  }

  /// Memeriksa lagi batas potongan dan modal staf dengan stok saat ini.
  /// Hasilnya yang disetujui pemilik, untuk catatan aktivitas.
  Future<String?> _periksaBatas(
    Tempat tempat,
    Pelaku pelaku,
    IsiKeranjang isi,
    PilihanKasir pilihan,
  ) async {
    final orang = {
      for (final s in await (_data.select(
        _data.tabelStaf,
      )..where((t) => t.id.isIn([pelaku.stafId, ?pelaku.disetujuiOleh]))).get())
        s.id: s.peran,
    };
    if (orang[pelaku.stafId] == Peran.pemilik) return null;
    final barang = await _kasir.ambilIsi(tempat, {
      for (final b in isi.baris) ?b.barangId,
    });
    final hasil = periksaKeranjang(
      isi,
      barang: barang,
      stokModal: await _kasir.stokModal(tempat, barang.values),
      pilihan: pilihan,
      batasDiskon: batasDiskonStaf,
    );
    if (hasil.perluPin.isEmpty) return null;
    if (orang[pelaku.disetujuiOleh] != Peran.pemilik) {
      throw const TidakBisaDisimpan(
        'Nota ini perlu PIN pemilik. Kembali ke keranjang, lalu tekan Bayar '
        'lagi.',
      );
    }
    return [
      if (hasil.lewatDiskon.isNotEmpty) 'potongan melebihi batas',
      if (hasil.lewatModal.isNotEmpty) 'dijual di bawah harga beli',
    ].join(', ');
  }

  Future<BarisTerjual> _simpanBaris(
    Tempat tempat,
    String notaId,
    KeranjangBaris b,
    PerubahanStok stok,
  ) async {
    final h = b.hitungan;
    final barisId = idBaru();
    final barangId = b.barangId;
    final (barang, keluar) = barangId == null
        ? (null, null)
        : (
            (await stok.baca(barangId)).$1,
            await stok.keluar(
              barangId,
              Jumlah(h.jumlah.perseribu * b.isi),
              alasan: AlasanStok.terjual,
              notaBarisId: barisId,
              satuan: b.satuan,
              isi: b.isi,
            ),
          );
    final waktu = _data.sekarang();
    await _data
        .into(_data.tabelNotaBaris)
        .insert(
          TabelNotaBarisCompanion.insert(
            id: barisId,
            usahaId: tempat.usahaId,
            tokoId: tempat.tokoId,
            notaId: notaId,
            urutan: b.urutan,
            barangId: Value(barangId),
            nama: b.nama,
            kode: Value(barang?.kode),
            satuan: Value(b.satuan),
            isi: Value(b.isi),
            stokDihitung: barang?.stokDihitung ?? false,
            jumlah: h.jumlah.perseribu,
            harga: h.harga,
            hargaAsal: Value(b.hargaAsal),
            diskonPersen: Value(b.diskonPersen),
            diskon: Value(h.diskon),
            subtotal: h.subtotal,
            modal: Value(keluar?.nilai),
            catatan: Value(b.catatan),
            dibuatPada: waktu,
          ),
        );
    for (final (i, m) in (keluar?.modal ?? const <BagianModal>[]).indexed) {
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
              jumlah: m.jumlah.perseribu,
              hargaBeli: keluar!.hargaBeli(m),
              nilai: m.nilai,
              dibuatPada: waktu,
            ),
          );
    }
    return BarisTerjual(
      jumlah: h.jumlah,
      subtotal: h.subtotal,
      modal: keluar?.modal,
    );
  }

  /// Bagian yang nol tidak ditulis, misalnya kasbon tanpa uang muka.
  Future<void> _simpanBayar(
    Tempat tempat,
    String notaId,
    _Bayaran bayaran,
  ) async {
    final (:cara, :bayar, :hasil) = bayaran;
    final baris = [
      for (final (i, c) in cara.indexed)
        if (hasil.diterima[i] > 0)
          (
            jenis: c.jenis,
            caraBayarId: c.id as String?,
            nama: c.nama,
            jumlah: hasil.diterima[i],
            diterima: bayar[i].tunai ? bayar[i].jumlah : null,
            mdr: hasil.mdr[i],
          ),
      if (hasil.sisaKasbon > 0)
        (
          jenis: JenisBayar.kasbon,
          caraBayarId: null,
          nama: JenisBayar.kasbon.nama,
          jumlah: hasil.sisaKasbon,
          diterima: null,
          mdr: 0,
        ),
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
              jumlah: b.jumlah,
              diterima: Value(b.diterima),
              mdr: Value(b.mdr),
              dibuatPada: _data.sekarang(),
            ),
          );
    }
  }
}

typedef _Bayaran = ({
  List<CaraBayar> cara,
  List<Bayar> bayar,
  HasilBayar hasil,
});

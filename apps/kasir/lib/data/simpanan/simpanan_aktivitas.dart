import 'package:drift/drift.dart';

import '../data_kasirio.dart';
import '../tabel/umum.dart';
import 'umum.dart';

/// Tindakan yang dicatat. Kodenya tidak boleh diganti setelah dipakai.
enum Tindakan implements Berkode {
  tokoDibuat('toko_dibuat'),
  tokoDiubah('toko_diubah'),
  stafDitambah('staf_ditambah'),
  stafDiubah('staf_diubah'),
  stafDinonaktifkan('staf_dinonaktifkan'),
  stafDiaktifkan('staf_diaktifkan'),
  stafDihapus('staf_dihapus'),
  pinStafDibuat('pin_staf_dibuat'),

  /// Ganti kasir.
  kasirMasuk('kasir_masuk'),

  /// PIN pemilik lupa, dan staf "Kasir" dibuat supaya tetap bisa jualan.
  jualanSebagaiKasir('jualan_sebagai_kasir'),
  pengaturanDiubah('pengaturan_diubah'),
  caraBayarDitambah('cara_bayar_ditambah'),
  caraBayarDiubah('cara_bayar_diubah'),
  caraBayarDihapus('cara_bayar_dihapus'),

  /// Potongan melebihi batas atau harga di bawah modal, disetujui pemilik.
  notaDisetujui('nota_disetujui'),
  notaDibatalkan('nota_dibatalkan'),
  notaDiretur('nota_diretur'),
  pesananDitahan('pesanan_ditahan'),
  pesananDiubah('pesanan_diubah'),

  /// Masuk Arsip.
  pesananDihapus('pesanan_dihapus'),
  pesananDipulihkan('pesanan_dipulihkan'),
  pesananDipisah('pesanan_dipisah'),
  pesananDigabung('pesanan_digabung'),
  pelangganDitambah('pelanggan_ditambah'),
  pelangganDiubah('pelanggan_diubah'),

  /// Diskon, pajak, atau biaya.
  potonganDitambah('potongan_ditambah'),
  potonganDiubah('potongan_diubah'),
  potonganDihapus('potongan_dihapus'),
  pinDibuat('pin_dibuat'),
  pinDiganti('pin_diganti'),

  /// Dua ini hanya ada di catatan versi lama yang memakai kode pemulihan.
  /// Kodenya tidak boleh dipakai untuk hal lain.
  pinDibuatUlang('pin_dibuat_ulang'),
  kodePemulihanDibuat('kode_pemulihan_dibuat'),
  barangDitambah('barang_ditambah'),
  barangDiubah('barang_diubah'),
  barangDihapus('barang_dihapus'),

  /// Hapus barang diurungkan.
  barangDipulihkan('barang_dipulihkan'),
  kategoriDitambah('kategori_ditambah'),
  kategoriDiubah('kategori_diubah'),
  kategoriDihapus('kategori_dihapus'),

  /// Harga beli stok yang belum terjual dibetulkan.
  hargaBeliDiperbaiki('harga_beli_diperbaiki'),
  printerDitambah('printer_ditambah'),
  printerDiubah('printer_diubah'),
  printerDihapus('printer_dihapus'),
  shiftDibuka('shift_dibuka'),
  shiftDitutup('shift_ditutup'),

  /// Uang di laci berbeda dari hitungan saat shift ditutup.
  shiftSelisih('shift_selisih'),
  laciDitambah('laci_ditambah'),
  laciDiubah('laci_diubah'),
  laciDihapus('laci_dihapus'),

  /// Pemilik menyimpan cadangan ke file.
  cadanganDisimpan('cadangan_disimpan'),

  /// Data di perangkat ini berasal dari file cadangan.
  cadanganDikembalikan('cadangan_dikembalikan');

  const Tindakan(this.kode);

  @override
  final String kode;
}

class SimpananAktivitas {
  SimpananAktivitas(this._data);

  final DataKasirio _data;

  /// Dipanggil di dalam transaksi yang sama dengan perubahannya.
  Future<void> catat(
    Tempat tempat,
    Pelaku pelaku,
    Tindakan tindakan, {
    String? keterangan,
  }) => _data
      .into(_data.tabelAktivitas)
      .insert(
        TabelAktivitasCompanion.insert(
          id: idBaru(),
          usahaId: tempat.usahaId,
          tokoId: tempat.tokoId,
          perangkatId: tempat.perangkatId,
          stafId: pelaku.stafId,
          disetujuiOleh: Value(pelaku.disetujuiOleh),
          tindakan: tindakan.kode,
          keterangan: Value(keterangan),
          dibuatPada: _data.sekarang(),
        ),
      );

  /// Catatan terbaru lebih dulu.
  Stream<List<Aktivitas>> pantau(String usahaId, {int paling = 100}) =>
      (_data.select(_data.tabelAktivitas)
            ..where((t) => t.usahaId.equals(usahaId))
            ..orderBy([
              (t) => OrderingTerm.desc(t.dibuatPada),
              (t) => OrderingTerm.desc(t.id),
            ])
            ..limit(paling))
          .watch();
}

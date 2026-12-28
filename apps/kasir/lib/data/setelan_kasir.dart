import 'simpanan/simpanan_pengaturan.dart';
import 'tabel/pengaturan.dart';
import 'tabel/umum.dart';

enum TampilanBarang implements Berkode {
  daftar('daftar', 'Daftar'),
  kotak('kotak', 'Kotak');

  const TampilanBarang(this.kode, this.nama);

  @override
  final String kode;
  final String nama;
}

/// Pengaturan yang berlaku di layar kasir.
abstract final class SetelanKasir {
  static final tampilan = Setelan.pilihan(
    'kasir_tampilan',
    Lingkup.toko,
    TampilanBarang.values,
    bawaan: TampilanBarang.daftar,
  );
  static final lihatRak = _toko('kasir_lihat_rak');
  static final lihatDiskon = _toko('kasir_lihat_diskon', bawaan: true);
  static final lihatHargaBeli = _toko('kasir_lihat_harga_beli');
  static final tabTersedia = _toko('kasir_tab_tersedia', bawaan: true);
  static final nomorMeja = _toko('kasir_nomor_meja');
  static final perkiraanUntung = _toko('kasir_perkiraan_untung');
  static final jualNominal = _toko('kasir_jual_nominal');

  /// Staf butuh PIN pemilik untuk menjual di bawah modal.
  static final pinBawahModal = _toko('kasir_pin_bawah_modal', bawaan: true);

  /// Perseratus persen. Diatur di halaman Pembayaran.
  static final layanan = Setelan.angka(
    'layanan_persen',
    Lingkup.toko,
    bawaan: 0,
  );

  /// Total dibulatkan ke atas ke kelipatan ini. Nol berarti tidak dibulatkan.
  /// Diatur di halaman Pembayaran.
  static final pembulatan = Setelan.angka(
    'pembulatan_kelipatan',
    Lingkup.toko,
    bawaan: 0,
  );

  static const pilihanPembulatan = [0, 100, 500, 1000];

  /// Kasir boleh mencatat nota sebagai kasbon. Diatur di halaman Pembayaran.
  static final kasbon = _toko('bayar_kasbon', bawaan: true);

  static final panduanDitutup = Setelan.nyala(
    'panduan_ditutup',
    Lingkup.perangkat,
    bawaan: false,
  );

  static Setelan<bool> _toko(String kunci, {bool bawaan = false}) =>
      Setelan.nyala(kunci, Lingkup.toko, bawaan: bawaan);
}

import 'simpanan/simpanan_pengaturan.dart';
import 'tabel/pengaturan.dart';

/// Isi struk pembeli, sama untuk semua perangkat di toko itu.
class SetelanStruk {
  const SetelanStruk({
    this.atas = '',
    this.bawah = bawahBawaan,
    this.alamat = true,
    this.kasir = true,
    this.alamatPelanggan = false,
    this.nomorBarang = false,
    this.satuan = false,
    this.jumlahBarang = false,
    this.persenPajak = false,
    this.tandaTangan = false,
  });

  static const bawahBawaan = 'Terima kasih atas kunjungan Anda!';

  /// Tulisan toko di atas dan di bawah struk.
  final String atas;
  final String bawah;

  /// Alamat dan nomor HP toko.
  final bool alamat;
  final bool kasir;
  final bool alamatPelanggan;
  final bool nomorBarang;
  final bool satuan;
  final bool jumlahBarang;
  final bool persenPajak;

  /// Tempat tanda tangan, hanya di nota yang ada kasbonnya.
  final bool tandaTangan;

  static final kunciAtas = Setelan.teks('struk_atas', Lingkup.toko);
  static final kunciBawah = Setelan.teks(
    'struk_bawah',
    Lingkup.toko,
    bawaan: bawahBawaan,
  );
  static final kunciAlamat = _nyala('alamat', bawaan: true);
  static final kunciKasir = _nyala('kasir', bawaan: true);
  static final kunciAlamatPelanggan = _nyala('alamat_pelanggan');
  static final kunciNomorBarang = _nyala('nomor_barang');
  static final kunciSatuan = _nyala('satuan');
  static final kunciJumlahBarang = _nyala('jumlah_barang');
  static final kunciPersenPajak = _nyala('persen_pajak');
  static final kunciTandaTangan = _nyala('tanda_tangan');

  static Setelan<bool> _nyala(String kunci, {bool bawaan = false}) =>
      Setelan.nyala('struk_$kunci', Lingkup.toko, bawaan: bawaan);

  SetelanStruk ganti({
    String? atas,
    String? bawah,
    bool? alamat,
    bool? kasir,
    bool? alamatPelanggan,
    bool? nomorBarang,
    bool? satuan,
    bool? jumlahBarang,
    bool? persenPajak,
    bool? tandaTangan,
  }) => SetelanStruk(
    atas: atas ?? this.atas,
    bawah: bawah ?? this.bawah,
    alamat: alamat ?? this.alamat,
    kasir: kasir ?? this.kasir,
    alamatPelanggan: alamatPelanggan ?? this.alamatPelanggan,
    nomorBarang: nomorBarang ?? this.nomorBarang,
    satuan: satuan ?? this.satuan,
    jumlahBarang: jumlahBarang ?? this.jumlahBarang,
    persenPajak: persenPajak ?? this.persenPajak,
    tandaTangan: tandaTangan ?? this.tandaTangan,
  );
}

import 'package:inti_dart/inti_dart.dart';
import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/metode_modal.dart';
import 'package:kasir/data/simpanan/daftar_barang.dart';
import 'package:kasir/data/simpanan/simpanan_data_barang.dart';
import 'package:kasir/data/simpanan/simpanan_pengaturan.dart';
import 'package:kasir/data/simpanan/simpanan_pin.dart';
import 'package:kasir/data/simpanan/simpanan_stok.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/staf.dart';
import 'package:kasir/data/tabel/stok.dart';
import 'package:kasir/data/tabel/umum.dart';

import 'alat_data.dart';

PermintaanBarang minta({
  String teks = '',
  String? kategoriId,
  SaringStok saring = SaringStok.semua,
  UrutBarang urut = UrutBarang.abjad,
  bool hanyaBerstok = false,
  int paling = 100,
}) => (
  teks: teks,
  kategoriId: kategoriId,
  saring: saring,
  urut: urut,
  hanyaBerstok: hanyaBerstok,
  paling: paling,
);

extension BarangUji on TokoUji {
  SimpananStok get stokToko => SimpananStok(data);
  SimpananDataBarang get dataBarang => SimpananDataBarang(data);
  DaftarBarang get daftar => DaftarBarang(data);

  Future<String> barangBaru(
    String nama, {
    int hargaBeli = 100,
    int hargaJual = 1000,
    int stok = 0,
    int? minimum,
    bool dihitung = true,
    String? kategoriId,
  }) => dataBarang.tambah(
    tempat,
    pemilik,
    IsiBarang(
      nama: nama,
      satuan: 'Pcs',
      hargaBeli: hargaBeli,
      hargaJual: hargaJual,
      stokMinimum: minimum,
      stokDihitung: dihitung,
      kategoriId: kategoriId,
    ),
    stokAwal: Jumlah(stok),
  );

  Future<Pelaku> staf(Peran peran) async {
    final id = idBaru();
    final waktu = data.sekarang();
    await data
        .into(data.tabelStaf)
        .insert(
          TabelStafCompanion.insert(
            id: id,
            usahaId: tempat.usahaId,
            nama: peran.nama,
            peran: peran,
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
        );
    return Pelaku(id);
  }

  Future<BuktiPemilik> bukti() async {
    final pin = SimpananPin(data, hash: const HashUji());
    return (await pin.buatPertama(tempat, '2580')).bukti;
  }

  Future<void> pakaiMetode(MetodeToko metode) =>
      SimpananPengaturan(data)
          .simpan(tempat, pemilik, setelanMetodeModal, metode);

  Future<void> datang(String id, int jumlah, int harga) => stokToko.tambah(
    tempat,
    pemilik,
    id,
    jumlah: Jumlah(jumlah),
    alasan: AlasanStok.barangDatang,
    hargaBeli: harga,
  );

  /// Seperti baris nota. Mengembalikan modalnya.
  Future<StokKeluar> jual(String id, int jumlah) => stokToko.ubah(
    tempat,
    pemilik,
    (stok) => stok.keluar(id, Jumlah(jumlah), alasan: AlasanStok.terjual),
  );

  Future<RincianBarang> rincian(String id) async =>
      (await daftar.pantauRincian(tempat, id).first)!;

  /// (jumlah awal, sisa, harga beli, nilai), dari yang paling lama.
  Future<List<(int, int, int, int)>> lapisan(String id) async {
    final semua = await (data.select(
      data.tabelStokLapisan,
    )..where((t) => t.barangId.equals(id))).get();
    semua.sort((a, b) => a.masukPada.compareTo(b.masukPada));
    return [
      for (final l in semua) (l.jumlahAwal, l.sisa, l.hargaBeli, l.nilaiSisa),
    ];
  }

  /// Sisa lapisan sama dengan stok, kecuali saat minus.
  Future<bool> stokCocok() async {
    final beda = await data
        .customSelect(
          'SELECT s.barang_id FROM stok s WHERE max(s.jumlah, 0) <> ('
          'SELECT coalesce(sum(sisa), 0) FROM stok_lapisan l '
          'WHERE l.barang_id = s.barang_id AND l.toko_id = s.toko_id) '
          'OR s.jumlah <> (SELECT sum(jumlah) FROM stok_riwayat r '
          'WHERE r.barang_id = s.barang_id AND r.toko_id = s.toko_id)',
        )
        .get();
    return beda.isEmpty;
  }
}

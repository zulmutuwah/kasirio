import 'package:kasir/data/data_kasirio.dart';
import 'package:kasir/data/hitungan_keranjang.dart';
import 'package:kasir/data/simpanan/simpanan_keranjang.dart';
import 'package:kasir/data/simpanan/simpanan_nota.dart';
import 'package:kasir/data/simpanan/pembaca_nota.dart';
import 'package:kasir/data/simpanan/umum.dart';
import 'package:kasir/data/tabel/pembayaran.dart';
import 'package:kasir/data/tabel/pesanan.dart';
import 'package:kasir/data/tabel/umum.dart';

import 'alat_data.dart';
import 'alat_jualan.dart';

/// Nota yang disimpan lewat jalan yang sama dengan layar bayar.
extension NotaUji on TokoUji {
  SimpananNota get notaToko => SimpananNota(data);

  KeranjangBaris baris(
    String? barangId, {
    int jumlah = 1000,
    int harga = 1000,
    int isi = 1,
    int? nominal,
    int? hargaAsal,
    int? diskonPersen,
    int? diskonRupiah,
    String nama = 'Barang uji',
  }) => KeranjangBaris(
    perangkatId: tempat.perangkatId,
    urutan: 0,
    barangId: barangId,
    nama: nama,
    satuan: barangId == null ? null : 'Pcs',
    isi: isi,
    jumlah: jumlah,
    harga: harga,
    nominal: nominal,
    hargaAsal: hargaAsal,
    diskonPersen: diskonPersen,
    diskonRupiah: diskonRupiah,
  );

  IsiKeranjang isiKeranjang(
    List<KeranjangBaris> baris, {
    String? pelangganId,
    int? diskonPersen,
    int? diskonRupiah,
    int layanan = 0,
    int pajak = 0,
    String? meja,
    String? catatan,
    String? pesananId,
    List<(String, int)> biaya = const [],
  }) => IsiKeranjang(
    Keranjang(
      perangkatId: tempat.perangkatId,
      jenis: JenisPesanan.umum,
      pelangganId: pelangganId,
      diskonPersen: diskonPersen,
      diskonRupiah: diskonRupiah,
      layananPersen: layanan,
      pajakPersen: pajak,
      meja: meja,
      catatan: catatan,
      pesananId: pesananId,
    ),
    baris: [for (final (i, b) in baris.indexed) b.copyWith(urutan: i)],
    biaya: [
      for (final (i, (nama, jumlah)) in biaya.indexed)
        KeranjangBiaya(
          perangkatId: tempat.perangkatId,
          urutan: i,
          nama: nama,
          jumlah: jumlah,
        ),
    ],
  );

  /// Tanpa [bayar], dibayar tunai dengan uang pas.
  Future<NotaLengkap> jualNota(
    IsiKeranjang isi, {
    String? id,
    Pelaku? pelaku,
    List<(JenisBayar, int)>? bayar,
    bool kasbon = false,
    int? tempoHari,
    int kelipatan = 0,
    int? total,
    SekalianNota? sekalian,
  }) async {
    final semua = total ?? isi.total(kelipatan: kelipatan).total;
    return notaToko.jual(
      tempat,
      pelaku ?? pemilik,
      PermintaanNota(
        id: id ?? idBaru(),
        isi: isi,
        total: semua,
        bayar: [
          for (final (jenis, jumlah) in bayar ?? [(JenisBayar.tunai, semua)])
            (caraBayarId: (await caraBayar(jenis)).id, jumlah: jumlah),
        ],
        kasbon: kasbon,
        tempoHari: tempoHari,
      ),
      sekalian: sekalian,
    );
  }

  Future<String> pelanggan(String nama) async {
    final id = idBaru();
    final waktu = data.sekarang();
    await data
        .into(data.tabelPelanggan)
        .insert(
          TabelPelangganCompanion.insert(
            id: id,
            usahaId: tempat.usahaId,
            nama: nama,
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
        );
    return id;
  }

  /// Shift yang sedang berjalan, tanpa uang awal.
  Future<Shift> bukaShift(
    String stafId, {
    String laci = 'Laci 1',
    String? perangkatId,
  }) async {
    final waktu = data.sekarang();
    final laciId = idBaru();
    await data
        .into(data.tabelLaci)
        .insert(
          TabelLaciCompanion.insert(
            id: laciId,
            usahaId: tempat.usahaId,
            tokoId: tempat.tokoId,
            nama: laci,
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
        );
    return data
        .into(data.tabelShift)
        .insertReturning(
          TabelShiftCompanion.insert(
            id: idBaru(),
            usahaId: tempat.usahaId,
            tokoId: tempat.tokoId,
            perangkatId: perangkatId ?? tempat.perangkatId,
            laciId: laciId,
            stafId: stafId,
            dibukaPada: waktu,
            uangAwal: 0,
            dibuatPada: waktu,
            diubahPada: waktu,
          ),
        );
  }

  Future<int> banyak(String tabel) async =>
      (await data.customSelect('SELECT count(*) n FROM $tabel').getSingle())
          .read<int>('n');

  /// Seluruh isi tabel yang disentuh penyimpanan nota.
  Future<Map<String, List<Map<String, Object?>>>> potretData() async => {
    for (final tabel in const [
      'nota',
      'nota_baris',
      'nota_modal',
      'nota_bayar',
      'nota_biaya',
      'stok',
      'stok_riwayat',
      'stok_lapisan',
      'kasbon_catatan',
      'shift_kas',
      'aktivitas',
      'keranjang',
      'keranjang_baris',
      'keranjang_biaya',
    ])
      tabel: [
        for (final b in await data.customSelect('SELECT * FROM $tabel').get())
          b.data,
      ],
  };
}

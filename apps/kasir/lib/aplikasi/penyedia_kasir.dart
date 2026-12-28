import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/data_kasirio.dart';
import '../data/simpanan/simpanan_barang.dart';
import '../data/simpanan/simpanan_kasir.dart';
import '../data/simpanan/simpanan_keranjang.dart';
import '../data/simpanan/simpanan_pelanggan.dart';
import '../data/simpanan/simpanan_potongan.dart';
import '../data/simpanan/umum.dart';
import 'penyedia.dart';

// Semuanya hanya dibaca setelah toko ada.

final penyediaSimpananKasir = Provider<SimpananKasir>(
  (ref) => SimpananKasir(ref.watch(penyediaData).requireValue),
);

final penyediaSimpananKeranjang = Provider<SimpananKeranjang>(
  (ref) => SimpananKeranjang(ref.watch(penyediaData).requireValue),
);

final penyediaSimpananPelanggan = Provider<SimpananPelanggan>(
  (ref) => SimpananPelanggan(ref.watch(penyediaData).requireValue),
);

final penyediaSimpananPotongan = Provider<SimpananPotongan>(
  (ref) => SimpananPotongan(ref.watch(penyediaData).requireValue),
);

Tempat _tempat(Ref ref) => ref.watch(penyediaTempat).requireValue!;

final penyediaPilihanKasir = StreamProvider<PilihanKasir>(
  (ref) => ref.watch(penyediaSimpananKasir).pantauPilihan(_tempat(ref)),
);

final penyediaBarangKasir = StreamProvider.autoDispose
    .family<List<BarangStok>, SaringBarang>(
      (ref, saring) =>
          ref.watch(penyediaSimpananKasir).pantau(_tempat(ref), saring),
    );

final penyediaKategoriKasir = StreamProvider.autoDispose<List<Kategori>>(
  (ref) => ref.watch(penyediaSimpananKasir).pantauKategori(_tempat(ref)),
);

final penyediaLangkahToko = StreamProvider.autoDispose<LangkahToko>(
  (ref) => ref.watch(penyediaSimpananKasir).pantauLangkah(_tempat(ref)),
);

final penyediaBawaanNota = StreamProvider<BawaanNota>(
  (ref) => ref.watch(penyediaSimpananPotongan).pantauBawaan(_tempat(ref)),
);

final penyediaDiskon = StreamProvider.autoDispose<List<Diskon>>(
  (ref) => ref.watch(penyediaSimpananPotongan).pantauDiskon(_tempat(ref)),
);

final penyediaPajak = StreamProvider.autoDispose<List<Pajak>>(
  (ref) => ref.watch(penyediaSimpananPotongan).pantauPajak(_tempat(ref)),
);

final penyediaBiaya = StreamProvider.autoDispose<List<Biaya>>(
  (ref) => ref.watch(penyediaSimpananPotongan).pantauBiaya(_tempat(ref)),
);

/// Pelanggan yang nama atau nomor HP-nya memuat teks itu.
final penyediaPelanggan = StreamProvider.autoDispose
    .family<List<Pelanggan>, String>(
      (ref, teks) =>
          ref.watch(penyediaSimpananPelanggan).pantau(_tempat(ref), teks: teks),
    );

final penyediaSatuPelanggan = StreamProvider.autoDispose
    .family<Pelanggan?, String>(
      (ref, id) =>
          ref.watch(penyediaSimpananPelanggan).pantauSatu(_tempat(ref), id),
    );

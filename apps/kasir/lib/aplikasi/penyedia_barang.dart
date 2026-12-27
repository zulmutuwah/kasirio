import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/metode_modal.dart';
import '../data/simpanan/daftar_barang.dart';
import '../data/simpanan/simpanan_barang.dart';
import '../data/simpanan/simpanan_data_barang.dart';
import '../data/simpanan/simpanan_kategori.dart';
import '../data/simpanan/simpanan_stok.dart';
import '../data/simpanan/umum.dart';
import 'penyedia.dart';

/// Barang, kategori, dan stok. Dipakai halaman Manajemen.
final penyediaSimpananStok = Provider<SimpananStok>(
  (ref) => SimpananStok(ref.watch(penyediaData).requireValue),
);

final penyediaSimpananDataBarang = Provider<SimpananDataBarang>(
  (ref) => SimpananDataBarang(ref.watch(penyediaData).requireValue),
);

final penyediaSimpananKategori = Provider<SimpananKategori>(
  (ref) => SimpananKategori(ref.watch(penyediaData).requireValue),
);

final _penyediaDaftar = Provider<DaftarBarang>(
  (ref) => DaftarBarang(ref.watch(penyediaData).requireValue),
);

Tempat _tempat(Ref ref) => ref.watch(penyediaTempat).requireValue!;

final penyediaBarang = StreamProvider.autoDispose
    .family<List<BarangStok>, PermintaanBarang>(
      (ref, minta) => ref.watch(_penyediaDaftar).pantau(_tempat(ref), minta),
      retry: (_, _) => null,
    );

final penyediaRingkasanStok = StreamProvider.autoDispose<RingkasanStok>(
  (ref) => ref.watch(_penyediaDaftar).pantauRingkasan(_tempat(ref)),
  retry: (_, _) => null,
);

/// Kosong kalau barangnya sudah dihapus.
final penyediaRincianBarang = StreamProvider.autoDispose
    .family<RincianBarang?, String>(
      (ref, id) => ref.watch(_penyediaDaftar).pantauRincian(_tempat(ref), id),
      retry: (_, _) => null,
    );

final penyediaKategori = StreamProvider.autoDispose<List<KategoriBarang>>(
  (ref) => ref.watch(penyediaSimpananKategori).pantau(_tempat(ref)),
  retry: (_, _) => null,
);

final penyediaMetodeModal = StreamProvider.autoDispose<MetodeToko>(
  (ref) => ref.watch(penyediaSimpananStok).pantauMetode(_tempat(ref)),
  retry: (_, _) => null,
);

/// `masuk` kosong berarti masuk dan keluar.
final penyediaRiwayatStok = StreamProvider.autoDispose
    .family<List<CatatanStok>, ({String barangId, bool? masuk, int paling})>(
      (ref, minta) => ref
          .watch(penyediaSimpananStok)
          .pantauRiwayat(
            _tempat(ref),
            minta.barangId,
            masuk: minta.masuk,
            paling: minta.paling,
          ),
      retry: (_, _) => null,
    );

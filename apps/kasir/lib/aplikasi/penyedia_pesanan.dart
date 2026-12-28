import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/simpanan/simpanan_barang.dart';
import '../data/simpanan/simpanan_pesanan.dart';
import 'penyedia.dart';
import 'penyedia_kasir.dart';

// Semuanya hanya dibaca setelah toko ada.

final penyediaSimpananPesanan = Provider<SimpananPesanan>(
  (ref) => SimpananPesanan(ref.watch(penyediaData).requireValue),
);

final penyediaPesanan = StreamProvider.autoDispose
    .family<List<PesananLengkap>, SaringPesanan>(
      (ref, saring) => ref
          .watch(penyediaSimpananPesanan)
          .pantau(ref.watch(penyediaTempat).requireValue!, saring),
    );

/// Banyaknya pesanan yang belum dibayar.
final penyediaBanyakPesanan = StreamProvider.autoDispose<int>(
  (ref) => ref
      .watch(penyediaSimpananPesanan)
      .pantauBanyak(ref.watch(penyediaTempat).requireValue!),
);

/// Barang di satu pesanan menurut data yang sekarang. Isiannya ID barang yang
/// disambung spasi, supaya isi yang sama tidak dibaca ulang.
final penyediaBarangPesanan = StreamProvider.autoDispose
    .family<Map<String, BarangStok>, String>(
      (ref, id) => ref
          .watch(penyediaSimpananKasir)
          .pantauIsi(
            ref.watch(penyediaTempat).requireValue!,
            id.isEmpty ? const {} : id.split(' ').toSet(),
          ),
    );

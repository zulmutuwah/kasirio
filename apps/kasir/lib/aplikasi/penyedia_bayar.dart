import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/data_kasirio.dart';
import '../data/simpanan/nomor_nota.dart';
import '../data/simpanan/pembaca_nota.dart';
import '../data/simpanan/simpanan_cara_bayar.dart';
import '../data/simpanan/simpanan_kasbon.dart';
import '../data/simpanan/simpanan_nota.dart';
import '../data/simpanan/simpanan_pengaturan.dart';
import '../data/simpanan/uang_laci.dart';
import '../data/simpanan/umum.dart';
import 'penyedia.dart';

// Semuanya hanya dibaca setelah toko ada.

final penyediaSimpananNota = Provider<SimpananNota>(
  (ref) => SimpananNota(ref.watch(penyediaData).requireValue),
);

final penyediaPembacaNota = Provider<PembacaNota>(
  (ref) => PembacaNota(ref.watch(penyediaData).requireValue),
);

final penyediaSimpananCaraBayar = Provider<SimpananCaraBayar>(
  (ref) => SimpananCaraBayar(ref.watch(penyediaData).requireValue),
);

final penyediaSimpananKasbon = Provider<SimpananKasbon>(
  (ref) => SimpananKasbon(ref.watch(penyediaData).requireValue),
);

final penyediaNomorNota = Provider<NomorNota>(
  (ref) => NomorNota(ref.watch(penyediaData).requireValue),
);

final penyediaUangLaci = Provider<UangLaci>(
  (ref) => UangLaci(ref.watch(penyediaData).requireValue),
);

final _penyediaPengaturan = Provider<SimpananPengaturan>(
  (ref) => SimpananPengaturan(ref.watch(penyediaData).requireValue),
);

Tempat _tempat(Ref ref) => ref.watch(penyediaTempat).requireValue!;

/// Semua cara bayar toko, termasuk yang dimatikan.
final penyediaCaraBayar = StreamProvider<List<CaraBayar>>(
  (ref) => ref.watch(penyediaSimpananCaraBayar).pantau(_tempat(ref)),
);

/// Sisa kasbon satu pelanggan.
final penyediaSisaKasbon = StreamProvider.autoDispose.family<int, String>(
  (ref, pelangganId) =>
      ref.watch(penyediaSimpananKasbon).pantauSisa(_tempat(ref), pelangganId),
);

/// Nomor urut nota berikutnya di perangkat ini.
final penyediaNomorUrut = StreamProvider.autoDispose<int>(
  (ref) => ref.watch(penyediaNomorNota).pantau(_tempat(ref)),
);

final penyediaUlangUrut = StreamProvider.autoDispose<UlangUrut>(
  (ref) => ref
      .watch(_penyediaPengaturan)
      .pantau(_tempat(ref), NomorNota.setelanUlang),
);

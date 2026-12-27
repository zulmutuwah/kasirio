import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/setelan_shift.dart';
import '../data/simpanan/simpanan_shift.dart';
import '../data/simpanan/umum.dart';
import 'penyedia.dart';

// Semuanya hanya dibaca setelah toko ada. Yang memakai staf menerima ID staf
// yang sedang bertugas, karena isinya tergantung izinnya.

final penyediaSimpananShift = Provider<SimpananShift>(
  (ref) => SimpananShift(ref.watch(penyediaData).requireValue),
);

Tempat _tempat(Ref ref) => ref.watch(penyediaTempat).requireValue!;

/// Shift yang menerima uang dari jualan staf itu.
final penyediaShiftBerjalan = StreamProvider.autoDispose
    .family<RincianShift?, String>(
      (ref, stafId) =>
          ref.watch(penyediaSimpananShift).pantauBerjalan(_tempat(ref), stafId),
    );

final penyediaRincianShift = StreamProvider.autoDispose
    .family<RincianShift?, ({String stafId, String shiftId})>(
      (ref, k) => ref
          .watch(penyediaSimpananShift)
          .pantauRincian(_tempat(ref), k.stafId, k.shiftId),
    );

final penyediaShiftLainnya = StreamProvider.autoDispose
    .family<List<RingkasShift>, String>(
      (ref, stafId) =>
          ref.watch(penyediaSimpananShift).pantauLainnya(_tempat(ref), stafId),
    );

final penyediaRiwayatShift = StreamProvider.autoDispose
    .family<List<RingkasShift>, ({String stafId, int paling})>(
      (ref, k) => ref
          .watch(penyediaSimpananShift)
          .pantauRiwayat(_tempat(ref), k.stafId, paling: k.paling),
    );

final penyediaLaci = StreamProvider.autoDispose<List<KeadaanLaci>>(
  (ref) => ref.watch(penyediaSimpananShift).pantauLaci(_tempat(ref)),
);

final penyediaPerluBukaShift = StreamProvider.autoDispose.family<bool, String>(
  (ref, stafId) =>
      ref.watch(penyediaSimpananShift).pantauPerluBuka(_tempat(ref), stafId),
);

final penyediaSembunyikanHitungan = StreamProvider.autoDispose<bool>(
  (ref) => ref
      .watch(penyediaSimpananShift)
      .pantauSetelan(_tempat(ref), SetelanShift.sembunyikan),
);

final penyediaIngatkanShift = StreamProvider.autoDispose<bool>(
  (ref) => ref
      .watch(penyediaSimpananShift)
      .pantauSetelan(_tempat(ref), SetelanShift.ingatkan),
);

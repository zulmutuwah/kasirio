import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/simpanan/daftar_nota.dart';
import '../data/simpanan/pembaca_nota.dart';
import '../data/simpanan/simpanan_retur.dart';
import '../data/simpanan/umum.dart';
import 'penyedia.dart';
import 'penyedia_bayar.dart';

// Semuanya hanya dibaca setelah toko ada.

final penyediaSimpananRetur = Provider<SimpananRetur>(
  (ref) => SimpananRetur(ref.watch(penyediaData).requireValue),
);

final _penyediaDaftarNota = Provider<DaftarNota>(
  (ref) => DaftarNota(ref.watch(penyediaData).requireValue),
);

Tempat _tempat(Ref ref) => ref.watch(penyediaTempat).requireValue!;

/// Batal, retur, dan sisa satu nota.
final penyediaKeadaanNota = StreamProvider.autoDispose
    .family<KeadaanNota?, String>(
      (ref, notaId) =>
          ref.watch(penyediaPembacaNota).pantauKeadaan(_tempat(ref), notaId),
    );

/// Daftar Nota untuk staf itu. Isinya tergantung izinnya.
final penyediaDaftarNota = StreamProvider.autoDispose
    .family<List<RingkasNota>, ({String stafId, PermintaanDaftarNota minta})>(
      (ref, k) => ref
          .watch(_penyediaDaftarNota)
          .pantau(_tempat(ref), k.stafId, k.minta),
    );

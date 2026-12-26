import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/data_kasirio.dart';
import '../data/hash_pin.dart';
import '../data/simpanan/simpanan_pin.dart';
import '../data/simpanan/simpanan_sesi.dart';
import '../data/simpanan/simpanan_staf.dart';
import '../data/simpanan/simpanan_toko.dart';
import '../data/simpanan/umum.dart';

/// Data di perangkat. Dibuka sekali saat aplikasi mulai.
final penyediaData = FutureProvider<DataKasirio>((ref) async {
  final data = await bukaDataKasirio();
  ref.onDispose(data.close);
  // Membaca sesuatu, supaya data yang rusak atau terlalu baru ketahuan di
  // sini, bukan di tengah jualan.
  await data.customSelect('SELECT 1').get();
  return data;
}, retry: (_, _) => null);

/// Kosong kalau toko belum dibuat.
final penyediaTempat = FutureProvider<Tempat?>(
  (ref) async => SimpananToko(await ref.watch(penyediaData.future)).tempat(),
  retry: (_, _) => null,
);

final penyediaHash = Provider<HashPin>((_) => const HashArgon2());

final penyediaSimpananToko = Provider<SimpananToko>(
  (ref) => SimpananToko(ref.watch(penyediaData).requireValue),
);

final penyediaSimpananPin = Provider<SimpananPin>(
  (ref) => SimpananPin(
    ref.watch(penyediaData).requireValue,
    hash: ref.watch(penyediaHash),
  ),
);

final penyediaSimpananStaf = Provider<SimpananStaf>(
  (ref) => SimpananStaf(
    ref.watch(penyediaData).requireValue,
    hash: ref.watch(penyediaHash),
  ),
);

final penyediaSimpananSesi = Provider<SimpananSesi>(
  (ref) => SimpananSesi(
    ref.watch(penyediaData).requireValue,
    hash: ref.watch(penyediaHash),
  ),
);

/// Yang sedang bertugas. Kosong kalau terkunci.
final penyediaPetugas = StreamProvider<Staf?>(
  (ref) => ref.watch(penyediaSimpananSesi).pantau(),
  retry: (_, _) => null,
);

/// Hanya dibaca setelah toko ada.
final penyediaToko = StreamProvider<Toko?>(
  (ref) => ref
      .watch(penyediaSimpananToko)
      .pantau(ref.watch(penyediaTempat).requireValue!.tokoId),
);

/// Semua staf yang belum dihapus, termasuk yang tidak aktif.
final penyediaDaftarStaf = StreamProvider<List<Staf>>(
  (ref) => ref
      .watch(penyediaSimpananStaf)
      .pantau(ref.watch(penyediaTempat).requireValue!.usahaId),
);

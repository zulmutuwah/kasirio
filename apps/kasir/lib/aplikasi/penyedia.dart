import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/data_kasirio.dart';
import '../data/simpanan/simpanan_pin.dart';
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

final penyediaSimpananToko = Provider<SimpananToko>(
  (ref) => SimpananToko(ref.watch(penyediaData).requireValue),
);

final penyediaSimpananPin = Provider<SimpananPin>(
  (ref) => SimpananPin(ref.watch(penyediaData).requireValue),
);

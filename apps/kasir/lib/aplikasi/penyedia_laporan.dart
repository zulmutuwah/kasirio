import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;

import '../data/simpanan/pembaca_laporan.dart';
import '../data/simpanan/umum.dart';
import 'penyedia.dart';

// Semuanya hanya dibaca setelah toko ada. `stafId` pertama adalah ID yang
// sedang bertugas, karena isinya tergantung izinnya.

final penyediaPembacaLaporan = Provider<PembacaLaporan>(
  (ref) => PembacaLaporan(ref.watch(penyediaData).requireValue),
);

Tempat _tempat(Ref ref) => ref.watch(penyediaTempat).requireValue!;

/// Tanggal hari ini menurut jam perangkat di toko. Berganti sendiri lewat
/// tengah malam, juga setelah perangkatnya tidur.
final penyediaHariIni = NotifierProvider.autoDispose<HariIni, DateTime>(
  HariIni.new,
);

class HariIni extends Notifier<DateTime> {
  @override
  DateTime build() {
    final data = ref.watch(penyediaData).requireValue;
    DateTime baca() {
      final kini = data.sekarang().toLocal();
      return DateTime(kini.year, kini.month, kini.day);
    }

    final jam = Timer.periodic(
      const Duration(minutes: 1),
      (_) => state = baca(),
    );
    ref.onDispose(jam.cancel);
    return baca();
  }
}

typedef KunciLaporan = ({String stafId, MintaLaporan minta});

final penyediaLaporanPenjualan = StreamProvider.autoDispose
    .family<LaporanPenjualan, KunciLaporan>(
      (ref, k) => ref
          .watch(penyediaPembacaLaporan)
          .pantauPenjualan(_tempat(ref), k.stafId, k.minta),
      retry: (_, _) => null,
    );

final penyediaKasbonDekat = StreamProvider.autoDispose
    .family<List<KasbonDekat>, String>(
      (ref, stafId) =>
          ref.watch(penyediaPembacaLaporan).pantauKasbon(_tempat(ref), stafId),
      retry: (_, _) => null,
    );

final penyediaPilihanSaring = StreamProvider.autoDispose
    .family<PilihanSaring, String>(
      (ref, stafId) =>
          ref.watch(penyediaPembacaLaporan).pantauPilihan(_tempat(ref), stafId),
      retry: (_, _) => null,
    );

final penyediaLaporanShift = StreamProvider.autoDispose
    .family<
      LaporanShift,
      ({String stafId, Masa masa, String? kasirId, int paling})
    >(
      (ref, k) => ref
          .watch(penyediaPembacaLaporan)
          .pantauShift(
            _tempat(ref),
            k.stafId,
            masa: k.masa,
            kasirId: k.kasirId,
            paling: k.paling,
          ),
      retry: (_, _) => null,
    );

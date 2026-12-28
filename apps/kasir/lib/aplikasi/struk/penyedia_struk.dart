import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data_kasirio.dart';
import '../../data/setelan_struk.dart';
import '../../data/simpanan/pembaca_nota.dart';
import '../../data/simpanan/simpanan_printer.dart';
import '../../data/simpanan/simpanan_struk.dart';
import '../../data/simpanan/umum.dart';
import '../penyedia.dart';
import '../penyedia_bayar.dart';
import 'pencetak.dart';

// Semuanya hanya dibaca setelah toko ada.

final penyediaSimpananPrinter = Provider<SimpananPrinter>(
  (ref) => SimpananPrinter(ref.watch(penyediaData).requireValue),
);

final penyediaSimpananStruk = Provider<SimpananStruk>(
  (ref) => SimpananStruk(ref.watch(penyediaData).requireValue),
);

final penyediaPencetak =
    NotifierProvider<Pencetak, Map<String, PekerjaanCetak>>(Pencetak.new);

Tempat _tempat(Ref ref) => ref.watch(penyediaTempat).requireValue!;

/// Printer di perangkat ini. Yang utama lebih dulu.
final penyediaPrinter = StreamProvider<List<Printer>>(
  (ref) => ref.watch(penyediaSimpananPrinter).pantau(_tempat(ref)),
);

final penyediaSetelanStruk = StreamProvider<SetelanStruk>(
  (ref) => ref.watch(penyediaSimpananStruk).pantauSetelan(_tempat(ref)),
);

/// Struk Belum Tercetak di perangkat ini.
final penyediaStrukBelum = StreamProvider<List<StrukBelum>>(
  (ref) => ref
      .watch(penyediaSimpananStruk)
      .pantauBelum(
        _tempat(ref),
        ref.watch(penyediaPetugas.select((p) => p.value?.id)),
      ),
);

final penyediaRiwayatCetak = StreamProvider.autoDispose
    .family<RiwayatCetak, String>(
      (ref, notaId) =>
          ref.watch(penyediaSimpananStruk).pantauRiwayat(_tempat(ref), notaId),
    );

/// Kosong kalau notanya tidak ada di toko ini. Nota tidak pernah berubah, jadi
/// cukup dibaca sekali.
final penyediaNota = FutureProvider.autoDispose.family<NotaLengkap?, String>(
  (ref, notaId) => ref.watch(penyediaPembacaNota).ambil(_tempat(ref), notaId),
);

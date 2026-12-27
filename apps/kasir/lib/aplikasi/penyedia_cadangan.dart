import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/cadangan/ruang_nota.dart';
import '../data/setelan_ruang.dart';
import '../data/simpanan/simpanan_cadangan.dart';
import '../data/simpanan/simpanan_pengaturan.dart';
import '../data/simpanan/umum.dart';
import '../perangkat/bagikan.dart';
import '../perangkat/penyimpanan.dart';
import 'penyedia.dart';

// Selain bagian perangkat, semuanya hanya dibaca setelah toko ada.

final penyediaBagikanFile = Provider<Future<bool> Function(String jalur)>(
  (_) => bagikanFile,
);

final penyediaBacaRuang = Provider<Future<Ruang?> Function()>((_) => bacaRuang);

final penyediaSimpananCadangan = Provider<SimpananCadangan>(
  (ref) => SimpananCadangan(ref.watch(penyediaData).requireValue),
);

Tempat _tempat(Ref ref) => ref.watch(penyediaTempat).requireValue!;

/// Kapan pemilik terakhir menyimpan cadangan.
final penyediaCadanganTerakhir = StreamProvider<DateTime?>(
  (ref) => ref.watch(penyediaSimpananCadangan).pantauTerakhir(_tempat(ref)),
);

/// Sudah waktunya diingatkan menyimpan cadangan.
final penyediaPengingatCadangan = StreamProvider<bool>(
  (ref) => ref.watch(penyediaSimpananCadangan).pantauPengingat(_tempat(ref)),
);

typedef CadanganOtomatis = ({String jalur, DateTime waktu, int ukuran});

/// Cadangan yang dibuat sendiri sebelum versi baru, terbaru lebih dulu.
final penyediaCadanganOtomatis =
    FutureProvider.autoDispose<List<CadanganOtomatis>>((ref) async {
      final tempat = await ref.watch(penyediaTempatCadangan.future);
      return [
        for (final c in await tempat.otomatis())
          (jalur: c.file.path, waktu: c.waktu, ukuran: c.ukuran),
      ];
    }, retry: (_, _) => null);

/// Sisa penyimpanan. Dibaca ulang setiap ada nota baru dan setiap aplikasi
/// dibuka lagi. Ruang khusus nota diisi lagi di sini kalau sempat terpakai.
final penyediaRuang = StreamProvider<Ruang?>((ref) {
  final data = ref.watch(penyediaData).requireValue;
  final baca = ref.watch(penyediaBacaRuang);
  final pantau = AppLifecycleListener(onResume: ref.invalidateSelf);
  ref.onDispose(pantau.dispose);
  return data.setiapBerubah({data.tabelNota}, () async {
    final ruang = await baca();
    if (ruang == null) return null;
    final khusus = await ref.read(penyediaRuangNota.future);
    final sebelum = await khusus.tersisih();
    await khusus.sisihkan(ruang.bebas);
    return await khusus.tersisih() == sebelum ? ruang : await baca();
  });
}, retry: (_, _) => null);

enum KeadaanRuang { cukup, sedikit, genting }

KeadaanRuang keadaanRuang(int bebas) => bebas < batasRuangGenting
    ? KeadaanRuang.genting
    : bebas < batasRuangSedikit
    ? KeadaanRuang.sedikit
    : KeadaanRuang.cukup;

/// Pengingat untuk keadaan itu perlu tampil. Waktunya diperiksa lagi setiap
/// ada nota baru, supaya muncul lagi walaupun aplikasinya tidak pernah ditutup.
final penyediaIngatRuang = StreamProvider.family<bool, KeadaanRuang>((
  ref,
  keadaan,
) {
  final data = ref.watch(penyediaData).requireValue;
  final tempat = _tempat(ref);
  final bebas = ref.watch(penyediaRuang).value?.bebas;
  if (bebas == null || keadaanRuang(bebas) != keadaan) {
    return Stream.value(false);
  }
  return data.setiapBerubah({data.tabelNota, data.tabelPengaturan}, () async {
    final ditunda = await SimpananPengaturan(data)
        .ambil(tempat, setelanRuangDitunda(keadaan));
    // Jam perangkat bisa dimundurkan, jadi selisihnya tidak bertanda.
    final sejak = data.sekarang().difference(
      DateTime.fromMillisecondsSinceEpoch(ditunda),
    );
    return sejak.abs() >= SetelanRuang.jeda;
  }).distinct();
});

Setelan<int> setelanRuangDitunda(KeadaanRuang keadaan) =>
    keadaan == KeadaanRuang.genting
    ? SetelanRuang.gentingDitunda
    : SetelanRuang.sedikitDitunda;

/// Yang dipakai Kasirio di perangkat ini, dalam byte.
typedef PakaiRuang = ({int data, int khusus});

final penyediaPakaiRuang = FutureProvider.autoDispose<PakaiRuang>((ref) async {
  final tempat = await ref.watch(penyediaTempatCadangan.future);
  final khusus = await ref.watch(penyediaRuangNota.future);
  return (data: await tempat.ukuranData(), khusus: await khusus.tersisih());
}, retry: (_, _) => null);

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/data_kasirio.dart';
import '../../data/simpanan/umum.dart';
import '../../data/tabel/printer.dart';
import '../../perangkat/esc_pos.dart';
import '../../perangkat/printer.dart';
import '../penyedia.dart';
import '../penyedia_bayar.dart';
import 'penyedia_struk.dart';
import 'susunan_struk.dart';

enum TahapCetak { jalan, terkirim, gagal }

/// Pencetakan terakhir struk satu nota, sejak aplikasi dibuka.
class PekerjaanCetak {
  const PekerjaanCetak(
    this.printer, {
    required this.lembar,
    this.tahap = TahapCetak.jalan,
    this.sebab,
    this.ulang = false,
  });

  final Printer printer;
  final int lembar;
  final TahapCetak tahap;

  /// Terisi kalau gagal.
  final SebabGagalCetak? sebab;

  /// Struknya sudah pernah terkirim sebelum ini.
  final bool ulang;
}

/// Mencetak di belakang layar, jadi kasir tidak pernah menunggu printer.
///
/// Satu printer mengerjakan satu cetakan pada satu waktu. Isinya: keadaan
/// setiap nota yang dicetak, menurut ID notanya.
class Pencetak extends Notifier<Map<String, PekerjaanCetak>> {
  final _antre = <String, Future<void>>{};

  @override
  Map<String, PekerjaanCetak> build() => const {};

  /// Mencetak struk satu nota dan mencatat hasilnya. Tidak pernah melempar
  /// kesalahan: hasilnya ada di [PekerjaanCetak.tahap].
  ///
  /// Kalau struk yang sama masih berjalan, yang baru diabaikan.
  Future<PekerjaanCetak> cetakNota(
    Tempat tempat,
    Pelaku pelaku,
    String notaId,
    Printer printer, {
    int? lembar,
  }) async {
    final lama = state[notaId];
    if (lama != null && lama.tahap == TahapCetak.jalan) return lama;
    final banyak = lembar ?? printer.lembar;
    _tulis(notaId, PekerjaanCetak(printer, lembar: banyak));

    final hasil = await _bergiliran(printer.id, () async {
      final simpanan = ref.read(penyediaSimpananStruk);
      var ulang = false;
      SebabGagalCetak? sebab;
      try {
        await simpanan.pastikanBolehCetak(tempat, pelaku);
        final nota = await ref.read(penyediaPembacaNota).ambil(tempat, notaId);
        if (nota == null) throw const GagalCetak(SebabGagalCetak.lain);
        ulang = (await simpanan.riwayat(tempat, notaId)).pernah;
        await _kirim(
          printer,
          susunStruk(
            nota,
            toko: await ref.read(penyediaSimpananToko).toko(tempat),
            lebar: printer.hurufPerBaris,
            setelan: await simpanan.setelan(tempat),
            cetakUlang: ulang,
          ),
          banyak,
        );
      } on GagalCetak catch (e) {
        sebab = e.sebab;
      } on Object {
        sebab = SebabGagalCetak.lain;
      }
      try {
        await simpanan.catat(
          tempat,
          pelaku,
          notaId,
          printerId: printer.id,
          lembar: banyak,
          sebab: sebab,
        );
      } on Object {
        // Struknya sudah terlanjur dikirim atau gagal. Yang dilihat kasir
        // tetap harus yang sebenarnya terjadi.
      }
      return PekerjaanCetak(
        printer,
        lembar: banyak,
        tahap: sebab == null ? TahapCetak.terkirim : TahapCetak.gagal,
        sebab: sebab,
        ulang: ulang,
      );
    });
    _tulis(notaId, hasil);
    return hasil;
  }

  /// Mencetak setelah nota selesai, kalau printer utamanya diatur begitu.
  Future<void> cetakOtomatis(
    Tempat tempat,
    Pelaku pelaku,
    String notaId,
  ) async {
    final utama = (await ref.read(penyediaSimpananPrinter).semua(tempat))
        .where((p) => p.utama && p.cetakOtomatis)
        .firstOrNull;
    if (utama == null || !ref.mounted) return;
    await cetakNota(tempat, pelaku, notaId, utama);
  }

  /// Mencetak yang bukan nota, misalnya cetak percobaan atau rekap shift.
  /// Tidak dicatat, dan melempar [GagalCetak] kalau tidak sampai.
  Future<void> cetakBaris(
    Printer printer,
    List<BarisCetak> baris, {
    int lembar = 1,
  }) => _bergiliran(printer.id, () => _kirim(printer, baris, lembar));

  /// Melempar [GagalCetak] kalau printernya tidak siap.
  Future<void> periksa(Printer printer) =>
      _bergiliran(printer.id, () => _jalur(printer).periksa(printer.alamat));

  Future<void> _kirim(Printer printer, List<BarisCetak> baris, int lembar) =>
      _jalur(printer).kirim(
        printer.alamat,
        perintahCetak(
          baris,
          lembar: lembar,
          barisKosong: printer.barisKosong,
          // Printer 58 mm hampir tidak pernah punya pemotong, dan sebagian
          // malah mencetak perintahnya sebagai huruf.
          potong: printer.lebarKertas >= 80,
        ),
      );

  JalurPrinter _jalur(Printer printer) =>
      ref.read(penyediaJalurPrinter)[printer.sambungan] ??
      (throw const GagalCetak(SebabGagalCetak.tidakTersambung));

  Future<T> _bergiliran<T>(String printerId, Future<T> Function() tugas) {
    final sebelum = _antre[printerId] ?? Future<void>.value();
    final hasil = sebelum.then((_) => tugas());
    _antre[printerId] = hasil.then<void>((_) {}, onError: (Object _) {});
    return hasil;
  }

  void _tulis(String notaId, PekerjaanCetak pekerjaan) {
    if (!ref.mounted) return;
    final baru = {...state}
      ..remove(notaId)
      ..[notaId] = pekerjaan;
    // Hanya yang terakhir yang mungkin masih dilihat kasir.
    if (baru.length > 50) baru.remove(baru.keys.first);
    state = baru;
  }
}

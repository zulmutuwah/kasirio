import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia.dart';
import '../../aplikasi/struk/penyedia_struk.dart';
import '../../aplikasi/struk/susunan_struk.dart';
import '../../data/data_kasirio.dart';
import '../../data/izin.dart';
import '../../data/simpanan/pembaca_nota.dart';
import '../../data/simpanan/umum.dart';
import '../../data/tabel/printer.dart';
import '../../perangkat/bagikan.dart';
import '../../perangkat/esc_pos.dart';
import '../../perangkat/printer.dart';
import '../../tampilan/tampilan.dart';
import 'layar_printer.dart';
import 'lembar_struk.dart';

/// Bisa diganti di test, karena membuka aplikasi lain.
final penyediaBagikanGambar =
    Provider<Future<void> Function(Uint8List png, {required String nama})>(
      (_) => bagikanGambar,
    );

String tulisKertas(Printer p) => '${p.sambungan.nama}, ${p.lebarKertas} mm';

/// Apa yang terjadi dan langkah berikutnya.
String tulisSebab(Printer p, SebabGagalCetak sebab) => switch (sebab) {
  SebabGagalCetak.kertasHabis =>
    'Kertas di ${p.nama} habis. Ganti kertasnya, lalu cetak lagi.',
  SebabGagalCetak.bluetoothMati =>
    'Bluetooth perangkat ini mati, jadi ${p.nama} tidak tersambung.',
  SebabGagalCetak.izinDitolak =>
    'Kasirio belum diizinkan memakai ${p.nama}. Izinkan dulu, lalu cetak '
        'lagi.',
  SebabGagalCetak.tidakTersambung =>
    '${p.nama} tidak tersambung. Pastikan printernya menyala '
        '${p.sambungan == Sambungan.jaringan ? 'dan satu jaringan' : 'dan dekat'}.',
  SebabGagalCetak.lain =>
    'Struknya belum bisa dikirim ke ${p.nama}. Coba cetak lagi.',
};

/// Mulai mencetak tanpa menunggu printernya. Keadaannya tampil di
/// `StatusStruk`. Tanpa [printer], memakai printer utama.
Future<void> mulaiCetak(
  BuildContext context,
  String notaId, {
  Printer? printer,
  int? lembar,
}) async {
  final wadah = ProviderScope.containerOf(context, listen: false);
  final petugas = wadah.read(penyediaPetugas).value;
  if (petugas == null) return;
  if (printer == null) {
    final semua = await wadah
        .read(penyediaSimpananPrinter)
        .semua(wadah.read(penyediaTempat).requireValue!);
    if (semua.isEmpty) {
      if (context.mounted) await _belumAda(context, petugas);
      return;
    }
    printer = semua.first;
  }
  unawaited(
    wadah
        .read(penyediaPencetak.notifier)
        .cetakNota(
          wadah.read(penyediaTempat).requireValue!,
          Pelaku(petugas.id),
          notaId,
          printer,
          lembar: lembar,
        ),
  );
}

/// Mencetak yang bukan nota di printer utama, misalnya rekap shift. [baris]
/// menyusun isinya selebar kertasnya. Hasilnya langsung dikabarkan.
Future<void> cetakLembar(
  BuildContext context,
  String nama,
  List<String> Function(int lebar) baris,
) async {
  final wadah = ProviderScope.containerOf(context, listen: false);
  final printer =
      (await wadah
              .read(penyediaSimpananPrinter)
              .semua(wadah.read(penyediaTempat).requireValue!))
          .firstOrNull;
  if (printer == null) {
    if (context.mounted) await bukaPrinter(context);
    return;
  }
  String kabar;
  try {
    await wadah.read(penyediaPencetak.notifier).cetakBaris(printer, [
      for (final b in baris(printer.hurufPerBaris)) BarisCetak(b),
    ]);
    kabar = '$nama dikirim ke ${printer.nama}.';
  } on GagalCetak catch (e) {
    kabar = tulisSebab(printer, e.sebab);
  }
  if (context.mounted) kabari(context, kabar);
}

Future<void> _belumAda(BuildContext context, Staf petugas) async {
  final bisaAtur = petugas.peran.bolehAturPrinter;
  final tambah = await bukaDialog<bool>(
    context,
    judul: 'Belum ada printer',
    isi: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          'Notanya tetap tersimpan. Struknya bisa dibagikan ke pembeli, atau '
          'dicetak setelah printernya ada'
          '${bisaAtur ? '.' : '. Printer ditambahkan oleh pemilik.'}',
          style: Huruf.isi,
        ),
        if (bisaAtur)
          Tombol('Atur printer', ditekan: () => Navigator.of(context).pop(true))
        else
          Tombol('Tutup', ditekan: () => Navigator.of(context).pop()),
      ],
    ),
  );
  if (tambah == true && context.mounted) await bukaPrinter(context);
}

/// Mencetak satu struk ini di printer lain. Printer utama tidak berubah.
Future<void> pakaiPrinterLain(
  BuildContext context,
  String notaId, {
  int? lembar,
}) async {
  final wadah = ProviderScope.containerOf(context, listen: false);
  final semua = await wadah
      .read(penyediaSimpananPrinter)
      .semua(wadah.read(penyediaTempat).requireValue!);
  if (!context.mounted) return;
  final dipilih = await bukaDialog<Printer>(
    context,
    judul: 'Pilih printer',
    isi: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          'Hanya untuk struk ini. Printer utama tidak berubah.',
          style: Huruf.isi,
        ),
        Kartu(
          isi: [
            for (final p in semua)
              Baris(
                p.nama,
                keterangan: '${tulisKertas(p)}${p.utama ? ', utama' : ''}',
                ditekan: () => Navigator.of(context).pop(p),
              ),
          ],
        ),
      ],
    ),
  );
  if (dipilih != null && context.mounted) {
    await mulaiCetak(context, notaId, printer: dipilih, lembar: lembar);
  }
}

/// Membuka pilihan berbagi dengan gambar struknya. Tidak dihitung sebagai
/// struk yang sudah dicetak.
Future<void> bagikanStruk(BuildContext context, NotaLengkap nota) async {
  final wadah = ProviderScope.containerOf(context, listen: false);
  final tempat = wadah.read(penyediaTempat).requireValue!;
  final png = await gambarStruk(
    susunStruk(
      nota,
      toko: await wadah.read(penyediaSimpananToko).toko(tempat),
      lebar: lebarStrukBawaan,
      setelan: await wadah.read(penyediaSimpananStruk).setelan(tempat),
    ),
  );
  await wadah.read(penyediaBagikanGambar)(
    png,
    nama: 'Struk ${nota.nota.nomor}',
  );
}

Future<void> bukaPrinter(BuildContext context) {
  final wadah = ProviderScope.containerOf(context, listen: false);
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => LayarPrinter(
        tempat: wadah.read(penyediaTempat).requireValue!,
        petugas: wadah.read(penyediaPetugas).requireValue!,
      ),
    ),
  );
}

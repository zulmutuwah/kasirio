import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/simpanan/simpanan_pin.dart';
import '../data/simpanan/umum.dart';
import '../fitur/awal/alur_lupa_pin.dart';
import '../fitur/awal/alur_pin.dart';
import '../tampilan/tampilan.dart';
import 'isi_pin.dart';
import 'penyedia.dart';

/// Meminta persetujuan pemilik dengan PIN. Kosong kalau dibatalkan.
///
/// [untuk] melanjutkan kalimat "Untuk ...", misalnya "membatalkan nota". Kalau
/// PIN belum dibuat atau lupa, PIN dibuat dulu, lalu tindakannya dilanjutkan.
Future<BuktiPemilik?> mintaPinPemilik(
  BuildContext context,
  WidgetRef ref,
  Tempat tempat, {
  required String untuk,
}) async {
  final pemilik = await ref.read(penyediaSimpananPin).pemilik(tempat);
  if (!context.mounted) return null;
  if (pemilik.pinHash == null) {
    return _buka(
      context,
      (tutup) => AlurPin(
        tempat: tempat,
        tujuan: PinDibutuhkan(untuk),
        kembali: () => tutup(null),
        selesai: tutup,
      ),
    );
  }

  final jawaban = await bukaDialog<_Jawaban>(
    context,
    judul: 'PIN pemilik',
    isi: (context) {
      final simpanan = ref.read(penyediaSimpananPin);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text('Untuk $untuk.', style: Huruf.isi),
          IsiPin(
            tombol: 'Lanjut',
            periksa: (pin) => simpanan.periksaPin(tempat, pin),
            sisaTunggu: () => simpanan.sisaTunggu(tempat),
            cocok: (bukti) => Navigator.of(context).pop(_Benar(bukti)),
            lupa: () => Navigator.of(context).pop(const _Lupa()),
          ),
        ],
      );
    },
  );
  if (!context.mounted) return null;
  return switch (jawaban) {
    null => null,
    _Benar(:final bukti) => bukti,
    _Lupa() => bukaLupaPin(context, tempat),
  };
}

Future<BuktiPemilik?> bukaLupaPin(BuildContext context, Tempat tempat) => _buka(
  context,
  (tutup) =>
      AlurLupaPin(tempat: tempat, selesai: tutup, kembali: () => tutup(null)),
);

/// Membuat PIN pemilik, atau menggantinya setelah PIN lama diisi.
Future<void> gantiPinPemilik(
  BuildContext context,
  WidgetRef ref,
  Tempat tempat,
) async {
  final bukti = await _buktiPinLama(
    context,
    ref,
    tempat,
    untuk: 'mengganti PIN',
  );
  if (bukti == null || !context.mounted) return;
  await _buka(
    context,
    (tutup) => AlurPin(
      tempat: tempat,
      tujuan: PinDibuatUlang(bukti),
      kembali: () => tutup(null),
      selesai: tutup,
    ),
  );
}

/// Meminta PIN, lalu mengganti kode pemulihannya.
Future<void> buatKodePemulihanBaru(
  BuildContext context,
  WidgetRef ref,
  Tempat tempat,
) async {
  final bukti = await _buktiPinLama(
    context,
    ref,
    tempat,
    untuk: 'membuat kode pemulihan baru',
  );
  if (bukti == null || !context.mounted) return;
  final PinBaru baru;
  try {
    baru = await ref.read(penyediaSimpananPin).buatKodeBaru(tempat, bukti);
  } on Exception {
    if (context.mounted) kabari(context, 'Kode belum dibuat. Coba lagi.');
    return;
  }
  if (!context.mounted) return;
  await _buka(
    context,
    (tutup) =>
        AlurPin(tempat: tempat, tujuan: KodeDiganti(baru), selesai: tutup),
  );
}

/// Kosong juga kalau PIN baru saja dibuat di tengah jalan, misalnya lewat Lupa
/// PIN. PIN dan kodenya sudah baru, jadi tidak perlu diganti dua kali.
Future<BuktiPemilik?> _buktiPinLama(
  BuildContext context,
  WidgetRef ref,
  Tempat tempat, {
  required String untuk,
}) async {
  final simpanan = ref.read(penyediaSimpananPin);
  final sebelum = await simpanan.pemilik(tempat);
  if (!context.mounted) return null;
  final bukti = await mintaPinPemilik(context, ref, tempat, untuk: untuk);
  final sesudah = await simpanan.pemilik(tempat);
  return sesudah.pinHash == sebelum.pinHash ? bukti : null;
}

Future<BuktiPemilik?> _buka(
  BuildContext context,
  Widget Function(ValueChanged<BuktiPemilik?> tutup) halaman,
) => Navigator.of(context).push(
  MaterialPageRoute<BuktiPemilik>(
    builder: (context) => halaman((bukti) => Navigator.of(context).pop(bukti)),
  ),
);

sealed class _Jawaban {
  const _Jawaban();
}

class _Benar extends _Jawaban {
  const _Benar(this.bukti);

  final BuktiPemilik bukti;
}

class _Lupa extends _Jawaban {
  const _Lupa();
}

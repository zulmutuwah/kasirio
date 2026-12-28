import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/data_kasirio.dart';
import '../data/simpanan/simpanan_pin.dart';
import '../data/simpanan/umum.dart';
import '../data/tabel/staf.dart';
import '../fitur/awal/alur_pin.dart';
import '../fitur/awal/layar_lupa_pin.dart';
import '../tampilan/tampilan.dart';
import 'isi_pin.dart';
import 'penyedia.dart';

/// Pemilik sudah setuju. [bukti] kosong kalau pemilik belum punya PIN.
typedef IzinPemilik = ({BuktiPemilik? bukti});

/// Meminta persetujuan pemilik dengan PIN. Kosong kalau dibatalkan atau lupa.
///
/// [untuk] melanjutkan kalimat "Untuk ...", misalnya "membatalkan nota".
Future<BuktiPemilik?> mintaPinPemilik(
  BuildContext context,
  WidgetRef ref,
  Tempat tempat, {
  required String untuk,
}) async {
  final pemilik = await ref.read(penyediaSimpananPin).pemilik(tempat);
  if (!context.mounted) return null;
  if (pemilik.pinHash == null) {
    // Staf baru bisa ditambah setelah PIN ada. Kalau sampai terjadi, PIN tidak
    // boleh dibuat dari sini, karena yang memegang perangkat bisa siapa saja.
    kabari(context, 'PIN pemilik belum dibuat. Minta pemilik membuatnya dulu.');
    return null;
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
  switch (jawaban) {
    case null:
      return null;
    case _Benar(:final bukti):
      return bukti;
    case _Lupa():
      await bukaLupaPin(context, tempat);
      return null;
  }
}

/// Seperti [mintaPinPemilik], tetapi pemilik yang belum punya PIN cukup
/// menekan [tombol] setelah membaca [tanya]. Tanpa [tanya], langsung setuju.
Future<IzinPemilik?> mintaIzinPemilik(
  BuildContext context,
  WidgetRef ref,
  Tempat tempat, {
  required Staf petugas,
  required String untuk,
  ({String judul, String isi, String tombol})? tanya,
}) async {
  final pemilik = await ref.read(penyediaSimpananPin).pemilik(tempat);
  if (!context.mounted) return null;
  if (pemilik.pinHash == null && petugas.peran == Peran.pemilik) {
    if (tanya == null) return (bukti: null);
    final setuju = await bukaDialog<bool>(
      context,
      judul: tanya.judul,
      isi: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(tanya.isi, style: Huruf.isi),
          Tombol(tanya.tombol, ditekan: () => Navigator.of(context).pop(true)),
        ],
      ),
    );
    return setuju ?? false ? (bukti: null) : null;
  }
  final bukti = await mintaPinPemilik(context, ref, tempat, untuk: untuk);
  return bukti == null ? null : (bukti: bukti);
}

/// `true` kalau pemakai mau memilih orang lain di layar Ganti kasir.
Future<bool> bukaLupaPin(BuildContext context, Tempat tempat) async =>
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(builder: (_) => LayarLupaPin(tempat: tempat)),
    ) ??
    false;

/// Membuat PIN pemilik yang pertama. `false` kalau tidak jadi.
Future<bool> buatPinPemilik(
  BuildContext context,
  Tempat tempat,
  Pelaku pelaku, {
  bool untukStaf = false,
}) => _bukaAlurPin(context, tempat, PinPertama(pelaku, untukStaf: untukStaf));

/// Mengganti PIN pemilik setelah PIN lama diisi.
Future<void> gantiPinPemilik(
  BuildContext context,
  WidgetRef ref,
  Tempat tempat,
) async {
  final bukti = await mintaPinPemilik(
    context,
    ref,
    tempat,
    untuk: 'mengganti PIN',
  );
  if (bukti == null || !context.mounted) return;
  await _bukaAlurPin(context, tempat, PinDiganti(bukti));
}

Future<bool> _bukaAlurPin(
  BuildContext context,
  Tempat tempat,
  TujuanPin tujuan,
) async =>
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (context) => AlurPin(
          tempat: tempat,
          tujuan: tujuan,
          selesai: (_) => Navigator.of(context).pop(true),
          kembali: () => Navigator.of(context).pop(false),
        ),
      ),
    ) ??
    false;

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

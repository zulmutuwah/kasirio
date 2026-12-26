import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:material_ui/material_ui.dart';

import '../data/simpanan/simpanan_pin.dart';
import '../data/simpanan/umum.dart';
import '../fitur/awal/alur_lupa_pin.dart';
import '../fitur/awal/alur_pin.dart';
import '../tampilan/tampilan.dart';
import 'penyedia.dart';
import 'tunggu_coba.dart';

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
    isi: (_) => _IsiPin(tempat: tempat, untuk: untuk),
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

/// Meminta PIN, lalu mengganti kode pemulihannya.
Future<void> buatKodePemulihanBaru(
  BuildContext context,
  WidgetRef ref,
  Tempat tempat,
) async {
  final bukti = await mintaPinPemilik(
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

class _IsiPin extends ConsumerStatefulWidget {
  const _IsiPin({required this.tempat, required this.untuk});

  final Tempat tempat;
  final String untuk;

  @override
  ConsumerState<_IsiPin> createState() => _IsiPinState();
}

class _IsiPinState extends ConsumerState<_IsiPin> with TungguCoba {
  String _pin = '';
  String? _salah;
  bool _memeriksa = false;

  @override
  void initState() {
    super.initState();
    _periksaTunggu();
  }

  Future<void> _periksaTunggu() async {
    final sisa = await ref.read(penyediaSimpananPin).sisaTunggu(widget.tempat);
    if (mounted) mulaiTunggu(sisa);
  }

  Future<void> _periksa() async {
    if (_memeriksa || detikTunggu > 0 || _pin.length < pinTerpendek) return;
    setState(() => _memeriksa = true);
    HasilPeriksa? hasil;
    try {
      hasil = await ref
          .read(penyediaSimpananPin)
          .periksaPin(widget.tempat, _pin);
    } on Exception {
      hasil = null;
    }
    if (!mounted) return;
    if (hasil case Cocok(:final bukti)) {
      Navigator.of(context).pop(_Benar(bukti));
      return;
    }
    setState(() {
      _memeriksa = false;
      _pin = '';
      switch (hasil) {
        case TidakCocok(:final sisaCoba) when sisaCoba <= 2:
          _salah = 'PIN salah.${pesanSisaCoba(sisaCoba)}';
        case TidakCocok():
          _salah = 'PIN salah. Coba lagi.';
        case HarusMenunggu(:final sisa):
          _salah = null;
          mulaiTunggu(sisa);
        default:
          _salah = 'PIN belum bisa diperiksa. Coba lagi.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final menunggu = detikTunggu > 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text('Untuk ${widget.untuk}.', style: Huruf.isi),
        TombolPin(
          pin: _pin,
          aktif: !menunggu && !_memeriksa,
          berubah: (v) => setState(() {
            _pin = v;
            _salah = null;
          }),
          salah: menunggu
              ? 'Tunggu $detikTunggu detik, lalu coba lagi.'
              : _salah,
          selesai: _periksa,
        ),
        Tombol(
          _memeriksa ? 'Memeriksa...' : 'Lanjut',
          ditekan: menunggu || _memeriksa || _pin.length < pinTerpendek
              ? null
              : _periksa,
        ),
        Tombol(
          'Lupa PIN',
          jenis: JenisTombol.tautan,
          ditekan: () => Navigator.of(context).pop(const _Lupa()),
        ),
      ],
    );
  }
}

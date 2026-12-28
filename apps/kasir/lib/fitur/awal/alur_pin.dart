import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia.dart';
import '../../data/simpanan/simpanan_pin.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';

/// Kenapa PIN dibuat. Menentukan tulisan dan cara menyimpannya.
sealed class TujuanPin {
  const TujuanPin();
}

/// PIN pemilik yang pertama, dibuat [pelaku]. [untukStaf] kalau dibuat karena
/// mau menambah staf.
class PinPertama extends TujuanPin {
  const PinPertama(this.pelaku, {this.untukStaf = false});

  final Pelaku pelaku;
  final bool untukStaf;
}

/// PIN lama sudah diisi dengan benar.
class PinDiganti extends TujuanPin {
  const PinDiganti(this.bukti);

  final BuktiPemilik bukti;
}

/// Mengisi PIN baru dua kali, lalu menyimpannya.
class AlurPin extends ConsumerStatefulWidget {
  const AlurPin({
    super.key,
    required this.tempat,
    required this.tujuan,
    required this.selesai,
    required this.kembali,
  });

  final Tempat tempat;
  final TujuanPin tujuan;
  final ValueChanged<BuktiPemilik> selesai;

  /// Tombol panah di langkah pertama.
  final VoidCallback kembali;

  @override
  ConsumerState<AlurPin> createState() => _AlurPinState();
}

class _AlurPinState extends ConsumerState<AlurPin> {
  bool _ulangi = false;
  String _pin = '';
  String _pinPertama = '';
  String? _salah;
  bool _menyimpan = false;

  void _ke({required bool ulangi}) => setState(() {
    _ulangi = ulangi;
    _pin = '';
    _salah = null;
  });

  void _mundur() {
    if (!_menyimpan) _ke(ulangi: false);
  }

  void _lanjut() {
    if (_menyimpan || _pin.length < pinTerpendek) return;
    if (!_ulangi) {
      _pinPertama = _pin;
      _ke(ulangi: true);
    } else if (_pin != _pinPertama) {
      setState(() {
        _pin = '';
        _salah = 'PIN-nya tidak sama. Coba ulangi.';
      });
    } else {
      _simpan();
    }
  }

  Future<void> _simpan() async {
    setState(() => _menyimpan = true);
    final simpanan = ref.read(penyediaSimpananPin);
    final BuktiPemilik bukti;
    try {
      bukti = await switch (widget.tujuan) {
        PinPertama(:final pelaku) => simpanan.buatPertama(
          widget.tempat,
          pelaku,
          _pin,
        ),
        PinDiganti(bukti: final lama) => simpanan.ganti(
          widget.tempat,
          lama,
          _pin,
        ),
      };
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _pin = '';
        _salah = switch (e) {
          TidakBisaDisimpan(:final pesan) => pesan,
          _ => 'PIN belum tersimpan. Coba lagi.',
        };
      });
      return;
    }
    if (!mounted) return;
    kabari(context, switch (widget.tujuan) {
      PinPertama() => 'PIN pemilik sudah aktif.',
      PinDiganti() => 'PIN baru sudah aktif.',
    });
    widget.selesai(bukti);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_ulangi,
    onPopInvokedWithResult: (sudah, _) {
      if (!sudah) _mundur();
    },
    child: LayarSatuTugas(
      key: ValueKey(_ulangi),
      kembali: _ulangi ? _mundur : widget.kembali,
      judul: _ulangi
          ? 'Ulangi PIN'
          : switch (widget.tujuan) {
              PinPertama() => 'Buat PIN pemilik',
              PinDiganti() => 'Buat PIN baru',
            },
      penjelasan: _ulangi
          ? 'Ketik PIN yang sama sekali lagi.'
          : switch (widget.tujuan) {
              PinPertama(untukStaf: true) =>
                'Supaya staf tidak bisa membatalkan nota tanpa izin Anda. Isi '
                    '4 sampai 6 angka.',
              _ =>
                'PIN 4 sampai 6 angka. Diminta untuk hal penting, misalnya '
                    'membatalkan nota.',
            },
      isi: [
        const Pesan(
          'Catat PIN ini. Kalau lupa, PIN belum bisa dibuat ulang.',
          jenis: JenisPesan.peringatan,
        ),
        TombolPin(
          pin: _pin,
          aktif: !_menyimpan,
          berubah: (v) => setState(() {
            _pin = v;
            _salah = null;
          }),
          salah: _salah,
          peringatan: !_ulangi && pinMudahDitebak(_pin)
              ? 'PIN ini mudah ditebak orang lain.'
              : null,
          selesai: _lanjut,
        ),
        Tombol(
          _menyimpan
              ? 'Menyimpan...'
              : _ulangi
              ? 'Simpan PIN'
              : 'Lanjut',
          ditekan: _menyimpan || _pin.length < pinTerpendek ? null : _lanjut,
        ),
      ],
    ),
  );
}

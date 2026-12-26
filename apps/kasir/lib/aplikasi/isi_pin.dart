import 'package:inti_dart/inti_dart.dart';
import 'package:material_ui/material_ui.dart';

import '../data/simpanan/pemeriksa_pin.dart';
import '../data/simpanan/umum.dart';
import '../tampilan/tampilan.dart';
import 'tunggu_coba.dart';

/// Tombol angka yang memeriksa PIN, beserta pesan salah dan waktu tunggunya.
class IsiPin<T> extends StatefulWidget {
  const IsiPin({
    super.key,
    required this.periksa,
    required this.sisaTunggu,
    required this.cocok,
    required this.tombol,
    required this.lupa,
    this.tulisanLupa = 'Lupa PIN',
  });

  final Future<HasilPeriksa<T>> Function(String pin) periksa;
  final Future<Duration> Function() sisaTunggu;
  final ValueChanged<T> cocok;
  final String tombol;
  final String tulisanLupa;
  final VoidCallback lupa;

  @override
  State<IsiPin<T>> createState() => _IsiPinState<T>();
}

class _IsiPinState<T> extends State<IsiPin<T>> with TungguCoba {
  String _pin = '';
  String? _salah;
  bool _memeriksa = false;

  @override
  void initState() {
    super.initState();
    _periksaTunggu();
  }

  Future<void> _periksaTunggu() async {
    final sisa = await widget.sisaTunggu();
    if (mounted) mulaiTunggu(sisa);
  }

  Future<void> _periksa() async {
    if (_memeriksa || detikTunggu > 0 || _pin.length < pinTerpendek) return;
    setState(() => _memeriksa = true);
    HasilPeriksa<T>? hasil;
    var gagal = 'PIN belum bisa diperiksa. Coba lagi.';
    try {
      hasil = await widget.periksa(_pin);
    } on TidakBisaDisimpan catch (e) {
      gagal = e.pesan;
    } on Exception {
      // Pesannya sudah diisi di atas.
    }
    if (!mounted) return;
    if (hasil case Cocok(:final bukti)) {
      widget.cocok(bukti);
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
          _salah = gagal;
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
          _memeriksa ? 'Memeriksa...' : widget.tombol,
          ditekan: menunggu || _memeriksa || _pin.length < pinTerpendek
              ? null
              : _periksa,
        ),
        Tombol(
          widget.tulisanLupa,
          jenis: JenisTombol.tautan,
          ditekan: widget.lupa,
        ),
      ],
    );
  }
}

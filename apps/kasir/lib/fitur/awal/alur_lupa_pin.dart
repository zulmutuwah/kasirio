import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia.dart';
import '../../aplikasi/tunggu_coba.dart';
import '../../data/simpanan/pemeriksa_pin.dart';
import '../../data/simpanan/simpanan_pin.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'alur_pin.dart';
import 'isian_kode.dart';

/// Lupa PIN pemilik: isi kode pemulihan, lalu buat PIN baru.
///
/// Cara lewat akun menyusul bersama akun.
class AlurLupaPin extends ConsumerStatefulWidget {
  const AlurLupaPin({
    super.key,
    required this.tempat,
    required this.selesai,
    required this.kembali,
  });

  final Tempat tempat;
  final ValueChanged<BuktiPemilik> selesai;
  final VoidCallback kembali;

  @override
  ConsumerState<AlurLupaPin> createState() => _AlurLupaPinState();
}

class _AlurLupaPinState extends ConsumerState<AlurLupaPin> with TungguCoba {
  final _kode = TextEditingController();
  bool _isiKode = false;
  bool _memeriksa = false;
  String? _salah;
  BuktiPemilik? _bukti;

  @override
  void dispose() {
    _kode.dispose();
    super.dispose();
  }

  Future<void> _bukaIsiKode() async {
    setState(() => _isiKode = true);
    final sisa = await ref.read(penyediaSimpananPin).sisaTunggu(widget.tempat);
    if (mounted) mulaiTunggu(sisa);
  }

  void _tutupIsiKode() => setState(() {
    _isiKode = false;
    _salah = null;
    _kode.clear();
  });

  Future<void> _periksa() async {
    if (_memeriksa || detikTunggu > 0) return;
    final panjang = rapikanKode(_kode.text).length;
    if (panjang < panjangKodePemulihan) {
      setState(
        () => _salah =
            'Kodenya $panjangKodePemulihan huruf dan angka. Baru terisi '
            '$panjang.',
      );
      return;
    }
    setState(() {
      _memeriksa = true;
      _salah = null;
    });
    HasilPeriksa<BuktiPemilik>? hasil;
    try {
      hasil = await ref
          .read(penyediaSimpananPin)
          .periksaKode(widget.tempat, _kode.text);
    } on Exception {
      hasil = null;
    }
    if (!mounted) return;
    setState(() {
      _memeriksa = false;
      switch (hasil) {
        case Cocok(:final bukti):
          _bukti = bukti;
        case TidakCocok(:final sisaCoba):
          _salah =
              'Kodenya tidak cocok. Periksa lagi hurufnya.'
              '${pesanSisaCoba(sisaCoba)}';
        case HarusMenunggu(:final sisa):
          mulaiTunggu(sisa);
        case null:
          _salah = 'Kodenya belum bisa diperiksa. Coba lagi.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bukti = _bukti;
    if (bukti != null) {
      return AlurPin(
        tempat: widget.tempat,
        tujuan: PinDibuatUlang(bukti),
        selesai: (b) => widget.selesai(b!),
      );
    }
    return PopScope(
      canPop: !_isiKode,
      onPopInvokedWithResult: (sudah, _) {
        if (!sudah) _tutupIsiKode();
      },
      child: _isiKode ? _layarKode() : _layarCara(),
    );
  }

  Widget _layarCara() => LayarSatuTugas(
    kembali: widget.kembali,
    judul: 'Lupa PIN pemilik',
    penjelasan: 'Buat PIN baru dengan kode pemulihan.',
    isi: [
      Kartu(
        isi: [
          Baris(
            'Pakai kode pemulihan',
            keterangan:
                'Kode 12 huruf yang disimpan saat PIN dibuat. Bisa tanpa '
                'internet.',
            ditekan: _bukaIsiKode,
          ),
        ],
      ),
      Text(
        'Tanpa kode ini, PIN tidak bisa dibuat ulang. Jualan tetap bisa '
        'seperti biasa.',
        style: Huruf.isi,
      ),
    ],
  );

  Widget _layarKode() => LayarSatuTugas(
    kembali: _tutupIsiKode,
    judul: 'Masukkan kode pemulihan',
    penjelasan:
        'Huruf besar atau kecil sama saja. Tanda hubung terisi sendiri.',
    isi: [
      if (detikTunggu > 0)
        Pesan(
          'Terlalu banyak salah. Coba lagi dalam $detikTunggu detik.',
          jenis: JenisPesan.peringatan,
        ),
      IsianKode(
        label: 'Kode pemulihan',
        panjang: panjangKodePemulihan,
        contoh: 'XXXX-XXXX-XXXX',
        pengendali: _kode,
        salah: _salah,
        berubah: () => setState(() => _salah = null),
        selesai: _periksa,
      ),
      Tombol(
        _memeriksa ? 'Memeriksa...' : 'Lanjut',
        ditekan: _memeriksa || detikTunggu > 0 ? null : _periksa,
      ),
    ],
  );
}

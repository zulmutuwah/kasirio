import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia.dart';
import '../../data/simpanan/simpanan_pin.dart';
import '../../data/simpanan/umum.dart';
import '../../perangkat/bagikan.dart';
import '../../tampilan/tampilan.dart';
import 'isian_kode.dart';

/// Kenapa PIN dibuat. Menentukan tulisan dan cara keluarnya.
sealed class TujuanPin {
  const TujuanPin();
}

/// Ditawarkan setelah toko baru dibuat. Boleh dilewati.
class PinTokoBaru extends TujuanPin {
  const PinTokoBaru();
}

/// Baru sekarang dibutuhkan, misalnya untuk "membatalkan nota".
class PinDibutuhkan extends TujuanPin {
  const PinDibutuhkan(this.untuk);

  final String untuk;
}

/// Lupa PIN, dan sudah dibuktikan dengan kode pemulihan.
class PinDibuatUlang extends TujuanPin {
  const PinDibuatUlang(this.bukti);

  final BuktiPemilik bukti;
}

/// PIN tetap, hanya kode pemulihannya yang baru.
class KodeDiganti extends TujuanPin {
  const KodeDiganti(this.baru);

  final PinBaru baru;
}

enum _Langkah { buat, ulangi, kode, pastikan }

/// Membuat PIN pemilik, menampilkan kode pemulihan, lalu memastikannya
/// tersimpan.
class AlurPin extends ConsumerStatefulWidget {
  const AlurPin({
    super.key,
    required this.tempat,
    required this.tujuan,
    required this.selesai,
    this.kembali,
  });

  final Tempat tempat;
  final TujuanPin tujuan;

  /// Kosong kalau PIN dilewati.
  final ValueChanged<BuktiPemilik?> selesai;

  /// Tombol panah di langkah pertama.
  final VoidCallback? kembali;

  @override
  ConsumerState<AlurPin> createState() => _AlurPinState();
}

class _AlurPinState extends ConsumerState<AlurPin> {
  late _Langkah _langkah;
  PinBaru? _baru;
  String _pin = '';
  String _pinPertama = '';
  String? _salah;
  bool _menyimpan = false;
  final _akhirKode = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.tujuan case KodeDiganti(:final baru)) {
      _baru = baru;
      _langkah = _Langkah.kode;
    } else {
      _langkah = _Langkah.buat;
    }
  }

  @override
  void dispose() {
    _akhirKode.dispose();
    super.dispose();
  }

  void _ke(_Langkah langkah) => setState(() {
    _langkah = langkah;
    _pin = '';
    _salah = null;
    _akhirKode.clear();
  });

  void _mundur() {
    switch (_langkah) {
      case _Langkah.ulangi when !_menyimpan:
        _ke(_Langkah.buat);
      case _Langkah.pastikan when !_menyimpan:
        _ke(_Langkah.kode);
      case _Langkah.kode:
        kabari(context, 'Simpan kodenya dulu, lalu ketuk Sudah saya simpan.');
      default:
        break;
    }
  }

  void _lanjutPin() {
    if (_menyimpan || _pin.length < pinTerpendek) return;
    if (_langkah == _Langkah.buat) {
      _pinPertama = _pin;
      _ke(_Langkah.ulangi);
    } else if (_pin != _pinPertama) {
      setState(() {
        _pin = '';
        _salah = 'PIN-nya tidak sama. Coba ulangi.';
      });
    } else {
      _simpanPin();
    }
  }

  Future<void> _simpanPin() async {
    setState(() => _menyimpan = true);
    final simpanan = ref.read(penyediaSimpananPin);
    try {
      final baru = await switch (widget.tujuan) {
        PinDibuatUlang(:final bukti) => simpanan.ganti(
          widget.tempat,
          bukti,
          _pin,
        ),
        _ => simpanan.buatPertama(widget.tempat, _pin),
      };
      if (!mounted) return;
      _menyimpan = false;
      _baru = baru;
      _pinPertama = '';
      _ke(_Langkah.kode);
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
    }
  }

  Future<void> _pastikan() async {
    if (_menyimpan) return;
    final isian = rapikanKode(_akhirKode.text);
    if (isian != _akhir) {
      setState(
        () => _salah = isian.length < 4
            ? 'Ketik 4 huruf atau angka terakhir.'
            : 'Belum cocok. Lihat lagi kode yang Anda simpan.',
      );
      return;
    }
    setState(() => _menyimpan = true);
    try {
      await ref.read(penyediaSimpananPin).pastikanKode(widget.tempat);
    } on Exception {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _salah = 'Belum tersimpan. Coba lagi.';
      });
      return;
    }
    if (mounted) _selesai(dipastikan: true);
  }

  void _selesai({required bool dipastikan}) {
    kabari(context, switch (widget.tujuan) {
      PinTokoBaru() => 'Toko siap dipakai.',
      KodeDiganti() when dipastikan => 'Kode baru sudah aktif.',
      KodeDiganti() => 'Kode baru aktif, tetapi belum dipastikan tersimpan.',
      _ when dipastikan => 'PIN baru sudah aktif.',
      _ => 'PIN aktif. Kode belum dipastikan tersimpan.',
    });
    widget.selesai(_baru!.bukti);
  }

  void _lewatiPin() {
    kabari(context, 'PIN bisa dibuat saat dibutuhkan.');
    widget.selesai(null);
  }

  String get _akhir => _baru!.kode.substring(panjangKodePemulihan - 4);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _langkah == _Langkah.buat,
      onPopInvokedWithResult: (sudah, _) {
        if (!sudah) _mundur();
      },
      child: switch (_langkah) {
        _Langkah.buat || _Langkah.ulangi => _layarPin(),
        _Langkah.kode => _layarKode(),
        _Langkah.pastikan => _layarPastikan(),
      },
    );
  }

  Widget _layarPin() {
    final ulangi = _langkah == _Langkah.ulangi;
    final tujuan = widget.tujuan;
    return LayarSatuTugas(
      key: ValueKey(_langkah),
      kembali: ulangi ? _mundur : widget.kembali,
      judul: ulangi
          ? 'Ulangi PIN'
          : tujuan is PinDibuatUlang
          ? 'Buat PIN baru'
          : 'Buat PIN pemilik',
      penjelasan: ulangi
          ? 'Ketik PIN yang sama sekali lagi.'
          : switch (tujuan) {
              PinDibutuhkan(:final untuk) =>
                '${untuk[0].toUpperCase()}${untuk.substring(1)} butuh PIN '
                    'pemilik. Buat dulu, sekali saja.',
              _ =>
                'PIN 4 sampai 6 angka. Diminta untuk hal penting, misalnya '
                    'membatalkan nota.',
            },
      isi: [
        TombolPin(
          pin: _pin,
          aktif: !_menyimpan,
          berubah: (v) => setState(() {
            _pin = v;
            _salah = null;
          }),
          salah: _salah,
          peringatan: !ulangi && pinMudahDitebak(_pin)
              ? 'PIN ini mudah ditebak orang lain.'
              : null,
          selesai: _lanjutPin,
        ),
        Tombol(
          _menyimpan
              ? 'Menyimpan...'
              : ulangi
              ? 'Simpan PIN'
              : 'Lanjut',
          ditekan: _menyimpan || _pin.length < pinTerpendek ? null : _lanjutPin,
        ),
        if (tujuan is PinTokoBaru && !ulangi)
          Tombol('Nanti saja', jenis: JenisTombol.garis, ditekan: _lewatiPin),
      ],
    );
  }

  Widget _layarKode() {
    final kode = tulisKode(_baru!.kode);
    return LayarSatuTugas(
      key: ValueKey(_langkah),
      judul: 'Simpan kode pemulihan',
      penjelasan:
          'Kalau lupa PIN, kode ini dipakai untuk membuat PIN baru. Tidak '
          'butuh akun atau internet.',
      isi: [
        _KotakKode(kode),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: Tombol(
                'Salin',
                jenis: JenisTombol.sekunder,
                ditekan: () async {
                  await Clipboard.setData(ClipboardData(text: kode));
                  if (mounted) kabari(context, 'Kode disalin.');
                },
              ),
            ),
            Expanded(
              child: Tombol(
                'Bagikan',
                jenis: JenisTombol.sekunder,
                ditekan: () => _bagikan(kode),
              ),
            ),
          ],
        ),
        const Pesan(
          'Kode ini hanya tampil sekali. Simpan di luar perangkat ini, dan '
          'jangan berikan ke orang lain.',
          jenis: JenisPesan.peringatan,
        ),
        Tombol('Sudah saya simpan', ditekan: () => _ke(_Langkah.pastikan)),
      ],
    );
  }

  Future<void> _bagikan(String kode) async {
    try {
      await bagikanTeks('Kode pemulihan PIN Kasirio: $kode');
    } on Exception {
      if (mounted) {
        kabari(context, 'Belum bisa dibagikan. Pakai Salin saja.');
      }
    }
  }

  Widget _layarPastikan() {
    return LayarSatuTugas(
      key: ValueKey(_langkah),
      kembali: _mundur,
      judul: 'Pastikan kodenya tersimpan',
      penjelasan:
          'Ketik 4 huruf atau angka terakhir dari kode yang Anda simpan.',
      isi: [
        IsianKode(
          label: '4 huruf terakhir',
          panjang: 4,
          pengendali: _akhirKode,
          salah: _salah,
          berubah: () => setState(() => _salah = null),
          selesai: _pastikan,
        ),
        Column(
          spacing: 10,
          children: [
            Tombol('Selesai', ditekan: _menyimpan ? null : _pastikan),
            Tombol(
              'Lihat kodenya lagi',
              jenis: JenisTombol.sekunder,
              ditekan: _menyimpan ? null : _mundur,
            ),
            Tombol(
              'Lewati',
              jenis: JenisTombol.tautan,
              ditekan: _menyimpan ? null : () => _selesai(dipastikan: false),
            ),
          ],
        ),
      ],
    );
  }
}

class _KotakKode extends StatelessWidget {
  const _KotakKode(this.kode);

  final String kode;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      // Dieja satu per satu, supaya pembaca layar tidak membacanya sebagai kata.
      label: 'Kode pemulihan: ${kode.replaceAll('-', '').split('').join(' ')}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
        decoration: BoxDecoration(
          color: Warna.permukaan,
          borderRadius: sudutKartu,
          border: Border.all(color: Warna.navy, width: 2),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(kode, maxLines: 1, style: Huruf.kode),
        ),
      ),
    );
  }
}

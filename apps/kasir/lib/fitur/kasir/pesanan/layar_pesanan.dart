import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../../aplikasi/penyedia_kasir.dart';
import '../../../aplikasi/penyedia_pesanan.dart';
import '../../../data/data_kasirio.dart' show Staf;
import '../../../data/hitungan_keranjang.dart';
import '../../../data/simpanan/simpanan_pesanan.dart';
import '../../../data/simpanan/umum.dart';
import '../../../data/tabel/pesanan.dart';
import '../../../tampilan/tampilan.dart';
import '../kendali_keranjang.dart';
import 'isian_gabung.dart';
import 'rincian_pesanan.dart';
import 'umum.dart';

/// Hasil Pesanan Tertahan kalau ada pesanan yang dipindah ke keranjang.
typedef PesananDibuka = ({bool pisah, bool adaYangDitahan});

enum _Saring {
  semua('Semua'),
  umum('Umum', jenis: JenisPesanan.umum),
  meja('Makan di tempat', jenis: JenisPesanan.meja),
  arsip('Arsip');

  const _Saring(this.nama, {this.jenis});

  final String nama;
  final JenisPesanan? jenis;
}

/// Pesanan Tertahan dan Arsip.
class LayarPesanan extends ConsumerStatefulWidget {
  const LayarPesanan({super.key, required this.tempat, required this.petugas});

  final Tempat tempat;
  final Staf petugas;

  @override
  ConsumerState<LayarPesanan> createState() => _LayarPesananState();
}

class _LayarPesananState extends ConsumerState<LayarPesanan> {
  static const _sekaliMuat = 50;

  String _teks = '';
  _Saring _saring = _Saring.semua;
  int _paling = _sekaliMuat;
  bool _sibuk = false;

  /// Hasil terakhir, tetap tampil selama hasil barunya dibaca.
  List<PesananLengkap>? _lama;

  SaringPesanan get _minta => (
    teks: _teks.trim(),
    jenis: _saring.jenis,
    arsip: _saring == _Saring.arsip,
    paling: _paling,
  );

  Pelaku get _pelaku => Pelaku(widget.petugas.id);
  SimpananPesanan get _simpanan => ref.read(penyediaSimpananPesanan);

  void _muatLagi() {
    if ((_lama?.length ?? 0) < _paling) return;
    setState(() => _paling += _sekaliMuat);
  }

  Future<void> _sekali(Future<void> Function() tindakan) async {
    if (_sibuk) return;
    _sibuk = true;
    try {
      await tindakan();
    } on Object catch (e) {
      if (mounted) kabari(context, pesanGagalPesanan(e));
    } finally {
      _sibuk = false;
    }
  }

  Future<void> _rincian(PesananLengkap p) async {
    final pilih = await bukaDialog<PilihanPesanan>(
      context,
      judul: p.sebutan,
      isi: (_) => RincianPesanan(p),
    );
    if (pilih == null || !mounted) return;
    await _sekali(
      () => switch (pilih) {
        PilihanPesanan.buka => _buka(p, pisah: false),
        PilihanPesanan.pisah => _buka(p, pisah: true),
        PilihanPesanan.gabung => _gabung(p),
        PilihanPesanan.hapus => _arsipkan(p),
        PilihanPesanan.pulihkan => _pulihkan(p),
      },
    );
  }

  Future<void> _buka(PesananLengkap p, {required bool pisah}) async {
    var adaYangDitahan = false;
    await ref.read(penyediaKeranjang.notifier).gantiDengan((isi) {
      adaYangDitahan = !isi.kosong && isi.keranjang.pesananId != p.id;
      return _simpanan.buka(widget.tempat, _pelaku, p.id, sekarang: isi);
    });
    if (!mounted) return;
    Navigator.of(context)
        .pop<PesananDibuka>((pisah: pisah, adaYangDitahan: adaYangDitahan));
  }

  Future<void> _gabung(PesananLengkap p) async {
    final digabung = await bukaDialog<bool>(
      context,
      judul: 'Gabung pesanan',
      isi: (_) => IsianGabung(tempat: widget.tempat, pelaku: _pelaku, asal: p),
    );
    if (digabung == true && mounted) kabari(context, 'Pesanan digabung.');
  }

  Future<void> _arsipkan(PesananLengkap p) async {
    await _simpanan.arsipkan(widget.tempat, _pelaku, p.id);
    if (!mounted) return;
    kabari(
      context,
      '${p.sebutan} dipindah ke Arsip.',
      urungkan: () => unawaited(_sekali(() => _pulihkan(p))),
    );
  }

  Future<void> _pulihkan(PesananLengkap p) async {
    await _simpanan.pulihkan(widget.tempat, _pelaku, p.id);
    if (mounted) kabari(context, '${p.sebutan} dipulihkan.');
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(penyediaPesanan(_minta));
    if (data.value case final baru?) _lama = baru;
    final semua = _lama ?? const <PesananLengkap>[];
    final banyak = ref.watch(penyediaBanyakPesanan).value ?? 0;
    final kelipatan = ref.watch(penyediaPilihanKasir).value?.pembulatan ?? 0;
    final dibuka = ref.watch(
      penyediaKeranjang.select((k) => k.value?.isi.keranjang.pesananId),
    );
    final mencari = _teks.trim().isNotEmpty;

    return HalamanDaftar(
      judul: 'Pesanan Tertahan',
      sampaiBawah: _muatLagi,
      atas: [
        IsianCari(
          petunjuk: 'Cari nama, meja, atau barang',
          berubah: (v) => setState(() {
            _teks = v;
            _paling = _sekaliMuat;
          }),
        ),
        Pilihan(
          sebaris: true,
          daftar: {
            for (final s in _Saring.values)
              s: s == _Saring.semua ? '${s.nama} ($banyak)' : s.nama,
          },
          terpilih: _saring,
          dipilih: (s) => setState(() {
            _saring = s;
            _paling = _sekaliMuat;
            _lama = null;
          }),
        ),
        if (data.hasError)
          Pesan(
            'Pesanan belum bisa dibaca. Datanya tidak diubah.',
            tindakan: 'Coba lagi',
            ditekan: () => ref.invalidate(penyediaPesanan(_minta)),
          )
        else if (_lama != null && semua.isEmpty)
          _Kosong(mencari: mencari, arsip: _saring == _Saring.arsip),
      ],
      banyak: semua.length,
      baris: (context, i) {
        final p = semua[i];
        return Baris(
          p.sebutan,
          keterangan: [
            ringkasIsi(p.isi),
            [
              if (p.pesanan.meja case final m?) 'Meja $m',
              tulisWaktu(p.pesanan.dibuatPada),
              p.pembuat,
            ].join(', '),
            if (p.id == dibuka) 'Sedang dibuka di keranjang',
          ].join('\n'),
          terpilih: p.id == dibuka,
          akhir: Text(
            tulisRupiah(p.isi.total(kelipatan: kelipatan).total),
            style: Huruf.baris,
          ),
          ditekan: () => unawaited(_rincian(p)),
        );
      },
    );
  }
}

class _Kosong extends StatelessWidget {
  const _Kosong({required this.mencari, required this.arsip});

  final bool mencari;
  final bool arsip;

  @override
  Widget build(BuildContext context) {
    final (judul, penjelasan) = mencari
        ? ('Tidak ditemukan', 'Coba kata lain, atau lihat di Arsip.')
        : arsip
        ? (
            'Arsip masih kosong',
            'Pesanan yang dihapus ada di sini, dan bisa dipulihkan.',
          )
        : (
            'Belum ada pesanan tertahan',
            'Tekan Tahan di keranjang untuk menyimpannya di sini.',
          );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Column(
        spacing: 6,
        children: [
          Text(judul, style: Huruf.judulKartu, textAlign: TextAlign.center),
          Text(penjelasan, style: Huruf.isi, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

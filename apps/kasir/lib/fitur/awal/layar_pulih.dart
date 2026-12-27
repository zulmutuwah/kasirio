import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia.dart';
import '../../data/cadangan/berkas_cadangan.dart';
import '../../data/cadangan/ruang_nota.dart';
import '../../data/cadangan/salinan_data.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/umum.dart';
import '../../perangkat/berkas.dart';
import '../../tampilan/tampilan.dart';

/// Memilih file cadangan, memeriksa isinya, lalu memakainya. Tidak butuh
/// internet.
class LayarPulih extends ConsumerStatefulWidget {
  const LayarPulih({super.key, required this.kembali, required this.selesai});

  final VoidCallback kembali;

  /// Datanya sudah kembali. Isinya nama toko.
  final ValueChanged<String> selesai;

  @override
  ConsumerState<LayarPulih> createState() => _LayarPulihState();
}

enum _Kerja { diam, memeriksa, memakai }

class _LayarPulihState extends ConsumerState<LayarPulih> {
  final _sandi = TextEditingController();
  _Kerja _kerja = _Kerja.diam;

  /// Terisi kalau filenya terkunci dan menunggu kata sandi.
  File? _terkunci;
  IsiCadangan? _isi;
  String? _gagal;
  String? _salahSandi;

  @override
  void dispose() {
    _sandi.dispose();
    super.dispose();
  }

  void _ulang([String? gagal]) => setState(() {
    _kerja = _Kerja.diam;
    _terkunci = null;
    _isi = null;
    _salahSandi = null;
    _gagal = gagal;
    _sandi.clear();
  });

  Future<void> _pilih() async {
    if (_kerja != _Kerja.diam) return;
    setState(() {
      _kerja = _Kerja.memeriksa;
      _gagal = null;
    });
    try {
      final tempat = await ref.read(penyediaTempatCadangan.future);
      final file = await tempat.tempatPilihan();
      final dapat = await ref.read(penyediaJendelaBerkas)!.pilih(file);
      if (!mounted) return;
      if (!dapat) return setState(() => _kerja = _Kerja.diam);
      _sandi.clear();
      _terkunci = null;
      await _periksa(file);
    } on Object catch (e) {
      if (mounted) _ulang(_tulisGagal(e));
    }
  }

  Future<void> _bukaKunci() async {
    final file = _terkunci;
    if (file == null || _kerja != _Kerja.diam) return;
    if (_sandi.text.isEmpty) {
      return setState(() => _salahSandi = 'Isi kata sandinya dulu.');
    }
    setState(() {
      _kerja = _Kerja.memeriksa;
      _salahSandi = null;
    });
    await _periksa(file, kataSandi: _sandi.text);
  }

  Future<void> _periksa(File file, {String? kataSandi}) async {
    try {
      final tempat = await ref.read(penyediaTempatCadangan.future);
      final isi = await tempat.periksa(
        file,
        versiTabel: DataKasirio.versiTabel,
        kataSandi: kataSandi,
      );
      if (!mounted) return;
      setState(() {
        _kerja = _Kerja.diam;
        _isi = isi;
        _terkunci = null;
      });
    } on KataSandiCadangan catch (e) {
      if (!mounted) return;
      setState(() {
        _kerja = _Kerja.diam;
        _terkunci = file;
        _salahSandi = e.salah
            ? 'Kata sandinya salah. Periksa huruf besar dan kecilnya.'
            : null;
      });
    } on Object catch (e) {
      if (mounted) _ulang(_tulisGagal(e));
    }
  }

  Future<void> _pakai(IsiCadangan isi) async {
    if (_kerja != _Kerja.diam) return;
    setState(() {
      _kerja = _Kerja.memakai;
      _gagal = null;
    });
    // Dibaca sekarang, karena data harus dibuka lagi walaupun layarnya sudah
    // tertutup.
    final wadah = ProviderScope.containerOf(context, listen: false);
    String? gagal;
    var ditutup = false;
    try {
      final tempat = await wadah.read(penyediaTempatCadangan.future);
      final data = await wadah.read(penyediaData.future);
      await tempat.pakai(
        tutupData: () async {
          ditutup = true;
          await data.close();
        },
      );
    } on Object catch (e) {
      gagal = _tulisGagal(e);
    }
    if (ditutup) {
      wadah.invalidate(penyediaData);
      try {
        await wadah.read(penyediaTempat.future);
      } on Object {
        // Layar pertama menjelaskan data yang belum bisa dibuka.
      }
    }
    if (!mounted) return;
    if (gagal != null) return _ulang(gagal);
    widget.selesai(isi.toko);
  }

  static String _tulisGagal(Object salah) => switch (salah) {
    BukanCadangan() || CadanganRusak() =>
      'File ini bukan cadangan Kasirio, atau filenya rusak. Pilih file lain, '
          'atau kirim ulang dari perangkat lama.',
    CadanganLebihBaru() =>
      'Cadangan ini dibuat dengan Kasirio yang lebih baru. Perbarui Kasirio '
          'di perangkat ini, lalu coba lagi.',
    PenyimpananPenuh() || GagalBerkas(penuh: true) => _penuh,
    TidakBisaDisimpan(:final pesan) => pesan,
    _ when karenaPenuh(salah) => _penuh,
    _ => 'Cadangannya belum bisa dipakai. Filenya tidak diubah. Coba lagi.',
  };

  static const _penuh =
      'Penyimpanan perangkat ini tidak cukup. Kosongkan sebagian, lalu coba '
      'lagi.';

  void _kembali() {
    if (_kerja != _Kerja.diam) return;
    if (_isi != null || _terkunci != null) return _ulang();
    unawaited(_buangPilihan());
    widget.kembali();
  }

  /// File yang tidak jadi dipakai berisi data pelanggan. Kalau gagal di sini,
  /// dibuang saat aplikasi dibuka lagi.
  Future<void> _buangPilihan() async {
    try {
      await (await ref.read(penyediaTempatCadangan.future)).bersihkan();
    } on Object {
      return;
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (sudah, _) {
      if (!sudah) _kembali();
    },
    child: switch ((_isi, _terkunci)) {
      (final isi?, _) => _periksaIsi(isi),
      (_, _?) => _mintaSandi(),
      _ => _pilihFile(),
    },
  );

  Widget _pilihFile() => LayarSatuTugas(
    kembali: _kembali,
    judul: 'Kembalikan dari cadangan',
    penjelasan: 'Untuk toko yang pindah perangkat. Bisa tanpa internet.',
    isi: [
      if (_gagal != null) Pesan(_gagal!),
      Text(
        'Pindahkan file cadangan dari perangkat lama ke perangkat ini, lalu '
        'pilih filenya. Nama filenya berakhiran $akhiranCadangan.',
        style: Huruf.isi,
      ),
      Tombol(
        _kerja == _Kerja.memeriksa
            ? 'Memeriksa file...'
            : 'Pilih file cadangan',
        ditekan: _kerja == _Kerja.diam ? _pilih : null,
      ),
    ],
  );

  Widget _mintaSandi() => LayarSatuTugas(
    kembali: _kembali,
    judul: 'Cadangan ini terkunci',
    penjelasan: 'Isi kata sandi yang dibuat saat cadangan disimpan.',
    isi: [
      Isian(
        label: 'Kata sandi',
        pengendali: _sandi,
        rahasia: true,
        langsungIsi: true,
        salah: _salahSandi,
        berubah: (_) {
          if (_salahSandi != null) setState(() => _salahSandi = null);
        },
        selesai: (_) => _bukaKunci(),
      ),
      Tombol(
        _kerja == _Kerja.memeriksa ? 'Membuka...' : 'Buka',
        ditekan: _kerja == _Kerja.diam ? _bukaKunci : null,
      ),
      Tombol(
        'Pilih file lain',
        jenis: JenisTombol.sekunder,
        ditekan: _kerja == _Kerja.diam ? _pilih : null,
      ),
    ],
  );

  Widget _periksaIsi(IsiCadangan isi) => LayarSatuTugas(
    kembali: _kembali,
    judul: 'Periksa isi cadangan',
    penjelasan: 'Pastikan ini toko Anda sebelum dipakai.',
    isi: [
      Kartu(
        judul: isi.toko,
        isi: [
          BarisNilai('Disimpan', tulisWaktu(isi.waktu)),
          BarisNilai('Barang', tulisAngka(isi.barang)),
          BarisNilai('Pelanggan', tulisAngka(isi.pelanggan)),
          BarisNilai('Nota', tulisAngka(isi.nota)),
        ],
      ),
      const Pesan(
        'Penjualan setelah tanggal itu tidak ada di cadangan ini. Setelah '
        'dipakai, berhenti jualan di perangkat lama, karena nota dari dua '
        'perangkat belum bisa digabung.',
        jenis: JenisPesan.peringatan,
      ),
      Tombol(
        _kerja == _Kerja.memakai ? 'Mengembalikan data...' : 'Pakai data ini',
        ditekan: _kerja == _Kerja.diam ? () => _pakai(isi) : null,
      ),
      Tombol(
        'Pilih file lain',
        jenis: JenisTombol.sekunder,
        ditekan: _kerja == _Kerja.diam ? _pilihLagi : null,
      ),
    ],
  );

  Future<void> _pilihLagi() {
    _ulang();
    return _pilih();
  }
}

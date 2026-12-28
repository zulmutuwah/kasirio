import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_shift.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'umum.dart';

/// Mencatat kas masuk atau keluar di shift itu.
Future<void> bukaIsianKas(
  BuildContext context, {
  required Tempat tempat,
  required Staf petugas,
  required String shiftId,
  required bool masuk,
}) => bukaDialog<void>(
  context,
  judul: masuk ? 'Kas masuk' : 'Kas keluar',
  isi: (_) => _IsianKas(
    tempat: tempat,
    petugas: petugas,
    shiftId: shiftId,
    masuk: masuk,
  ),
);

class _IsianKas extends ConsumerStatefulWidget {
  const _IsianKas({
    required this.tempat,
    required this.petugas,
    required this.shiftId,
    required this.masuk,
  });

  final Tempat tempat;
  final Staf petugas;
  final String shiftId;
  final bool masuk;

  @override
  ConsumerState<_IsianKas> createState() => _IsianKasState();
}

class _IsianKasState extends ConsumerState<_IsianKas> {
  final _jumlah = TextEditingController();
  final _keterangan = TextEditingController();
  bool _menyimpan = false;
  String? _salahJumlah;
  String? _salahKeterangan;
  String? _gagal;

  @override
  void dispose() {
    _jumlah.dispose();
    _keterangan.dispose();
    super.dispose();
  }

  void _diubah() => setState(() {
    _salahJumlah = _salahKeterangan = _gagal = null;
  });

  Future<void> _simpan() async {
    if (_menyimpan) return;
    final jumlah = bacaRupiah(_jumlah.text) ?? 0;
    setState(() {
      _gagal = null;
      _salahJumlah = jumlah == 0 ? 'Isi jumlahnya dulu.' : null;
      _salahKeterangan = _keterangan.text.trim().isEmpty
          ? 'Isi keterangannya dulu.'
          : null;
    });
    if (_salahJumlah != null || _salahKeterangan != null) return;
    setState(() => _menyimpan = true);
    try {
      await ref
          .read(penyediaSimpananShift)
          .catatKas(
            widget.tempat,
            Pelaku(widget.petugas.id),
            widget.shiftId,
            masuk: widget.masuk,
            jumlah: jumlah,
            keterangan: _keterangan.text,
          );
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _gagal = pesanGagal(e);
      });
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    kabari(
      context,
      '${widget.masuk ? 'Kas masuk' : 'Kas keluar'} ${tulisRupiah(jumlah)} '
      'dicatat.',
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Text(
        widget.masuk
            ? 'Uang yang ditambahkan ke laci, bukan dari jualan.'
            : 'Uang yang diambil dari laci, misalnya untuk belanja.',
        style: Huruf.isi,
      ),
      IsianRupiah(
        label: 'Jumlah',
        pengendali: _jumlah,
        salah: _salahJumlah,
        berubah: (_) => _diubah(),
      ),
      Isian(
        label: 'Keterangan',
        contoh: widget.masuk ? 'Uang receh' : 'Beli galon',
        pengendali: _keterangan,
        salah: _salahKeterangan,
        berubah: (_) => _diubah(),
      ),
      if (_gagal != null) Pesan(_gagal!),
      Text(
        'Catatan tidak bisa dihapus. Kalau salah, catat kebalikannya.',
        style: Huruf.keterangan,
      ),
      Tombol(
        _menyimpan ? 'Menyimpan...' : 'Simpan',
        ditekan: _menyimpan ? null : _simpan,
      ),
    ],
  );
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/minta_pin.dart';
import '../../aplikasi/penyedia_barang.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/daftar_barang.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'umum.dart';

/// Membetulkan harga beli satu kedatangan. Khusus pemilik, dengan PIN.
class IsianHargaLapisan extends ConsumerStatefulWidget {
  const IsianHargaLapisan({
    super.key,
    required this.tempat,
    required this.petugas,
    required this.rincian,
    required this.lapisan,
  });

  final Tempat tempat;
  final Staf petugas;
  final RincianBarang rincian;
  final StokLapisan lapisan;

  @override
  ConsumerState<IsianHargaLapisan> createState() => _IsianHargaLapisanState();
}

class _IsianHargaLapisanState extends ConsumerState<IsianHargaLapisan> {
  late final _harga = TextEditingController(
    text: isianRupiah(widget.lapisan.hargaBeli),
  );
  bool _menyimpan = false;
  String? _salah;

  @override
  void dispose() {
    _harga.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_menyimpan) return;
    final harga = bacaRupiah(_harga.text);
    if (harga == null) {
      setState(() => _salah = 'Isi harga belinya dulu.');
      return;
    }
    if (harga == widget.lapisan.hargaBeli) {
      setState(() => _salah = 'Harganya masih sama.');
      return;
    }
    final izin = await mintaIzinPemilik(
      context,
      ref,
      widget.tempat,
      petugas: widget.petugas,
      untuk: 'mengubah harga beli',
      tanya: (
        judul: 'Ubah harga beli?',
        isi:
            'Dari ${tulisRupiah(widget.lapisan.hargaBeli)} menjadi '
            '${tulisRupiah(harga)}. Nota lama tidak berubah.',
        tombol: 'Ubah harga beli',
      ),
    );
    if (izin == null || !mounted) return;
    setState(() {
      _menyimpan = true;
      _salah = null;
    });
    try {
      await ref
          .read(penyediaSimpananStok)
          .perbaikiHarga(
            widget.tempat,
            Pelaku(widget.petugas.id),
            izin.bukti,
            widget.lapisan.id,
            hargaBeli: harga,
          );
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _salah = pesanGagal(e);
      });
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    kabari(context, 'Harga beli diperbaiki.');
  }

  @override
  Widget build(BuildContext context) {
    final satuan = widget.rincian.barang.satuan;
    final l = widget.lapisan;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.rincian.barang.nama, style: Huruf.judulKartu),
            Text(
              'Masuk ${tulisTanggal(l.masukPada)}, sisa '
              '${tulisStok(l.sisa, satuan)}',
              style: Huruf.keterangan,
            ),
          ],
        ),
        IsianRupiah(
          label: 'Harga beli per $satuan',
          pengendali: _harga,
          salah: _salah,
          berubah: (_) => setState(() => _salah = null),
        ),
        Text(
          'Hanya mengubah modal stok yang belum terjual. Nota lama tetap. '
          'Perubahannya masuk catatan aktivitas.',
          style: Huruf.keterangan,
        ),
        Tombol(
          _menyimpan ? 'Menyimpan...' : 'Simpan',
          ditekan: _menyimpan ? null : _simpan,
        ),
      ],
    );
  }
}

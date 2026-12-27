import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_kasir.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';

/// Isian pelanggan baru, atau yang diubah.
class IsianPelanggan extends ConsumerStatefulWidget {
  const IsianPelanggan({
    super.key,
    required this.tempat,
    required this.pelaku,
    this.pelanggan,
    this.nama,
    required this.disimpan,
  });

  final Tempat tempat;
  final Pelaku pelaku;

  /// Kosong berarti pelanggan baru.
  final Pelanggan? pelanggan;

  /// Nama awal pelanggan baru, dari teks yang tadi dicari.
  final String? nama;
  final ValueChanged<Pelanggan> disimpan;

  @override
  ConsumerState<IsianPelanggan> createState() => _IsianPelangganState();
}

class _IsianPelangganState extends ConsumerState<IsianPelanggan> {
  late final _nama = TextEditingController(
    text: widget.pelanggan?.nama ?? widget.nama,
  );
  late final _telepon = TextEditingController(text: widget.pelanggan?.telepon);
  late final _alamat = TextEditingController(text: widget.pelanggan?.alamat);
  String? _salah;
  bool _menyimpan = false;

  @override
  void dispose() {
    _nama.dispose();
    _telepon.dispose();
    _alamat.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_menyimpan) return;
    setState(() {
      _menyimpan = true;
      _salah = null;
    });
    final simpanan = ref.read(penyediaSimpananPelanggan);
    final Pelanggan hasil;
    try {
      hasil = switch (widget.pelanggan) {
        null => await simpanan.tambah(
          widget.tempat,
          widget.pelaku,
          nama: _nama.text,
          telepon: _telepon.text,
          alamat: _alamat.text,
        ),
        final lama => await simpanan.ubah(
          widget.tempat,
          widget.pelaku,
          lama.id,
          nama: _nama.text,
          telepon: _telepon.text,
          alamat: _alamat.text,
        ),
      };
    } on Exception catch (e) {
      if (!mounted) return;
      return setState(() {
        _menyimpan = false;
        _salah = switch (e) {
          TidakBisaDisimpan(:final pesan) => pesan,
          _ => 'Belum tersimpan. Coba lagi.',
        };
      });
    }
    if (mounted) widget.disimpan(hasil);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Isian(
        label: 'Nama',
        pengendali: _nama,
        besarkanKata: true,
        salah: _salah,
        berubah: (_) {
          if (_salah != null) setState(() => _salah = null);
        },
      ),
      Isian(
        label: 'Nomor HP (boleh kosong)',
        pengendali: _telepon,
        papanKetik: TextInputType.phone,
        penyaring: [
          FilteringTextInputFormatter.allow(RegExp('[0-9+ -]')),
          LengthLimitingTextInputFormatter(20),
        ],
      ),
      Isian(
        label: 'Alamat (boleh kosong)',
        pengendali: _alamat,
        besarkanKata: true,
      ),
      Tombol(
        _menyimpan ? 'Menyimpan...' : 'Simpan',
        ditekan: _menyimpan ? null : _simpan,
      ),
    ],
  );
}

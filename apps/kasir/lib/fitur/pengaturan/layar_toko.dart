import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/simpanan_toko.dart';
import '../../data/simpanan/umum.dart';
import '../../data/tabel/usaha.dart';
import '../../tampilan/tampilan.dart';

/// Identitas toko, yang nanti tampil di struk.
class LayarToko extends ConsumerStatefulWidget {
  const LayarToko({super.key, required this.tempat, required this.pelaku});

  final Tempat tempat;
  final Pelaku pelaku;

  @override
  ConsumerState<LayarToko> createState() => _LayarTokoState();
}

class _LayarTokoState extends ConsumerState<LayarToko> {
  late final Future<(Toko, Usaha)> _data = _ambil();
  final _nama = TextEditingController();
  final _pemilik = TextEditingController();
  final _telepon = TextEditingController();
  final _alamat = TextEditingController();
  final _kota = TextEditingController();
  final _motto = TextEditingController();
  JenisUsaha? _jenis;
  bool _berubah = false;
  bool _menyimpan = false;
  String? _salahNama;
  String? _gagal;

  Future<(Toko, Usaha)> _ambil() async {
    final simpanan = ref.read(penyediaSimpananToko);
    final toko = await simpanan.toko(widget.tempat);
    final usaha = await simpanan.usaha(widget.tempat);
    _nama.text = toko.nama;
    _pemilik.text = toko.penanggungJawab ?? '';
    _telepon.text = toko.telepon ?? '';
    _alamat.text = toko.alamat ?? '';
    _kota.text = toko.kota ?? '';
    _motto.text = toko.motto ?? '';
    _jenis = usaha.jenis;
    return (toko, usaha);
  }

  @override
  void dispose() {
    for (final p in [_nama, _pemilik, _telepon, _alamat, _kota, _motto]) {
      p.dispose();
    }
    super.dispose();
  }

  void _diubah() => setState(() {
    _berubah = true;
    _salahNama = null;
  });

  Future<void> _simpan() async {
    if (_menyimpan) return;
    if (_nama.text.trim().isEmpty) {
      setState(() => _salahNama = 'Isi nama toko dulu.');
      return;
    }
    setState(() {
      _menyimpan = true;
      _gagal = null;
    });
    try {
      await ref
          .read(penyediaSimpananToko)
          .ubah(
            widget.tempat,
            widget.pelaku,
            IsiToko(
              nama: _nama.text,
              penanggungJawab: _pemilik.text,
              telepon: _telepon.text,
              alamat: _alamat.text,
              kota: _kota.text,
              motto: _motto.text,
              jenis: _jenis,
            ),
          );
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _gagal = switch (e) {
          TidakBisaDisimpan(:final pesan) => pesan,
          _ => 'Belum tersimpan. Coba lagi.',
        };
      });
      return;
    }
    if (!mounted) return;
    setState(() => _berubah = false);
    kabari(context, 'Pengaturan toko disimpan.');
    Navigator.of(context).pop();
  }

  Future<void> _tanyaBuang() async {
    final buang = await bukaDialog<bool>(
      context,
      judul: 'Perubahan belum disimpan',
      isi: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text('Kalau keluar sekarang, perubahannya hilang.', style: Huruf.isi),
          Tombol('Lanjut mengisi', ditekan: () => Navigator.of(context).pop()),
          Tombol(
            'Buang perubahan',
            jenis: JenisTombol.bahaya,
            ditekan: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (buang != true || !mounted) return;
    setState(() => _berubah = false);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_berubah && !_menyimpan,
      onPopInvokedWithResult: (sudah, _) {
        if (!sudah && !_menyimpan) _tanyaBuang();
      },
      child: FutureBuilder(
        future: _data,
        builder: (context, data) => Halaman(
          judul: 'Toko',
          isi: [
            if (data.hasError)
              const Pesan(
                'Data toko belum bisa dibaca. Kembali, lalu buka lagi.',
              )
            else if (data.hasData)
              ..._isian(),
          ],
          bawah: data.hasData
              ? Tombol(
                  _menyimpan ? 'Menyimpan...' : 'Simpan',
                  ditekan: _menyimpan ? null : _simpan,
                )
              : null,
        ),
      ),
    );
  }

  List<Widget> _isian() => [
    if (_gagal != null) Pesan(_gagal!),
    Isian(
      label: 'Nama toko',
      pengendali: _nama,
      besarkanKata: true,
      salah: _salahNama,
      berubah: (_) => _diubah(),
    ),
    Isian(
      label: 'Nama pemilik (boleh kosong)',
      pengendali: _pemilik,
      besarkanKata: true,
      berubah: (_) => _diubah(),
    ),
    Isian(
      label: 'Nomor HP toko (boleh kosong)',
      contoh: '0812-0000-0000',
      pengendali: _telepon,
      papanKetik: TextInputType.phone,
      penyaring: [
        FilteringTextInputFormatter.allow(RegExp('[0-9+ -]')),
        LengthLimitingTextInputFormatter(20),
      ],
      berubah: (_) => _diubah(),
    ),
    Isian(
      label: 'Alamat (boleh kosong)',
      pengendali: _alamat,
      besarkanKata: true,
      berubah: (_) => _diubah(),
    ),
    Isian(
      label: 'Kota (boleh kosong)',
      pengendali: _kota,
      besarkanKata: true,
      berubah: (_) => _diubah(),
    ),
    Isian(
      label: 'Motto (boleh kosong)',
      contoh: 'Tampil di struk',
      pengendali: _motto,
      berubah: (_) => _diubah(),
    ),
    IsianDropdown<JenisUsaha?>(
      label: 'Jenis usaha',
      contoh: 'Pilih jenis usaha',
      daftar: {
        for (final j in JenisUsaha.values) j: j.nama,
        null: 'Belum ditentukan',
      },
      terpilih: _jenis,
      dipilih: (j) {
        _jenis = j;
        _diubah();
      },
    ),
  ];
}

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia.dart';
import '../../aplikasi/struk/penyedia_struk.dart';
import '../../aplikasi/struk/susunan_struk.dart';
import '../../data/data_kasirio.dart';
import '../../data/setelan_struk.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'cetak_percobaan.dart';
import 'contoh_struk.dart';
import 'lembar_struk.dart';

/// Struk: tulisan toko dan yang ditampilkan, dengan contoh langsung.
class LayarIsiStruk extends ConsumerStatefulWidget {
  const LayarIsiStruk({super.key, required this.tempat, required this.pelaku});

  final Tempat tempat;
  final Pelaku pelaku;

  @override
  ConsumerState<LayarIsiStruk> createState() => _LayarIsiStrukState();
}

class _LayarIsiStrukState extends ConsumerState<LayarIsiStruk> {
  late final Future<void> _data = _ambil();
  final _contoh = contohNota();
  final _atas = TextEditingController();
  final _bawah = TextEditingController();
  late Toko _toko;
  Printer? _printer;
  SetelanStruk _isi = const SetelanStruk();
  bool _berubah = false;
  bool _menyimpan = false;
  String? _gagal;

  Future<void> _ambil() async {
    _toko = await ref.read(penyediaSimpananToko).toko(widget.tempat);
    _isi = await ref.read(penyediaSimpananStruk).setelan(widget.tempat);
    _printer = (await ref.read(penyediaSimpananPrinter).semua(widget.tempat))
        .firstOrNull;
    _atas.text = _isi.atas;
    _bawah.text = _isi.bawah;
  }

  @override
  void dispose() {
    _atas.dispose();
    _bawah.dispose();
    super.dispose();
  }

  void _ubah(SetelanStruk baru) => setState(() {
    _isi = baru;
    _berubah = true;
  });

  Future<void> _simpan() async {
    if (_menyimpan) return;
    setState(() {
      _menyimpan = true;
      _gagal = null;
    });
    try {
      await ref
          .read(penyediaSimpananStruk)
          .simpanSetelan(widget.tempat, widget.pelaku, _isi);
    } on Exception catch (e) {
      if (!mounted) return;
      return setState(() {
        _menyimpan = false;
        _gagal = e is TidakBisaDisimpan
            ? e.pesan
            : 'Belum tersimpan. Coba lagi.';
      });
    }
    if (!mounted) return;
    setState(() {
      _menyimpan = false;
      _berubah = false;
    });
    kabari(context, 'Isi struk disimpan.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => JagaPerubahan(
    berubah: _berubah,
    menyimpan: _menyimpan,
    child: FutureBuilder(
      future: _data,
      builder: (context, data) {
        final siap = data.connectionState == ConnectionState.done;
        return Halaman(
          judul: 'Struk',
          isi: [
            if (data.hasError)
              const Pesan(
                'Isi struk belum bisa dibaca. Kembali, lalu buka '
                'lagi.',
              )
            else if (siap)
              ..._halaman(),
          ],
          bawah: siap && !data.hasError
              ? Tombol(
                  _menyimpan ? 'Menyimpan...' : 'Simpan',
                  ditekan: _menyimpan ? null : () => unawaited(_simpan()),
                )
              : null,
        );
      },
    ),
  );

  List<Widget> _halaman() {
    final p = _printer;
    final lebar = p?.hurufPerBaris ?? lebarStrukBawaan;
    final contoh = susunStruk(
      _contoh,
      toko: _toko,
      lebar: lebar,
      setelan: _isi,
    );
    final lembar = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        LembarStruk(contoh),
        Text(
          p == null
              ? 'Contoh di kertas 58 mm.'
              : 'Contoh di kertas ${p.lebarKertas} mm, mengikuti ${p.nama}.',
          textAlign: TextAlign.center,
          style: Huruf.keterangan,
        ),
        if (p != null) TombolCetakPercobaan(p, isi: contoh),
      ],
    );
    final isian = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        if (_gagal != null) Pesan(_gagal!),
        Isian(
          label: 'Tulisan di atas (boleh kosong)',
          contoh: 'Contoh: Buka setiap hari',
          pengendali: _atas,
          penyaring: [LengthLimitingTextInputFormatter(150)],
          berubah: (v) => _ubah(_isi.ganti(atas: v)),
        ),
        Isian(
          label: 'Tulisan di bawah (boleh kosong)',
          contoh: SetelanStruk.bawahBawaan,
          pengendali: _bawah,
          penyaring: [LengthLimitingTextInputFormatter(150)],
          berubah: (v) => _ubah(_isi.ganti(bawah: v)),
        ),
        Kartu(
          judul: 'Yang ditampilkan',
          isi: [
            _saklar(
              'Alamat dan nomor HP toko',
              _isi.alamat,
              (v) => _isi.ganti(alamat: v),
            ),
            _saklar('Nama kasir', _isi.kasir, (v) => _isi.ganti(kasir: v)),
            _saklar(
              'Alamat pelanggan',
              _isi.alamatPelanggan,
              (v) => _isi.ganti(alamatPelanggan: v),
            ),
            _saklar(
              'Nomor di depan barang',
              _isi.nomorBarang,
              (v) => _isi.ganti(nomorBarang: v),
            ),
            _saklar('Satuan barang', _isi.satuan, (v) => _isi.ganti(satuan: v)),
            _saklar(
              'Jumlah semua barang',
              _isi.jumlahBarang,
              (v) => _isi.ganti(jumlahBarang: v),
            ),
            _saklar(
              'Persen pajak',
              _isi.persenPajak,
              (v) => _isi.ganti(persenPajak: v),
            ),
            _saklar(
              'Tempat tanda tangan',
              _isi.tandaTangan,
              (v) => _isi.ganti(tandaTangan: v),
              keterangan: 'Hanya di nota yang ada kasbonnya',
            ),
          ],
        ),
      ],
    );
    if (layarHp(context)) return [lembar, isian];
    // Berdampingan, supaya pengaruhnya langsung terlihat.
    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 20,
        children: [
          Expanded(child: isian),
          Expanded(child: lembar),
        ],
      ),
    ];
  }

  Widget _saklar(
    String judul,
    bool nyala,
    SetelanStruk Function(bool nyala) baru, {
    String? keterangan,
  }) => BarisSaklar(
    judul,
    keterangan: keterangan,
    nyala: nyala,
    diubah: (v) => _ubah(baru(v)),
  );
}

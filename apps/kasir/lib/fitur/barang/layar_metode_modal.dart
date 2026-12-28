import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/minta_pin.dart';
import '../../aplikasi/penyedia_barang.dart';
import '../../data/data_kasirio.dart';
import '../../data/izin.dart';
import '../../data/metode_modal.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'umum.dart';

/// Cara toko menghitung modal. Pengelola melihat, pemilik yang mengganti.
class LayarMetodeModal extends ConsumerStatefulWidget {
  const LayarMetodeModal({
    super.key,
    required this.tempat,
    required this.petugas,
  });

  final Tempat tempat;
  final Staf petugas;

  @override
  ConsumerState<LayarMetodeModal> createState() => _LayarMetodeModalState();
}

class _LayarMetodeModalState extends ConsumerState<LayarMetodeModal> {
  MetodeToko? _pilihan;
  bool _menyimpan = false;
  String? _gagal;

  Future<void> _simpan(MetodeToko metode) async {
    if (_menyimpan) return;
    final izin = await mintaIzinPemilik(
      context,
      ref,
      widget.tempat,
      petugas: widget.petugas,
      untuk: 'mengganti metode modal',
      tanya: (
        judul: 'Ganti metode modal?',
        isi:
            'Mulai nota berikutnya, modal dihitung dengan ${metode.nama}. Nota '
            'dan stok yang sudah ada tidak diubah.',
        tombol: 'Ganti metode',
      ),
    );
    if (izin == null || !mounted) return;
    setState(() {
      _menyimpan = true;
      _gagal = null;
    });
    try {
      await ref
          .read(penyediaSimpananStok)
          .gantiMetode(
            widget.tempat,
            Pelaku(widget.petugas.id),
            izin.bukti,
            metode,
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
    setState(() {
      _menyimpan = false;
      _pilihan = null;
    });
    kabari(context, 'Metode modal diganti ke ${metode.nama}.');
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(penyediaMetodeModal);
    final sekarang = data.value;
    final boleh = widget.petugas.peran.bolehAturModal;
    final pilihan = _pilihan ?? sekarang;
    final diganti = pilihan != null && pilihan != sekarang;
    return Halaman(
      judul: 'Metode Modal',
      isi: [
        Text(
          'Menentukan harga beli mana yang dipakai saat barang terjual, supaya '
          'untungnya benar.',
          style: Huruf.isi,
        ),
        if (data.hasError)
          Pesan(
            'Metode modal belum bisa dibaca. Datanya tidak diubah.',
            tindakan: 'Coba lagi',
            ditekan: () => ref.invalidate(penyediaMetodeModal),
          ),
        if (pilihan != null) ...[
          Kartu(
            isi: [
              for (final m in MetodeToko.values)
                _Metode(
                  m,
                  aktif: m == pilihan,
                  dipakai: m == sekarang,
                  ditekan: boleh && !_menyimpan
                      ? () => setState(() {
                          _pilihan = m;
                          _gagal = null;
                        })
                      : null,
                ),
            ],
          ),
          _Contoh(pilihan),
          Text(
            boleh
                ? 'Mengganti metode hanya berlaku untuk nota berikutnya. Nota '
                      'dan stok yang sudah ada tidak diubah.'
                : 'Hanya pemilik yang bisa mengganti metode modal.',
            style: Huruf.keterangan,
          ),
        ],
        if (_gagal != null) Pesan(_gagal!),
      ],
      bawah: boleh && diganti
          ? Tombol(
              _menyimpan ? 'Menyimpan...' : 'Pakai ${pilihan.nama}',
              ditekan: _menyimpan ? null : () => _simpan(pilihan),
            )
          : null,
    );
  }
}

class _Metode extends StatelessWidget {
  const _Metode(
    this.metode, {
    required this.aktif,
    required this.dipakai,
    required this.ditekan,
  });

  final MetodeToko metode;
  final bool aktif;
  final bool dipakai;
  final VoidCallback? ditekan;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: ditekan != null,
      selected: aktif,
      child: InkWell(
        onTap: ditekan,
        child: Container(
          color: aktif ? Warna.sekunder : null,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            spacing: 12,
            children: [
              Icon(
                aktif ? Icons.radio_button_checked : Icons.radio_button_off,
                color: aktif ? Warna.utamaDitekan : Warna.teksPudar,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dipakai ? '${metode.nama} (dipakai)' : metode.nama,
                      style: Huruf.baris,
                    ),
                    Text(metode.penjelasan, style: Huruf.keterangan),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Contoh yang sama untuk semua metode, dihitung dengan rumus yang sama
/// dengan nota.
class _Contoh extends StatelessWidget {
  const _Contoh(this.metode);

  final MetodeToko metode;

  static const _lama = 10000;
  static const _baru = 12000;
  static const _jual = 15000;

  @override
  Widget build(BuildContext context) {
    final sepuluh = Jumlah.utuh(10);
    var stok = const StokBarang();
    for (final (id, harga) in [('lama', _lama), ('baru', _baru)]) {
      stok = barangMasuk(stok, id: id, jumlah: sepuluh, hargaBeli: harga).stok;
    }
    final modal = jumlahModal(
      barangKeluar(
        stok,
        metode: metode.metode,
        jumlah: sepuluh,
        hargaBeli: _baru,
      ).modal,
    );
    final jual = sepuluh.kali(_jual);
    return Kartu(
      judul: 'Contoh ${metode.nama}',
      isi: [
        BarisNilai('Datang pertama', '10 Pcs, ${tulisRupiah(_lama)}'),
        BarisNilai('Datang kedua', '10 Pcs, ${tulisRupiah(_baru)}'),
        BarisNilai('Terjual 10 Pcs', tulisRupiah(jual)),
        BarisNilai('Modalnya', tulisRupiah(modal)),
        BarisNilai('Untung', tulisRupiah(jual - modal)),
      ],
    );
  }
}

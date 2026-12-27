import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../../aplikasi/penyedia_kasir.dart';
import '../../../aplikasi/penyedia_pesanan.dart';
import '../../../data/hitungan_keranjang.dart';
import '../../../data/hitungan_pesanan.dart';
import '../../../data/simpanan/simpanan_pesanan.dart';
import '../../../data/simpanan/umum.dart';
import '../../../tampilan/tampilan.dart';
import '../bagian/rincian_total.dart';
import '../kendali_keranjang.dart';
import 'umum.dart';

/// Isi dialog Gabung pesanan: pilih pesanannya, lalu setujui akibatnya.
/// Mengembalikan benar kalau sudah digabung.
class IsianGabung extends ConsumerStatefulWidget {
  const IsianGabung({
    super.key,
    required this.tempat,
    required this.pelaku,
    required this.asal,
  });

  final Tempat tempat;
  final Pelaku pelaku;

  /// Pesanan yang tetap ada. Yang lain masuk ke sini.
  final PesananLengkap asal;

  @override
  ConsumerState<IsianGabung> createState() => _IsianGabungState();
}

class _IsianGabungState extends ConsumerState<IsianGabung> {
  static const _paling = 50;

  String _teks = '';
  final _dipilih = <String, PesananLengkap>{};
  HasilGabung? _hasil;
  bool _sibuk = false;
  String? _gagal;

  List<String> get _id => [widget.asal.id, ..._dipilih.keys];

  Future<void> _kerjakan(Future<void> Function() tindakan) async {
    if (_sibuk) return;
    setState(() {
      _sibuk = true;
      _gagal = null;
    });
    try {
      await tindakan();
    } on Object catch (e) {
      // Kembali ke daftar, karena yang dilihat sudah tidak sama.
      _hasil = null;
      _gagal = pesanGagalPesanan(e);
    }
    if (mounted) setState(() => _sibuk = false);
  }

  Future<void> _lihat() async => _hasil = await ref
      .read(penyediaSimpananPesanan)
      .lihatGabung(widget.tempat, _id);

  Future<void> _gabung(HasilGabung hasil) async {
    await ref
        .read(penyediaSimpananPesanan)
        .gabung(widget.tempat, widget.pelaku, _id, disetujui: hasil);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final hasil = _hasil;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        if (_gagal case final g?) Pesan(g),
        ...hasil == null ? _pilih() : _setujui(hasil),
      ],
    );
  }

  List<Widget> _pilih() {
    final dibuka = ref.watch(
      penyediaKeranjang.select((k) => k.value?.isi.keranjang.pesananId),
    );
    final kelipatan = ref.watch(penyediaPilihanKasir).value?.pembulatan ?? 0;
    final semua = ref
        .watch(
          penyediaPesanan((
            teks: _teks.trim(),
            jenis: null,
            arsip: false,
            paling: _paling,
          )),
        )
        .value;
    final lainnya = [
      for (final p in semua ?? const <PesananLengkap>[])
        if (p.id != widget.asal.id && p.id != dibuka) p,
    ];
    return [
      Text(
        'Pilih pesanan yang dimasukkan ke ${widget.asal.sebutan}.',
        style: Huruf.isi,
      ),
      if (lainnya.length > 8 || _teks.isNotEmpty)
        IsianCari(
          petunjuk: 'Cari nama, meja, atau barang',
          berubah: (v) => setState(() => _teks = v),
        ),
      if (semua != null && lainnya.isEmpty)
        Text(
          _teks.trim().isEmpty
              ? 'Belum ada pesanan lain. Pesanan yang sedang dibuka di '
                    'keranjang harus ditahan dulu.'
              : 'Tidak ditemukan. Coba kata lain.',
          style: Huruf.isi,
        )
      else if (lainnya.isNotEmpty)
        Kartu(
          isi: [
            for (final p in lainnya)
              Baris(
                p.sebutan,
                keterangan:
                    '${ringkasIsi(p.isi)}\n'
                    '${tulisRupiah(p.isi.total(kelipatan: kelipatan).total)}',
                terpilih: _dipilih.containsKey(p.id),
                panah: false,
                awal: Icon(
                  _dipilih.containsKey(p.id)
                      ? Icons.check_box
                      : Icons.check_box_outline_blank,
                  color: _dipilih.containsKey(p.id)
                      ? Warna.utama
                      : Warna.teksPudar,
                ),
                ditekan: () => setState(
                  () => _dipilih.containsKey(p.id)
                      ? _dipilih.remove(p.id)
                      : _dipilih[p.id] = p,
                ),
              ),
          ],
        ),
      Tombol(
        'Lanjut',
        ditekan: _dipilih.isEmpty || _sibuk ? null : () => _kerjakan(_lihat),
      ),
    ];
  }

  List<Widget> _setujui(HasilGabung hasil) {
    final kelipatan = ref.watch(penyediaPilihanKasir).value?.pembulatan ?? 0;
    final semua = [widget.asal, ..._dipilih.values];
    final pelanggan = {for (final p in semua) ?p.pelanggan};
    return [
      if (hasil.kembaliBawaan.isNotEmpty)
        Text(
          'Barang yang sama dijumlahkan: ${hasil.kembaliBawaan.join(', ')}. '
          'Harga dan diskonnya kembali ke daftar barang, dan catatannya '
          'dikosongkan.',
          style: Huruf.isi,
        ),
      Text(
        'Diskon nota, layanan, pajak, dan biaya kembali ke pilihan bawaan '
        'toko.',
        style: Huruf.isi,
      ),
      if (pelanggan.length > 1)
        Text('Pelanggan yang dipakai: ${pelanggan.first}.', style: Huruf.isi),
      Kartu(
        isi: [
          for (final p in semua)
            BarisNilai(
              p.sebutan,
              tulisRupiah(p.isi.total(kelipatan: kelipatan).total),
            ),
        ],
      ),
      BarisUang(
        'Total setelah digabung',
        tulisRupiah(hasil.isi.total(kelipatan: kelipatan).total),
      ),
      const Pesan(
        'Penggabungan tidak bisa diurungkan.',
        jenis: JenisPesan.peringatan,
      ),
      Tombol(
        _sibuk ? 'Menggabungkan...' : 'Gabungkan ${semua.length} pesanan',
        ditekan: _sibuk ? null : () => _kerjakan(() => _gabung(hasil)),
      ),
      Tombol(
        'Pilih lagi',
        jenis: JenisTombol.garis,
        ditekan: _sibuk ? null : () => setState(() => _hasil = null),
      ),
    ];
  }
}

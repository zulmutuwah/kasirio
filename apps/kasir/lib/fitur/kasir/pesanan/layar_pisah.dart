import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../../aplikasi/penyedia.dart';
import '../../../aplikasi/penyedia_kasir.dart';
import '../../../aplikasi/penyedia_pesanan.dart';
import '../../../data/data_kasirio.dart';
import '../../../data/hitungan_keranjang.dart';
import '../../../data/hitungan_pesanan.dart';
import '../../../data/simpanan/simpanan_potongan.dart';
import '../../../data/simpanan/umum.dart';
import '../../../tampilan/tampilan.dart';
import '../kendali_keranjang.dart';
import 'umum.dart';

/// Pisah Nota: memilih barang di keranjang yang dibayar sekarang. Ditutup
/// dengan benar kalau yang dipilih sudah ada di keranjang dan siap dibayar.
class LayarPisah extends ConsumerStatefulWidget {
  const LayarPisah({super.key, required this.tempat});

  final Tempat tempat;

  @override
  ConsumerState<LayarPisah> createState() => _LayarPisahState();
}

class _LayarPisahState extends ConsumerState<LayarPisah> {
  // Keranjang tidak berubah selama layar ini terbuka.
  late final _isi = ref.read(penyediaKeranjang).requireValue.isi;
  late final _dibayar = List.filled(_isi.baris.length, 0);
  bool _menyimpan = false;
  String? _gagal;

  void _atur(int i, int jumlah) => setState(() {
    _dibayar[i] = min(max(jumlah, 0), _isi.baris[i].jumlah);
    _gagal = null;
  });

  Future<void> _ketik(int i) => bukaDialog<void>(
    context,
    judul: _isi.baris[i].nama,
    isi: (_) => _IsianDibayar(
      baris: _isi.baris[i],
      dibayar: _dibayar[i],
      disimpan: (jumlah) => _atur(i, jumlah),
    ),
  );

  Future<void> _pisah() async {
    if (_menyimpan) return;
    setState(() {
      _menyimpan = true;
      _gagal = null;
    });
    final simpanan = ref.read(penyediaSimpananPesanan);
    final pelaku = Pelaku(ref.read(penyediaPetugas).requireValue!.id);
    try {
      await ref
          .read(penyediaKeranjang.notifier)
          .gantiDengan(
            (isi) => simpanan.pisah(widget.tempat, pelaku, isi, _dibayar),
          );
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _gagal = pesanGagalPesanan(e);
      });
      return;
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final kelipatan = ref.watch(penyediaPilihanKasir).value?.pembulatan ?? 0;
    final bagi = bagiKeranjang(
      _isi,
      _dibayar,
      bawaan: ref.watch(penyediaBawaanNota).value ?? const BawaanNota(),
    );
    final semua = bagi.sisa.kosong;
    final k = _isi.keranjang;
    final adaPilihanNota =
        k.diskonPersen != null ||
        k.diskonRupiah != null ||
        k.layananPersen > 0 ||
        _isi.biaya.isNotEmpty ||
        _isi.baris.any((b) => b.diskon != null);
    return PopScope(
      canPop: !_menyimpan,
      child: Halaman(
        judul: 'Pisah Nota',
        bawah: Tombol(
          _menyimpan ? 'Menyimpan...' : 'Bayar yang dipilih',
          ditekan: _menyimpan || semua || bagi.dipisah.kosong ? null : _pisah,
        ),
        isi: [
          Text(
            'Pilih barang yang dibayar sekarang. Sisanya tetap di Pesanan '
            'Tertahan.',
            style: Huruf.isi,
          ),
          if (_gagal case final g?) Pesan(g),
          Kartu(
            isi: [
              for (final (i, b) in _isi.baris.indexed)
                _BarisPisah(
                  baris: b,
                  dibayar: _dibayar[i],
                  diatur: _menyimpan ? null : (jumlah) => _atur(i, jumlah),
                  diketik: _menyimpan ? null : () => unawaited(_ketik(i)),
                ),
            ],
          ),
          if (semua)
            const Pesan(
              'Semua barang dipilih. Sisakan sebagian, atau kembali dan bayar '
              'langsung dari keranjang.',
              jenis: JenisPesan.peringatan,
            ),
          KotakAngka([
            Angka(
              'Dibayar sekarang',
              tulisRupiah(bagi.dipisah.total(kelipatan: kelipatan).total),
            ),
            Angka(
              'Sisa pesanan',
              tulisRupiah(
                semua ? 0 : bagi.sisa.total(kelipatan: kelipatan).total,
              ),
            ),
          ]),
          if (adaPilihanNota)
            Text(
              'Nota yang dipisah tanpa diskon, layanan, dan biaya. Sisa '
              'pesanannya tidak berubah.',
              style: Huruf.keterangan,
            ),
        ],
      ),
    );
  }
}

class _BarisPisah extends StatelessWidget {
  const _BarisPisah({
    required this.baris,
    required this.dibayar,
    required this.diatur,
    required this.diketik,
  });

  final KeranjangBaris baris;
  final int dibayar;
  final ValueChanged<int>? diatur;
  final VoidCallback? diketik;

  @override
  Widget build(BuildContext context) {
    final atur = diatur;
    final satuan = baris.satuan == null ? '' : ' ${baris.satuan}';
    final sebagian = dibayar > 0 && dibayar < baris.jumlah;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(baris.nama, style: Huruf.baris),
                Text(
                  'Ada ${tulisJumlah(baris.jumlah)}$satuan, '
                  '${tulisRupiah(baris.hitungan.subtotal)}',
                  style: Huruf.keterangan,
                ),
                if (baris.nominal != null && sebagian)
                  Text(
                    'Kalau dibagi, dihitung ${tulisRupiah(baris.harga)} '
                    'per${satuan.isEmpty ? ' satuan' : satuan}.',
                    style: Huruf.keterangan.copyWith(color: Warna.peringatan),
                  ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                onPressed: atur == null || dibayar == 0
                    ? null
                    : () => atur(dibayar - 1000),
                tooltip: 'Kurangi ${baris.nama}',
                icon: const Icon(Icons.remove),
              ),
              Flexible(
                child: Semantics(
                  hint: 'Ketik jumlahnya',
                  child: Tombol(
                    '${tulisJumlah(dibayar)} dari '
                    '${tulisJumlah(baris.jumlah)}',
                    jenis: JenisTombol.tautan,
                    penuh: false,
                    ditekan: diketik,
                  ),
                ),
              ),
              IconButton(
                onPressed: atur == null || dibayar == baris.jumlah
                    ? null
                    : () => atur(dibayar + 1000),
                tooltip: 'Tambah ${baris.nama}',
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IsianDibayar extends StatefulWidget {
  const _IsianDibayar({
    required this.baris,
    required this.dibayar,
    required this.disimpan,
  });

  final KeranjangBaris baris;
  final int dibayar;
  final ValueChanged<int> disimpan;

  @override
  State<_IsianDibayar> createState() => _IsianDibayarState();
}

class _IsianDibayarState extends State<_IsianDibayar> {
  late final _jumlah = TextEditingController(
    text: widget.dibayar == 0 ? '' : isianJumlah(widget.dibayar),
  );
  String? _salah;

  @override
  void dispose() {
    _jumlah.dispose();
    super.dispose();
  }

  void _pakai(int? jumlah) {
    if (jumlah == null || jumlah > widget.baris.jumlah) {
      return setState(
        () => _salah = 'Isi paling banyak ${tulisJumlah(widget.baris.jumlah)}.',
      );
    }
    widget.disimpan(jumlah);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      IsianJumlah(
        label: 'Dibayar sekarang',
        pengendali: _jumlah,
        satuan: widget.baris.satuan,
        salah: _salah,
        berubah: (_) => setState(() => _salah = null),
      ),
      Tombol(
        'Pakai jumlah ini',
        ditekan: () => _pakai(bacaJumlah(_jumlah.text)?.perseribu),
      ),
      Tombol(
        'Semuanya, ${tulisJumlah(widget.baris.jumlah)}',
        jenis: JenisTombol.garis,
        ditekan: () => _pakai(widget.baris.jumlah),
      ),
    ],
  );
}

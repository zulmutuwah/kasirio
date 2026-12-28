import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_kasir.dart';
import '../../aplikasi/sambungan.dart';
import '../../aplikasi/susunan_pita.dart';
import '../../data/data_kasirio.dart';
import '../../data/izin.dart';
import '../../data/simpanan/simpanan_barang.dart';
import '../../data/simpanan/umum.dart';
import '../../perangkat/alat_scan.dart';
import '../../perangkat/scan_kamera.dart';
import '../../tampilan/tampilan.dart';
import 'bagian/daftar_barang.dart';
import 'bagian/isian_baris.dart';
import 'bagian/isian_ketik_harga.dart';
import 'bagian/panel_keranjang.dart';
import '../../data/hitungan_keranjang.dart';
import 'kendali_keranjang.dart';
import 'pesanan/layar_pesanan.dart' show PesananDibuka;
import 'pesanan/tombol_pesanan.dart';

/// Transaksi Kasir. Di HP, daftar barang dan keranjang bergantian. Di layar
/// lebar berdampingan.
class LayarKasir extends ConsumerStatefulWidget {
  const LayarKasir({
    super.key,
    required this.tempat,
    required this.petugas,
    required this.menu,
  });

  final Tempat tempat;
  final Staf petugas;
  final Widget menu;

  @override
  ConsumerState<LayarKasir> createState() => _LayarKasirState();
}

class _LayarKasirState extends ConsumerState<LayarKasir> {
  late final AlatScan _alat;
  bool _lihatKeranjang = false;

  @override
  void initState() {
    super.initState();
    _alat = AlatScan(
      terbaca: (kode) => unawaited(_dariKode(kode)),
      aktif: () => mounted && (ModalRoute.of(context)?.isCurrent ?? false),
    )..mulai();
  }

  @override
  void dispose() {
    _alat.berhenti();
    super.dispose();
  }

  KendaliKeranjang get _kendali => ref.read(penyediaKeranjang.notifier);

  /// Barang timbangan ditanya dulu jumlahnya.
  Future<void> _pilih(BarangStok barang) async {
    if (!ref.read(penyediaKeranjang).hasValue) return;
    if (!satuanTimbangan(barang.barang.satuan)) return _kendali.tambah(barang);
    await bukaDialog<void>(
      context,
      judul: barang.barang.nama,
      isi: (_) => IsianTimbangan(barang: barang),
    );
  }

  /// Dari alat scan, kamera, atau kode yang diketik di kolom cari. Hasilnya
  /// isi keranjang untuk barang itu, supaya terlihat di layar kamera.
  Future<String?> _dariKode(String kode) async {
    final barang = await ref
        .read(penyediaSimpananKasir)
        .denganKode(widget.tempat, kode);
    if (!mounted) return null;
    if (barang != null) {
      await _pilih(barang);
      if (!mounted) return null;
      final isi = ref.read(penyediaKeranjang).value?.isi;
      final jumlah = (isi?.baris ?? const [])
          .where((b) => b.barangId == barang.barang.id)
          .fold(0, (j, b) => j + b.jumlah);
      if (jumlah == 0) return null;
      return '${barang.barang.nama}: ${tulisJumlah(jumlah)} '
          '${barang.barang.satuan} di keranjang';
    }
    // Memakai dialog, supaya barang yang gagal terbaca tidak terlewat.
    await bukaDialog<void>(
      context,
      judul: 'Barang belum ada',
      isi: (dialog) => _BelumAda(
        kode: kode,
        tambah: _bisaTambah
            ? () {
                Navigator.of(dialog).pop();
                _tambahBarang(kode);
              }
            : null,
        ketik: () {
          Navigator.of(dialog).pop();
          _ketikHarga();
        },
      ),
    );
    return null;
  }

  bool get _bisaTambah =>
      widget.petugas.peran.bolehUbahBarang &&
      ref.read(penyediaSambunganKasir).tambahBarang != null;

  void _tambahBarang([String? kode]) => unawaited(
    ref.read(penyediaSambunganKasir).tambahBarang!(context, kode: kode),
  );

  void _ketikHarga() => unawaited(
    bukaDialog<void>(
      context,
      judul: 'Ketik harga saja',
      isi: (_) => const IsianKetikHarga(),
    ),
  );

  void _aturKeranjang(bool lihat) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _lihatKeranjang = lihat);
  }

  void _pesananDibuka(PesananDibuka hasil) {
    _aturKeranjang(true);
    if (hasil.adaYangDitahan) {
      kabari(context, 'Isi keranjang sebelumnya ikut ditahan.');
    }
    if (hasil.pisah) unawaited(bukaPisahNota(context, ref, widget.tempat));
  }

  @override
  Widget build(BuildContext context) {
    // Dari dialog atau alat scan, isinya bisa habis selagi keranjang terbuka.
    final adaIsi = ref.watch(
      penyediaKeranjang.select((k) => !(k.value?.isi.kosong ?? true)),
    );
    // Setelah dibayar, HP kembali ke daftar barang untuk pembeli berikutnya.
    ref.listen(penyediaKeranjang.select((k) => k.value?.isi.kosong ?? true), (
      _,
      kosong,
    ) {
      final diDepan = ModalRoute.of(context)?.isCurrent ?? true;
      if (kosong && !diDepan && _lihatKeranjang) _aturKeranjang(false);
    });
    final hp = layarHp(context);
    final diKeranjang = hp && _lihatKeranjang;
    final kamera = ref.watch(penyediaScanKamera);
    final pita = susunPita(
      ref,
      tempat: widget.tempat,
      petugas: widget.petugas,
      // Di keranjang HP tempatnya dipakai isi keranjang.
      ringkas: diKeranjang,
    );
    final daftar = DaftarBarangKasir(
      petugas: widget.petugas,
      dipilih: _pilih,
      kode: _dariKode,
      tambah: _bisaTambah ? _tambahBarang : null,
      ketikHarga: _ketikHarga,
    );
    final panel = PanelKeranjang(
      tempat: widget.tempat,
      petugas: widget.petugas,
      kaki: !hp,
    );

    return PopScope(
      canPop: !diKeranjang,
      onPopInvokedWithResult: (sudah, _) {
        if (!sudah && diKeranjang) _aturKeranjang(false);
      },
      child: Scaffold(
        appBar: AppBar(
          // Tombol di kanan menyisakan sedikit tempat untuk judul di HP.
          titleSpacing: hp ? 4 : null,
          title: Text(diKeranjang ? 'Keranjang' : 'Transaksi Kasir'),
          leading: diKeranjang
              ? BackButton(onPressed: () => _aturKeranjang(false))
              : null,
          actions: diKeranjang
              ? null
              : [
                  if (kamera != null)
                    IconButton(
                      onPressed: () =>
                          unawaited(kamera.buka(context, terbaca: _dariKode)),
                      tooltip: 'Scan dengan kamera',
                      icon: const Icon(Icons.qr_code_scanner),
                    ),
                  if (!hp && _bisaTambah)
                    IconButton(
                      onPressed: _tambahBarang,
                      tooltip: 'Tambah barang',
                      icon: const Icon(Icons.add_box_outlined),
                    ),
                  if (!hp)
                    IconButton(
                      onPressed: _ketikHarga,
                      tooltip: 'Ketik harga saja',
                      icon: const Icon(Icons.dialpad),
                    ),
                  TombolPesanan(
                    tempat: widget.tempat,
                    petugas: widget.petugas,
                    dibuka: _pesananDibuka,
                  ),
                  // Di HP tempatnya tidak cukup untuk semua ikon.
                  if (hp)
                    PopupMenuButton<VoidCallback>(
                      tooltip: 'Pilihan lain',
                      color: Warna.permukaan,
                      onSelected: (tindakan) => tindakan(),
                      itemBuilder: (_) => [
                        if (_bisaTambah)
                          PopupMenuItem(
                            value: _tambahBarang,
                            child: Text('Tambah barang', style: Huruf.baris),
                          ),
                        PopupMenuItem(
                          value: _ketikHarga,
                          child: Text('Ketik harga saja', style: Huruf.baris),
                        ),
                      ],
                    ),
                  const SizedBox(width: 4),
                ],
        ),
        drawer: widget.menu,
        // Di sini, supaya kabar singkat muncul di atasnya.
        bottomNavigationBar: !hp || !adaIsi
            ? null
            : !diKeranjang
            ? _BilahKeranjang(ditekan: () => _aturKeranjang(true))
            : DecoratedBox(
                decoration: const BoxDecoration(
                  color: Warna.permukaan,
                  border: Border(top: BorderSide(color: Warna.garis)),
                ),
                child: SafeArea(child: KakiKeranjang(tempat: widget.tempat)),
              ),
        body: SafeArea(
          child: Column(
            children: [
              pita,
              Expanded(
                child: hp
                    // Daftarnya tetap ada, supaya posisi gesernya tidak hilang.
                    ? IndexedStack(
                        index: diKeranjang ? 1 : 0,
                        sizing: StackFit.expand,
                        children: [daftar, panel],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: daftar),
                          const VerticalDivider(width: 1, color: Warna.garis),
                          SizedBox(
                            width: 420,
                            child: ColoredBox(
                              color: Warna.permukaan,
                              child: panel,
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Isi dan total keranjang di bawah daftar barang, khusus HP.
class _BilahKeranjang extends ConsumerWidget {
  const _BilahKeranjang({required this.ditekan});

  final VoidCallback ditekan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isi = ref.watch(penyediaKeranjang).value?.isi;
    if (isi == null) return const SizedBox();
    final kelipatan = ref.watch(penyediaPilihanKasir).value?.pembulatan ?? 0;
    final teks = Huruf.tombol.copyWith(color: Colors.white);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: MergeSemantics(
          child: Semantics(
            button: true,
            child: Material(
              color: Warna.utama,
              borderRadius: sudutTombol,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: ditekan,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      spacing: 12,
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${isi.baris.length} barang',
                                style: Huruf.keterangan.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                tulisRupiah(
                                  isi.total(kelipatan: kelipatan).total,
                                ),
                                style: Huruf.judulBilah.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text('Lanjut', style: teks),
                        const Icon(Icons.chevron_right, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BelumAda extends StatelessWidget {
  const _BelumAda({
    required this.kode,
    required this.tambah,
    required this.ketik,
  });

  final String kode;
  final VoidCallback? tambah;
  final VoidCallback ketik;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Text(
        'Kode $kode tidak ditemukan di daftar barang yang dijual.',
        style: Huruf.isi,
      ),
      if (tambah != null) Tombol('Tambah barang', ditekan: tambah),
      Tombol(
        'Ketik harga saja',
        jenis: tambah == null ? JenisTombol.utama : JenisTombol.sekunder,
        ditekan: ketik,
      ),
    ],
  );
}

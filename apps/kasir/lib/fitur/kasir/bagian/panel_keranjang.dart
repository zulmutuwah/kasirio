import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../../aplikasi/minta_pin.dart';
import '../../../aplikasi/penyedia_kasir.dart';
import '../../../aplikasi/sambungan.dart';
import '../../../data/data_kasirio.dart';
import '../../../data/izin.dart';
import '../../../data/simpanan/simpanan_barang.dart';
import '../../../data/simpanan/simpanan_kasir.dart';
import '../../../data/simpanan/simpanan_keranjang.dart';
import '../../../data/simpanan/simpanan_pesanan.dart';
import '../../../data/simpanan/umum.dart';
import '../../../tampilan/tampilan.dart';
import '../../pelanggan/pilih_pelanggan.dart';
import '../../../data/hitungan_keranjang.dart';
import '../kendali_keranjang.dart';
import '../pesanan/layar_pisah.dart';
import '../pesanan/umum.dart';
import 'isian_baris.dart';
import 'isian_nota.dart';
import 'pita_tukar.dart';
import 'rincian_total.dart';

/// Isi keranjang, pilihan untuk seluruh nota, dan totalnya.
class PanelKeranjang extends ConsumerStatefulWidget {
  const PanelKeranjang({
    super.key,
    required this.tempat,
    required this.petugas,
    this.kaki = true,
  });

  final Tempat tempat;
  final Staf petugas;

  /// Menampilkan [KakiKeranjang] di bawahnya. Di HP, kakinya ada di bilah
  /// bawah halaman.
  final bool kaki;

  @override
  ConsumerState<PanelKeranjang> createState() => _PanelKeranjangState();
}

class _PanelKeranjangState extends ConsumerState<PanelKeranjang> {
  final _barisAkhir = GlobalKey();

  KendaliKeranjang get _kendali => ref.read(penyediaKeranjang.notifier);

  void _hapus(int urutan) {
    final nama = ref
        .read(penyediaKeranjang)
        .requireValue
        .isi
        .baris[urutan]
        .nama;
    final kendali = _kendali;
    final lama = kendali.hapus(urutan);
    kabari(
      context,
      '$nama dihapus.${_masihTertahan(lama)}',
      urungkan: () => kendali.kembalikan(lama, urutan: urutan),
    );
  }

  void _kosongkan() {
    final kendali = _kendali;
    final lama = kendali.kosongkan();
    kabari(
      context,
      'Keranjang dikosongkan.${_masihTertahan(lama)}',
      urungkan: () => kendali.kembalikan(lama),
    );
  }

  /// Mengosongkan keranjang tidak menghapus pesanan asalnya.
  String _masihTertahan(IsiKeranjang lama) {
    final sekarang = ref.read(penyediaKeranjang).requireValue.isi;
    return lama.keranjang.pesananId != null &&
            sekarang.keranjang.pesananId == null
        ? ' Pesanannya masih tertahan.'
        : '';
  }

  void _dialog(String judul, Widget isi) =>
      unawaited(bukaDialog<void>(context, judul: judul, isi: (_) => isi));

  @override
  Widget build(BuildContext context) {
    ref.listen(penyediaKeranjang.select((k) => k.value?.isi.baris.length), (
      lama,
      baru,
    ) {
      if (lama == null || (baru ?? 0) <= lama) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final akhir = _barisAkhir.currentContext;
        if (akhir == null) return;
        Scrollable.ensureVisible(
          akhir,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          duration: const Duration(milliseconds: 150),
        );
      });
    });

    final nilai = ref.watch(penyediaKeranjang);
    if (nilai.hasError) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Align(
          alignment: Alignment.topCenter,
          child: Pesan(
            'Keranjang belum bisa dibuka.',
            tindakan: 'Coba lagi',
            ditekan: () => ref.invalidate(penyediaKeranjang),
          ),
        ),
      );
    }
    final keadaan = nilai.value;
    if (keadaan == null) return const SizedBox();
    final isi = keadaan.isi;
    if (isi.kosong) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Text('Keranjang masih kosong', style: Huruf.judulKartu),
              Text(
                'Barang yang dipilih muncul di sini.',
                textAlign: TextAlign.center,
                style: Huruf.isi,
              ),
            ],
          ),
        ),
      );
    }

    final pilihan =
        ref.watch(penyediaPilihanKasir).value ?? const PilihanKasir();
    final barang = ref.watch(penyediaBarangKeranjang).value ?? const {};
    final periksa =
        ref.watch(penyediaPeriksaKeranjang).value ?? const PeriksaKeranjang();
    final total = isi.total(kelipatan: pilihan.pembulatan);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                // Di layar lebar sudah tampil di atas daftar barang.
                if (!widget.kaki && isi.tukar != null) const PitaTukar(),
                ..._peringatan(keadaan, periksa),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              '${isi.baris.length} barang',
                              style: Huruf.judulKartu,
                            ),
                          ),
                          if (isi.keranjang.pesananId != null)
                            Text(_sebutan(isi.keranjang), style: Huruf.label),
                        ],
                      ),
                    ),
                    if (bisaDipisah(isi))
                      Tombol(
                        'Pisah nota',
                        jenis: JenisTombol.tautan,
                        penuh: false,
                        ditekan: () => unawaited(
                          bukaPisahNota(context, ref, widget.tempat),
                        ),
                      ),
                    Tombol(
                      'Kosongkan',
                      jenis: JenisTombol.tautan,
                      penuh: false,
                      ditekan: _kosongkan,
                    ),
                  ],
                ),
                Kartu(
                  isi: [
                    for (final b in isi.baris)
                      _BarisKeranjang(
                        key: b.urutan == isi.baris.length - 1
                            ? _barisAkhir
                            : null,
                        baris: b,
                        barang: barang[b.barangId],
                        ditekan: () => _dialog(
                          b.nama,
                          IsianBaris(
                            baris: b,
                            petugas: widget.petugas,
                            barang: barang[b.barangId],
                            dihapus: () => _hapus(b.urutan),
                          ),
                        ),
                        jumlahDiubah: (jumlah) => jumlah <= 0
                            ? _hapus(b.urutan)
                            : _kendali.aturJumlah(b.urutan, jumlah),
                      ),
                  ],
                ),
                _untukNota(isi, pilihan),
                RincianTotal(isi, total: total),
                if (pilihan.perkiraanUntung &&
                    widget.petugas.peran.bolehLihatModal)
                  _Untung(periksa),
              ],
            ),
          ),
        ),
        if (widget.kaki) ...[
          const Divider(),
          KakiKeranjang(tempat: widget.tempat),
        ],
      ],
    );
  }

  /// Pesanan tertahan yang sedang dibuka.
  String _sebutan(Keranjang k) => sebutanPesanan(
    nama: k.nama,
    pelanggan: k.pelangganId == null
        ? null
        : ref.watch(penyediaSatuPelanggan(k.pelangganId!)).value?.nama,
    meja: k.meja,
  );

  List<Widget> _peringatan(
    KeadaanKeranjang keadaan,
    PeriksaKeranjang periksa,
  ) => [
    if (keadaan.gagalSimpan)
      Pesan(
        'Keranjang belum tersimpan di perangkat ini. Jualan tetap bisa '
        'dilanjutkan.',
        tindakan: 'Coba lagi',
        ditekan: _kendali.cobaSimpanLagi,
      ),
    if (keadaan.dipulihkan)
      const Pesan(
        'Keranjang terakhir dibuka lagi. Periksa dulu isinya.',
        jenis: JenisPesan.berhasil,
      ),
    if (periksa.stokKurang.isNotEmpty)
      Pesan(
        'Stok kurang: ${periksa.stokKurang.map((b) => '${b.barang.nama} '
            '(stok ${tulisJumlah(b.stok)} ${b.barang.satuan})').join(', ')}. '
        'Tetap bisa dijual.',
        jenis: JenisPesan.peringatan,
      ),
    if (!keadaan.sudahDisetujui(periksa))
      Pesan(
        [
          if (periksa.lewatDiskon.isNotEmpty)
            'Potongannya lebih dari '
                '${tulisPersen(batasDiskonStaf.perseratus)}.',
          if (periksa.lewatModal.isNotEmpty)
            'Ada yang dijual di bawah harga beli.',
          'Perlu PIN pemilik sebelum dibayar.',
        ].join(' '),
        jenis: JenisPesan.peringatan,
        tindakan: 'Isi PIN',
        ditekan: () => unawaited(_setujui(context, ref, widget.tempat)),
      ),
  ];

  /// Yang sudah diisi berwarna, dan tulisannya memuat isinya.
  Widget _untukNota(IsiKeranjang isi, PilihanKasir pilihan) {
    final k = isi.keranjang;
    final adaDiskon = k.diskonPersen != null || k.diskonRupiah != null;
    final pelanggan = k.pelangganId == null
        ? null
        : ref.watch(penyediaSatuPelanggan(k.pelangganId!)).value;
    Widget tombol(String kosong, String? terisi, VoidCallback ditekan) =>
        Tombol(
          terisi ?? kosong,
          jenis: terisi == null ? JenisTombol.garis : JenisTombol.sekunder,
          penuh: false,
          ditekan: ditekan,
        );

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        tombol(
          'Pelanggan',
          pelanggan?.nama,
          () => _dialog(
            'Pelanggan',
            PilihPelanggan(
              tempat: widget.tempat,
              pelaku: Pelaku(widget.petugas.id),
              terpilih: k.pelangganId,
              dipilih: _kendali.aturPelanggan,
            ),
          ),
        ),
        if (pilihan.nomorMeja || k.meja != null)
          tombol(
            'Meja',
            k.meja == null ? null : 'Meja ${k.meja}',
            () => _dialog(
              'Nomor meja',
              IsianSatuTeks(
                label: 'Nomor meja',
                isi: k.meja,
                contoh: 'Contoh: 5',
                disimpan: _kendali.aturMeja,
              ),
            ),
          ),
        if (widget.petugas.peran.bolehDiskon)
          tombol(
            'Diskon',
            !adaDiskon
                ? null
                : 'Diskon ${k.namaDiskon ?? (k.diskonPersen != null ? tulisPersen(k.diskonPersen!) : tulisRupiah(k.diskonRupiah!))}',
            () => _dialog('Diskon nota', const IsianDiskonNota()),
          ),
        tombol(
          'Pajak',
          k.pajakPersen == 0 ? null : k.namaPajak ?? 'Pajak',
          () => _dialog('Pajak', const IsianPajakNota()),
        ),
        tombol(
          'Biaya',
          isi.biaya.isEmpty
              ? null
              : isi.biaya.length == 1
              ? isi.biaya.first.nama
              : '${isi.biaya.length} biaya',
          () => _dialog('Biaya lain', const IsianBiayaNota()),
        ),
        tombol(
          'Catatan',
          k.catatan == null ? null : 'Catatan: ${k.catatan}',
          () => _dialog(
            'Catatan nota',
            IsianSatuTeks(
              label: 'Catatan',
              isi: k.catatan,
              contoh: 'Contoh: diambil sore',
              disimpan: _kendali.aturCatatan,
            ),
          ),
        ),
      ],
    );
  }
}

class _BarisKeranjang extends StatelessWidget {
  const _BarisKeranjang({
    super.key,
    required this.baris,
    required this.barang,
    required this.ditekan,
    required this.jumlahDiubah,
  });

  final KeranjangBaris baris;
  final BarangStok? barang;
  final VoidCallback ditekan;
  final ValueChanged<int> jumlahDiubah;

  @override
  Widget build(BuildContext context) {
    final h = baris.hitungan;
    final satuan = baris.satuan == null ? '' : ' ${baris.satuan}';
    final asal = barang?.barang;
    final keterangan = [
      baris.satuan == null
          ? tulisRupiah(h.harga)
          : '${tulisRupiah(h.harga)} per ${baris.satuan}',
      if (h.diskon > 0) 'diskon ${tulisRupiah(h.diskon)}',
      if (baris.hargaAsal != null) 'harga sementara',
    ].join(', ');
    final kabar = [
      if (asal?.dihapusPada != null)
        'Sudah dihapus dari daftar barang.'
      else if (asal != null && asal.hargaJual != baris.hargaNormal)
        'Harga di daftar barang sekarang ${tulisRupiah(asal.hargaJual)}.',
    ].join();

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 8, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Semantics(
              button: true,
              hint: 'Ubah barang ini',
              child: InkWell(
                onTap: ditekan,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 8, 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(baris.nama, style: Huruf.baris),
                            Text(keterangan, style: Huruf.keterangan),
                            if (baris.catatan != null)
                              Text(
                                'Catatan: ${baris.catatan}',
                                style: Huruf.keterangan,
                              ),
                            if (kabar.isNotEmpty)
                              Text(
                                kabar,
                                style: Huruf.keterangan.copyWith(
                                  color: Warna.peringatan,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Text(tulisRupiah(h.subtotal), style: Huruf.baris),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (baris.nominal != null)
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
                    child: Text(
                      'Senilai ${tulisRupiah(baris.nominal!)}, dapat '
                      '${tulisJumlah(h.jumlah.perseribu)}$satuan',
                      textAlign: TextAlign.end,
                      style: Huruf.label,
                    ),
                  ),
                )
              else ...[
                IconButton(
                  onPressed: () => jumlahDiubah(baris.jumlah - 1000),
                  tooltip: baris.jumlah <= 1000
                      ? 'Hapus ${baris.nama}'
                      : 'Kurangi ${baris.nama}',
                  icon: Icon(
                    baris.jumlah <= 1000 ? Icons.delete_outline : Icons.remove,
                    color: Warna.teksKedua,
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 44),
                  child: Text(
                    '${tulisJumlah(baris.jumlah)}$satuan',
                    textAlign: TextAlign.center,
                    style: Huruf.baris,
                  ),
                ),
                IconButton(
                  onPressed: () => jumlahDiubah(baris.jumlah + 1000),
                  tooltip: 'Tambah ${baris.nama}',
                  icon: const Icon(Icons.add, color: Warna.utamaDitekan),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Untung extends StatelessWidget {
  const _Untung(this.periksa);

  final PeriksaKeranjang periksa;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      BarisUang('Perkiraan untung', tulisRupiah(periksa.untung)),
      if (periksa.adaTanpaModal)
        Text(
          'Belum termasuk barang yang harga belinya tidak diketahui.',
          style: Huruf.keterangan,
        ),
    ],
  );
}

/// Meminta PIN kalau masih ada yang belum disetujui. Benar kalau boleh
/// dilanjutkan.
Future<bool> _setujui(
  BuildContext context,
  WidgetRef ref,
  Tempat tempat,
) async {
  try {
    final kendali = ref.read(penyediaKeranjang.notifier);
    final hasil = await kendali.periksa();
    if (!context.mounted) return false;
    if (ref.read(penyediaKeranjang).requireValue.sudahDisetujui(hasil)) {
      return true;
    }
    final bukti = await mintaPinPemilik(
      context,
      ref,
      tempat,
      untuk: [
        if (hasil.lewatDiskon.isNotEmpty)
          'potongan lebih dari ${tulisPersen(batasDiskonStaf.perseratus)}',
        if (hasil.lewatModal.isNotEmpty) 'menjual di bawah harga beli',
      ].join(' dan '),
    );
    if (bukti == null || !context.mounted) return false;
    kendali.setujui(hasil, bukti);
    return true;
  } on Exception {
    if (context.mounted) kabari(context, 'Belum berhasil. Coba lagi.');
    return false;
  }
}

/// Memeriksa batas potongan dan modal, lalu membuka pembayaran.
Future<void> bayarKeranjang(
  BuildContext context,
  WidgetRef ref,
  Tempat tempat,
) async {
  final buka = ref.read(penyediaSambunganKasir).bayar;
  if (buka == null || !await _setujui(context, ref, tempat)) return;
  final siap = await ref.read(penyediaKeranjang.notifier).siapkan();
  if (siap != null && context.mounted) await buka(context, siap);
}

/// Membuka Pisah Nota, lalu membayar bagian yang dipilih.
Future<void> bukaPisahNota(
  BuildContext context,
  WidgetRef ref,
  Tempat tempat,
) async {
  final dipisah = await Navigator.of(
    context,
  ).push(MaterialPageRoute<bool>(builder: (_) => LayarPisah(tempat: tempat)));
  if (dipisah != true || !context.mounted) return;
  try {
    await bayarKeranjang(context, ref, tempat);
  } on Exception {
    // Yang dipisah sudah ada di keranjang, jadi cukup tekan Bayar.
    if (context.mounted) kabari(context, 'Belum berhasil. Tekan Bayar lagi.');
  }
}

/// Total, Bayar, dan Tahan. Tombolnya tampil setelah disambungkan.
class KakiKeranjang extends ConsumerStatefulWidget {
  const KakiKeranjang({super.key, required this.tempat});

  final Tempat tempat;

  @override
  ConsumerState<KakiKeranjang> createState() => _KakiKeranjangState();
}

class _KakiKeranjangState extends ConsumerState<KakiKeranjang> {
  bool _sibuk = false;

  Future<void> _sekali(Future<void> Function() tindakan) async {
    if (_sibuk) return;
    setState(() => _sibuk = true);
    try {
      await tindakan();
    } on Exception {
      if (mounted) kabari(context, 'Belum berhasil. Coba lagi.');
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isi = ref.watch(penyediaKeranjang).value?.isi;
    if (isi == null) return const SizedBox();
    final kelipatan = ref.watch(penyediaPilihanKasir).value?.pembulatan ?? 0;
    final sambungan = ref.watch(penyediaSambunganKasir);
    final tombol = [
      if (sambungan.tahan case final buka?)
        Expanded(
          child: Tombol(
            'Tahan',
            jenis: JenisTombol.sekunder,
            ditekan: _sibuk ? null : () => _sekali(() => buka(context)),
          ),
        ),
      if (sambungan.bayar != null)
        Expanded(
          flex: 2,
          child: Tombol(
            'Bayar',
            ditekan: _sibuk
                ? null
                : () => _sekali(
                    () => bayarKeranjang(context, ref, widget.tempat),
                  ),
          ),
        ),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          MergeSemantics(
            child: Row(
              spacing: 12,
              children: [
                Text('Total', style: Huruf.judulKartu),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      tulisRupiah(isi.total(kelipatan: kelipatan).total),
                      style: Huruf.angkaBesar,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (tombol.isNotEmpty) Row(spacing: 10, children: tombol),
        ],
      ),
    );
  }
}

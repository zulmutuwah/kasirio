import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_barang.dart';
import '../../data/data_kasirio.dart';
import '../../data/izin.dart';
import '../../data/metode_modal.dart';
import '../../data/simpanan/daftar_barang.dart';
import '../../data/simpanan/simpanan_stok.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'isian_harga_lapisan.dart';
import 'layar_isi_barang.dart';
import 'ubah_stok.dart';
import 'umum.dart';

/// Semua tentang satu barang. Angka modal dan untung hanya untuk yang
/// berizin.
class LayarRincianBarang extends ConsumerStatefulWidget {
  const LayarRincianBarang({
    super.key,
    required this.tempat,
    required this.petugas,
    required this.barangId,
  });

  final Tempat tempat;
  final Staf petugas;
  final String barangId;

  @override
  ConsumerState<LayarRincianBarang> createState() => _LayarRincianBarangState();
}

class _LayarRincianBarangState extends ConsumerState<LayarRincianBarang> {
  static const _sekaliMuat = 60;

  bool _riwayat = false;
  bool? _masuk;
  int _paling = _sekaliMuat;
  List<CatatanStok>? _catatan;

  Future<void> _hapus(Barang barang) async {
    final hapus = await bukaDialog<bool>(
      context,
      judul: 'Hapus ${barang.nama}?',
      isi: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text(
            'Barangnya hilang dari daftar dan tidak bisa dijual lagi. Nota '
            'dan riwayat stoknya tetap ada.',
            style: Huruf.isi,
          ),
          Tombol(
            'Hapus barang',
            jenis: JenisTombol.bahaya,
            ditekan: () => Navigator.of(context).pop(true),
          ),
          Tombol(
            'Batal',
            jenis: JenisTombol.garis,
            ditekan: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
    if (hapus != true || !mounted) return;
    final simpanan = ref.read(penyediaSimpananDataBarang);
    final pelaku = Pelaku(widget.petugas.id);
    try {
      await simpanan.hapus(widget.tempat, pelaku, barang.id);
    } on Exception catch (e) {
      if (mounted) kabari(context, pesanGagal(e));
      return;
    }
    if (!mounted) return;
    // Layar ini segera ditutup, jadi Urungkan memakai navigatornya.
    final navigator = Navigator.of(context)..pop();
    kabari(
      navigator.context,
      '${barang.nama} dihapus.',
      urungkan: () async {
        var pesan = '${barang.nama} dikembalikan.';
        try {
          await simpanan.pulihkan(widget.tempat, pelaku, barang.id);
        } on Exception catch (e) {
          pesan = pesanGagal(e);
        }
        if (navigator.mounted) kabari(navigator.context, pesan);
      },
    );
  }

  Future<void> _ubahHarga(RincianBarang rincian, StokLapisan lapisan) =>
      bukaDialog<void>(
        context,
        judul: 'Ubah harga beli',
        isi: (_) => IsianHargaLapisan(
          tempat: widget.tempat,
          petugas: widget.petugas,
          rincian: rincian,
          lapisan: lapisan,
        ),
      );

  void _muatLagi() {
    if (!_riwayat || (_catatan?.length ?? 0) < _paling) return;
    setState(() => _paling += _sekaliMuat);
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(penyediaRincianBarang(widget.barangId));
    final rincian = data.value;
    if (rincian == null) {
      return Halaman(
        judul: 'Rincian Barang',
        isi: [
          if (data.hasError)
            Pesan(
              'Barang ini belum bisa dibaca. Datanya tidak diubah.',
              tindakan: 'Coba lagi',
              ditekan: () =>
                  ref.invalidate(penyediaRincianBarang(widget.barangId)),
            )
          else if (data.hasValue)
            const DaftarKosong(
              'Barang ini sudah dihapus',
              'Nota dan riwayat stoknya tetap ada.',
            ),
        ],
      );
    }

    final peran = widget.petugas.peran;
    final b = rincian.barang;
    var catatan = const <CatatanStok>[];
    var riwayatGagal = false;
    if (_riwayat) {
      final minta = (barangId: b.id, masuk: _masuk, paling: _paling);
      final isi = ref.watch(penyediaRiwayatStok(minta));
      if (isi.value case final baru?) _catatan = baru;
      riwayatGagal = isi.hasError;
      catatan = _catatan ?? const [];
    }
    final tombol = [
      if (peran.bolehUbahBarang)
        Tombol(
          'Ubah barang',
          jenis: b.stokDihitung ? JenisTombol.garis : JenisTombol.utama,
          ditekan: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => LayarIsiBarang(
                tempat: widget.tempat,
                petugas: widget.petugas,
                rincian: rincian,
              ),
            ),
          ),
        ),
      if (peran.bolehUbahStok && b.stokDihitung)
        Tombol(
          'Ubah stok',
          ditekan: () => bukaUbahStok(
            context,
            tempat: widget.tempat,
            petugas: widget.petugas,
            barang: b,
          ),
        ),
    ];

    return HalamanDaftar(
      judul: 'Rincian Barang',
      atas: [
        _Kepala(rincian),
        if (b.stokDihitung)
          Pilihan(
            daftar: const {false: 'Ringkasan', true: 'Riwayat stok'},
            terpilih: _riwayat,
            dipilih: (r) => setState(() => _riwayat = r),
          ),
        if (!_riwayat) ...[
          _Ringkasan(
            rincian,
            lihatModal: peran.bolehLihatModal,
            ubahHarga: peran.bolehAturModal
                ? (l) => _ubahHarga(rincian, l)
                : null,
          ),
          if (peran.bolehHapusBarang)
            Tombol(
              'Hapus barang',
              jenis: JenisTombol.bahaya,
              ditekan: () => _hapus(b),
            ),
        ] else ...[
          Pilihan<bool?>(
            daftar: const {null: 'Semua', true: 'Masuk', false: 'Keluar'},
            terpilih: _masuk,
            dipilih: (m) => setState(() {
              _masuk = m;
              _paling = _sekaliMuat;
            }),
          ),
          if (riwayatGagal)
            Pesan(
              'Riwayat stok belum bisa dibaca. Datanya tidak diubah.',
              tindakan: 'Coba lagi',
              ditekan: () => ref.invalidate(penyediaRiwayatStok),
            )
          else if (_catatan != null && catatan.isEmpty)
            const DaftarKosong(
              'Belum ada riwayat',
              'Setiap barang masuk dan keluar tercatat di sini.',
            ),
        ],
      ],
      banyak: catatan.length,
      sampaiBawah: _muatLagi,
      baris: (context, i) => _BarisRiwayat(catatan[i], satuan: b.satuan),
      bawah: tombol.isEmpty
          ? null
          : Row(
              spacing: 10,
              children: [for (final t in tombol) Expanded(child: t)],
            ),
    );
  }
}

class _Kepala extends StatelessWidget {
  const _Kepala(this.rincian);

  final RincianBarang rincian;

  @override
  Widget build(BuildContext context) {
    final b = rincian.barang;
    final lencana = lencanaStok(b, rincian.stok);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Semantics(header: true, child: Text(b.nama, style: Huruf.judulHalaman)),
        Text(
          [b.kode, rincian.kategori?.nama ?? 'Tanpa kategori'].join(', '),
          style: Huruf.keterangan,
        ),
        ?lencana,
      ],
    );
  }
}

class _Ringkasan extends StatelessWidget {
  const _Ringkasan(
    this.rincian, {
    required this.lihatModal,
    required this.ubahHarga,
  });

  final RincianBarang rincian;
  final bool lihatModal;

  /// Kosong kalau tidak boleh.
  final ValueChanged<StokLapisan>? ubahHarga;

  @override
  Widget build(BuildContext context) {
    final r = rincian;
    final b = r.barang;
    final persen = persenUntung(hargaJual: r.hargaBersih, modal: r.modalSatu);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        KotakAngka([
          Angka(
            'Harga jual',
            tulisRupiah(r.hargaBersih),
            keterangan: r.hargaBersih == b.hargaJual
                ? 'per ${b.satuan}'
                : 'dari ${tulisRupiah(b.hargaJual)}',
          ),
          if (b.stokDihitung)
            Angka(
              'Stok',
              tulisStok(r.stok, b.satuan),
              keterangan: (b.stokMinimum ?? 0) == 0
                  ? null
                  : 'batas ${tulisJumlah(b.stokMinimum!)}',
              warna: r.stok < 0 ? Warna.bahaya : null,
            ),
          if (lihatModal) ...[
            Angka(
              'Modal',
              tulisRupiah(r.modalSatu),
              keterangan: 'per ${b.satuan}',
            ),
            Angka(
              'Untung',
              tulisRupiah(r.untungSatu),
              keterangan: persen == null
                  ? 'per ${b.satuan}'
                  : '$persen% dari modal',
              warna: r.untungSatu < 0 ? Warna.bahaya : null,
            ),
          ],
        ]),
        if (lihatModal && r.untungSatu < 0)
          const Pesan(
            'Harga jualnya di bawah modal, jadi setiap penjualan rugi.',
            jenis: JenisPesan.peringatan,
          ),
        if (lihatModal && b.stokDihitung && r.stok > 0)
          _Lapisan(r, ubahHarga: ubahHarga),
        if (lihatModal)
          Kartu(
            judul: 'Penjualan',
            isi: [
              BarisNilai('Sudah terjual', tulisStok(r.terjual, b.satuan)),
              BarisNilai('Uang dari penjualan', tulisRupiah(r.penjualan)),
              if (b.stokDihitung && r.stok > 0) ...[
                BarisNilai('Modal stok yang ada', tulisRupiah(r.nilai)),
                BarisNilai(
                  'Untung kalau stok habis terjual',
                  tulisRupiah(r.untungKalauHabis),
                ),
              ],
            ],
          ),
        Kartu(
          judul: 'Data barang',
          isi: [
            BarisNilai(
              'Jenis',
              b.stokDihitung ? 'Barang biasa' : 'Jasa atau tanpa stok',
            ),
            BarisNilai('Satuan', b.satuan),
            if (lihatModal && b.stokDihitung)
              BarisNilai('Harga beli terakhir', tulisRupiah(b.hargaBeli)),
            if (b.diskonPersen case final d? when d > 0)
              BarisNilai('Diskon tetap', '${isianPersen(d)}%'),
            if (b.diskonRupiah case final d? when d > 0)
              BarisNilai('Diskon tetap', tulisRupiah(d)),
            if (b.rak case final rak?) BarisNilai('Rak', rak),
            if (b.beratGram case final berat?)
              BarisNilai('Berat', '${tulisJumlah(berat * 1000)} gram'),
            if (b.keterangan case final teks?) BarisNilai('Keterangan', teks),
            BarisNilai('Tampil di kasir', b.tampilDiKasir ? 'Ya' : 'Tidak'),
          ],
        ),
      ],
    );
  }
}

/// Stok yang tersisa menurut kedatangannya, dari yang paling lama.
class _Lapisan extends StatefulWidget {
  const _Lapisan(this.rincian, {required this.ubahHarga});

  final RincianBarang rincian;
  final ValueChanged<StokLapisan>? ubahHarga;

  @override
  State<_Lapisan> createState() => _LapisanState();
}

class _LapisanState extends State<_Lapisan> {
  static const _sedikit = 5;
  bool _semua = false;

  @override
  Widget build(BuildContext context) {
    final semua = widget.rincian.lapisan;
    final satuan = widget.rincian.barang.satuan;
    final tampil = _semua ? semua : semua.take(_sedikit).toList();
    return Kartu(
      judul: 'Stok menurut kedatangan',
      isi: [
        for (final l in tampil)
          Baris(
            '${tulisStok(l.sisa, satuan)}, ${tulisRupiah(l.hargaBeli)}',
            keterangan: [
              'Masuk ${tulisTanggal(l.masukPada)}',
              if (l.sisa < l.jumlahAwal)
                'sisa dari ${tulisJumlah(l.jumlahAwal)}',
            ].join(', '),
            akhir: widget.ubahHarga == null
                ? null
                : Tombol(
                    'Ubah harga',
                    jenis: JenisTombol.tautan,
                    penuh: false,
                    ditekan: () => widget.ubahHarga!(l),
                  ),
          ),
        if (tampil.length < semua.length)
          Baris(
            'Tampilkan semua (${semua.length})',
            ditekan: () => setState(() => _semua = true),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(switch (widget.rincian.metode) {
            MetodeToko.rataRata =>
              'Metode rata-rata: modalnya sama untuk semua stok.',
            MetodeToko.lamaDulu => 'Yang paling lama masuk terjual dulu.',
            MetodeToko.baruDulu => 'Yang paling baru masuk terjual dulu.',
            MetodeToko.hargaTerakhir =>
              'Modal semua stok memakai harga beli terakhir.',
          }, style: Huruf.keterangan),
        ),
      ],
    );
  }
}

class _BarisRiwayat extends StatelessWidget {
  const _BarisRiwayat(this.catatan, {required this.satuan});

  final CatatanStok catatan;

  /// Satuan terkecil barangnya sekarang.
  final String satuan;

  @override
  Widget build(BuildContext context) {
    final r = catatan.riwayat;
    final masuk = r.jumlah > 0;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.alasan.nama, style: Huruf.baris),
                  Text(
                    '${tulisWaktu(r.dibuatPada)}, ${catatan.oleh}',
                    style: Huruf.keterangan,
                  ),
                  if (r.catatan case final teks?)
                    Text(teks, style: Huruf.keterangan),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${masuk ? '+' : ''}'
                  '${tulisStok(r.jumlah ~/ r.isi, r.satuan)}',
                  style: Huruf.baris.copyWith(
                    color: masuk ? Warna.berhasil : Warna.teks,
                  ),
                ),
                Text(
                  'Stok ${tulisJumlah(catatan.sesudah)}',
                  style: Huruf.keterangan,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

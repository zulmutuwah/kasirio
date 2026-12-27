import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_barang.dart';
import '../../data/data_kasirio.dart';
import '../../data/izin.dart';
import '../../data/simpanan/daftar_barang.dart';
import '../../data/simpanan/umum.dart';
import '../../data/tabel/stok.dart';
import '../../tampilan/tampilan.dart';
import 'umum.dart';

/// Dialog menambah, mengurangi, atau menyamakan stok satu barang.
Future<void> bukaUbahStok(
  BuildContext context, {
  required Tempat tempat,
  required Staf petugas,
  required Barang barang,
}) => bukaDialog<void>(
  context,
  judul: 'Ubah stok',
  isi: (_) => _MuatStok(tempat: tempat, petugas: petugas, barang: barang),
);

enum _Cara {
  tambah('Tambah'),
  kurangi('Kurangi'),
  samakan('Samakan');

  const _Cara(this.nama);

  final String nama;
}

const _alasanTambah = [AlasanStok.barangDatang, AlasanStok.koreksi];
const _alasanKurang = [
  AlasanStok.rusak,
  AlasanStok.kedaluwarsa,
  AlasanStok.hilang,
  AlasanStok.dipakaiSendiri,
  AlasanStok.koreksi,
];

/// Menunggu stoknya terbaca, supaya isiannya selalu mulai dari angka terbaru.
class _MuatStok extends ConsumerWidget {
  const _MuatStok({
    required this.tempat,
    required this.petugas,
    required this.barang,
  });

  final Tempat tempat;
  final Staf petugas;
  final Barang barang;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(penyediaRincianBarang(barang.id));
    return switch (data) {
      AsyncValue(:final value?) => _IsianUbahStok(
        tempat: tempat,
        petugas: petugas,
        rincian: value,
      ),
      AsyncValue(hasError: true) => Pesan(
        'Stoknya belum bisa dibaca. Datanya tidak diubah.',
        tindakan: 'Coba lagi',
        ditekan: () => ref.invalidate(penyediaRincianBarang(barang.id)),
      ),
      AsyncValue(hasValue: true) => const Pesan('Barang ini sudah dihapus.'),
      _ => const SizedBox(height: 120),
    };
  }
}

class _IsianUbahStok extends ConsumerStatefulWidget {
  const _IsianUbahStok({
    required this.tempat,
    required this.petugas,
    required this.rincian,
  });

  final Tempat tempat;
  final Staf petugas;

  /// Ikut berubah kalau stoknya berubah selama dialog terbuka.
  final RincianBarang rincian;

  @override
  ConsumerState<_IsianUbahStok> createState() => _IsianUbahStokState();
}

class _IsianUbahStokState extends ConsumerState<_IsianUbahStok> {
  final _jumlah = TextEditingController();
  final _hargaBeli = TextEditingController();
  final _catatan = TextEditingController();
  _Cara _cara = _Cara.tambah;
  AlasanStok _tambah = AlasanStok.barangDatang;
  AlasanStok? _kurang;

  /// Stok yang dilihat saat mulai menghitung.
  late int _tercatat = widget.rincian.stok;
  bool _menyimpan = false;
  String? _salahJumlah;
  String? _salahHarga;
  String? _salahAlasan;
  String? _gagal;

  Barang get _barang => widget.rincian.barang;

  @override
  void dispose() {
    _jumlah.dispose();
    _hargaBeli.dispose();
    _catatan.dispose();
    super.dispose();
  }

  void _segarkan([VoidCallback? ubah]) => setState(() {
    ubah?.call();
    _salahJumlah = _salahHarga = _salahAlasan = _gagal = null;
  });

  bool get _berkurang =>
      _cara == _Cara.kurangi ||
      _cara == _Cara.samakan &&
          (bacaJumlah(_jumlah.text)?.perseribu ?? _tercatat) < _tercatat;

  bool get _datang =>
      _cara == _Cara.tambah && _tambah == AlasanStok.barangDatang;

  Future<void> _simpan() async {
    if (_menyimpan) return;
    final jumlah = bacaJumlah(_jumlah.text);
    final harga = bacaRupiah(_hargaBeli.text);
    setState(() {
      _gagal = null;
      _salahJumlah =
          jumlah == null || _cara != _Cara.samakan && jumlah == Jumlah.nol
          ? 'Isi jumlahnya dulu.'
          : null;
      _salahHarga = _datang && harga == null
          ? 'Isi harga beli barang yang datang.'
          : null;
      _salahAlasan = _berkurang && _kurang == null
          ? 'Pilih alasannya dulu.'
          : null;
    });
    if (_salahJumlah != null || _salahHarga != null || _salahAlasan != null) {
      return;
    }
    setState(() => _menyimpan = true);
    final simpanan = ref.read(penyediaSimpananStok);
    final pelaku = Pelaku(widget.petugas.id);
    try {
      await switch (_cara) {
        _Cara.tambah => simpanan.tambah(
          widget.tempat,
          pelaku,
          _barang.id,
          jumlah: jumlah!,
          alasan: _tambah,
          hargaBeli: _datang ? harga : null,
          catatan: _catatan.text,
        ),
        _Cara.kurangi => simpanan.kurangi(
          widget.tempat,
          pelaku,
          _barang.id,
          jumlah: jumlah!,
          alasan: _kurang!,
          catatan: _catatan.text,
        ),
        _Cara.samakan => simpanan.samakan(
          widget.tempat,
          pelaku,
          _barang.id,
          hitungan: jumlah!,
          tercatat: _tercatat,
          alasan: _kurang ?? AlasanStok.koreksi,
          catatan: _catatan.text,
        ),
      };
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _gagal = pesanGagal(e);
        // Pesannya sudah menyebut stok yang baru, jadi boleh dicoba lagi.
        _tercatat = widget.rincian.stok;
      });
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    kabari(context, 'Stok ${_barang.nama} diubah.');
  }

  /// Stok sesudah disimpan, supaya salah ketik ketahuan lebih dulu.
  String? get _hasil {
    final jumlah = bacaJumlah(_jumlah.text)?.perseribu;
    if (jumlah == null) return null;
    final sekarang = widget.rincian.stok;
    if (_cara == _Cara.samakan) {
      final beda = jumlah - _tercatat;
      if (beda == 0) return 'Sama dengan yang tercatat.';
      return beda > 0
          ? 'Lebih ${tulisStok(beda, _barang.satuan)} dari yang tercatat.'
          : 'Kurang ${tulisStok(-beda, _barang.satuan)} dari yang tercatat.';
    }
    final sesudah = _cara == _Cara.tambah
        ? sekarang + jumlah
        : sekarang - jumlah;
    return sesudah < 0 && _cara == _Cara.kurangi
        ? 'Melebihi stok yang tercatat.'
        : 'Stok menjadi ${tulisStok(sesudah, _barang.satuan)}.';
  }

  @override
  Widget build(BuildContext context) {
    final b = _barang;
    final lihatModal = widget.petugas.peran.bolehLihatModal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(b.nama, style: Huruf.judulKartu),
            Text(
              'Stok tercatat ${tulisStok(widget.rincian.stok, b.satuan)}',
              style: Huruf.keterangan,
            ),
          ],
        ),
        Pilihan(
          daftar: {for (final c in _Cara.values) c: c.nama},
          terpilih: _cara,
          dipilih: (c) => _segarkan(() {
            _cara = c;
            _tercatat = widget.rincian.stok;
          }),
        ),
        if (_cara == _Cara.tambah)
          Pilihan(
            daftar: {for (final a in _alasanTambah) a: a.nama},
            terpilih: _tambah,
            dipilih: (a) => _segarkan(() => _tambah = a),
          ),
        IsianJumlah(
          label: _cara == _Cara.samakan ? 'Hitungan di rak' : 'Jumlah',
          pengendali: _jumlah,
          satuan: b.satuan,
          keterangan: _hasil,
          salah: _salahJumlah,
          berubah: (_) => _segarkan(),
        ),
        if (_datang)
          IsianRupiah(
            label: 'Harga beli per ${b.satuan}',
            pengendali: _hargaBeli,
            keterangan: lihatModal && b.hargaBeli > 0
                ? 'Terakhir ${tulisRupiah(b.hargaBeli)}. Isi 0 kalau gratis.'
                : 'Isi 0 kalau gratis.',
            salah: _salahHarga,
            berubah: (_) => _segarkan(),
          ),
        if (_berkurang)
          IsianDropdown<AlasanStok>(
            label: 'Alasan',
            contoh: 'Pilih alasan',
            daftar: {for (final a in _alasanKurang) a: a.nama},
            terpilih: _kurang,
            salah: _salahAlasan,
            dipilih: (a) => _segarkan(() => _kurang = a),
          ),
        Isian(label: 'Catatan (boleh kosong)', pengendali: _catatan),
        if (_gagal != null) Pesan(_gagal!),
        Tombol(
          _menyimpan ? 'Menyimpan...' : 'Simpan',
          ditekan: _menyimpan ? null : _simpan,
        ),
      ],
    );
  }
}

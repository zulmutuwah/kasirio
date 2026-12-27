import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_barang.dart';
import '../../data/data_kasirio.dart';
import '../../data/izin.dart';
import '../../data/simpanan/simpanan_kategori.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'umum.dart';

class LayarKategori extends ConsumerWidget {
  const LayarKategori({super.key, required this.tempat, required this.petugas});

  final Tempat tempat;
  final Staf petugas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(penyediaKategori);
    final semua = data.value ?? const <KategoriBarang>[];
    final boleh = petugas.peran.bolehUbahBarang;
    return HalamanDaftar(
      judul: 'Kategori Barang',
      atas: [
        if (data.hasError)
          Pesan(
            'Daftar kategori belum bisa dibaca. Datanya tidak diubah.',
            tindakan: 'Coba lagi',
            ditekan: () => ref.invalidate(penyediaKategori),
          )
        else if (data.hasValue && semua.isEmpty)
          const DaftarKosong(
            'Belum ada kategori',
            'Kategori memudahkan mencari barang di kasir, misalnya Minuman.',
          )
        else if (semua.isNotEmpty)
          Text('${semua.length} kategori', style: Huruf.keterangan),
      ],
      banyak: semua.length,
      baris: (context, i) => Baris(
        semua[i].kategori.nama,
        keterangan: '${semua[i].banyakBarang} barang',
        ditekan: boleh
            ? () => _ubah(context, semua[i], [
                for (final k in semua)
                  if (k != semua[i]) k.kategori,
              ])
            : null,
      ),
      bawah: boleh
          ? Tombol(
              'Tambah kategori',
              ditekan: () =>
                  bukaTambahKategori(context, tempat: tempat, petugas: petugas),
            )
          : null,
    );
  }

  Future<void> _ubah(
    BuildContext context,
    KategoriBarang kategori,
    List<Kategori> lainnya,
  ) async {
    final hapus = await bukaDialog<bool>(
      context,
      judul: 'Ubah kategori',
      isi: (_) => _IsianKategori(
        tempat: tempat,
        petugas: petugas,
        kategori: kategori.kategori,
      ),
    );
    if (hapus != true || !context.mounted) return;
    await bukaDialog<void>(
      context,
      judul: 'Hapus ${kategori.kategori.nama}?',
      isi: (_) => _HapusKategori(
        tempat: tempat,
        petugas: petugas,
        kategori: kategori,
        lainnya: lainnya,
      ),
    );
  }
}

/// Mengembalikan id kategori yang baru. Kosong kalau batal.
Future<String?> bukaTambahKategori(
  BuildContext context, {
  required Tempat tempat,
  required Staf petugas,
}) => bukaDialog<String>(
  context,
  judul: 'Tambah kategori',
  isi: (_) => _IsianKategori(tempat: tempat, petugas: petugas),
);

class _IsianKategori extends ConsumerStatefulWidget {
  const _IsianKategori({
    required this.tempat,
    required this.petugas,
    this.kategori,
  });

  final Tempat tempat;
  final Staf petugas;
  final Kategori? kategori;

  @override
  ConsumerState<_IsianKategori> createState() => _IsianKategoriState();
}

class _IsianKategoriState extends ConsumerState<_IsianKategori> {
  late final _nama = TextEditingController(text: widget.kategori?.nama);
  bool _menyimpan = false;
  String? _salah;

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_menyimpan) return;
    setState(() {
      _menyimpan = true;
      _salah = null;
    });
    final simpanan = ref.read(penyediaSimpananKategori);
    final pelaku = Pelaku(widget.petugas.id);
    String? baru;
    try {
      if (widget.kategori case final lama?) {
        await simpanan.gantiNama(widget.tempat, pelaku, lama.id, _nama.text);
      } else {
        baru = await simpanan.tambah(widget.tempat, pelaku, _nama.text);
      }
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _salah = pesanGagal(e);
      });
      return;
    }
    if (!mounted) return;
    if (widget.kategori == null) {
      Navigator.of(context).pop(baru);
    } else {
      Navigator.of(context).pop();
    }
    kabari(context, 'Kategori ${_nama.text.trim()} disimpan.');
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Isian(
        label: 'Nama kategori',
        contoh: 'Misalnya Minuman',
        pengendali: _nama,
        besarkanKata: true,
        salah: _salah,
        berubah: (_) => setState(() => _salah = null),
        selesai: (_) => _simpan(),
      ),
      Tombol(
        _menyimpan ? 'Menyimpan...' : 'Simpan',
        ditekan: _menyimpan ? null : _simpan,
      ),
      if (widget.kategori != null)
        Tombol(
          'Hapus kategori',
          jenis: JenisTombol.bahaya,
          ditekan: _menyimpan ? null : () => Navigator.of(context).pop(true),
        ),
    ],
  );
}

class _HapusKategori extends ConsumerStatefulWidget {
  const _HapusKategori({
    required this.tempat,
    required this.petugas,
    required this.kategori,
    required this.lainnya,
  });

  final Tempat tempat;
  final Staf petugas;
  final KategoriBarang kategori;
  final List<Kategori> lainnya;

  @override
  ConsumerState<_HapusKategori> createState() => _HapusKategoriState();
}

class _HapusKategoriState extends ConsumerState<_HapusKategori> {
  String? _tujuan;
  bool _menyimpan = false;
  String? _gagal;

  Future<void> _hapus() async {
    if (_menyimpan) return;
    setState(() {
      _menyimpan = true;
      _gagal = null;
    });
    try {
      await ref
          .read(penyediaSimpananKategori)
          .hapus(
            widget.tempat,
            Pelaku(widget.petugas.id),
            widget.kategori.kategori.id,
            pindahKe: _tujuan,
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
    Navigator.of(context).pop();
    kabari(context, 'Kategori ${widget.kategori.kategori.nama} dihapus.');
  }

  @override
  Widget build(BuildContext context) {
    final banyak = widget.kategori.banyakBarang;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          banyak == 0
              ? 'Tidak ada barang di kategori ini.'
              : '$banyak barang di kategori ini tidak ikut dihapus.',
          style: Huruf.isi,
        ),
        if (banyak > 0 && widget.lainnya.isNotEmpty)
          IsianDropdown<String?>(
            label: 'Pindahkan barangnya ke',
            contoh: 'Tanpa kategori',
            daftar: {
              null: 'Tanpa kategori',
              for (final k in widget.lainnya) k.id: k.nama,
            },
            terpilih: _tujuan,
            dipilih: (id) => setState(() => _tujuan = id),
          ),
        if (_gagal != null) Pesan(_gagal!),
        Tombol(
          _menyimpan ? 'Menghapus...' : 'Hapus kategori',
          jenis: JenisTombol.bahaya,
          ditekan: _menyimpan ? null : _hapus,
        ),
        Tombol(
          'Batal',
          jenis: JenisTombol.garis,
          ditekan: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

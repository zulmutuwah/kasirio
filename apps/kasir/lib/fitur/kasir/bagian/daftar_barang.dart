import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../../aplikasi/penyedia.dart';
import '../../../aplikasi/penyedia_kasir.dart';
import '../../../data/data_kasirio.dart';
import '../../../data/izin.dart';
import '../../../data/setelan_kasir.dart';
import '../../../data/simpanan/simpanan_barang.dart';
import '../../../data/simpanan/simpanan_kasir.dart';
import '../../../tampilan/tampilan.dart';
import '../../../data/hitungan_keranjang.dart';
import '../kendali_keranjang.dart';
import 'langkah_pertama.dart';
import 'pita_tukar.dart';

const _sekaliMuat = 60;

/// Kelompok yang bukan kategori.
const _semua = '';
const _tersedia = '*';

/// Cari, kategori, dan daftar barang yang dijual.
class DaftarBarangKasir extends ConsumerStatefulWidget {
  const DaftarBarangKasir({
    super.key,
    required this.petugas,
    required this.dipilih,
    required this.kode,
    required this.tambah,
    required this.ketikHarga,
  });

  final Staf petugas;
  final ValueChanged<BarangStok> dipilih;

  /// Enter di kolom cari, atau hasil alat scan yang masuk ke sana.
  final ValueChanged<String> kode;
  final VoidCallback? tambah;
  final VoidCallback ketikHarga;

  @override
  ConsumerState<DaftarBarangKasir> createState() => _DaftarBarangKasirState();
}

class _DaftarBarangKasirState extends ConsumerState<DaftarBarangKasir> {
  final _cari = TextEditingController();
  final _geser = ScrollController();
  String _kelompok = _semua;
  int _paling = _sekaliMuat;

  /// Tetap tampil selagi hasil pencarian baru dibaca, supaya tidak berkedip.
  List<BarangStok>? _terakhir;

  @override
  void initState() {
    super.initState();
    _geser.addListener(() {
      final posisi = _geser.position;
      if (posisi.extentAfter < 400 && (_terakhir?.length ?? 0) >= _paling) {
        setState(() => _paling += _sekaliMuat);
      }
    });
  }

  @override
  void dispose() {
    _cari.dispose();
    _geser.dispose();
    super.dispose();
  }

  void _saring(VoidCallback ubah) {
    setState(() {
      ubah();
      _paling = _sekaliMuat;
    });
    if (_geser.hasClients) _geser.jumpTo(0);
  }

  Future<void> _selesaiMengetik(String teks) async {
    final kode = teks.trim();
    if (kode.isEmpty) return;
    final hasil = await ref.read(penyediaSimpananKasir).cari(
      ref.read(penyediaTempat).requireValue!,
      (teks: kode, kategoriId: null, tersedia: false, paling: _sekaliMuat),
    );
    if (!mounted) return;
    final tepat = hasil.any(
      (b) => b.barang.kode.toLowerCase() == kode.toLowerCase(),
    );
    // Nama yang sedang dicari bukan kode yang salah.
    if (!tepat && (hasil.isNotEmpty || !RegExp(r'^\d{6,}$').hasMatch(kode))) {
      return;
    }
    _saring(_cari.clear);
    widget.kode(kode);
  }

  @override
  Widget build(BuildContext context) {
    final pilihan =
        ref.watch(penyediaPilihanKasir).value ?? const PilihanKasir();
    final kategori = ref.watch(penyediaKategoriKasir).value ?? const [];
    final langkah = ref.watch(penyediaLangkahToko).value;

    // Kategori atau tabnya bisa hilang selagi terpilih.
    final ada = switch (_kelompok) {
      _semua => true,
      _tersedia => pilihan.tabTersedia,
      final id => kategori.any((k) => k.id == id),
    };
    final kelompok = ada ? _kelompok : _semua;
    final hasil = ref.watch(
      penyediaBarangKasir((
        teks: _cari.text.trim(),
        kategoriId: kelompok == _semua || kelompok == _tersedia
            ? null
            : kelompok,
        tersedia: kelompok == _tersedia,
        paling: _paling,
      )),
    );
    if (hasil.value case final isi? when !hasil.isLoading) _terakhir = isi;
    final barang = _terakhir;

    if (langkah != null && !langkah.adaBarang) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            LangkahPertama(petugas: widget.petugas),
            _Kosong(
              'Belum ada barang',
              widget.tambah == null
                  ? 'Mau jualan sekarang? Ketik harganya saja.'
                  : 'Tambah barang supaya tinggal pilih saat ada pembeli. Mau '
                        'jualan sekarang? Ketik harganya saja.',
              tambah: widget.tambah,
              ketikHarga: widget.ketikHarga,
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PitaTukar(jarak: EdgeInsets.fromLTRB(16, 12, 16, 0)),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: _KolomCari(
            pengendali: _cari,
            berubah: () => _saring(() {}),
            selesai: _selesaiMengetik,
          ),
        ),
        if (kategori.isNotEmpty || pilihan.tabTersedia)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Pilihan(
              daftar: {
                _semua: 'Semua',
                if (pilihan.tabTersedia) _tersedia: 'Tersedia',
                for (final k in kategori) k.id: k.nama,
              },
              terpilih: kelompok,
              dipilih: (k) => _saring(() => _kelompok = k),
            ),
          ),
        const SizedBox(height: 10),
        Expanded(child: _isi(context, barang, pilihan, hasil.hasError)),
      ],
    );
  }

  Widget _isi(
    BuildContext context,
    List<BarangStok>? barang,
    PilihanKasir pilihan,
    bool gagal,
  ) {
    if (gagal) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Align(
          alignment: Alignment.topCenter,
          child: Pesan(
            'Daftar barang belum bisa dibaca. Tutup aplikasi, lalu buka lagi.',
          ),
        ),
      );
    }
    if (barang == null) return const SizedBox();
    if (barang.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: _Kosong(
          'Barang tidak ditemukan',
          _cari.text.trim().isEmpty
              ? 'Pilih kelompok lain.'
              : 'Periksa ejaannya, atau ketik harganya saja.',
          ketikHarga: widget.ketikHarga,
        ),
      );
    }
    final modal =
        pilihan.lihatHargaBeli && widget.petugas.peran.bolehLihatModal;
    Widget butir(int i) => _Butir(
      barang[i],
      key: ValueKey(barang[i].barang.id),
      pilihan: pilihan,
      lihatModal: modal,
      ditekan: () => widget.dipilih(barang[i]),
    );
    return CustomScrollView(
      controller: _geser,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverToBoxAdapter(
            child: LangkahPertama(petugas: widget.petugas, jarakBawah: 12),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          sliver: switch (pilihan.tampilan) {
            TampilanBarang.daftar => SliverList.separated(
              itemCount: barang.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, i) => butir(i),
            ),
            TampilanBarang.kotak => SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 190,
                // Mengikuti ukuran huruf, supaya tulisannya tidak terpotong.
                mainAxisExtent:
                    28 +
                    MediaQuery.textScalerOf(context)
                        .scale(modal || pilihan.lihatRak ? 140 : 118),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemCount: barang.length,
              itemBuilder: (_, i) => butir(i),
            ),
          },
        ),
      ],
    );
  }
}

class _KolomCari extends StatelessWidget {
  const _KolomCari({
    required this.pengendali,
    required this.berubah,
    required this.selesai,
  });

  final TextEditingController pengendali;
  final VoidCallback berubah;
  final ValueChanged<String> selesai;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder garis(Color warna, double tebal) => OutlineInputBorder(
      borderRadius: sudutTombol,
      borderSide: BorderSide(color: warna, width: tebal),
    );
    return Semantics(
      label: 'Cari nama atau kode',
      child: TextField(
        controller: pengendali,
        style: Huruf.isian,
        textInputAction: TextInputAction.search,
        autocorrect: false,
        onChanged: (_) => berubah(),
        onSubmitted: selesai,
        decoration: InputDecoration(
          hintText: 'Cari nama atau kode',
          hintStyle: Huruf.isian.copyWith(color: Warna.teksPudar),
          filled: true,
          fillColor: Warna.permukaan,
          constraints: const BoxConstraints(minHeight: 48),
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
          prefixIcon: const Icon(Icons.search, color: Warna.teksKedua),
          suffixIcon: pengendali.text.isEmpty
              ? null
              : IconButton(
                  onPressed: () {
                    pengendali.clear();
                    berubah();
                  },
                  tooltip: 'Hapus pencarian',
                  icon: const Icon(Icons.close, color: Warna.teksKedua),
                ),
          enabledBorder: garis(Warna.garisIsian, 1),
          focusedBorder: garis(Warna.utama, 2),
        ),
      ),
    );
  }
}

/// Satu barang. Jumlahnya di keranjang ikut tampil.
class _Butir extends ConsumerWidget {
  const _Butir(
    this.isi, {
    super.key,
    required this.pilihan,
    required this.lihatModal,
    required this.ditekan,
  });

  final BarangStok isi;
  final PilihanKasir pilihan;
  final bool lihatModal;
  final VoidCallback ditekan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = isi.barang;
    final dipilih = ref.watch(
      penyediaKeranjang.select(
        (k) => (k.value?.isi.baris ?? const <KeranjangBaris>[])
            .where((x) => x.barangId == b.id)
            .fold(0, (a, x) => a + x.jumlah),
      ),
    );
    final habis = b.stokDihitung && isi.stok <= 0;
    final potongan = pilihan.lihatDiskon ? diskonBawaan(b, b.hargaJual) : 0;
    final stok = !b.stokDihitung
        ? null
        : habis
        ? 'Stok habis'
        : 'Stok ${tulisJumlah(isi.stok)} ${b.satuan}';
    final keterangan = [
      if (pilihan.lihatRak && b.rak != null) 'Rak ${b.rak}',
      if (lihatModal) 'Beli ${tulisRupiah(b.hargaBeli)}',
    ].join(', ');
    final kotak = pilihan.tampilan == TampilanBarang.kotak;

    final harga = Column(
      crossAxisAlignment: kotak
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(tulisRupiah(b.hargaJual - potongan), style: Huruf.baris),
        if (potongan > 0)
          Text(
            tulisRupiah(b.hargaJual),
            semanticsLabel: 'Harga asal ${tulisRupiah(b.hargaJual)}',
            style: Huruf.keterangan.copyWith(
              decoration: TextDecoration.lineThrough,
            ),
          ),
      ],
    );
    final nama = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          b.nama,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Huruf.baris,
        ),
        if (stok != null)
          Text(
            stok,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Huruf.keterangan.copyWith(
              color: habis ? Warna.peringatan : null,
            ),
          ),
        if (keterangan.isNotEmpty)
          Text(
            keterangan,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Huruf.keterangan,
          ),
      ],
    );
    final tanda = dipilih == 0
        ? null
        : Container(
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: const BoxDecoration(
              color: Warna.navy,
              borderRadius: sudutTombol,
            ),
            child: Text(
              tulisJumlah(dipilih),
              semanticsLabel: '${tulisJumlah(dipilih)} di keranjang',
              textAlign: TextAlign.center,
              style: Huruf.label.copyWith(fontSize: 13, color: Colors.white),
            ),
          );

    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: Warna.permukaan,
          shape: RoundedRectangleBorder(
            borderRadius: sudutKartu,
            side: BorderSide(color: dipilih > 0 ? Warna.navy : Warna.garis),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: ditekan,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: kotak
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: nama),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(child: harga),
                            ?tanda,
                          ],
                        ),
                      ],
                    )
                  : Row(
                      spacing: 12,
                      children: [
                        Inisial(b.nama),
                        Expanded(child: nama),
                        harga,
                        ?tanda,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Kosong extends StatelessWidget {
  const _Kosong(
    this.judul,
    this.penjelasan, {
    this.tambah,
    required this.ketikHarga,
  });

  final String judul;
  final String penjelasan;
  final VoidCallback? tambah;
  final VoidCallback ketikHarga;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: lebarSatuTugas),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          const SizedBox(height: 14),
          Semantics(
            header: true,
            child: Text(
              judul,
              textAlign: TextAlign.center,
              style: Huruf.judulBilah,
            ),
          ),
          Text(penjelasan, textAlign: TextAlign.center, style: Huruf.isi),
          const SizedBox(height: 4),
          if (tambah != null) Tombol('Tambah barang', ditekan: tambah),
          Tombol(
            'Ketik harga saja',
            jenis: tambah == null ? JenisTombol.utama : JenisTombol.sekunder,
            ditekan: ketikHarga,
          ),
        ],
      ),
    ),
  );
}

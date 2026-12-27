import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_barang.dart';
import '../../data/data_kasirio.dart';
import '../../data/izin.dart';
import '../../data/simpanan/daftar_barang.dart';
import '../../data/simpanan/simpanan_barang.dart';
import '../../data/simpanan/simpanan_kategori.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'layar_isi_barang.dart';
import 'layar_rincian_barang.dart';
import 'pencarian_barang.dart';
import 'umum.dart';

/// Semua barang dan jasa.
class LayarBarang extends ConsumerStatefulWidget {
  const LayarBarang({super.key, required this.tempat, required this.petugas});

  final Tempat tempat;
  final Staf petugas;

  @override
  ConsumerState<LayarBarang> createState() => _LayarBarangState();
}

class _LayarBarangState extends ConsumerState<LayarBarang>
    with PencarianBarang {
  @override
  bool get hanyaBerstok => false;

  void _buka(Widget halaman) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => halaman));

  Future<void> _aturDaftar() => bukaDialog<void>(
    context,
    judul: 'Saring dan urutkan',
    isi: (_) => StatefulBuilder(
      builder: (context, segarkan) {
        void ubah(VoidCallback tindakan) {
          ubahPencarian(tindakan);
          segarkan(() {});
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Text('Stok', style: Huruf.label),
            Pilihan(
              daftar: {for (final s in SaringStok.values) s: s.nama},
              terpilih: saring,
              dipilih: (s) => ubah(() => saring = s),
            ),
            const SizedBox(height: 2),
            Text('Urutkan', style: Huruf.label),
            Pilihan(
              daftar: {for (final u in UrutBarang.values) u: u.nama},
              terpilih: urut,
              dipilih: (u) => ubah(() => urut = u),
            ),
            const SizedBox(height: 2),
            Tombol('Lihat barang', ditekan: () => Navigator.of(context).pop()),
          ],
        );
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final peran = widget.petugas.peran;
    final data = pantauBarang();
    final barang = data.value ?? const [];
    final kategori = {
      for (final k
          in ref.watch(penyediaKategori).value ?? const <KategoriBarang>[])
        k.kategori.id: k.kategori.nama,
    };
    // Kategori yang sedang dipakai menyaring bisa saja baru dihapus.
    if (kategoriId != null && !kategori.containsKey(kategoriId)) {
      kategoriId = null;
    }
    return HalamanDaftar(
      judul: 'Barang dan Jasa',
      atas: [
        IsianCari(
          petunjuk: 'Cari nama atau kode',
          berubah: (t) => ubahPencarian(() => teks = t),
        ),
        if (kategori.isNotEmpty)
          Pilihan<String?>(
            daftar: {null: 'Semua', ...kategori},
            terpilih: kategoriId,
            dipilih: (id) => ubahPencarian(() => kategoriId = id),
            sebaris: true,
          ),
        Align(
          alignment: Alignment.centerRight,
          child: Tombol(
            [
              if (saring != SaringStok.semua) saring.nama,
              'Urut: ${urut.nama.toLowerCase()}',
            ].join(', '),
            jenis: JenisTombol.tautan,
            penuh: false,
            ditekan: _aturDaftar,
          ),
        ),
        if (data.hasError)
          Pesan(
            'Daftar barang belum bisa dibaca. Datanya tidak diubah.',
            tindakan: 'Coba lagi',
            ditekan: cobaLagi,
          )
        else if (data.hasValue && barang.isEmpty)
          disaring
              ? const DaftarKosong(
                  'Tidak ada barang yang cocok',
                  'Periksa tulisannya, atau pilih Semua.',
                )
              : DaftarKosong(
                  'Belum ada barang',
                  peran.bolehUbahBarang
                      ? 'Tambah barang pertama, lalu isi stoknya.'
                      : 'Barang ditambahkan oleh pemilik atau admin stok.',
                ),
      ],
      banyak: barang.length,
      sampaiBawah: muatLagi,
      baris: (context, i) {
        final BarangStok(barang: b, :stok) = barang[i];
        return BarisBarang(
          barang: b,
          stok: stok,
          keterangan: [b.kode, ?kategori[b.kategoriId]].join(', '),
          utama: tulisRupiah(b.hargaJual),
          kedua: b.stokDihitung ? tulisStok(stok, b.satuan) : 'Tanpa stok',
          ditekan: () => _buka(
            LayarRincianBarang(
              tempat: widget.tempat,
              petugas: widget.petugas,
              barangId: b.id,
            ),
          ),
        );
      },
      bawah: peran.bolehUbahBarang
          ? Tombol(
              'Tambah barang',
              ditekan: () => _buka(
                LayarIsiBarang(tempat: widget.tempat, petugas: widget.petugas),
              ),
            )
          : null,
    );
  }
}

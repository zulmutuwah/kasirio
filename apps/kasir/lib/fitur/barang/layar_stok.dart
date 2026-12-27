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
import 'layar_rincian_barang.dart';
import 'pencarian_barang.dart';
import 'ubah_stok.dart';
import 'umum.dart';

/// Stok semua barang yang stoknya dihitung.
class LayarStok extends ConsumerStatefulWidget {
  const LayarStok({super.key, required this.tempat, required this.petugas});

  final Tempat tempat;
  final Staf petugas;

  @override
  ConsumerState<LayarStok> createState() => _LayarStokState();
}

class _LayarStokState extends ConsumerState<LayarStok> with PencarianBarang {
  @override
  bool get hanyaBerstok => true;

  void _buka(Barang barang) {
    if (widget.petugas.peran.bolehUbahStok) {
      bukaUbahStok(
        context,
        tempat: widget.tempat,
        petugas: widget.petugas,
        barang: barang,
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LayarRincianBarang(
          tempat: widget.tempat,
          petugas: widget.petugas,
          barangId: barang.id,
        ),
      ),
    );
  }

  Future<void> _modalPerKategori(
    RingkasanStok ringkasan,
    Map<String, String> kategori,
  ) {
    final urut = ringkasan.modalPerKategori.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return bukaDialog<void>(
      context,
      judul: 'Modal stok per kategori',
      isi: (_) => Kartu(
        isi: [
          for (final MapEntry(key: id, value: modal) in urut)
            BarisNilai(kategori[id] ?? 'Tanpa kategori', tulisRupiah(modal)),
          BarisNilai('Semua', tulisRupiah(ringkasan.modal)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final peran = widget.petugas.peran;
    final data = pantauBarang();
    final barang = data.value ?? const [];
    final ringkasan = ref.watch(penyediaRingkasanStok).value;
    final kategori = {
      for (final k
          in ref.watch(penyediaKategori).value ?? const <KategoriBarang>[])
        k.kategori.id: k.kategori.nama,
    };
    String denganBanyak(SaringStok s) => ringkasan == null
        ? s.nama
        : '${s.nama} (${switch (s) {
            SaringStok.semua => ringkasan.berstok,
            SaringStok.menipis => ringkasan.menipis,
            SaringStok.habis => ringkasan.habis,
          }})';

    return HalamanDaftar(
      judul: 'Manajemen Stok',
      atas: [
        if (ringkasan != null && peran.bolehLihatModal && ringkasan.modal > 0)
          Kartu(
            isi: [
              Baris(
                'Modal stok ${tulisRupiah(ringkasan.modal)}',
                keterangan: 'Lihat per kategori',
                ditekan: () => _modalPerKategori(ringkasan, kategori),
              ),
            ],
          ),
        IsianCari(
          petunjuk: 'Cari nama atau kode',
          berubah: (t) => ubahPencarian(() => teks = t),
        ),
        Pilihan(
          daftar: {for (final s in SaringStok.values) s: denganBanyak(s)},
          terpilih: saring,
          dipilih: (s) => ubahPencarian(() {
            saring = s;
            urut = s == SaringStok.semua
                ? UrutBarang.abjad
                : UrutBarang.stokSedikit;
          }),
        ),
        if (data.hasError)
          Pesan(
            'Stok belum bisa dibaca. Datanya tidak diubah.',
            tindakan: 'Coba lagi',
            ditekan: cobaLagi,
          )
        else if (data.hasValue && barang.isEmpty)
          teks.trim().isNotEmpty
              ? const DaftarKosong(
                  'Tidak ada barang yang cocok',
                  'Periksa tulisannya, atau pilih Semua.',
                )
              : switch (saring) {
                  SaringStok.semua => const DaftarKosong(
                    'Belum ada barang yang stoknya dihitung',
                    'Tambah barang dulu di Barang dan Jasa.',
                  ),
                  SaringStok.menipis => const DaftarKosong(
                    'Tidak ada yang menipis',
                    'Batasnya diatur di data tiap barang.',
                  ),
                  SaringStok.habis => const DaftarKosong(
                    'Tidak ada yang habis',
                    'Semua barang masih punya stok.',
                  ),
                },
      ],
      banyak: barang.length,
      sampaiBawah: muatLagi,
      baris: (context, i) {
        final BarangStok(barang: b, :stok) = barang[i];
        return BarisBarang(
          barang: b,
          stok: stok,
          keterangan: [
            b.kode,
            if (b.stokMinimum case final batas? when batas > 0)
              'batas ${tulisJumlah(batas)}',
          ].join(', '),
          utama: tulisStok(stok, b.satuan),
          ditekan: () => _buka(b),
        );
      },
    );
  }
}

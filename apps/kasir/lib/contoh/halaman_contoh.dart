import 'package:inti_dart/inti_dart.dart';
import 'package:material_ui/material_ui.dart';

import '../tampilan/tampilan.dart';

/// Semua komponen dasar di satu halaman, untuk diperiksa pemilik.
/// Dihapus dari aplikasi sebelum dibagikan ke toko.
class HalamanContoh extends StatefulWidget {
  const HalamanContoh({super.key});

  @override
  State<HalamanContoh> createState() => _HalamanContohState();
}

class _HalamanContohState extends State<HalamanContoh> {
  String _pin = '';
  String? _jenis = 'obat';

  void _belum() => kabari(context, 'Ini hanya contoh.');

  void _bukaDialog() => bukaDialog<void>(
    context,
    judul: 'Batalkan nota?',
    isi: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Text(
          'Stok barang kembali, dan uangnya keluar dari laci.',
          style: Huruf.isi,
        ),
        Tombol(
          'Batalkan nota',
          jenis: JenisTombol.bahaya,
          ditekan: () {
            Navigator.of(context).pop();
            kabari(this.context, 'Nota dibatalkan.', urungkan: () {});
          },
        ),
        Tombol(
          'Kembali',
          jenis: JenisTombol.garis,
          ditekan: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final bagian = [
      _Bagian('Tulisan', [
        Text('Judul halaman', style: Huruf.judulHalaman),
        Text(
          'Isi halaman menjelaskan apa yang terjadi dan langkah berikutnya.',
          style: Huruf.isi,
        ),
        Text('Total', style: Huruf.label),
        Text(tulisRupiah(107000), style: Huruf.angkaBesar),
      ]),
      _Bagian('Tombol', [
        Tombol('Bayar', ditekan: _belum),
        Tombol('Simpan', jenis: JenisTombol.sekunder, ditekan: _belum),
        Tombol('Nanti saja', jenis: JenisTombol.garis, ditekan: _belum),
        Tombol('Hapus barang', jenis: JenisTombol.bahaya, ditekan: _belum),
        const Tombol('Belum bisa ditekan', ditekan: null),
        Tombol('Lupa PIN', jenis: JenisTombol.tautan, ditekan: _belum),
      ]),
      const _Bagian('Isian', [
        Isian(label: 'Nama toko', contoh: 'Contoh: Toko Kenanga'),
        Isian(
          label: 'Harga jual',
          papanKetik: TextInputType.number,
          salah: 'Isi harga jual dulu.',
        ),
        Isian(
          label: 'Kata sandi',
          rahasia: true,
          keterangan: 'Minimal 8 huruf atau angka.',
        ),
      ]),
      _Bagian('Pilihan', [
        Pilihan(
          daftar: const {
            'kelontong': 'Kelontong',
            'obat': 'Obat dan kosmetik',
            'grosir': 'Grosir',
            'makanan': 'Makanan dan minuman',
          },
          terpilih: _jenis,
          dipilih: (v) => setState(() => _jenis = v),
        ),
      ]),
      _Bagian('Daftar', [
        Kartu(
          judul: 'Staf',
          isi: [
            Baris(
              'Kasir Utama',
              keterangan: 'Pemilik',
              awal: const Inisial('Kasir Utama'),
              ditekan: _belum,
            ),
            Baris(
              'Sari',
              keterangan: 'Kasir, tanpa PIN',
              awal: const Inisial('Sari'),
              ditekan: _belum,
            ),
            Baris(
              'Penjualan hari ini',
              akhir: Text(tulisRupiah(1250000), style: Huruf.baris),
            ),
          ],
        ),
      ]),
      _Bagian('Pesan', [
        Pesan(
          'Internet terputus. Data dikirim sendiri saat internet kembali.',
          jenis: JenisPesan.peringatan,
          tindakan: 'Coba lagi',
          ditekan: _belum,
        ),
        const Pesan('PIN baru sudah aktif.', jenis: JenisPesan.berhasil),
        const Pesan('Kodenya tidak cocok. Periksa lagi hurufnya.'),
        Tombol(
          'Buka dialog',
          jenis: JenisTombol.sekunder,
          ditekan: _bukaDialog,
        ),
      ]),
      _Bagian('PIN', [
        TombolPin(
          pin: _pin,
          berubah: (v) => setState(() => _pin = v),
          selesai: _belum,
        ),
      ]),
    ];

    final hp = layarHp(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Contoh tampilan')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(hp ? 16 : 24),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: hp ? lebarHp : 960),
              child: hp
                  ? _Kolom(bagian)
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 40,
                      children: [
                        Expanded(child: _Kolom(bagian.sublist(0, 3))),
                        Expanded(child: _Kolom(bagian.sublist(3))),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Kolom extends StatelessWidget {
  const _Kolom(this.isi);

  final List<Widget> isi;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 32,
    children: isi,
  );
}

class _Bagian extends StatelessWidget {
  const _Bagian(this.judul, this.isi);

  final String judul;
  final List<Widget> isi;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Semantics(header: true, child: Text(judul, style: Huruf.judulBilah)),
      ...isi,
    ],
  );
}

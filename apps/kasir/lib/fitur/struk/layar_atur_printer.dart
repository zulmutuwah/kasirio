import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/struk/penyedia_struk.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/simpanan_printer.dart';
import '../../data/simpanan/umum.dart';
import '../../data/tabel/printer.dart';
import '../../perangkat/printer_jaringan.dart';
import '../../tampilan/tampilan.dart';
import 'cetak_percobaan.dart';
import 'layar_periksa_printer.dart';

/// Atur Printer: kertas, lembar, dan cetak otomatis.
class LayarAturPrinter extends ConsumerStatefulWidget {
  const LayarAturPrinter(
    this.printer, {
    super.key,
    required this.tempat,
    required this.pelaku,
    this.baru = false,
  });

  final Printer printer;
  final Tempat tempat;
  final Pelaku pelaku;

  /// Baru saja ditambahkan.
  final bool baru;

  @override
  ConsumerState<LayarAturPrinter> createState() => _LayarAturPrinterState();
}

class _LayarAturPrinterState extends ConsumerState<LayarAturPrinter> {
  late Printer _isi = widget.printer;
  late final _nama = TextEditingController(text: _isi.nama);
  late final _alamat = TextEditingController(text: _isi.alamat);
  String? _salahNama;
  String? _salahAlamat;
  String? _gagal;
  bool _menyimpan = false;
  bool _selesai = false;

  bool get _jaringan => _isi.sambungan == Sambungan.jaringan;

  Printer get _draf => _isi.copyWith(
    nama: _nama.text.trim(),
    alamat: _jaringan ? _alamat.text.trim() : null,
  );

  @override
  void dispose() {
    _nama.dispose();
    _alamat.dispose();
    super.dispose();
  }

  void _ubah(Printer baru) => setState(() => _isi = baru);

  Future<void> _simpan() async {
    final draf = _draf;
    setState(() {
      _salahNama = draf.nama.isEmpty ? 'Isi nama printernya dulu.' : null;
      _salahAlamat = _jaringan && PrinterJaringan.baca(draf.alamat) == null
          ? 'Tulis seperti 192.168.1.50, sesuai printernya.'
          : null;
    });
    if (_salahNama != null || _salahAlamat != null) return;
    await _jalankan(
      () => ref
          .read(penyediaSimpananPrinter)
          .ubah(widget.tempat, widget.pelaku, draf),
      () => kabari(context, '${draf.nama} disimpan.'),
    );
  }

  Future<void> _hapus() async {
    final simpanan = ref.read(penyediaSimpananPrinter);
    final (tempat, pelaku, p) = (widget.tempat, widget.pelaku, widget.printer);
    await _jalankan(
      () => simpanan.hapus(tempat, pelaku, p.id),
      () => kabari(
        context,
        '${p.nama} dihapus.',
        urungkan: () =>
            simpanan.hapus(tempat, pelaku, p.id, urungkan: true).ignore(),
      ),
    );
  }

  Future<void> _jalankan(
    Future<void> Function() tindakan,
    VoidCallback berhasil,
  ) async {
    if (_menyimpan) return;
    setState(() {
      _menyimpan = true;
      _gagal = null;
    });
    try {
      await tindakan();
    } on Exception catch (e) {
      if (!mounted) return;
      return setState(() {
        _menyimpan = false;
        _gagal = e is TidakBisaDisimpan
            ? e.pesan
            : 'Belum tersimpan. Coba lagi.';
      });
    }
    if (!mounted) return;
    setState(() {
      _menyimpan = false;
      _selesai = true;
    });
    berhasil();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = _isi;
    return JagaPerubahan(
      berubah: !_selesai && _draf != widget.printer,
      menyimpan: _menyimpan,
      child: Halaman(
        judul: 'Atur Printer',
        isi: [
          if (_gagal != null) Pesan(_gagal!),
          if (widget.baru)
            const Pesan(
              'Printer ditambahkan. Pilih lebar kertasnya, lalu coba cetak.',
              jenis: JenisPesan.berhasil,
            ),
          Isian(
            label: 'Nama printer',
            contoh: 'Contoh: Printer kasir',
            pengendali: _nama,
            salah: _salahNama,
            berubah: (_) => setState(() => _salahNama = null),
          ),
          if (_jaringan)
            Isian(
              label: 'Alamat IP printer',
              contoh: 'Contoh: 192.168.1.50',
              pengendali: _alamat,
              salah: _salahAlamat,
              berubah: (_) => setState(() => _salahAlamat = null),
            ),
          Kartu(
            judul: 'Lebar kertas',
            isi: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Pilihan(
                  daftar: const {
                    SimpananPrinter.lebar58: '58 mm',
                    SimpananPrinter.lebar80: '80 mm',
                  },
                  terpilih: p.lebarKertas,
                  dipilih: (lebar) => _ubah(
                    p.copyWith(
                      lebarKertas: lebar,
                      hurufPerBaris: SimpananPrinter.hurufUntuk(lebar),
                    ),
                  ),
                ),
              ),
              _BarisJumlah(
                'Huruf per baris',
                keterangan: 'Kurangi kalau tulisannya terlipat',
                nilai: p.hurufPerBaris,
                batas: SimpananPrinter.batasHuruf,
                diubah: (n) => _ubah(p.copyWith(hurufPerBaris: n)),
              ),
              _BarisJumlah(
                'Baris kosong di akhir',
                keterangan: 'Tambah kalau tulisan bawahnya ikut tersobek',
                nilai: p.barisKosong,
                batas: SimpananPrinter.batasBarisKosong,
                diubah: (n) => _ubah(p.copyWith(barisKosong: n)),
              ),
            ],
          ),
          TombolCetakPercobaan(_draf),
          Kartu(
            judul: 'Saat mencetak nota',
            isi: [
              if (widget.printer.utama)
                const Baris(
                  'Printer utama',
                  keterangan: 'Semua struk dicetak di sini',
                )
              else
                BarisSaklar(
                  'Jadikan printer utama',
                  keterangan: 'Menggantikan printer utama yang sekarang',
                  nyala: p.utama,
                  diubah: (v) => _ubah(p.copyWith(utama: v)),
                ),
              if (p.utama)
                BarisSaklar(
                  'Cetak otomatis',
                  keterangan: 'Struk langsung dicetak setelah nota selesai',
                  nyala: p.cetakOtomatis,
                  diubah: (v) => _ubah(p.copyWith(cetakOtomatis: v)),
                ),
              _BarisJumlah(
                'Lembar per nota',
                nilai: p.lembar,
                batas: SimpananPrinter.batasLembar,
                diubah: (n) => _ubah(p.copyWith(lembar: n)),
              ),
            ],
          ),
          Tombol(
            'Periksa printer',
            jenis: JenisTombol.sekunder,
            ditekan: () => unawaited(bukaPeriksaPrinter(context, _draf)),
          ),
          Tombol(
            'Hapus printer',
            jenis: JenisTombol.bahaya,
            ditekan: _menyimpan ? null : () => unawaited(_hapus()),
          ),
        ],
        bawah: Tombol(
          _menyimpan ? 'Menyimpan...' : 'Simpan',
          ditekan: _menyimpan ? null : () => unawaited(_simpan()),
        ),
      ),
    );
  }
}

/// Angka kecil yang diubah satu demi satu.
class _BarisJumlah extends StatelessWidget {
  const _BarisJumlah(
    this.judul, {
    this.keterangan,
    required this.nilai,
    required this.batas,
    required this.diubah,
  });

  final String judul;
  final String? keterangan;
  final int nilai;
  final (int, int) batas;
  final ValueChanged<int> diubah;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(judul, style: Huruf.baris),
              if (keterangan != null)
                Text(keterangan!, style: Huruf.keterangan),
            ],
          ),
        ),
        IconButton(
          onPressed: nilai <= batas.$1 ? null : () => diubah(nilai - 1),
          tooltip: 'Kurangi ${judul.toLowerCase()}',
          icon: const Icon(Icons.remove),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 28),
          child: Text(
            '$nilai',
            textAlign: TextAlign.center,
            style: Huruf.baris,
          ),
        ),
        IconButton(
          onPressed: nilai >= batas.$2 ? null : () => diubah(nilai + 1),
          tooltip: 'Tambah ${judul.toLowerCase()}',
          icon: const Icon(Icons.add),
        ),
      ],
    ),
  );
}

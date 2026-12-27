import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/struk/penyedia_struk.dart';
import '../../data/simpanan/umum.dart';
import '../../data/tabel/printer.dart';
import '../../perangkat/printer.dart';
import '../../perangkat/printer_jaringan.dart';
import '../../tampilan/tampilan.dart';
import 'layar_atur_printer.dart';
import 'layar_periksa_printer.dart';

/// Tambah Printer. Hanya cara sambung yang bekerja di perangkat ini yang
/// tampil.
class LayarTambahPrinter extends ConsumerStatefulWidget {
  const LayarTambahPrinter({
    super.key,
    required this.tempat,
    required this.pelaku,
  });

  final Tempat tempat;
  final Pelaku pelaku;

  @override
  ConsumerState<LayarTambahPrinter> createState() => _LayarTambahPrinterState();
}

class _LayarTambahPrinterState extends ConsumerState<LayarTambahPrinter> {
  final _alamat = TextEditingController();
  late Sambungan _sambungan;

  List<PrinterDitemukan> _ditemukan = const [];
  SebabGagalCetak? _sebab;
  bool _mencari = false;

  /// Pencarian yang sudah ditinggal tidak boleh mengisi pilihan yang baru.
  int _cariKe = 0;

  String? _salahAlamat;

  /// Printer jaringan yang alamatnya benar tetapi tidak menjawab.
  bool _tidakMenjawab = false;
  bool _menyimpan = false;
  String? _gagal;

  @override
  void initState() {
    super.initState();
    _sambungan = ref.read(penyediaJalurPrinter).keys.first;
    _mulaiCari();
  }

  @override
  void dispose() {
    _alamat.dispose();
    super.dispose();
  }

  JalurPrinter get _jalur => ref.read(penyediaJalurPrinter)[_sambungan]!;

  void _pilih(Sambungan s) {
    if (s == _sambungan) return;
    setState(() {
      _sambungan = s;
      _gagal = null;
    });
    _mulaiCari();
  }

  void _mulaiCari() {
    final jalur = _jalur;
    final ke = ++_cariKe;
    if (jalur is! PencariPrinter) return;
    setState(() {
      _mencari = true;
      _sebab = null;
      _ditemukan = const [];
    });
    unawaited(_cari(jalur as PencariPrinter, ke));
  }

  Future<void> _cari(PencariPrinter jalur, int ke) async {
    var ditemukan = const <PrinterDitemukan>[];
    SebabGagalCetak? sebab;
    try {
      ditemukan = await jalur.cari();
    } on GagalCetak catch (e) {
      sebab = e.sebab;
    } on Exception {
      sebab = SebabGagalCetak.lain;
    }
    if (!mounted || ke != _cariKe) return;
    setState(() {
      _mencari = false;
      _ditemukan = ditemukan;
      _sebab = sebab;
    });
  }

  /// Menyambung dulu, supaya salah alamat ketahuan sebelum jualan.
  Future<void> _sambungkan() async {
    if (_menyimpan) return;
    if (PrinterJaringan.baca(_alamat.text) == null) {
      return setState(
        () => _salahAlamat = 'Tulis seperti 192.168.1.50, sesuai printernya.',
      );
    }
    setState(() {
      _menyimpan = true;
      _gagal = null;
      _tidakMenjawab = false;
    });
    try {
      await _jalur.periksa(_alamat.text.trim());
    } on Exception catch (e) {
      if (!mounted) return;
      // Kertas habis berarti printernya memang ada.
      if (e is! GagalCetak || e.sebab != SebabGagalCetak.kertasHabis) {
        return setState(() {
          _menyimpan = false;
          _tidakMenjawab = true;
        });
      }
    }
    if (!mounted) return;
    _menyimpan = false;
    await _tambah(_alamat.text.trim(), 'Printer jaringan');
  }

  Future<void> _tambah(String alamat, String nama) async {
    if (_menyimpan) return;
    setState(() {
      _menyimpan = true;
      _gagal = null;
    });
    try {
      final printer = await ref
          .read(penyediaSimpananPrinter)
          .tambah(
            widget.tempat,
            widget.pelaku,
            sambungan: _sambungan,
            alamat: alamat,
            nama: nama,
          );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => LayarAturPrinter(
            printer,
            tempat: widget.tempat,
            pelaku: widget.pelaku,
            baru: true,
          ),
        ),
      );
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _gagal = e is TidakBisaDisimpan
            ? e.pesan
            : 'Belum tersimpan. Coba lagi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final semua = ref.watch(penyediaJalurPrinter);
    return Halaman(
      judul: 'Tambah Printer',
      isi: [
        if (semua.length > 1)
          Pilihan(
            daftar: {for (final s in semua.keys) s: s.nama},
            terpilih: _sambungan,
            dipilih: _menyimpan ? (_) {} : _pilih,
          ),
        if (_gagal != null) Pesan(_gagal!),
        if (_jalur is PencariPrinter) ..._daftar() else ..._isianJaringan(),
      ],
    );
  }

  List<Widget> _daftar() {
    final bluetooth = _sambungan == Sambungan.bluetooth;
    final sudahAda = {
      for (final p in ref.watch(penyediaPrinter).value ?? const [])
        if (p.sambungan == _sambungan) p.alamat,
    };
    final cariLagi = Tombol(
      _mencari
          ? 'Mencari...'
          : _sebab == SebabGagalCetak.izinDitolak
          ? 'Izinkan'
          : 'Cari lagi',
      jenis: JenisTombol.sekunder,
      ditekan: _mencari ? null : _mulaiCari,
    );
    if (_mencari) return [cariLagi];
    if (_sebab case final sebab?) {
      return [
        Pesan(switch (sebab) {
          SebabGagalCetak.bluetoothMati =>
            'Bluetooth perangkat ini mati. Nyalakan dulu, lalu cari lagi.',
          SebabGagalCetak.izinDitolak =>
            'Kasirio perlu izin perangkat di sekitar untuk memakai printer '
                'Bluetooth. Jualan tetap bisa tanpa izin ini.',
          _ =>
            'Daftar printernya belum bisa dibaca di perangkat ini. Coba '
                'lagi, atau pakai cara sambung lain.',
        }, jenis: JenisPesan.peringatan),
        cariLagi,
        TombolPengaturanPrinter(_sambungan, sebab),
      ];
    }
    return [
      if (_ditemukan.isEmpty)
        Kartu(
          judul: bluetooth
              ? 'Belum ada yang dipasangkan'
              : 'Belum ada printer yang tercolok',
          isi: [
            const Baris('1. Nyalakan printer', keterangan: 'Lampunya hidup'),
            if (bluetooth) ...const [
              Baris(
                '2. Pasangkan di pengaturan Bluetooth',
                keterangan:
                    'Pilih nama printernya. Kalau diminta kode, biasanya 0000 '
                    'atau 1234',
              ),
              Baris('3. Kembali ke sini', keterangan: 'Lalu tekan Cari lagi'),
            ] else ...const [
              Baris(
                '2. Colokkan kabelnya',
                keterangan:
                    'Untuk HP atau tablet, pakai sambungan OTG kalau perlu',
              ),
              Baris('3. Tekan Cari lagi'),
            ],
          ],
        )
      else ...[
        Kartu(
          judul: 'Pilih printernya',
          isi: [
            for (final p in _ditemukan)
              Baris(
                p.nama,
                keterangan: sudahAda.contains(p.alamat)
                    ? 'Sudah ditambahkan'
                    : bluetooth
                    ? p.alamat
                    : null,
                ditekan: _menyimpan || sudahAda.contains(p.alamat)
                    ? null
                    : () => unawaited(_tambah(p.alamat, p.nama)),
              ),
          ],
        ),
        if (bluetooth)
          Text(
            'Yang tampil hanya yang sudah dipasangkan di pengaturan Bluetooth '
            'perangkat ini.',
            style: Huruf.keterangan,
          ),
      ],
      cariLagi,
      if (bluetooth)
        TombolPengaturanPrinter(_sambungan, SebabGagalCetak.bluetoothMati),
    ];
  }

  List<Widget> _isianJaringan() => [
    Isian(
      label: 'Alamat IP printer',
      contoh: 'Contoh: 192.168.1.50',
      pengendali: _alamat,
      papanKetik: const TextInputType.numberWithOptions(decimal: true),
      penyaring: [
        // Papan angka sebagian HP hanya punya koma.
        TextInputFormatter.withFunction(
          (_, baru) => baru.copyWith(text: baru.text.replaceAll(',', '.')),
        ),
        FilteringTextInputFormatter.allow(RegExp('[0-9.:]')),
        LengthLimitingTextInputFormatter(21),
      ],
      keterangan:
          'Tertulis di kertas uji printer. Biasanya keluar kalau tombol FEED '
          'ditahan saat printer dinyalakan.',
      salah: _salahAlamat,
      berubah: (_) => setState(() {
        _salahAlamat = null;
        _tidakMenjawab = false;
      }),
    ),
    if (_tidakMenjawab)
      Pesan(
        'Printernya belum menjawab. Pastikan menyala dan memakai WiFi atau '
        'router yang sama.',
        jenis: JenisPesan.peringatan,
        tindakan: 'Simpan saja',
        ditekan: () =>
            unawaited(_tambah(_alamat.text.trim(), 'Printer jaringan')),
      ),
    Tombol(
      _menyimpan ? 'Menyambung...' : 'Sambungkan',
      ditekan: _menyimpan ? null : () => unawaited(_sambungkan()),
    ),
  ];
}

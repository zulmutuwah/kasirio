import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_kasir.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/simpanan_potongan.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import '../kasir/bagian/isian_potongan.dart';

/// Diskon, Pajak, Biaya: pilihan cepat yang muncul di kasir.
class LayarPotongan extends ConsumerWidget {
  const LayarPotongan({
    super.key,
    required this.tempat,
    required this.pelaku,
    this.menu,
  });

  final Tempat tempat;
  final Pelaku pelaku;
  final Widget? menu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void buka(String judul, _Jenis jenis, [Object? lama]) => bukaDialog<void>(
      context,
      judul: judul,
      isi: (_) => _IsianPilihan(
        tempat: tempat,
        pelaku: pelaku,
        jenis: jenis,
        lama: lama,
        halaman: context,
      ),
    );

    Widget kartu(
      String judul,
      String kosong,
      String tambah,
      _Jenis jenis,
      List<(Object, String, String)> daftar,
    ) => Kartu(
      judul: judul,
      isi: [
        if (daftar.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(kosong, style: Huruf.isi),
          ),
        for (final (isi, nama, keterangan) in daftar)
          Baris(
            nama,
            keterangan: keterangan,
            ditekan: () => buka('Ubah ${jenis.nama}', jenis, isi),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Tombol(
              tambah,
              jenis: JenisTombol.tautan,
              penuh: false,
              ditekan: () => buka(tambah, jenis),
            ),
          ),
        ),
      ],
    );

    return Halaman(
      judul: 'Diskon, Pajak, Biaya',
      menu: menu,
      isi: [
        kartu(
          'Diskon',
          'Belum ada. Kasir tetap bisa mengetik diskonnya sendiri.',
          'Tambah diskon',
          _Jenis.diskon,
          [
            for (final d in ref.watch(penyediaDiskon).value ?? const <Diskon>[])
              (
                d,
                d.nama,
                d.persen != null
                    ? tulisPersen(d.persen!)
                    : tulisRupiah(d.rupiah!),
              ),
          ],
        ),
        kartu(
          'Pajak',
          'Belum ada. Nota dibuat tanpa pajak.',
          'Tambah pajak',
          _Jenis.pajak,
          [
            for (final p in ref.watch(penyediaPajak).value ?? const <Pajak>[])
              (
                p,
                p.nama,
                '${tulisPersen(p.persen)}'
                    '${p.bawaan ? ', dipakai di setiap nota baru' : ''}',
              ),
          ],
        ),
        kartu(
          'Biaya lain',
          'Belum ada. Contohnya ongkos kirim atau bungkus.',
          'Tambah biaya',
          _Jenis.biaya,
          [
            for (final b in ref.watch(penyediaBiaya).value ?? const <Biaya>[])
              (
                b,
                b.nama,
                '${tulisRupiah(b.rupiah)}'
                    '${b.otomatis ? ', masuk ke setiap nota baru' : ''}',
              ),
          ],
        ),
      ],
    );
  }
}

enum _Jenis {
  diskon('diskon', 'Contoh: Langganan'),
  pajak('pajak', 'Contoh: PPN'),
  biaya('biaya', 'Contoh: Ongkos kirim');

  const _Jenis(this.nama, this.contoh);

  final String nama;
  final String contoh;
}

class _IsianPilihan extends ConsumerStatefulWidget {
  const _IsianPilihan({
    required this.tempat,
    required this.pelaku,
    required this.jenis,
    required this.lama,
    required this.halaman,
  });

  final Tempat tempat;
  final Pelaku pelaku;
  final _Jenis jenis;

  /// [Diskon], [Pajak], atau [Biaya]. Kosong berarti baru.
  final Object? lama;

  /// Tempat kabar setelah dialog ditutup.
  final BuildContext halaman;

  @override
  ConsumerState<_IsianPilihan> createState() => _IsianPilihanState();
}

class _IsianPilihanState extends ConsumerState<_IsianPilihan> {
  late final TextEditingController _nama;
  late final TextEditingController _besar;
  late final PengendaliPotongan _potongan;
  late bool _selalu;
  String? _salahNama;
  String? _salahBesar;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    final lama = widget.lama;
    final (nama, besar) = switch (lama) {
      Diskon() => (lama.nama, ''),
      Pajak() => (lama.nama, isiPersen(lama.persen)),
      Biaya() => (lama.nama, tulisAngka(lama.rupiah)),
      _ => ('', ''),
    };
    _nama = TextEditingController(text: nama);
    _besar = TextEditingController(text: besar);
    _potongan = PengendaliPotongan(
      persen: lama is Diskon ? lama.persen : null,
      rupiah: lama is Diskon ? lama.rupiah : null,
      bolehTanpa: false,
    );
    _selalu = switch (lama) {
      Pajak() => lama.bawaan,
      Biaya() => lama.otomatis,
      _ => false,
    };
  }

  @override
  void dispose() {
    _nama.dispose();
    _besar.dispose();
    _potongan.buang();
    super.dispose();
  }

  SimpananPotongan get _simpanan => ref.read(penyediaSimpananPotongan);

  Future<void> _simpan() async {
    final persen = bacaPersenPotongan(_besar.text);
    final rupiah = bacaUang(_besar.text);
    final besarSah = switch (widget.jenis) {
      _Jenis.diskon => _potongan.periksa(null),
      _Jenis.pajak => persen != null,
      _Jenis.biaya => rupiah != null,
    };
    setState(() {
      _salahNama = _nama.text.trim().isEmpty ? 'Isi namanya dulu.' : null;
      _salahBesar = besarSah
          ? null
          : widget.jenis == _Jenis.pajak && _besar.text.isNotEmpty
          ? 'Persennya paling banyak 100.'
          : 'Isi besar ${widget.jenis.nama}nya dulu.';
    });
    if (_salahNama != null || !besarSah) return;
    final (tempat, pelaku, nama) = (widget.tempat, widget.pelaku, _nama.text);
    final lama = widget.lama;
    await _jalankan(
      () => switch (widget.jenis) {
        _Jenis.diskon => _simpanan.simpanDiskon(
          tempat,
          pelaku,
          id: lama is Diskon ? lama.id : null,
          nama: nama,
          persen: _potongan.persen,
          rupiah: _potongan.rupiah,
        ),
        _Jenis.pajak => _simpanan.simpanPajak(
          tempat,
          pelaku,
          id: lama is Pajak ? lama.id : null,
          nama: nama,
          persen: persen!,
          bawaan: _selalu,
        ),
        _Jenis.biaya => _simpanan.simpanBiaya(
          tempat,
          pelaku,
          id: lama is Biaya ? lama.id : null,
          nama: nama,
          rupiah: rupiah!,
          otomatis: _selalu,
        ),
      },
      () => kabari(widget.halaman, 'Tersimpan.'),
    );
  }

  Future<void> _hapus() async {
    final simpanan = _simpanan;
    final (tempat, pelaku) = (widget.tempat, widget.pelaku);
    Future<void> atur({required bool urungkan}) => switch (widget.lama) {
      final Diskon d => simpanan.hapusDiskon(
        tempat,
        pelaku,
        d,
        urungkan: urungkan,
      ),
      final Pajak p => simpanan.hapusPajak(
        tempat,
        pelaku,
        p,
        urungkan: urungkan,
      ),
      final Biaya b => simpanan.hapusBiaya(
        tempat,
        pelaku,
        b,
        urungkan: urungkan,
      ),
      _ => Future.value(),
    };
    await _jalankan(
      () => atur(urungkan: false),
      () => kabari(
        widget.halaman,
        '${_nama.text.trim()} dihapus.',
        urungkan: () => atur(urungkan: true).ignore(),
      ),
    );
  }

  Future<void> _jalankan(
    Future<void> Function() tindakan,
    VoidCallback berhasil,
  ) async {
    if (_menyimpan) return;
    setState(() => _menyimpan = true);
    try {
      await tindakan();
    } on Exception catch (e) {
      if (!mounted) return;
      return setState(() {
        _menyimpan = false;
        _salahNama = switch (e) {
          TidakBisaDisimpan(:final pesan) => pesan,
          _ => 'Belum tersimpan. Coba lagi.',
        };
      });
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    if (widget.halaman.mounted) berhasil();
  }

  @override
  Widget build(BuildContext context) {
    final jenis = widget.jenis;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Isian(
          label: 'Nama',
          pengendali: _nama,
          contoh: jenis.contoh,
          salah: _salahNama,
          berubah: (_) => setState(() => _salahNama = null),
        ),
        if (jenis == _Jenis.diskon)
          IsianPotongan(
            _potongan,
            label: 'Jenis diskon',
            berubah: () => setState(() {}),
          )
        else
          Isian(
            label: jenis == _Jenis.pajak ? 'Besar pajak (%)' : 'Besar biaya',
            pengendali: _besar,
            contoh: jenis == _Jenis.pajak ? 'Contoh: 11' : 'Contoh: 5.000',
            papanKetik: const TextInputType.numberWithOptions(decimal: true),
            penyaring: [
              if (jenis == _Jenis.pajak)
                PenyaringPecahan.persen
              else
                const PenyaringRupiah(),
            ],
            salah: _salahBesar,
            berubah: (_) => setState(() => _salahBesar = null),
          ),
        if (jenis != _Jenis.diskon)
          Kartu(
            isi: [
              BarisSaklar(
                'Pakai di setiap nota baru',
                keterangan: 'Kasir tetap bisa menghapusnya di nota itu.',
                nyala: _selalu,
                diubah: (v) => setState(() => _selalu = v),
              ),
            ],
          ),
        Tombol(
          _menyimpan ? 'Menyimpan...' : 'Simpan',
          ditekan: _menyimpan ? null : _simpan,
        ),
        if (widget.lama != null)
          Tombol(
            'Hapus',
            jenis: JenisTombol.bahaya,
            ditekan: _menyimpan ? null : _hapus,
          ),
      ],
    );
  }
}

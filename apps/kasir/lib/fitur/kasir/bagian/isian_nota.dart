import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../../aplikasi/penyedia_kasir.dart';
import '../../../data/data_kasirio.dart' show Biaya;
import '../../../data/simpanan/umum.dart';
import '../../../tampilan/tampilan.dart';
import '../kendali_keranjang.dart';
import 'isian_potongan.dart';

const _terpilih = Icon(Icons.check, size: 20, color: Warna.utamaDitekan);

/// Isi dialog diskon untuk seluruh nota: pilihan cepat toko, atau diketik.
class IsianDiskonNota extends ConsumerStatefulWidget {
  const IsianDiskonNota({super.key});

  @override
  ConsumerState<IsianDiskonNota> createState() => _IsianDiskonNotaState();
}

class _IsianDiskonNotaState extends ConsumerState<IsianDiskonNota> {
  late final PengendaliPotongan _potongan;
  String? _salah;

  @override
  void initState() {
    super.initState();
    final nota = ref.read(penyediaKeranjang).requireValue.isi.keranjang;
    // Yang dari pilihan cepat sudah ditandai di daftarnya.
    final diketik = nota.namaDiskon == null;
    _potongan = PengendaliPotongan(
      persen: diketik ? nota.diskonPersen : null,
      rupiah: diketik ? nota.diskonRupiah : null,
      bolehTanpa: false,
    );
  }

  @override
  void dispose() {
    _potongan.buang();
    super.dispose();
  }

  void _pakai({String? nama, int? persen, int? rupiah}) {
    try {
      ref
          .read(penyediaKeranjang.notifier)
          .aturDiskon(nama: nama, persen: persen, rupiah: rupiah);
    } on TidakBisaDisimpan catch (e) {
      return setState(() => _salah = e.pesan);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final nota = ref.watch(penyediaKeranjang).requireValue.isi.keranjang;
    final daftar = ref.watch(penyediaDiskon).value ?? const [];
    final ada = nota.diskonPersen != null || nota.diskonRupiah != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        if (_salah case final s?) Pesan(s),
        if (daftar.isNotEmpty)
          Kartu(
            isi: [
              for (final d in daftar)
                Baris(
                  d.nama,
                  keterangan: d.persen != null
                      ? tulisPersen(d.persen!)
                      : tulisRupiah(d.rupiah!),
                  akhir:
                      nota.namaDiskon == d.nama &&
                          nota.diskonPersen == d.persen &&
                          nota.diskonRupiah == d.rupiah
                      ? _terpilih
                      : null,
                  ditekan: () =>
                      _pakai(nama: d.nama, persen: d.persen, rupiah: d.rupiah),
                ),
            ],
          ),
        IsianPotongan(
          _potongan,
          label: daftar.isEmpty ? 'Diskon untuk seluruh nota' : 'Diskon lain',
          berubah: () => setState(() {}),
        ),
        Tombol(
          'Pakai diskon ini',
          ditekan: () {
            if (_potongan.periksa(null)) {
              _pakai(persen: _potongan.persen, rupiah: _potongan.rupiah);
            } else {
              setState(() {});
            }
          },
        ),
        if (ada)
          Tombol(
            'Tanpa diskon',
            jenis: JenisTombol.garis,
            ditekan: () => _pakai(),
          ),
      ],
    );
  }
}

/// Isi dialog pajak. Pilihannya diatur di Diskon, Pajak, Biaya.
class IsianPajakNota extends ConsumerWidget {
  const IsianPajakNota({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nota = ref.watch(penyediaKeranjang).requireValue.isi.keranjang;
    final daftar = ref.watch(penyediaPajak).value ?? const [];
    void pakai({String? nama, int persen = 0}) {
      ref
          .read(penyediaKeranjang.notifier)
          .aturPajak(nama: nama, persen: persen);
      Navigator.of(context).pop();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Kartu(
          isi: [
            Baris(
              'Tanpa pajak',
              akhir: nota.pajakPersen == 0 ? _terpilih : null,
              ditekan: pakai,
            ),
            for (final p in daftar)
              Baris(
                p.nama,
                keterangan: tulisPersen(p.persen),
                akhir: nota.namaPajak == p.nama && nota.pajakPersen == p.persen
                    ? _terpilih
                    : null,
                ditekan: () => pakai(nama: p.nama, persen: p.persen),
              ),
          ],
        ),
      ],
    );
  }
}

/// Isi dialog biaya, misalnya ongkos kirim. Bisa lebih dari satu.
class IsianBiayaNota extends ConsumerStatefulWidget {
  const IsianBiayaNota({super.key});

  @override
  ConsumerState<IsianBiayaNota> createState() => _IsianBiayaNotaState();
}

class _IsianBiayaNotaState extends ConsumerState<IsianBiayaNota> {
  final _nama = TextEditingController();
  final _jumlah = TextEditingController();
  String? _salahNama;
  String? _salahJumlah;

  @override
  void dispose() {
    _nama.dispose();
    _jumlah.dispose();
    super.dispose();
  }

  List<({String nama, int jumlah})> get _sekarang => [
    for (final b in ref.read(penyediaKeranjang).requireValue.isi.biaya)
      (nama: b.nama, jumlah: b.jumlah),
  ];

  void _atur(List<({String nama, int jumlah})> biaya) =>
      ref.read(penyediaKeranjang.notifier).aturBiaya(biaya);

  void _tambahkan() {
    final nama = _nama.text.trim();
    final jumlah = bacaRupiah(_jumlah.text) ?? 0;
    setState(() {
      _salahNama = nama.isEmpty ? 'Isi nama biayanya dulu.' : null;
      _salahJumlah = jumlah == 0 ? 'Isi besar biayanya dulu.' : null;
    });
    if (nama.isEmpty || jumlah == 0) return;
    _atur([..._sekarang, (nama: nama, jumlah: jumlah)]);
    _nama.clear();
    _jumlah.clear();
  }

  @override
  Widget build(BuildContext context) {
    final dipakai = ref.watch(penyediaKeranjang).requireValue.isi.biaya;
    final daftar = [
      for (final b in ref.watch(penyediaBiaya).value ?? const <Biaya>[])
        if (!dipakai.any((d) => d.nama == b.nama)) b,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        if (dipakai.isNotEmpty)
          Kartu(
            judul: 'Dipakai di nota ini',
            isi: [
              for (final (i, b) in dipakai.indexed)
                Baris(
                  b.nama,
                  keterangan: tulisRupiah(b.jumlah),
                  akhir: IconButton(
                    onPressed: () => _atur(_sekarang..removeAt(i)),
                    tooltip: 'Hapus ${b.nama}',
                    icon: const Icon(Icons.close, color: Warna.teksKedua),
                  ),
                ),
            ],
          ),
        if (daftar.isNotEmpty)
          Kartu(
            judul: 'Pilihan toko',
            isi: [
              for (final b in daftar)
                Baris(
                  b.nama,
                  keterangan: tulisRupiah(b.rupiah),
                  ditekan: () =>
                      _atur([..._sekarang, (nama: b.nama, jumlah: b.rupiah)]),
                ),
            ],
          ),
        Isian(
          label: 'Nama biaya lain',
          pengendali: _nama,
          contoh: 'Contoh: Ongkos kirim',
          salah: _salahNama,
          berubah: (_) => setState(() => _salahNama = null),
        ),
        Isian(
          label: 'Besar biaya',
          pengendali: _jumlah,
          contoh: 'Contoh: 5.000',
          papanKetik: TextInputType.number,
          penyaring: const [PenyaringRupiah()],
          salah: _salahJumlah,
          berubah: (_) => setState(() => _salahJumlah = null),
          selesai: (_) => _tambahkan(),
        ),
        Tombol(
          'Tambah biaya',
          jenis: JenisTombol.sekunder,
          ditekan: _tambahkan,
        ),
        Tombol('Selesai', ditekan: () => Navigator.of(context).pop()),
      ],
    );
  }
}

/// Isi dialog satu kolom, untuk catatan nota dan nomor meja.
class IsianSatuTeks extends StatefulWidget {
  const IsianSatuTeks({
    super.key,
    required this.label,
    required this.isi,
    required this.contoh,
    required this.disimpan,
  });

  final String label;
  final String? isi;
  final String contoh;
  final ValueChanged<String> disimpan;

  @override
  State<IsianSatuTeks> createState() => _IsianSatuTeksState();
}

class _IsianSatuTeksState extends State<IsianSatuTeks> {
  late final _teks = TextEditingController(text: widget.isi);

  @override
  void dispose() {
    _teks.dispose();
    super.dispose();
  }

  void _simpan() {
    widget.disimpan(_teks.text);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Isian(
        label: widget.label,
        pengendali: _teks,
        contoh: widget.contoh,
        langsungIsi: true,
        selesai: (_) => _simpan(),
      ),
      Tombol('Simpan', ditekan: _simpan),
    ],
  );
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_bayar.dart';
import '../../aplikasi/penyedia_kasir.dart';
import '../../data/data_kasirio.dart';
import '../../data/setelan_kasir.dart';
import '../../data/simpanan/simpanan_cara_bayar.dart';
import '../../data/simpanan/simpanan_pengaturan.dart';
import '../../data/simpanan/umum.dart';
import '../../data/tabel/pembayaran.dart';
import '../../tampilan/tampilan.dart';

/// Pengaturan Pembayaran: cara bayar, kasbon, biaya layanan, dan pembulatan.
class LayarPembayaran extends ConsumerWidget {
  const LayarPembayaran({
    super.key,
    required this.tempat,
    required this.petugas,
  });

  final Tempat tempat;
  final Staf petugas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pilihan = ref.watch(penyediaPilihanKasir).value;
    final cara = ref.watch(penyediaCaraBayar).value;
    if (pilihan == null || cara == null) {
      return const Halaman(judul: 'Pembayaran', isi: []);
    }
    final pelaku = Pelaku(petugas.id);

    Future<void> atur<T>(Setelan<T> setelan, T nilai) async {
      try {
        await ref
            .read(penyediaSimpananKasir)
            .aturPilihan(tempat, pelaku, setelan, nilai);
      } on Exception catch (e) {
        if (context.mounted) kabari(context, _pesan(e));
      }
    }

    void bukaCara([CaraBayar? lama]) => unawaited(
      bukaDialog<void>(
        context,
        judul: lama?.nama ?? 'Tambah cara bayar',
        isi: (_) => _IsianCaraBayar(
          tempat: tempat,
          pelaku: pelaku,
          lama: lama,
          halaman: context,
        ),
      ),
    );

    const contoh = 12340;
    return Halaman(
      judul: 'Pembayaran',
      isi: [
        Kartu(
          judul: 'Cara bayar',
          isi: [
            for (final c in cara)
              Baris(
                c.nama,
                keterangan: !c.aktif
                    ? 'Tidak dipakai'
                    : c.berMdr
                    ? 'Dipotong ${tulisPotonganBank(c)}'
                    : 'Dipakai',
                ditekan: () => bukaCara(c),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Tombol(
                  'Tambah cara bayar',
                  jenis: JenisTombol.tautan,
                  penuh: false,
                  ditekan: bukaCara,
                ),
              ),
            ),
          ],
        ),
        Kartu(
          isi: [
            BarisSaklar(
              'Kasbon',
              keterangan: 'Pembeli yang namanya tercatat boleh berhutang.',
              nyala: pilihan.kasbon,
              diubah: (v) => atur(SetelanKasir.kasbon, v),
            ),
            Baris(
              'Biaya layanan',
              keterangan: pilihan.layanan == 0
                  ? 'Tidak dipakai'
                  : '${tulisPersen(pilihan.layanan)}, masuk ke setiap nota '
                        'baru',
              ditekan: () => unawaited(
                bukaDialog<void>(
                  context,
                  judul: 'Biaya layanan',
                  isi: (_) => _IsianLayanan(
                    persen: pilihan.layanan,
                    disimpan: (persen) => atur(SetelanKasir.layanan, persen),
                  ),
                ),
              ),
            ),
          ],
        ),
        Kartu(
          judul: 'Pembulatan total',
          isi: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Pilihan(
                    daftar: {
                      for (final k in SetelanKasir.pilihanPembulatan)
                        k: k == 0 ? 'Tidak' : tulisRupiah(k),
                    },
                    terpilih: pilihan.pembulatan,
                    dipilih: (k) => atur(SetelanKasir.pembulatan, k),
                  ),
                  Text(
                    pilihan.pembulatan == 0
                        ? 'Total ditagih apa adanya.'
                        : 'Selalu ke atas. Total ${tulisRupiah(contoh)} '
                              'menjadi ${tulisRupiah(hitungTotalNota(subtotal: contoh, kelipatan: pilihan.pembulatan).total)}.',
                    style: Huruf.keterangan,
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Misalnya "0,7% + Rp 500".
String tulisPotonganBank(CaraBayar c) => [
  if (c.mdrPersen > 0) tulisPersen(c.mdrPersen),
  if (c.mdrRupiah > 0) tulisRupiah(c.mdrRupiah),
].join(' + ');

String _pesan(Exception e) => switch (e) {
  TidakBisaDisimpan(:final pesan) => pesan,
  _ => 'Belum tersimpan. Coba lagi.',
};

class _IsianCaraBayar extends ConsumerStatefulWidget {
  const _IsianCaraBayar({
    required this.tempat,
    required this.pelaku,
    required this.lama,
    required this.halaman,
  });

  final Tempat tempat;
  final Pelaku pelaku;

  /// Kosong berarti baru.
  final CaraBayar? lama;

  /// Tempat kabar setelah dialog ditutup.
  final BuildContext halaman;

  @override
  ConsumerState<_IsianCaraBayar> createState() => _IsianCaraBayarState();
}

class _IsianCaraBayarState extends ConsumerState<_IsianCaraBayar> {
  late final _nama = TextEditingController(text: widget.lama?.nama);
  late final _persen = TextEditingController(
    text: _isiKecuali0(widget.lama?.mdrPersen, isiPersen),
  );
  late final _rupiah = TextEditingController(
    text: _isiKecuali0(widget.lama?.mdrRupiah, tulisAngka),
  );
  late bool _aktif = widget.lama?.aktif ?? true;
  String? _salahNama;
  String? _salahPersen;
  String? _gagal;
  bool _menyimpan = false;

  static String _isiKecuali0(int? nilai, String Function(int) tulis) =>
      nilai == null || nilai == 0 ? '' : tulis(nilai);

  @override
  void dispose() {
    _nama.dispose();
    _persen.dispose();
    _rupiah.dispose();
    super.dispose();
  }

  bool get _namaBisaDiubah =>
      widget.lama == null || widget.lama!.jenis == JenisBayar.lainnya;

  Future<void> _simpan() async {
    final persen = _persen.text.isEmpty ? 0 : bacaPersenPotongan(_persen.text);
    setState(() {
      _salahNama = _namaBisaDiubah && _nama.text.trim().isEmpty
          ? 'Isi namanya dulu.'
          : null;
      _salahPersen = persen == null ? 'Persennya paling banyak 100.' : null;
    });
    if (_salahNama != null || persen == null) return;
    final rupiah = bacaUang(_rupiah.text) ?? 0;
    final simpanan = ref.read(penyediaSimpananCaraBayar);
    await _jalankan(
      () => switch (widget.lama) {
        null => simpanan.tambah(
          widget.tempat,
          widget.pelaku,
          nama: _nama.text,
          mdrPersen: persen,
          mdrRupiah: rupiah,
        ),
        final lama => simpanan.ubah(
          widget.tempat,
          widget.pelaku,
          lama.id,
          nama: _nama.text,
          aktif: _aktif,
          mdrPersen: persen,
          mdrRupiah: rupiah,
        ),
      },
      () => kabari(widget.halaman, 'Tersimpan.'),
    );
  }

  Future<void> _hapus() async {
    final simpanan = ref.read(penyediaSimpananCaraBayar);
    final (tempat, pelaku, lama) = (widget.tempat, widget.pelaku, widget.lama!);
    await _jalankan(
      () => simpanan.hapus(tempat, pelaku, lama.id),
      () => kabari(
        widget.halaman,
        '${lama.nama} dihapus.',
        urungkan: () =>
            simpanan.hapus(tempat, pelaku, lama.id, urungkan: true).ignore(),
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
        _gagal = _pesan(e);
      });
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    if (widget.halaman.mounted) berhasil();
  }

  @override
  Widget build(BuildContext context) {
    final lama = widget.lama;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        if (lama != null)
          Kartu(
            isi: [
              BarisSaklar(
                'Dipakai di kasir',
                nyala: _aktif,
                diubah: (v) => setState(() => _aktif = v),
              ),
            ],
          ),
        if (_namaBisaDiubah)
          Isian(
            label: 'Nama',
            pengendali: _nama,
            contoh: 'Contoh: Dompet digital',
            salah: _salahNama,
            berubah: (_) => setState(() => _salahNama = null),
          ),
        if (lama == null || !lama.tunai) ...[
          Isian(
            label: 'Potongan bank (%)',
            pengendali: _persen,
            contoh: 'Contoh: 0,7',
            papanKetik: const TextInputType.numberWithOptions(decimal: true),
            penyaring: [PenyaringPecahan.persen],
            salah: _salahPersen,
            berubah: (_) => setState(() => _salahPersen = null),
          ),
          Isian(
            label: 'Potongan tetap',
            pengendali: _rupiah,
            contoh: '0',
            awalan: 'Rp',
            papanKetik: TextInputType.number,
            penyaring: const [PenyaringRupiah()],
            keterangan:
                'Potongannya ditanggung toko dan mengurangi untung bersih. '
                'Pembeli tetap membayar sebesar total.',
          ),
        ],
        if (_gagal != null) Pesan(_gagal!),
        Tombol(
          _menyimpan ? 'Menyimpan...' : 'Simpan',
          ditekan: _menyimpan ? null : _simpan,
        ),
        if (lama != null && _namaBisaDiubah)
          Tombol(
            'Hapus',
            jenis: JenisTombol.bahaya,
            ditekan: _menyimpan ? null : _hapus,
          ),
      ],
    );
  }
}

class _IsianLayanan extends StatefulWidget {
  const _IsianLayanan({required this.persen, required this.disimpan});

  final int persen;
  final ValueChanged<int> disimpan;

  @override
  State<_IsianLayanan> createState() => _IsianLayananState();
}

class _IsianLayananState extends State<_IsianLayanan> {
  late final _persen = TextEditingController(
    text: widget.persen == 0 ? '' : isiPersen(widget.persen),
  );
  String? _salah;

  @override
  void dispose() {
    _persen.dispose();
    super.dispose();
  }

  void _simpan() {
    final persen = _persen.text.isEmpty ? 0 : bacaPersenPotongan(_persen.text);
    if (persen == null) {
      return setState(() => _salah = 'Persennya paling banyak 100.');
    }
    widget.disimpan(persen);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Isian(
        label: 'Besar layanan (%)',
        pengendali: _persen,
        contoh: 'Contoh: 5',
        langsungIsi: true,
        papanKetik: const TextInputType.numberWithOptions(decimal: true),
        penyaring: [PenyaringPecahan.persen],
        keterangan:
            'Dihitung setelah diskon dan sebelum pajak. Kosongkan kalau tidak '
            'dipakai.',
        salah: _salah,
        berubah: (_) => setState(() => _salah = null),
      ),
      Tombol('Simpan', ditekan: _simpan),
    ],
  );
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/baris_nota.dart';
import '../../aplikasi/penyedia_laporan.dart';
import '../../aplikasi/penyedia_nota.dart';
import '../../aplikasi/sambungan_nota.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/daftar_nota.dart';
import '../../data/simpanan/pembaca_laporan.dart';
import '../../tampilan/tampilan.dart';
import 'tombol_saring.dart';
import 'umum.dart';

const _sekaliMuat = 50;

/// Nota di [masa], atau angka per tanggal, bulan, dan tahunnya kalau dipecah.
Future<void> bukaTransaksi(
  BuildContext context,
  Staf petugas,
  Masa masa,
  Saringan saringan, {
  PecahanMasa? pecah,
  String? judul,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => LayarLaporanTransaksi._(
      petugas: petugas,
      masa: masa,
      saringan: saringan,
      pecah: pecah,
      judul: judul ?? tulisMasa(masa),
    ),
  ),
);

enum _Tingkat {
  hariIni('Hari ini', null),
  bulanIni('Bulan ini', PecahanMasa.hari),
  tahunIni('Tahun ini', PecahanMasa.bulan),
  semua('Semua', PecahanMasa.tahun);

  const _Tingkat(this.nama, this.pecah);

  final String nama;
  final PecahanMasa? pecah;

  Masa? masa(DateTime tanggal) => switch (this) {
    _Tingkat.hariIni => Masa.hari(tanggal),
    bulanIni => Masa.bulan(tanggal.year, tanggal.month),
    tahunIni => Masa.tahun(tanggal.year),
    semua => null,
  };
}

/// Laporan Transaksi: mencari nota, atau membukanya per tahun, bulan, lalu
/// tanggal.
class LayarLaporanTransaksi extends ConsumerStatefulWidget {
  const LayarLaporanTransaksi({super.key, required this.petugas})
    : masa = null,
      saringan = tanpaSaringan,
      pecah = null,
      judul = null;

  const LayarLaporanTransaksi._({
    required this.petugas,
    required Masa this.masa,
    required this.saringan,
    required this.pecah,
    required String this.judul,
  });

  final Staf petugas;

  /// Terisi kalau dibuka dari laporan lain. Pencarian dan pilihan waktunya
  /// tidak tampil.
  final Masa? masa;
  final Saringan saringan;
  final PecahanMasa? pecah;
  final String? judul;

  @override
  ConsumerState<LayarLaporanTransaksi> createState() =>
      _LayarLaporanTransaksiState();
}

class _LayarLaporanTransaksiState extends ConsumerState<LayarLaporanTransaksi> {
  _Tingkat _tingkat = _Tingkat.hariIni;
  String _teks = '';
  late Saringan _saringan = widget.saringan;
  int _paling = _sekaliMuat;

  /// Tetap tampil selagi sambungannya dibaca.
  List<RingkasNota>? _notaTerakhir;

  void _ganti(VoidCallback ubah) => setState(() {
    ubah();
    _paling = _sekaliMuat;
    _notaTerakhir = null;
  });

  @override
  Widget build(BuildContext context) {
    final hariIni = ref.watch(penyediaHariIni);
    final utama = widget.masa == null;
    final mencari = _teks.trim().isNotEmpty;
    final masa = widget.masa ?? _tingkat.masa(hariIni);
    final pecah = utama ? _tingkat.pecah : widget.pecah;
    final daftarNota = mencari || pecah == null;

    final KunciLaporan kunci = (
      stafId: widget.petugas.id,
      minta: (
        masa: masa,
        stafId: _saringan.stafId,
        cara: _saringan.cara,
        pecah: pecah,
        barang: 0,
        banding: false,
      ),
    );
    final laporan = mencari ? null : ref.watch(penyediaLaporanPenjualan(kunci));
    final kunciNota = (
      stafId: widget.petugas.id,
      minta: (
        teks: _teks,
        stafId: _saringan.stafId,
        cara: _saringan.cara,
        saring: SaringNota.semua,
        // Yang dicari biasanya nota lama.
        mulai: mencari ? null : masa?.mulai,
        sampai: mencari ? null : masa?.sampai,
        paling: _paling,
      ),
    );
    final nota = daftarNota ? ref.watch(penyediaDaftarNota(kunciNota)) : null;
    if (nota?.value case final isi?) _notaTerakhir = isi;
    final semuaNota = daftarNota ? _notaTerakhir : null;

    // Dari yang terbaru. Yang tidak ada notanya tidak perlu dibuka.
    final potongan = daftarNota
        ? const <AngkaMasa>[]
        : [
            for (final m
                in laporan?.value?.perMasa.reversed ?? const <AngkaMasa>[])
              if (m.nota > 0) m,
          ];
    final kosong = daftarNota
        ? semuaNota != null && semuaNota.isEmpty
        : laporan?.value != null && potongan.isEmpty;

    return HalamanDaftar(
      judul: widget.judul ?? 'Laporan Transaksi',
      atas: [
        if (utama) ...[
          IsianCari(
            petunjuk: 'Cari nomor, pelanggan, atau barang',
            berubah: (t) => _ganti(() => _teks = t),
          ),
          if (!mencari)
            Pilihan(
              daftar: {for (final t in _Tingkat.values) t: t.nama},
              terpilih: _tingkat,
              dipilih: (t) => _ganti(() => _tingkat = t),
              sebaris: true,
            ),
        ],
        if (utama || _saringan != tanpaSaringan)
          TombolSaring(
            petugasId: widget.petugas.id,
            saringan: _saringan,
            diganti: (s) => _ganti(() => _saringan = s),
          ),
        if (laporan?.value case final l?) KotakPenjualan(l),
        if ((laporan?.hasError ?? false) || (nota?.hasError ?? false))
          PesanGagalLaporan(
            ulangi: () {
              ref.invalidate(penyediaLaporanPenjualan(kunci));
              ref.invalidate(penyediaDaftarNota(kunciNota));
            },
          )
        else if (kosong)
          TanpaNota(
            mencari || _saringan != tanpaSaringan
                ? 'Tidak ada nota yang cocok. Coba kata atau saringan lain.'
                : 'Tidak ada nota di waktu ini.',
          ),
      ],
      banyak: daftarNota ? semuaNota?.length ?? 0 : potongan.length,
      sampaiBawah: () {
        if (daftarNota && (_notaTerakhir?.length ?? 0) >= _paling) {
          setState(() => _paling += _sekaliMuat);
        }
      },
      baris: (context, i) => daftarNota
          ? BarisNota(
              semuaNota![i],
              ditekan: () => ref
                  .read(penyediaSambunganNota)
                  .buka(context, semuaNota[i].id),
            )
          : _BarisMasa(
              potongan[i],
              pecah: pecah,
              ditekan: () {
                final m = potongan[i].masa;
                bukaTransaksi(
                  context,
                  widget.petugas,
                  m,
                  _saringan,
                  judul: _namaMasa(m, pecah),
                  pecah: switch (pecah) {
                    PecahanMasa.tahun => PecahanMasa.bulan,
                    PecahanMasa.bulan => PecahanMasa.hari,
                    _ => null,
                  },
                );
              },
            ),
    );
  }
}

String _namaMasa(Masa masa, PecahanMasa pecah) => switch (pecah) {
  PecahanMasa.tahun => 'Tahun ${masa.mulai.year}',
  PecahanMasa.bulan => tulisBulan(masa.mulai),
  _ => tulisTanggal(masa.mulai),
};

class _BarisMasa extends StatelessWidget {
  const _BarisMasa(this.m, {required this.pecah, required this.ditekan});

  final AngkaMasa m;
  final PecahanMasa pecah;
  final VoidCallback ditekan;

  @override
  Widget build(BuildContext context) => Baris(
    _namaMasa(m.masa, pecah),
    keterangan: [
      '${tulisJumlah(m.transaksi * 1000)} transaksi',
      if (m.untung case final u?) 'untung ${tulisRupiah(u)}',
    ].join(', '),
    akhir: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.35,
      ),
      child: Text(
        tulisRupiah(m.omzet),
        textAlign: TextAlign.end,
        style: Huruf.label,
      ),
    ),
    ditekan: ditekan,
  );
}

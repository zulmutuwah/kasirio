import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_nota.dart';
import '../../aplikasi/sambungan_nota.dart';
import '../../aplikasi/sebutan_nota.dart';
import '../../data/data_kasirio.dart';
import '../../data/izin.dart';
import '../../data/simpanan/daftar_nota.dart';
import '../../data/simpanan/pembaca_nota.dart';
import '../../tampilan/tampilan.dart';

const _sekaliMuat = 50;

enum _Waktu {
  semua('Semua waktu'),
  hariIni('Hari ini'),
  kemarin('Kemarin'),
  tujuhHari('7 hari'),
  tigaPuluhHari('30 hari');

  const _Waktu(this.nama);

  final String nama;

  /// Batas akhirnya tidak termasuk.
  (DateTime?, DateTime?) dari(DateTime kini) {
    DateTime hari(int mundur) =>
        DateTime(kini.year, kini.month, kini.day - mundur);
    return switch (this) {
      semua => (null, null),
      hariIni => (hari(0), null),
      kemarin => (hari(1), hari(0)),
      tujuhHari => (hari(6), null),
      tigaPuluhHari => (hari(29), null),
    };
  }
}

/// Daftar Nota: mencari nota lama untuk dicetak, diretur, atau dibatalkan.
///
/// Tanpa jumlah total, karena itu ada di laporan.
class LayarDaftarNota extends ConsumerStatefulWidget {
  const LayarDaftarNota({super.key, required this.petugas, required this.menu});

  final Staf petugas;
  final Widget menu;

  @override
  ConsumerState<LayarDaftarNota> createState() => _LayarDaftarNotaState();
}

class _LayarDaftarNotaState extends ConsumerState<LayarDaftarNota> {
  String _teks = '';
  _Waktu _waktu = _Waktu.semua;
  SaringNota _saring = SaringNota.semua;
  int _paling = _sekaliMuat;

  /// Tetap tampil selagi sambungannya dibaca.
  List<RingkasNota>? _terakhir;

  void _ganti(VoidCallback ubah) => setState(() {
    ubah();
    _paling = _sekaliMuat;
  });

  @override
  Widget build(BuildContext context) {
    final mencari = _teks.trim().isNotEmpty;
    // Yang dicari biasanya nota lama, jadi waktunya tidak ikut menyaring.
    final (mulai, sampai) = mencari
        ? (null, null)
        : _waktu.dari(DateTime.now());
    final kunci = (
      stafId: widget.petugas.id,
      minta: (
        teks: _teks,
        stafId: null,
        cara: null,
        saring: _saring,
        mulai: mulai,
        sampai: sampai,
        paling: _paling,
      ),
    );
    final data = ref.watch(penyediaDaftarNota(kunci));
    if (data.value case final isi? when !data.isLoading) _terakhir = isi;
    final semua = _terakhir;
    final tanpaSaringan =
        !mencari && _waktu == _Waktu.semua && _saring == SaringNota.semua;

    return HalamanDaftar(
      judul: 'Daftar Nota',
      menu: widget.menu,
      atas: [
        IsianCari(
          petunjuk: 'Cari nomor, pelanggan, atau barang',
          berubah: (t) => _ganti(() => _teks = t),
        ),
        if (!mencari)
          Pilihan(
            daftar: {for (final w in _Waktu.values) w: w.nama},
            terpilih: _waktu,
            dipilih: (w) => _ganti(() => _waktu = w),
            sebaris: true,
          ),
        Pilihan(
          daftar: {for (final s in SaringNota.values) s: s.nama},
          terpilih: _saring,
          dipilih: (s) => _ganti(() => _saring = s),
          sebaris: true,
        ),
        if (!widget.petugas.peran.bolehLihatSemuaNota)
          Text('Hanya nota yang Anda buat.', style: Huruf.keterangan),
        if (data.hasError)
          Pesan(
            'Daftarnya belum bisa dibaca. Datanya tidak diubah.',
            tindakan: 'Coba lagi',
            ditekan: () => ref.invalidate(penyediaDaftarNota(kunci)),
          )
        else if (semua != null && semua.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(
              tanpaSaringan
                  ? 'Belum ada nota.'
                  : 'Tidak ada nota yang cocok. Coba kata atau saringan lain.',
              style: Huruf.isi,
              textAlign: TextAlign.center,
            ),
          ),
      ],
      banyak: semua?.length ?? 0,
      sampaiBawah: () {
        if ((_terakhir?.length ?? 0) >= _paling) {
          setState(() => _paling += _sekaliMuat);
        }
      },
      baris: (context, i) => _BarisNota(
        semua![i],
        ditekan: () =>
            ref.read(penyediaSambunganNota).buka(context, semua[i].id),
      ),
    );
  }
}

class _BarisNota extends StatelessWidget {
  const _BarisNota(this.n, {required this.ditekan});

  final RingkasNota n;
  final VoidCallback ditekan;

  @override
  Widget build(BuildContext context) {
    final total = n.total;
    return Baris(
      [sebutanNota(n.jenis, n.nomorUrut), ?n.pelanggan].join(', '),
      keterangan: [
        if (n.barang case final nama?)
          n.banyakBarang == 1
              ? nama
              : '$nama dan ${n.banyakBarang - 1} barang lain',
        [tulisWaktu(n.waktu), ?n.caraBayar, n.kasir].join(', '),
      ].join('\n'),
      akhir: total == null && n.status == StatusNota.selesai
          ? null
          : ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: 4,
                children: [
                  if (total != null)
                    Text(
                      tulisRupiah(total),
                      textAlign: TextAlign.end,
                      style: Huruf.label,
                    ),
                  if (n.status != StatusNota.selesai)
                    Lencana(
                      n.status.nama,
                      bahaya: n.status == StatusNota.dibatalkan,
                    ),
                ],
              ),
            ),
      ditekan: ditekan,
    );
  }
}

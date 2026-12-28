import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/baris_nota.dart';
import '../../aplikasi/penyedia_laporan.dart';
import '../../aplikasi/penyedia_nota.dart';
import '../../aplikasi/sambungan_nota.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/daftar_nota.dart';
import '../../tampilan/tampilan.dart';
import 'layar_laporan_transaksi.dart';
import 'tombol_saring.dart';
import 'umum.dart';

const _notaTerakhir = 5;

/// Laporan Penjualan: angka, grafik, dan nota di satu rentang waktu.
class LayarLaporanPenjualan extends ConsumerStatefulWidget {
  const LayarLaporanPenjualan({super.key, required this.petugas});

  final Staf petugas;

  @override
  ConsumerState<LayarLaporanPenjualan> createState() =>
      _LayarLaporanPenjualanState();
}

class _LayarLaporanPenjualanState extends ConsumerState<LayarLaporanPenjualan> {
  WaktuLaporan _waktu = const WaktuLaporan(RentangMasa.tujuhHari);
  Saringan _saringan = tanpaSaringan;

  @override
  Widget build(BuildContext context) {
    final hariIni = ref.watch(penyediaHariIni);
    final masa = _waktu.masa(hariIni);
    final pecah = pecahanUntuk(masa);
    return Halaman(
      judul: 'Laporan Penjualan',
      isi: [
        PilihMasa(
          terpilih: _waktu,
          hariIni: hariIni,
          dipilih: (w) => setState(() => _waktu = w),
        ),
        TombolSaring(
          petugasId: widget.petugas.id,
          saringan: _saringan,
          diganti: (s) => setState(() => _saringan = s),
        ),
        IsiLaporan(
          (
            stafId: widget.petugas.id,
            minta: (
              masa: masa,
              stafId: _saringan.stafId,
              cara: _saringan.cara,
              pecah: pecah,
              barang: 5,
              banding: true,
            ),
          ),
          isi: (l) => [
            KotakPenjualan(l),
            if (l.perMasa.every((m) => m.nota == 0))
              TanpaNota(
                _saringan == tanpaSaringan
                    ? 'Tidak ada penjualan di waktu ini.'
                    : 'Tidak ada penjualan yang cocok dengan saringannya.',
              )
            else ...[
              KartuGrafik(l, pecah: pecah),
              KartuUntung(l.angka),
              KartuCaraBayar(l),
              KartuTerlaris(l.barang),
              _RiwayatNota(
                petugas: widget.petugas,
                masa: masa,
                saringan: _saringan,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _RiwayatNota extends ConsumerWidget {
  const _RiwayatNota({
    required this.petugas,
    required this.masa,
    required this.saringan,
  });

  final Staf petugas;
  final Masa masa;
  final Saringan saringan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nota = ref
        .watch(
          penyediaDaftarNota((
            stafId: petugas.id,
            minta: (
              teks: '',
              stafId: saringan.stafId,
              cara: saringan.cara,
              saring: SaringNota.semua,
              mulai: masa.mulai,
              sampai: masa.sampai,
              paling: _notaTerakhir,
            ),
          )),
        )
        .value;
    if (nota == null || nota.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Kartu(
          judul: 'Nota terakhir',
          isi: [
            for (final n in nota)
              BarisNota(
                n,
                ditekan: () =>
                    ref.read(penyediaSambunganNota).buka(context, n.id),
              ),
          ],
        ),
        Tombol(
          'Lihat semua nota',
          jenis: JenisTombol.sekunder,
          ditekan: () => bukaTransaksi(context, petugas, masa, saringan),
        ),
      ],
    );
  }
}

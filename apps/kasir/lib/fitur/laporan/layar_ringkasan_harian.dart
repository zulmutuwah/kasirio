import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_laporan.dart';
import '../../aplikasi/sambungan_nota.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/pembaca_laporan.dart';
import '../../tampilan/tampilan.dart';
import 'layar_laporan_transaksi.dart';
import 'tombol_saring.dart';
import 'umum.dart';

/// Ringkasan Harian: angka satu hari dibandingkan dengan hari sebelumnya.
class LayarRingkasanHarian extends ConsumerStatefulWidget {
  const LayarRingkasanHarian({super.key, required this.petugas});

  final Staf petugas;

  @override
  ConsumerState<LayarRingkasanHarian> createState() =>
      _LayarRingkasanHarianState();
}

class _LayarRingkasanHarianState extends ConsumerState<LayarRingkasanHarian> {
  WaktuLaporan _waktu = const WaktuLaporan(RentangMasa.hariIni);

  @override
  Widget build(BuildContext context) {
    final hariIni = ref.watch(penyediaHariIni);
    final masa = _waktu.masa(hariIni);
    return Halaman(
      judul: 'Ringkasan Harian',
      isi: [
        PilihMasa(
          terpilih: _waktu,
          hariIni: hariIni,
          satuHari: true,
          dipilih: (w) => setState(() => _waktu = w),
        ),
        IsiLaporan(
          (
            stafId: widget.petugas.id,
            minta: (
              masa: masa,
              stafId: null,
              cara: null,
              pecah: PecahanMasa.jam,
              barang: 3,
              banding: true,
            ),
          ),
          isi: (l) => [
            KotakPenjualan(l),
            if (l.perCara.isEmpty && l.perMasa.every((m) => m.nota == 0))
              TanpaNota(
                masa == Masa.hari(hariIni)
                    ? 'Belum ada penjualan hari ini.'
                    : 'Tidak ada penjualan di tanggal ini.',
              )
            else ...[
              KartuUntung(l.angka),
              KartuCaraBayar(l),
              KartuTerlaris(l.barang),
              if (_palingRamai(l.perMasa) case final ramai?)
                Kartu(
                  judul: 'Paling ramai',
                  isi: [
                    BarisNilai(
                      'Pukul ${tulisJam(ramai.masa.mulai)} sampai '
                          '${tulisJam(ramai.masa.sampai)}',
                      '${ramai.transaksi} transaksi',
                    ),
                  ],
                ),
              Tombol(
                'Lihat semua nota',
                jenis: JenisTombol.sekunder,
                ditekan: () =>
                    bukaTransaksi(context, widget.petugas, masa, tanpaSaringan),
              ),
            ],
          ],
        ),
        if (masa == Masa.hari(hariIni))
          _Kasbon(petugasId: widget.petugas.id, hariIni: hariIni),
      ],
    );
  }

  /// Kalau sama ramainya, yang lebih awal.
  static AngkaMasa? _palingRamai(List<AngkaMasa> perJam) {
    AngkaMasa? ramai;
    for (final m in perJam) {
      if (m.transaksi > (ramai?.transaksi ?? 0)) ramai = m;
    }
    return ramai;
  }
}

/// Kasbon yang paling dekat jatuh temponya sekarang.
class _Kasbon extends ConsumerWidget {
  const _Kasbon({required this.petugasId, required this.hariIni});

  final String petugasId;
  final DateTime hariIni;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final semua = ref.watch(penyediaKasbonDekat(petugasId)).value;
    if (semua == null || semua.isEmpty) return const SizedBox.shrink();
    return Kartu(
      judul: 'Kasbon jatuh tempo terdekat',
      isi: [
        for (final k in semua)
          Baris(
            k.pelanggan,
            keterangan: switch (k.jatuhTempo) {
              null => 'Tanpa batas waktu',
              final t when t.isBefore(hariIni) =>
                'Lewat jatuh tempo ${tulisTanggal(t)}',
              final t => 'Jatuh tempo ${tulisTanggal(t)}',
            },
            akhir: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.32,
              ),
              child: Text(
                tulisRupiah(k.sisa),
                textAlign: TextAlign.end,
                style: Huruf.label,
              ),
            ),
            ditekan: () =>
                ref.read(penyediaSambunganNota).buka(context, k.notaId),
          ),
      ],
    );
  }
}

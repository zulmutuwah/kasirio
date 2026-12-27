import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_shift.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/simpanan_shift.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'layar_rincian_shift.dart';
import 'umum.dart';

const _sekaliMuat = 50;

/// Shift yang sudah ditutup, dari yang terakhir. Saringan dan jumlahnya ada
/// di Laporan Shift.
class LayarRiwayatShift extends ConsumerStatefulWidget {
  const LayarRiwayatShift({
    super.key,
    required this.tempat,
    required this.petugas,
  });

  final Tempat tempat;
  final Staf petugas;

  @override
  ConsumerState<LayarRiwayatShift> createState() => _LayarRiwayatShiftState();
}

class _LayarRiwayatShiftState extends ConsumerState<LayarRiwayatShift> {
  int _paling = _sekaliMuat;

  /// Tetap tampil selagi sambungannya dibaca.
  List<RingkasShift>? _terakhir;

  @override
  Widget build(BuildContext context) {
    final kunci = (stafId: widget.petugas.id, paling: _paling);
    final data = ref.watch(penyediaRiwayatShift(kunci));
    if (data.value case final isi?) _terakhir = isi;
    final semua = _terakhir;
    return HalamanDaftar(
      judul: 'Riwayat Shift',
      atas: [
        if (data.hasError)
          Pesan(
            'Riwayat belum bisa dibaca. Datanya tidak diubah.',
            tindakan: 'Coba lagi',
            ditekan: () => ref.invalidate(penyediaRiwayatShift(kunci)),
          )
        else if (semua != null && semua.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(
              'Belum ada shift yang ditutup.',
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
      baris: (context, i) {
        final r = semua![i];
        final selisih = r.shift.selisih!;
        return Baris(
          '${r.kasir}, ${r.laci}',
          keterangan: tulisRentang(r.shift.dibukaPada, r.shift.ditutupPada!),
          akhir: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.32,
            ),
            child: Text(
              tulisSelisih(selisih),
              textAlign: TextAlign.end,
              style: Huruf.label.copyWith(color: warnaSelisih(selisih)),
            ),
          ),
          ditekan: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => LayarRincianShift(
                tempat: widget.tempat,
                petugas: widget.petugas,
                shiftId: r.shift.id,
              ),
            ),
          ),
        );
      },
    );
  }
}

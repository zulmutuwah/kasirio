import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_laporan.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/pembaca_laporan.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'baris_shift.dart';

const _sekaliMuat = 50;

/// Laporan Shift: uang laci yang kurang atau lebih, menurut waktu dan staf.
class LayarLaporanShift extends ConsumerStatefulWidget {
  const LayarLaporanShift({
    super.key,
    required this.tempat,
    required this.petugas,
  });

  final Tempat tempat;
  final Staf petugas;

  @override
  ConsumerState<LayarLaporanShift> createState() => _LayarLaporanShiftState();
}

class _LayarLaporanShiftState extends ConsumerState<LayarLaporanShift> {
  WaktuLaporan _waktu = const WaktuLaporan(RentangMasa.tujuhHari);
  String? _kasirId;
  int _paling = _sekaliMuat;

  /// Tetap tampil selagi sambungannya dibaca.
  LaporanShift? _terakhir;

  void _ganti(VoidCallback ubah) => setState(() {
    ubah();
    _paling = _sekaliMuat;
    _terakhir = null;
  });

  @override
  Widget build(BuildContext context) {
    final hariIni = ref.watch(penyediaHariIni);
    final staf =
        ref.watch(penyediaPilihanSaring(widget.petugas.id)).value?.staf ??
        const <String, String>{};
    final kunci = (
      stafId: widget.petugas.id,
      masa: _waktu.masa(hariIni),
      kasirId: _kasirId,
      paling: _paling,
    );
    final data = ref.watch(penyediaLaporanShift(kunci));
    if (data.value case final isi?) _terakhir = isi;
    final l = _terakhir;
    return HalamanDaftar(
      judul: 'Laporan Shift',
      atas: [
        PilihMasa(
          terpilih: _waktu,
          hariIni: hariIni,
          dipilih: (w) => _ganti(() => _waktu = w),
        ),
        if (staf.length > 1)
          Pilihan<String?>(
            daftar: {null: 'Semua staf', ...staf},
            terpilih: _kasirId,
            dipilih: (s) => _ganti(() => _kasirId = s),
            sebaris: true,
          ),
        if (data.hasError)
          Pesan(
            'Laporannya belum bisa dibaca. Datanya tidak diubah.',
            tindakan: 'Coba lagi',
            ditekan: () => ref.invalidate(penyediaLaporanShift(kunci)),
          )
        else if (l != null) ...[
          KotakAngka([
            Angka(
              'Uang kurang',
              tulisRupiah(l.kurang),
              warna: l.kurang > 0 ? Warna.bahaya : null,
            ),
            Angka(
              'Uang lebih',
              tulisRupiah(l.lebih),
              warna: l.lebih > 0 ? Warna.peringatan : null,
            ),
            Angka('Shift ditutup', tulisJumlah(l.banyak * 1000)),
            Angka('Penjualan tunai', tulisRupiah(l.penjualanTunai)),
          ]),
          Text(
            'Menurut tanggal shiftnya dibuka. Shift yang masih berjalan belum '
            'dihitung.',
            style: Huruf.keterangan,
          ),
          if (l.banyak == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'Tidak ada shift yang ditutup di waktu ini.',
                style: Huruf.isi,
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ],
      banyak: l?.daftar.length ?? 0,
      sampaiBawah: () {
        if ((_terakhir?.daftar.length ?? 0) >= _paling) {
          setState(() => _paling += _sekaliMuat);
        }
      },
      baris: (context, i) => BarisShift(
        l!.daftar[i],
        tempat: widget.tempat,
        petugas: widget.petugas,
      ),
    );
  }
}

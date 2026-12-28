import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/data_kasirio.dart';
import '../data/izin.dart';
import '../data/simpanan/umum.dart';
import '../fitur/kasir/layar_kasir.dart';
import '../fitur/nota/layar_daftar_nota.dart';
import '../fitur/pengaturan/layar_akun.dart';
import '../fitur/pengaturan/layar_bantuan.dart';
import '../fitur/pengaturan/layar_profil.dart';
import '../fitur/shift/layar_shift.dart';
import 'halaman_laporan.dart';
import 'halaman_manajemen.dart';
import 'halaman_pengaturan.dart';
import 'menu_samping.dart';
import 'penyedia.dart';
import 'sambungan_nota.dart';

/// Halaman-halaman menu untuk orang yang sedang bertugas.
///
/// Dibuka di Transaksi Kasir, atau di Pengaturan untuk yang tidak berjualan.
class Rangka extends ConsumerStatefulWidget {
  const Rangka({super.key, required this.tempat, required this.petugas});

  final Tempat tempat;
  final Staf petugas;

  @override
  ConsumerState<Rangka> createState() => _RangkaState();
}

class _RangkaState extends ConsumerState<Rangka> {
  HalamanMenu get _awal => widget.petugas.peran.bolehJualan
      ? HalamanMenu.kasir
      : HalamanMenu.pengaturan;
  late HalamanMenu _halaman = _awal;

  void _ke(HalamanMenu halaman) => setState(() => _halaman = halaman);

  @override
  Widget build(BuildContext context) {
    ref.listen(penyediaKeKasir, (_, _) => _ke(HalamanMenu.kasir));
    final menu = MenuSamping(
      petugas: widget.petugas,
      toko: ref.watch(penyediaToko).value?.nama,
      aktif: _halaman,
      dipilih: _ke,
      bukaProfil: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => LayarProfil(tempat: widget.tempat),
        ),
      ),
    );
    return PopScope(
      canPop: _halaman == _awal,
      onPopInvokedWithResult: (sudah, _) {
        if (!sudah) _ke(_awal);
      },
      child: switch (_halaman) {
        HalamanMenu.kasir => LayarKasir(
          tempat: widget.tempat,
          petugas: widget.petugas,
          menu: menu,
        ),
        HalamanMenu.manajemen => HalamanManajemen(
          tempat: widget.tempat,
          petugas: widget.petugas,
          menu: menu,
        ),
        HalamanMenu.laporan => HalamanLaporan(
          tempat: widget.tempat,
          petugas: widget.petugas,
          menu: menu,
        ),
        HalamanMenu.shift => LayarShift(
          tempat: widget.tempat,
          petugas: widget.petugas,
          menu: menu,
        ),
        HalamanMenu.nota => LayarDaftarNota(
          petugas: widget.petugas,
          menu: menu,
        ),
        HalamanMenu.pengaturan => HalamanPengaturan(
          tempat: widget.tempat,
          petugas: widget.petugas,
          menu: menu,
        ),
        HalamanMenu.bantuan => LayarBantuan(menu: menu),
        HalamanMenu.akun => LayarAkun(menu: menu),
      },
    );
  }
}

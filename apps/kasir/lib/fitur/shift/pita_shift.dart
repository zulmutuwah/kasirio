import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_shift.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'isian_buka_shift.dart';

/// Staf yang menutup pengingatnya. Tampil lagi setelah aplikasi dibuka ulang.
final _penyediaDitutup = NotifierProvider<_Ditutup, Set<String>>(_Ditutup.new);

class _Ditutup extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void tutup(String stafId) => state = {...state, stafId};
}

/// Pengingat belum buka shift di atas daftar barang. Hanya mengingatkan:
/// kalau datanya gagal dibaca, pitanya tidak tampil dan jualan tetap jalan.
class PitaShift extends ConsumerWidget {
  const PitaShift({
    super.key,
    required this.tempat,
    required this.petugas,
    this.lain,
  });

  final Tempat tempat;
  final Staf petugas;

  /// Pengingat lain yang tampil kalau yang ini tidak perlu.
  final Widget? lain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perlu = ref.watch(penyediaPerluBukaShift(petugas.id)).value ?? false;
    if (!perlu || ref.watch(_penyediaDitutup).contains(petugas.id)) {
      return lain ?? const SizedBox();
    }
    return Semantics(
      container: true,
      child: ColoredBox(
        color: Warna.peringatanLatar,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                child: Text(
                  'Shift belum dibuka.',
                  style: Huruf.label.copyWith(color: Warna.peringatanTeks),
                ),
              ),
              Tombol(
                'Buka shift',
                jenis: JenisTombol.garis,
                penuh: false,
                ditekan: () =>
                    bukaDialogShift(context, tempat: tempat, petugas: petugas),
              ),
              IconButton(
                onPressed: () =>
                    ref.read(_penyediaDitutup.notifier).tutup(petugas.id),
                tooltip: 'Tutup pengingat',
                icon: const Icon(
                  Icons.close,
                  size: 20,
                  color: Warna.peringatanTeks,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../../aplikasi/penyedia_kasir.dart';
import '../../../data/hitungan_keranjang.dart';
import '../../../tampilan/tampilan.dart';
import '../kendali_keranjang.dart';

/// Pengingat selama keranjangnya melanjutkan retur: berapa yang ditambah
/// pembeli, atau dikembalikan kepadanya.
class PitaTukar extends ConsumerWidget {
  const PitaTukar({super.key, this.jarak = EdgeInsets.zero});

  final EdgeInsets jarak;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isi = ref.watch(penyediaKeranjang).value?.isi;
    final tukar = isi?.tukar;
    if (isi == null || tukar == null) return const SizedBox.shrink();
    final kelipatan = ref.watch(penyediaPilihanKasir).value?.pembulatan ?? 0;
    final total = isi.total(kelipatan: kelipatan).total;
    final beda = total - tukar.uangKembali;
    final uang = tulisRupiah(tukar.uangKembali);
    return Padding(
      padding: jarak,
      child: Pesan(
        isi.kosong
            ? 'Tukar barang. Uang retur $uang. Pilih barang penggantinya.'
            : 'Tukar barang. Uang retur $uang, '
                  '${switch (beda) {
                    0 => 'pas dengan barang barunya',
                    > 0 => 'jadi pembeli menambah ${tulisRupiah(beda)}',
                    _ => 'jadi kembalikan ${tulisRupiah(-beda)} ke pembeli',
                  }}. Nota barunya tetap dicatat ${tulisRupiah(total)}.',
        jenis: JenisPesan.berhasil,
        tindakan: 'Tidak jadi tukar',
        ditekan: () => ref.read(penyediaKeranjang.notifier).lepasTukar(),
      ),
    );
  }
}

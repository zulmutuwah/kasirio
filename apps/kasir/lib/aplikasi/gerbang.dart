import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../data/data_kasirio.dart';
import '../data/simpanan/umum.dart';
import '../fitur/awal/alur_pin.dart';
import '../fitur/awal/layar_toko_baru.dart';
import '../fitur/staf/layar_ganti_kasir.dart';
import '../tampilan/tampilan.dart';
import 'penyedia.dart';
import 'rangka.dart';

/// Menentukan layar pertama: toko baru, ganti kasir, atau halaman utama.
class Gerbang extends ConsumerStatefulWidget {
  const Gerbang({super.key});

  @override
  ConsumerState<Gerbang> createState() => _GerbangState();
}

class _GerbangState extends ConsumerState<Gerbang> {
  bool _tawarkanPin = false;

  @override
  Widget build(BuildContext context) {
    return ref
        .watch(penyediaTempat)
        .when(
          loading: () => const _Memuat(),
          error: (salah, _) =>
              _GagalDibuka(salah, cobaLagi: () => ref.invalidate(penyediaData)),
          data: (tempat) {
            if (tempat == null) {
              return LayarTokoBaru(
                dibuat: () {
                  _tawarkanPin = true;
                  ref.invalidate(penyediaTempat);
                },
              );
            }
            if (_tawarkanPin) {
              return AlurPin(
                tempat: tempat,
                tujuan: const PinTokoBaru(),
                selesai: (_) => setState(() => _tawarkanPin = false),
              );
            }
            return _Petugas(tempat);
          },
        );
  }
}

/// Halaman utama untuk yang sedang bertugas, atau layar ganti kasir.
class _Petugas extends ConsumerWidget {
  const _Petugas(this.tempat);

  final Tempat tempat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Halaman orang sebelumnya ditutup semua, termasuk dialognya.
    ref.listen(penyediaPetugas, (lama, baru) {
      if (lama?.value?.id != baru.value?.id) {
        Navigator.of(context).popUntil((r) => r.isFirst);
      }
    });
    return ref
        .watch(penyediaPetugas)
        .when(
          loading: () => const _Memuat(),
          error: (salah, _) =>
              _GagalDibuka(salah, cobaLagi: () => ref.invalidate(penyediaData)),
          data: (staf) => staf == null
              ? LayarGantiKasir(tempat: tempat)
              : Rangka(key: ValueKey(staf.id), tempat: tempat, petugas: staf),
        );
  }
}

class _Memuat extends StatelessWidget {
  const _Memuat();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Semantics(
        label: 'Membuka Kasirio',
        child: SvgPicture.asset(
          'assets/logo/ikon-aplikasi.svg',
          width: 64,
          height: 64,
        ),
      ),
    ),
  );
}

class _GagalDibuka extends StatelessWidget {
  const _GagalDibuka(this.salah, {required this.cobaLagi});

  final Object salah;
  final VoidCallback cobaLagi;

  @override
  Widget build(BuildContext context) => salah is DataLebihBaru
      ? const LayarSatuTugas(
          judul: 'Aplikasinya terlalu lama',
          penjelasan:
              'Data toko di perangkat ini dibuat dengan Kasirio yang lebih '
              'baru. Datanya aman. Pasang Kasirio versi terbaru untuk '
              'membukanya.',
          isi: [],
        )
      : LayarSatuTugas(
          judul: 'Data toko belum bisa dibuka',
          penjelasan:
              'Datanya tidak diubah. Coba lagi, atau tutup lalu buka lagi '
              'Kasirio. Jangan menghapus aplikasinya, karena data toko ikut '
              'terhapus.',
          isi: [Tombol('Coba lagi', ditekan: cobaLagi)],
        );
}

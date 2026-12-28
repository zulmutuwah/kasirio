import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../data/cadangan/ruang_nota.dart';
import '../data/data_kasirio.dart';
import '../data/simpanan/umum.dart';
import '../fitur/awal/alur_pin.dart';
import '../fitur/awal/layar_pembuka.dart';
import '../fitur/awal/layar_pulih.dart';
import '../fitur/awal/layar_toko_baru.dart';
import '../fitur/staf/layar_ganti_kasir.dart';
import '../tampilan/tampilan.dart';
import 'penyedia.dart';
import 'rangka.dart';

enum _Awal { pembuka, tokoBaru, pulih }

/// Menentukan layar pertama: pembuka, ganti kasir, atau halaman utama.
class Gerbang extends ConsumerStatefulWidget {
  const Gerbang({super.key});

  @override
  ConsumerState<Gerbang> createState() => _GerbangState();
}

class _GerbangState extends ConsumerState<Gerbang> {
  bool _tawarkanPin = false;
  _Awal _awal = _Awal.pembuka;

  void _ke(_Awal awal) => setState(() => _awal = awal);

  /// Toko masih kosong di perangkat ini.
  Widget _belumAda() => switch (_awal) {
    _Awal.pembuka => LayarPembuka(
      tokoBaru: () => _ke(_Awal.tokoBaru),
      kembalikan: () => _ke(_Awal.pulih),
    ),
    _Awal.tokoBaru => PopScope(
      canPop: false,
      onPopInvokedWithResult: (sudah, _) {
        if (!sudah) _ke(_Awal.pembuka);
      },
      child: LayarTokoBaru(
        kembali: () => _ke(_Awal.pembuka),
        dibuat: () {
          _tawarkanPin = true;
          ref.invalidate(penyediaTempat);
        },
      ),
    ),
    _Awal.pulih => LayarPulih(
      kembali: () => _ke(_Awal.pembuka),
      selesai: (toko) {
        _ke(_Awal.pembuka);
        kabari(context, 'Data $toko sudah kembali.');
      },
    ),
  };

  @override
  Widget build(BuildContext context) {
    final tempat = ref.watch(penyediaTempat);
    // Data dibuka ulang di tengah pengembalian. Layarnya tetap di tempat
    // sampai selesai, supaya kabar gagalnya tidak hilang.
    if (_awal == _Awal.pulih) return _belumAda();
    return tempat.when(
      loading: () => const _Memuat(),
      error: (salah, _) =>
          _GagalDibuka(salah, cobaLagi: () => ref.invalidate(penyediaData)),
      data: (tempat) {
        if (tempat == null) return _belumAda();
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
  Widget build(BuildContext context) => switch (salah) {
    DataLebihBaru() => const LayarSatuTugas(
      judul: 'Aplikasinya terlalu lama',
      penjelasan:
          'Data toko di perangkat ini dibuat dengan Kasirio yang lebih '
          'baru. Datanya aman. Pasang Kasirio versi terbaru untuk '
          'membukanya.',
      isi: [],
    ),
    PenyimpananPenuh() => LayarSatuTugas(
      judul: 'Penyimpanan perangkat habis',
      penjelasan:
          'Data toko aman, tetapi perlu sedikit ruang untuk dicadangkan '
          'sebelum dipakai versi baru. Hapus beberapa foto atau video, '
          'lalu coba lagi. Jangan menghapus aplikasi Kasirio.',
      isi: [Tombol('Coba lagi', ditekan: cobaLagi)],
    ),
    _ => LayarSatuTugas(
      judul: 'Data toko belum bisa dibuka',
      penjelasan:
          'Datanya tidak diubah. Coba lagi, atau tutup lalu buka lagi '
          'Kasirio. Jangan menghapus aplikasinya, karena data toko ikut '
          'terhapus.',
      isi: [Tombol('Coba lagi', ditekan: cobaLagi)],
    ),
  };
}

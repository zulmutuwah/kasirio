import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/struk/penyedia_struk.dart';
import '../../tampilan/tampilan.dart';
import 'layar_belum_tercetak.dart';

/// Pita yang ditutup muncul lagi kalau ada struk lain yang gagal.
class _Ditutup extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void tutup(Iterable<String> notaId) => state = notaId.toSet();
}

final _penyediaDitutup = NotifierProvider<_Ditutup, Set<String>>(_Ditutup.new);

/// Pengingat di atas layar kasir kalau ada struk yang belum tercetak.
class PitaStruk extends ConsumerWidget {
  const PitaStruk({super.key, this.lain});

  /// Pengingat lain yang tampil kalau tidak ada struk yang tertunda. Hanya
  /// satu pita pada satu waktu.
  final Widget? lain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final belum = [
      for (final s in ref.watch(penyediaStrukBelum).value ?? const [])
        s.notaId as String,
    ];
    if (ref.watch(_penyediaDitutup).containsAll(belum)) {
      return lain ?? const SizedBox();
    }
    const jenis = JenisPesan.peringatan;
    return Material(
      color: jenis.latar,
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '${belum.length} struk belum tercetak',
                style: Huruf.label.copyWith(color: jenis.teks),
              ),
            ),
            Tombol(
              'Lihat',
              jenis: JenisTombol.tautan,
              penuh: false,
              ditekan: () => unawaited(bukaStrukBelum(context)),
            ),
            IconButton(
              onPressed: () => ref.read(_penyediaDitutup.notifier).tutup(belum),
              tooltip: 'Tutup pengingat struk',
              icon: Icon(Icons.close, size: 20, color: jenis.teks),
            ),
          ],
        ),
      ),
    );
  }
}

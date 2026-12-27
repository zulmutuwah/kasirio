import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_bayar.dart';
import '../../aplikasi/penyedia_shift.dart';
import '../../data/data_kasirio.dart';
import '../../data/hitungan_retur.dart';
import '../../data/tabel/pembayaran.dart';
import '../../tampilan/tampilan.dart';

/// Lewat mana uangnya kembali, dan pembagiannya. Yang mengurangi kasbon ikut
/// ditulis.
class IsianUangKembali extends ConsumerWidget {
  const IsianUangKembali({
    super.key,
    required this.rencana,
    required this.petugas,
    required this.lewat,
    required this.dipilih,
  });

  final RencanaRetur rencana;
  final Staf petugas;

  /// Kosong berarti seperti saat dibayar.
  final CaraBayar? lewat;
  final ValueChanged<CaraBayar?> dipilih;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cara = [
      for (final c in ref.watch(penyediaCaraBayar).value ?? const <CaraBayar>[])
        if (c.aktif || c.jenis == JenisBayar.tunai) c,
    ];
    // Kosong kalau hitungannya disembunyikan dari petugas ini.
    final laci = ref
        .watch(penyediaShiftBerjalan(petugas.id))
        .value
        ?.hitungan
        ?.isi;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Kartu(
          isi: [
            BarisNilai('Nilai yang kembali', tulisRupiah(rencana.nilai.total)),
            if (rencana.potongKasbon > 0)
              BarisNilai('Kasbon berkurang', tulisRupiah(rencana.potongKasbon)),
            for (final u in rencana.uang)
              BarisNilai('Kembalikan ${u.nama}', tulisRupiah(u.jumlah)),
          ],
        ),
        if (rencana.uangKembali > 0)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Text('Uang kembali lewat', style: Huruf.label),
              Pilihan<String>(
                daftar: {
                  '': 'Seperti saat dibayar',
                  for (final c in cara) c.id: c.nama,
                },
                terpilih: lewat?.id ?? '',
                dipilih: (id) =>
                    dipilih(cara.where((c) => c.id == id).firstOrNull),
              ),
            ],
          ),
        if (laci != null && rencana.tunai > laci)
          Pesan(
            'Uang di laci menurut hitungan tinggal ${tulisRupiah(laci)}. '
            'Tambah dulu lewat Kas masuk, atau kembalikan lewat cara lain.',
            jenis: JenisPesan.peringatan,
          ),
      ],
    );
  }
}

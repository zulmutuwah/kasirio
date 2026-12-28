import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../../aplikasi/sambungan_struk.dart';
import '../../../data/simpanan/pembaca_nota.dart';
import '../../../tampilan/tampilan.dart';

/// Notanya sudah tersimpan. Kembaliannya dibuat paling besar, karena itu yang
/// harus diberikan kasir.
class LayarSelesai extends ConsumerStatefulWidget {
  const LayarSelesai({super.key, required this.nota});

  final NotaLengkap nota;

  @override
  ConsumerState<LayarSelesai> createState() => _LayarSelesaiState();
}

class _LayarSelesaiState extends ConsumerState<LayarSelesai> {
  bool _sibuk = false;

  Future<void> _jalankan(
    Future<void> Function(BuildContext context, NotaLengkap nota) tindakan,
  ) async {
    if (_sibuk) return;
    setState(() => _sibuk = true);
    try {
      await tindakan(context, widget.nota);
    } on Exception {
      if (mounted) {
        kabari(context, 'Belum berhasil. Notanya sudah tersimpan, coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.nota;
    final struk = ref.watch(penyediaSambunganStruk);
    final adaKembalian = n.kembalian > 0;
    final tombolStruk = [
      if (struk.cetak case final cetak?) ('Cetak struk', cetak),
      if (struk.bagikan case final bagikan?) ('Bagikan struk', bagikan),
    ];
    return LayarSatuTugas(
      isi: [
        const Icon(Icons.check_circle, size: 56, color: Warna.berhasil),
        Semantics(
          header: true,
          child: Text(
            'Nota tersimpan',
            textAlign: TextAlign.center,
            style: Huruf.judulBilah,
          ),
        ),
        MergeSemantics(
          child: Column(
            children: [
              Text(
                adaKembalian ? 'Kembalian' : 'Total',
                style: Huruf.judulKartu,
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  tulisRupiah(adaKembalian ? n.kembalian : n.nota.total),
                  style: Huruf.angkaBesar.copyWith(fontSize: 48),
                ),
              ),
            ],
          ),
        ),
        Kartu(
          isi: [
            if (adaKembalian) BarisNilai('Total', tulisRupiah(n.nota.total)),
            for (final b in n.bayar)
              BarisNilai(b.nama, tulisRupiah(b.diterima ?? b.jumlah)),
            if (n.jatuhTempo case final tempo?)
              BarisNilai('Jatuh tempo', tulisTanggal(tempo)),
            if (n.nota.namaPelanggan case final nama?)
              BarisNilai('Pelanggan', nama),
            BarisNilai('Nomor urut', '${n.nota.nomorUrut}'),
            BarisNilai('Nomor nota', n.nota.nomor),
          ],
        ),
        Tombol('Transaksi baru', ditekan: () => Navigator.of(context).pop()),
        if (tombolStruk.isNotEmpty)
          Row(
            spacing: 10,
            children: [
              for (final (nama, tindakan) in tombolStruk)
                Expanded(
                  child: Tombol(
                    nama,
                    jenis: JenisTombol.sekunder,
                    ditekan: _sibuk ? null : () => _jalankan(tindakan),
                  ),
                ),
            ],
          ),
        if (struk.kabar case final kabar?) kabar(n),
      ],
    );
  }
}

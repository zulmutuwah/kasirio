import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_laporan.dart';
import '../../tampilan/tampilan.dart';

/// Kosong berarti semua staf atau semua cara bayar.
typedef Saringan = ({String? stafId, String? cara});

const tanpaSaringan = (stafId: null, cara: null);

/// Menyaring laporan menurut staf dan cara bayar.
class TombolSaring extends ConsumerWidget {
  const TombolSaring({
    super.key,
    required this.petugasId,
    required this.saringan,
    required this.diganti,
  });

  final String petugasId;
  final Saringan saringan;
  final ValueChanged<Saringan> diganti;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pilihan = ref.watch(penyediaPilihanSaring(petugasId)).value;
    if (pilihan == null) return const SizedBox.shrink();
    final aktif = [
      ?pilihan.staf[saringan.stafId],
      ?pilihan.cara[saringan.cara],
    ];

    Future<void> buka() async {
      final baru = await bukaDialog<Saringan>(
        context,
        judul: 'Saring laporan',
        isi: (_) =>
            _IsiSaring(staf: pilihan.staf, cara: pilihan.cara, awal: saringan),
      );
      if (baru != null) diganti(baru);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Tombol(
          aktif.isEmpty ? 'Saring' : 'Saring: ${aktif.join(', ')}',
          jenis: aktif.isEmpty ? JenisTombol.garis : JenisTombol.sekunder,
          penuh: false,
          ditekan: buka,
        ),
        if (saringan.cara != null)
          Text(
            'Nota yang dibayar dengan dua cara dihitung seluruhnya.',
            style: Huruf.keterangan,
          ),
      ],
    );
  }
}

class _IsiSaring extends StatefulWidget {
  const _IsiSaring({
    required this.staf,
    required this.cara,
    required this.awal,
  });

  final Map<String, String> staf;
  final Map<String, String> cara;
  final Saringan awal;

  @override
  State<_IsiSaring> createState() => _IsiSaringState();
}

class _IsiSaringState extends State<_IsiSaring> {
  late Saringan _isi = widget.awal;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      if (widget.staf.length > 1)
        IsianDropdown<String?>(
          label: 'Staf',
          contoh: 'Semua staf',
          daftar: {null: 'Semua staf', ...widget.staf},
          terpilih: _isi.stafId,
          dipilih: (s) => setState(() => _isi = (stafId: s, cara: _isi.cara)),
        ),
      IsianDropdown<String?>(
        label: 'Cara bayar',
        contoh: 'Semua cara bayar',
        daftar: {null: 'Semua cara bayar', ...widget.cara},
        terpilih: _isi.cara,
        dipilih: (c) => setState(() => _isi = (stafId: _isi.stafId, cara: c)),
      ),
      Tombol('Tampilkan', ditekan: () => Navigator.of(context).pop(_isi)),
      if (widget.awal != tanpaSaringan)
        Tombol(
          'Hapus saringan',
          jenis: JenisTombol.garis,
          ditekan: () => Navigator.of(context).pop(tanpaSaringan),
        ),
    ],
  );
}

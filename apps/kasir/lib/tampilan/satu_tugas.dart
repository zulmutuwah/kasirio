import 'package:material_ui/material_ui.dart';

import 'tema.dart';

/// Kerangka layar satu tugas, misalnya toko baru dan PIN: satu kolom di tengah
/// yang bisa digeser.
class LayarSatuTugas extends StatelessWidget {
  const LayarSatuTugas({
    super.key,
    this.judul,
    this.penjelasan,
    this.kembali,
    required this.isi,
  });

  final String? judul;
  final String? penjelasan;

  /// Tombol panah di kiri atas. Kosong berarti tidak ada.
  final VoidCallback? kembali;
  final List<Widget> isi;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 56,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: kembali == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: IconButton(
                          onPressed: kembali,
                          tooltip: 'Kembali',
                          icon: const Icon(Icons.arrow_back),
                        ),
                      ),
              ),
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: lebarSatuTugas),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 16,
                      children: [
                        if (judul != null)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 6,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(judul!, style: Huruf.judulHalaman),
                              ),
                              if (penjelasan != null)
                                Text(penjelasan!, style: Huruf.isi),
                            ],
                          ),
                        ...isi,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

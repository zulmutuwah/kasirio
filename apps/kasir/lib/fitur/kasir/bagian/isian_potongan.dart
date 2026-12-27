import 'package:material_ui/material_ui.dart';

import '../../../tampilan/tampilan.dart';

enum _Jenis { tanpa, persen, rupiah }

/// Diskon persen atau rupiah yang sedang diketik.
class PengendaliPotongan {
  PengendaliPotongan({int? persen, int? rupiah, this.bolehTanpa = true})
    : _jenis = persen != null
          ? _Jenis.persen
          : rupiah != null
          ? _Jenis.rupiah
          : bolehTanpa
          ? _Jenis.tanpa
          : _Jenis.persen,
      _isiPersen = TextEditingController(
        text: persen == null ? '' : isiPersen(persen),
      ),
      _isiRupiah = TextEditingController(
        text: rupiah == null ? '' : tulisAngka(rupiah),
      );

  final bool bolehTanpa;
  final TextEditingController _isiPersen;
  final TextEditingController _isiRupiah;
  _Jenis _jenis;
  String? _salah;

  /// Perseratus persen. Kosong kalau bukan diskon persen.
  int? get persen =>
      _jenis == _Jenis.persen ? bacaPersen(_isiPersen.text) : null;
  int? get rupiah =>
      _jenis == _Jenis.rupiah ? bacaRupiah(_isiRupiah.text) : null;

  /// [paling] kosong berarti rupiahnya tidak dibatasi.
  bool sah(int? paling) => switch (_jenis) {
    _Jenis.tanpa => true,
    _Jenis.persen => persen != null,
    _Jenis.rupiah => rupiah != null && (paling == null || rupiah! <= paling),
  };

  /// Menyiapkan pesan salahnya. [untuk] misalnya "harganya".
  bool periksa(int? paling, {String untuk = ''}) {
    _salah = sah(paling)
        ? null
        : switch (_jenis) {
            _Jenis.persen when _isiPersen.text.isNotEmpty =>
              'Persennya paling banyak 100.',
            _Jenis.rupiah when rupiah != null => 'Diskonnya melebihi $untuk.',
            _ => 'Isi besar diskonnya dulu.',
          };
    return _salah == null;
  }

  void buang() {
    _isiPersen.dispose();
    _isiRupiah.dispose();
  }
}

class IsianPotongan extends StatelessWidget {
  const IsianPotongan(
    this.isi, {
    super.key,
    this.label = 'Diskon',
    required this.berubah,
  });

  final PengendaliPotongan isi;
  final String label;
  final VoidCallback berubah;

  @override
  Widget build(BuildContext context) {
    void ubah(VoidCallback tindakan) {
      tindakan();
      isi._salah = null;
      berubah();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(label, style: Huruf.label),
        Pilihan(
          daftar: {
            if (isi.bolehTanpa) _Jenis.tanpa: 'Tanpa diskon',
            _Jenis.persen: 'Persen',
            _Jenis.rupiah: 'Rupiah',
          },
          terpilih: isi._jenis,
          dipilih: (j) => ubah(() => isi._jenis = j),
        ),
        if (isi._jenis == _Jenis.persen)
          Isian(
            key: const ValueKey('persen'),
            label: 'Besar diskon (%)',
            pengendali: isi._isiPersen,
            contoh: 'Contoh: 10',
            papanKetik: const TextInputType.numberWithOptions(decimal: true),
            penyaring: [PenyaringPecahan.persen],
            salah: isi._salah,
            berubah: (_) => ubah(() {}),
          ),
        if (isi._jenis == _Jenis.rupiah)
          Isian(
            key: const ValueKey('rupiah'),
            label: 'Besar diskon (Rp)',
            pengendali: isi._isiRupiah,
            contoh: 'Contoh: 5.000',
            papanKetik: TextInputType.number,
            penyaring: const [PenyaringRupiah()],
            salah: isi._salah,
            berubah: (_) => ubah(() {}),
          ),
      ],
    );
  }
}

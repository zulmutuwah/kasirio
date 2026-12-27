import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../../tampilan/tampilan.dart';
import '../kendali_keranjang.dart';

/// Isi dialog "Ketik harga saja".
class IsianKetikHarga extends ConsumerStatefulWidget {
  const IsianKetikHarga({super.key});

  @override
  ConsumerState<IsianKetikHarga> createState() => _IsianKetikHargaState();
}

class _IsianKetikHargaState extends ConsumerState<IsianKetikHarga> {
  final _harga = TextEditingController();
  final _nama = TextEditingController();
  final _jumlah = TextEditingController(text: '1');
  String? _salahHarga;
  String? _salahJumlah;

  @override
  void dispose() {
    _harga.dispose();
    _nama.dispose();
    _jumlah.dispose();
    super.dispose();
  }

  void _tambahkan() {
    final harga = bacaRupiah(_harga.text) ?? 0;
    final jumlah = bacaJumlah(_jumlah.text)?.perseribu ?? 0;
    setState(() {
      _salahHarga = harga == 0 ? 'Isi harganya dulu.' : null;
      _salahJumlah = jumlah == 0 ? 'Isi jumlahnya dulu.' : null;
    });
    if (harga == 0 || jumlah == 0) return;
    ref
        .read(penyediaKeranjang.notifier)
        .tambahKetikHarga(harga: harga, nama: _nama.text, jumlah: jumlah);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Isian(
        label: 'Harga',
        pengendali: _harga,
        contoh: 'Contoh: 15.000',
        papanKetik: TextInputType.number,
        penyaring: const [PenyaringRupiah()],
        salah: _salahHarga,
        langsungIsi: true,
        berubah: (_) => setState(() => _salahHarga = null),
        selesai: (_) => _tambahkan(),
      ),
      Isian(
        label: 'Nama (boleh kosong)',
        pengendali: _nama,
        contoh: 'Barang lain',
        keterangan: 'Stoknya tidak dihitung, dan untungnya tidak diketahui.',
        selesai: (_) => _tambahkan(),
      ),
      Isian(
        label: 'Jumlah',
        pengendali: _jumlah,
        papanKetik: const TextInputType.numberWithOptions(decimal: true),
        penyaring: [PenyaringPecahan.jumlah],
        salah: _salahJumlah,
        berubah: (_) => setState(() => _salahJumlah = null),
        selesai: (_) => _tambahkan(),
      ),
      Tombol('Tambahkan', ditekan: _tambahkan),
    ],
  );
}

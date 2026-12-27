import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_shift.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/simpanan_shift.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'umum.dart';

Future<void> bukaDialogShift(
  BuildContext context, {
  required Tempat tempat,
  required Staf petugas,
}) => bukaDialog<void>(
  context,
  judul: 'Buka shift',
  isi: (dialog) => IsianBukaShift(
    tempat: tempat,
    petugas: petugas,
    terbuka: () => Navigator.of(dialog).pop(),
  ),
);

/// Pilih laci dan isi uang awalnya. Dipakai di halaman Shift Kasir dan di
/// dialog dari layar kasir.
class IsianBukaShift extends ConsumerStatefulWidget {
  const IsianBukaShift({
    super.key,
    required this.tempat,
    required this.petugas,
    this.terbuka,
  });

  final Tempat tempat;
  final Staf petugas;

  /// Dipanggil setelah shiftnya tersimpan.
  final VoidCallback? terbuka;

  @override
  ConsumerState<IsianBukaShift> createState() => _IsianBukaShiftState();
}

class _IsianBukaShiftState extends ConsumerState<IsianBukaShift> {
  final _uang = TextEditingController();
  String? _dipilih;

  /// Laci yang uang awalnya sudah terisi. Isian yang sudah diketik tidak
  /// ditimpa.
  String? _terisi;
  bool _diketik = false;
  bool _menyimpan = false;
  String? _salah;
  String? _gagal;

  @override
  void dispose() {
    _uang.dispose();
    super.dispose();
  }

  Future<void> _buka(KeadaanLaci laci) async {
    if (_menyimpan) return;
    final uang = bacaRupiah(_uang.text);
    if (uang == null) {
      setState(() => _salah = 'Isi uang awalnya. Kalau kosong, isi 0.');
      return;
    }
    setState(() {
      _menyimpan = true;
      _gagal = null;
    });
    try {
      await ref
          .read(penyediaSimpananShift)
          .buka(
            widget.tempat,
            Pelaku(widget.petugas.id),
            laciId: laci.laci.id,
            uangAwal: uang,
          );
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _gagal = pesanGagal(e);
      });
      return;
    }
    if (!mounted) return;
    kabari(context, 'Shift dibuka.');
    widget.terbuka?.call();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(penyediaLaci);
    final semua = data.value;
    if (semua == null) {
      return data.hasError
          ? Pesan(
              'Laci belum bisa dibaca. Jualan tetap bisa.',
              tindakan: 'Coba lagi',
              ditekan: () => ref.invalidate(penyediaLaci),
            )
          : const SizedBox(height: 160);
    }
    final kosong = [
      for (final l in semua)
        if (!l.dipakai) l,
    ];
    if (kosong.isEmpty) {
      return Pesan(
        '${semua.map((l) => '${l.laci.nama} sedang dipakai ${l.pemakai}').join('. ')}. '
        'Tutup shift itu dulu, atau tambah laci di Pengaturan Shift. Jualan '
        'tetap bisa.',
        jenis: JenisPesan.peringatan,
      );
    }
    final laci =
        kosong.where((l) => l.laci.id == _dipilih).firstOrNull ?? kosong.first;
    if (_terisi != laci.laci.id) {
      final pertama = _terisi == null;
      _terisi = laci.laci.id;
      void isi() {
        if (mounted && !_diketik) {
          _uang.text = isianRupiah(laci.ditinggal ?? 0);
        }
      }

      // Isian yang sudah tampil tidak boleh diganti di tengah menyusun layar.
      pertama
          ? isi()
          : WidgetsBinding.instance.addPostFrameCallback((_) => isi());
    }
    final ditinggal = laci.ditinggal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        if (semua.length > 4)
          IsianDropdown<String>(
            label: 'Laci',
            contoh: 'Pilih laci',
            daftar: {for (final l in kosong) l.laci.id: l.laci.nama},
            terpilih: laci.laci.id,
            dipilih: (id) => setState(() => _dipilih = id),
          )
        else if (semua.length > 1)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              Text('Laci', style: Huruf.label),
              Pilihan(
                daftar: {for (final l in kosong) l.laci.id: l.laci.nama},
                terpilih: laci.laci.id,
                dipilih: (id) => setState(() => _dipilih = id),
              ),
            ],
          ),
        IsianRupiah(
          label: 'Uang awal di laci',
          pengendali: _uang,
          keterangan: ditinggal == null
              ? 'Hitung uang di laci sebelum mulai jualan.'
              : 'Shift terakhir meninggalkan ${tulisRupiah(ditinggal)}. Hitung '
                    'dulu, lalu betulkan kalau berbeda.',
          salah: _salah,
          berubah: (_) => setState(() {
            _diketik = true;
            _salah = _gagal = null;
          }),
        ),
        if (_gagal != null) Pesan(_gagal!),
        Tombol(
          _menyimpan ? 'Menyimpan...' : 'Buka shift',
          ditekan: _menyimpan ? null : () => _buka(laci),
        ),
      ],
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_shift.dart';
import '../../data/setelan_shift.dart';
import '../../data/simpanan/simpanan_pengaturan.dart';
import '../../data/simpanan/simpanan_shift.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'umum.dart';

/// Pengaturan Shift: hitungan tersembunyi, pengingat, dan laci.
class LayarAturShift extends ConsumerWidget {
  const LayarAturShift({super.key, required this.tempat, required this.pelaku});

  final Tempat tempat;
  final Pelaku pelaku;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sembunyi = ref.watch(penyediaSembunyikanHitungan);
    final ingat = ref.watch(penyediaIngatkanShift);
    final laci = ref.watch(penyediaLaci);

    Future<void> atur(Setelan<bool> setelan, bool nilai) async {
      try {
        await ref
            .read(penyediaSimpananShift)
            .atur(tempat, pelaku, setelan, nilai);
      } on Exception catch (e) {
        if (context.mounted) kabari(context, pesanGagal(e));
      }
    }

    void isian([KeadaanLaci? l]) => bukaDialog<void>(
      context,
      judul: l == null ? 'Tambah laci' : l.laci.nama,
      isi: (_) => _IsianLaci(
        tempat: tempat,
        pelaku: pelaku,
        laci: l,
        bolehHapus: l != null && !l.dipakai && (laci.value?.length ?? 0) > 1,
      ),
    );

    return Halaman(
      judul: 'Pengaturan Shift',
      isi: [
        if (sembunyi.hasError || ingat.hasError || laci.hasError)
          Pesan(
            'Pengaturan belum bisa dibaca. Datanya tidak diubah.',
            tindakan: 'Coba lagi',
            ditekan: () {
              ref.invalidate(penyediaSembunyikanHitungan);
              ref.invalidate(penyediaIngatkanShift);
              ref.invalidate(penyediaLaci);
            },
          ),
        if ((sembunyi.value, ingat.value) case (
          final sembunyikan?,
          final ingatkan?,
        ))
          Kartu(
            isi: [
              BarisSaklar(
                'Sembunyikan hitungan dari kasir',
                keterangan:
                    'Kasir menghitung uang laci tanpa melihat angka aplikasi, '
                    'sampai shiftnya ditutup. Pemilik dan pengelola tetap '
                    'melihatnya.',
                nyala: sembunyikan,
                diubah: (v) => atur(SetelanShift.sembunyikan, v),
              ),
              BarisSaklar(
                'Ingatkan buka shift',
                keterangan: 'Tampil di halaman kasir. Jualan tetap bisa.',
                nyala: ingatkan,
                diubah: (v) => atur(SetelanShift.ingatkan, v),
              ),
            ],
          ),
        if (laci.value case final semua?) ...[
          Kartu(
            judul: 'Laci kasir',
            isi: [
              for (final l in semua)
                Baris(
                  l.laci.nama,
                  keterangan: l.pemakai == null
                      ? 'Tidak dipakai'
                      : 'Sedang dipakai ${l.pemakai}',
                  ditekan: () => isian(l),
                ),
            ],
          ),
          Tombol('Tambah laci', jenis: JenisTombol.sekunder, ditekan: isian),
        ],
      ],
    );
  }
}

class _IsianLaci extends ConsumerStatefulWidget {
  const _IsianLaci({
    required this.tempat,
    required this.pelaku,
    required this.laci,
    required this.bolehHapus,
  });

  final Tempat tempat;
  final Pelaku pelaku;
  final KeadaanLaci? laci;
  final bool bolehHapus;

  @override
  ConsumerState<_IsianLaci> createState() => _IsianLaciState();
}

class _IsianLaciState extends ConsumerState<_IsianLaci> {
  late final _nama = TextEditingController(text: widget.laci?.laci.nama);
  bool _menyimpan = false;
  bool _tanyaHapus = false;
  String? _salah;

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  Future<void> _jalankan(
    Future<void> Function(SimpananShift s) tindakan,
    String kabar,
  ) async {
    if (_menyimpan) return;
    setState(() {
      _menyimpan = true;
      _salah = null;
    });
    try {
      await tindakan(ref.read(penyediaSimpananShift));
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _tanyaHapus = false;
        _salah = pesanGagal(e);
      });
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    kabari(context, kabar);
  }

  @override
  Widget build(BuildContext context) {
    final laci = widget.laci;
    if (_tanyaHapus) {
      final ditinggal = laci!.ditinggal ?? 0;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text(
            [
              if (ditinggal > 0)
                'Shift terakhir meninggalkan ${tulisRupiah(ditinggal)} di laci '
                    'ini. Ambil dulu uangnya.',
              'Riwayat shiftnya tetap ada.',
            ].join(' '),
            style: Huruf.isi,
          ),
          Tombol(
            'Ya, hapus laci',
            jenis: JenisTombol.bahaya,
            ditekan: _menyimpan
                ? null
                : () => _jalankan(
                    (s) =>
                        s.hapusLaci(widget.tempat, widget.pelaku, laci.laci.id),
                    '${laci.laci.nama} dihapus.',
                  ),
          ),
          Tombol(
            'Batal',
            jenis: JenisTombol.garis,
            ditekan: () => setState(() => _tanyaHapus = false),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Isian(
          label: 'Nama laci',
          contoh: 'Laci 2',
          pengendali: _nama,
          besarkanKata: true,
          salah: _salah,
          berubah: (_) => setState(() => _salah = null),
        ),
        Tombol(
          _menyimpan ? 'Menyimpan...' : 'Simpan',
          ditekan: _menyimpan
              ? null
              : () => _jalankan(
                  (s) => s.simpanLaci(
                    widget.tempat,
                    widget.pelaku,
                    id: laci?.laci.id,
                    nama: _nama.text,
                  ),
                  laci == null ? 'Laci ditambahkan.' : 'Laci disimpan.',
                ),
        ),
        if (widget.bolehHapus)
          Tombol(
            'Hapus laci',
            jenis: JenisTombol.bahaya,
            ditekan: _menyimpan
                ? null
                : () => setState(() => _tanyaHapus = true),
          ),
      ],
    );
  }
}

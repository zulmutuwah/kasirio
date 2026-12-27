import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_shift.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/simpanan_shift.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'layar_rincian_shift.dart';
import 'umum.dart';

/// Lembar dan keping yang beredar, dari yang terbesar.
const _pecahan = [100000, 50000, 20000, 10000, 5000, 2000, 1000, 500, 200, 100];

/// Menghitung uang laci, lalu menutup shiftnya. Rincian lembarnya hanya untuk
/// membantu menghitung dan tidak disimpan.
class LayarTutupShift extends ConsumerStatefulWidget {
  const LayarTutupShift({
    super.key,
    required this.tempat,
    required this.petugas,
    required this.shiftId,
  });

  final Tempat tempat;
  final Staf petugas;
  final String shiftId;

  @override
  ConsumerState<LayarTutupShift> createState() => _LayarTutupShiftState();
}

class _LayarTutupShiftState extends ConsumerState<LayarTutupShift> {
  final _jumlah = TextEditingController();
  final _ditinggal = TextEditingController();
  final _catatan = TextEditingController();
  final _lembar = {for (final p in _pecahan) p: TextEditingController()};
  bool _hitungLembar = false;
  bool _berubah = false;
  bool _menyimpan = false;
  String? _salahJumlah;
  String? _salahDitinggal;
  String? _gagal;

  @override
  void dispose() {
    for (final p in [_jumlah, _ditinggal, _catatan, ..._lembar.values]) {
      p.dispose();
    }
    super.dispose();
  }

  void _diubah([VoidCallback? ubah]) => setState(() {
    ubah?.call();
    _berubah = true;
    _salahJumlah = _salahDitinggal = _gagal = null;
  });

  /// Kosong kalau belum ada yang diisi. Laci yang benar-benar kosong diisi 0.
  int? get _terhitung {
    if (!_hitungLembar) return bacaRupiah(_jumlah.text);
    final isi = {
      for (final MapEntry(key: pecahan, value: p) in _lembar.entries)
        pecahan: ?int.tryParse(p.text),
    };
    return isi.isEmpty ? null : hitungLembar(isi);
  }

  void _gantiCara(bool lembar) => _diubah(() {
    // Hasil hitungannya dibawa, supaya tidak perlu diketik lagi.
    if (!lembar && _terhitung != null) _jumlah.text = isianRupiah(_terhitung);
    _hitungLembar = lembar;
  });

  Future<void> _tutup(RincianShift r) async {
    if (_menyimpan) return;
    final terhitung = _terhitung;
    final ditinggal = bacaRupiah(_ditinggal.text) ?? terhitung;
    setState(() {
      _gagal = null;
      _salahJumlah = terhitung == null
          ? 'Isi uang yang ada di laci. Kalau kosong, isi 0.'
          : null;
      _salahDitinggal = terhitung != null && ditinggal! > terhitung
          ? 'Melebihi uang di laci. Paling banyak ${tulisRupiah(terhitung)}.'
          : null;
    });
    if (_salahJumlah != null || _salahDitinggal != null) return;
    final yakin = await bukaDialog<bool>(
      context,
      judul: 'Tutup shift ini?',
      isi: (dialog) => _Pastikan(terhitung: terhitung!, ditinggal: ditinggal!),
    );
    if (yakin != true || !mounted || _menyimpan) return;

    setState(() => _menyimpan = true);
    final Shift shift;
    try {
      shift = await ref
          .read(penyediaSimpananShift)
          .tutup(
            widget.tempat,
            Pelaku(widget.petugas.id),
            widget.shiftId,
            terhitung: terhitung!,
            ditinggal: ditinggal,
            catatan: _catatan.text,
            dilihat: r.hitungan?.isi,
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
    final selisih = shift.selisih!;
    kabari(
      context,
      selisih == 0
          ? 'Shift ditutup, uang cocok.'
          : 'Shift ditutup, uang ${selisih < 0 ? 'kurang' : 'lebih'} '
                '${tulisRupiah(selisih.abs())}.',
    );
    unawaited(
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => LayarRincianShift(
            tempat: widget.tempat,
            petugas: widget.petugas,
            shiftId: shift.id,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kunci = (stafId: widget.petugas.id, shiftId: widget.shiftId);
    final data = ref.watch(penyediaRincianShift(kunci));
    final r = data.value;
    final bisa = r != null && r.bolehTutup;
    return JagaPerubahan(
      berubah: _berubah && bisa,
      menyimpan: _menyimpan,
      child: Halaman(
        judul: 'Tutup Shift',
        isi: [
          if (bisa || _menyimpan && r != null)
            ..._isian(r)
          else if (data.hasError)
            Pesan(
              'Shift belum bisa dibaca. Datanya tidak diubah.',
              tindakan: 'Coba lagi',
              ditekan: () => ref.invalidate(penyediaRincianShift(kunci)),
            )
          else if (data.hasValue)
            const Pesan('Shift ini sudah ditutup, atau bukan shift Anda.'),
        ],
        bawah: bisa || _menyimpan && r != null
            ? Tombol(
                _menyimpan ? 'Menyimpan...' : 'Tutup shift',
                ditekan: _menyimpan ? null : () => _tutup(r),
              )
            : null,
      ),
    );
  }

  List<Widget> _isian(RincianShift r) {
    final terhitung = _terhitung;
    final ditinggal = bacaRupiah(_ditinggal.text);
    final hitungan = r.hitungan;
    final pas =
        terhitung != null && (ditinggal == null || ditinggal <= terhitung);
    final diambil = pas ? terhitung - (ditinggal ?? terhitung) : null;
    final selisih = terhitung == null || hitungan == null
        ? null
        : hitungTutupShift(
            gerakan: hitungan.gerakan,
            terhitung: terhitung,
            ditinggal: 0,
          ).selisih;
    return [
      Text('${r.kasir}, ${r.laci}', style: Huruf.judulKartu),
      KotakAngka([
        Angka(
          'Uang di laci',
          terhitung == null ? 'Belum diisi' : tulisRupiah(terhitung),
        ),
        Angka(
          'Seharusnya',
          hitungan == null ? 'Tersembunyi' : tulisRupiah(hitungan.isi),
          keterangan: hitungan == null
              ? 'Terlihat setelah ditutup'
              : 'Dihitung aplikasi',
          warna: hitungan == null ? Warna.teksKedua : null,
        ),
        if (hitungan != null)
          Angka(
            'Selisih',
            selisih == null ? 'Belum ada' : tulisSelisih(selisih),
            warna: selisih == null ? null : warnaSelisih(selisih),
          ),
      ]),
      Pilihan(
        daftar: const {false: 'Ketik jumlah', true: 'Hitung lembar'},
        terpilih: _hitungLembar,
        dipilih: (l) {
          if (l != _hitungLembar) _gantiCara(l);
        },
      ),
      if (!_hitungLembar)
        IsianRupiah(
          label: 'Uang yang ada di laci',
          pengendali: _jumlah,
          salah: _salahJumlah,
          berubah: (_) => _diubah(),
        )
      else ...[
        Kartu(
          judul: 'Jumlah lembar atau keping',
          isi: [
            for (final p in _pecahan)
              _BarisLembar(p, _lembar[p]!, berubah: _diubah),
          ],
        ),
        if (_salahJumlah != null) Pesan(_salahJumlah!),
      ],
      IsianRupiah(
        label: 'Ditinggal untuk shift berikutnya',
        pengendali: _ditinggal,
        keterangan: diambil == null || ditinggal == null
            ? 'Kosong berarti semuanya ditinggal.'
            : 'Yang diambil dari laci ${tulisRupiah(diambil)}.',
        salah: _salahDitinggal,
        berubah: (_) => _diubah(),
      ),
      Isian(
        label: 'Catatan (boleh kosong)',
        pengendali: _catatan,
        berubah: (_) => _diubah(),
      ),
      if (_gagal != null) Pesan(_gagal!),
    ];
  }
}

class _BarisLembar extends StatelessWidget {
  const _BarisLembar(this.pecahan, this.pengendali, {required this.berubah});

  final int pecahan;
  final TextEditingController pengendali;
  final VoidCallback berubah;

  @override
  Widget build(BuildContext context) {
    final banyak = int.tryParse(pengendali.text) ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tulisRupiah(pecahan), style: Huruf.baris),
                if (banyak > 0)
                  Text(
                    tulisRupiah(hitungLembar({pecahan: banyak})),
                    style: Huruf.keterangan,
                  ),
              ],
            ),
          ),
          SizedBox(
            width: 104,
            child: Semantics(
              label: 'Jumlah ${tulisRupiah(pecahan)}',
              child: TextField(
                controller: pengendali,
                onChanged: (_) => berubah(),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                textAlign: TextAlign.end,
                style: Huruf.isian,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(5),
                ],
                decoration: InputDecoration(
                  hintText: '0',
                  hintStyle: Huruf.isian.copyWith(color: Warna.teksPudar),
                  constraints: const BoxConstraints(minHeight: 48),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 13,
                  ),
                  enabledBorder: const OutlineInputBorder(
                    borderRadius: sudutTombol,
                    borderSide: BorderSide(color: Warna.garisIsian),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderRadius: sudutTombol,
                    borderSide: BorderSide(color: Warna.utama, width: 2),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Setelah ditutup, hitungannya tidak bisa diubah. Selisihnya tidak disebut di
/// sini, karena bisa sedang disembunyikan.
class _Pastikan extends StatelessWidget {
  const _Pastikan({required this.terhitung, required this.ditinggal});

  final int terhitung;
  final int ditinggal;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Text('Setelah ditutup, hitungannya tidak bisa diubah.', style: Huruf.isi),
      Kartu(
        isi: [
          BarisNilai('Uang di laci', tulisRupiah(terhitung)),
          BarisNilai('Ditinggal di laci', tulisRupiah(ditinggal)),
          BarisNilai('Diambil dari laci', tulisRupiah(terhitung - ditinggal)),
        ],
      ),
      Tombol('Ya, tutup shift', ditekan: () => Navigator.of(context).pop(true)),
      Tombol(
        'Periksa lagi',
        jenis: JenisTombol.garis,
        ditekan: () => Navigator.of(context).pop(),
      ),
    ],
  );
}

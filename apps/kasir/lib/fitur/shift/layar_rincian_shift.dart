import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia.dart';
import '../../aplikasi/penyedia_shift.dart';
import '../../aplikasi/sambungan_shift.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/simpanan_shift.dart';
import '../../data/simpanan/umum.dart';
import '../../data/tabel/shift.dart';
import '../../perangkat/bagikan.dart';
import '../../tampilan/tampilan.dart';
import 'layar_tutup_shift.dart';
import 'rekap_shift.dart';
import 'umum.dart';

/// Satu shift dengan setiap gerakan uangnya, berjalan atau sudah ditutup.
class LayarRincianShift extends ConsumerStatefulWidget {
  const LayarRincianShift({
    super.key,
    required this.tempat,
    required this.petugas,
    required this.shiftId,
  });

  final Tempat tempat;
  final Staf petugas;
  final String shiftId;

  @override
  ConsumerState<LayarRincianShift> createState() => _LayarRincianShiftState();
}

class _LayarRincianShiftState extends ConsumerState<LayarRincianShift> {
  JenisKas? _jenis;
  bool _sibuk = false;

  Future<void> _jalankan(Future<void> Function() tindakan, String gagal) async {
    if (_sibuk) return;
    setState(() => _sibuk = true);
    try {
      await tindakan();
    } on Exception {
      if (mounted) kabari(context, gagal);
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final kunci = (stafId: widget.petugas.id, shiftId: widget.shiftId);
    final data = ref.watch(penyediaRincianShift(kunci));
    final r = data.value;
    if (r == null) {
      return Halaman(
        judul: 'Rincian Shift',
        isi: [
          if (data.hasError)
            Pesan(
              'Shift belum bisa dibaca. Datanya tidak diubah.',
              tindakan: 'Coba lagi',
              ditekan: () => ref.invalidate(penyediaRincianShift(kunci)),
            )
          else if (data.hasValue)
            const Pesan(
              'Shift ini tidak bisa dibuka. Minta pemilik atau pengelola '
              'membukanya.',
            ),
        ],
      );
    }

    final ada = {for (final g in r.gerakan) g.jenis};
    final jenis = ada.contains(_jenis) ? _jenis : null;
    final tampil = [
      for (final g in r.gerakan.reversed)
        if (jenis == null || g.jenis == jenis) g,
    ];
    return HalamanDaftar(
      judul: 'Rincian Shift',
      atas: [
        ..._atas(r),
        Semantics(
          header: true,
          child: Text(
            r.hitungan == null ? 'Catatan kasir' : 'Gerakan uang',
            style: Huruf.judulKartu,
          ),
        ),
        if (ada.length > 1)
          Pilihan<JenisKas?>(
            sebaris: true,
            daftar: {
              null: 'Semua',
              for (final j in JenisKas.values)
                if (ada.contains(j)) j: j.nama,
            },
            terpilih: jenis,
            dipilih: (j) => setState(() => _jenis = j),
          ),
      ],
      banyak: tampil.length,
      baris: (_, i) => BarisGerakan(tampil[i]),
      bawah: r.bolehTutup
          ? Tombol(
              'Tutup shift',
              ditekan: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => LayarTutupShift(
                    tempat: widget.tempat,
                    petugas: widget.petugas,
                    shiftId: r.shift.id,
                  ),
                ),
              ),
            )
          : null,
    );
  }

  List<Widget> _atas(RincianShift r) {
    final s = r.shift;
    final hitungan = r.hitungan;
    return [
      KotakAngka([
        if (s.selisih case final selisih?) ...[
          Angka(
            'Selisih',
            selisih == 0 ? 'Cocok' : tulisRupiah(selisih),
            keterangan: selisih == 0
                ? 'Uang sesuai hitungan'
                : selisih < 0
                ? 'Uang kurang'
                : 'Uang lebih',
            warna: warnaSelisih(selisih),
          ),
          Angka('Seharusnya', tulisRupiah(s.seharusnya!)),
          Angka('Uang di laci', tulisRupiah(s.terhitung!)),
        ] else
          Angka(
            'Seharusnya di laci',
            hitungan == null ? 'Tersembunyi' : tulisRupiah(hitungan.isi),
            keterangan: hitungan == null
                ? 'Terlihat setelah shift ditutup'
                : 'Shift masih berjalan',
          ),
      ]),
      Kartu(
        judul: '${r.kasir}, ${r.laci}',
        isi: [
          BarisNilai('Mulai', tulisWaktu(s.dibukaPada)),
          BarisNilai(
            'Selesai',
            s.berjalan ? 'Masih berjalan' : tulisWaktu(s.ditutupPada!),
          ),
          BarisNilai('Nota', '${r.banyakNota}'),
          if (!s.berjalan) ...[
            BarisNilai('Ditinggal di laci', tulisRupiah(s.ditinggal!)),
            BarisNilai('Diambil dari laci', tulisRupiah(s.diambil!)),
          ],
          if (s.catatan case final catatan?) BarisNilai('Catatan', catatan),
        ],
      ),
      if (hitungan != null) KartuHitungan(hitungan),
      if (!s.berjalan) _tombolRekap(r),
    ];
  }

  Widget _tombolRekap(RincianShift r) {
    final cetak = ref.watch(penyediaSambunganShift).cetakRekap;
    final rekap = RekapShift(
      r,
      toko: ref.watch(penyediaToko).value?.nama ?? '',
    );
    return Row(
      spacing: 10,
      children: [
        if (cetak != null)
          Expanded(
            child: Tombol(
              'Cetak rekap',
              ditekan: _sibuk
                  ? null
                  : () => _jalankan(
                      () => cetak(context, rekap),
                      'Rekap belum tercetak. Shiftnya sudah tersimpan, coba '
                      'lagi.',
                    ),
            ),
          ),
        Expanded(
          child: Tombol(
            'Bagikan rekap',
            jenis: JenisTombol.sekunder,
            ditekan: _sibuk
                ? null
                : () => _jalankan(
                    () => bagikanTeks(rekap.pesan),
                    'Rekap belum terkirim. Shiftnya sudah tersimpan, coba '
                    'lagi.',
                  ),
          ),
        ),
      ],
    );
  }
}

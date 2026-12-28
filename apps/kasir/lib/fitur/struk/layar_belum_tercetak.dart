import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia.dart';
import '../../aplikasi/struk/pencetak.dart';
import '../../aplikasi/struk/penyedia_struk.dart';
import '../../data/simpanan/simpanan_struk.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'cetak.dart';
import 'layar_periksa_printer.dart';
import 'layar_rincian_nota.dart';

Future<void> bukaStrukBelum(BuildContext context) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => const LayarBelumTercetak()));

/// Struk Belum Tercetak. Tidak ada yang dicetak sendiri: kasir memilihnya.
class LayarBelumTercetak extends ConsumerStatefulWidget {
  const LayarBelumTercetak({super.key});

  @override
  ConsumerState<LayarBelumTercetak> createState() => _LayarBelumTercetakState();
}

class _LayarBelumTercetakState extends ConsumerState<LayarBelumTercetak> {
  /// Yang gagal terakhir kali dari halaman ini.
  PekerjaanCetak? _gagal;
  bool _semua = false;

  Future<void> _cetak(List<StrukBelum> daftar) async {
    final petugas = ref.read(penyediaPetugas).value;
    if (petugas == null) return;
    final tempat = ref.read(penyediaTempat).requireValue!;
    // Dibaca langsung, karena yang dipantau bisa belum terisi saat aplikasi
    // baru dibuka.
    final printer = (await ref.read(penyediaSimpananPrinter).semua(tempat))
        .firstOrNull;
    if (!mounted) return;
    if (printer == null) return mulaiCetak(context, daftar.first.notaId);
    setState(() {
      _gagal = null;
      _semua = daftar.length > 1;
    });
    final pencetak = ref.read(penyediaPencetak.notifier);
    var terkirim = 0;
    PekerjaanCetak? gagal;
    for (final s in daftar) {
      final hasil = await pencetak.cetakNota(
        tempat,
        Pelaku(petugas.id),
        s.notaId,
        printer,
      );
      if (hasil.tahap == TahapCetak.gagal) {
        // Sisanya akan gagal juga, jadi berhenti di sini.
        gagal = hasil;
        break;
      }
      terkirim++;
      if (!mounted) return;
    }
    if (!mounted) return;
    setState(() {
      _gagal = gagal;
      _semua = false;
    });
    if (terkirim > 0) {
      kabari(
        context,
        '${terkirim == 1 ? 'Struk' : '$terkirim struk'} dikirim ke '
        '${printer.nama}.',
      );
    }
  }

  Future<void> _kosongkan(List<StrukBelum> daftar) async {
    final petugas = ref.read(penyediaPetugas).value;
    if (petugas == null) return;
    final simpanan = ref.read(penyediaSimpananStruk);
    final tempat = ref.read(penyediaTempat).requireValue!;
    final id = [for (final s in daftar) s.notaId];
    try {
      await simpanan.lewati(tempat, Pelaku(petugas.id), id);
    } on Exception catch (e) {
      if (mounted) {
        kabari(
          context,
          e is TidakBisaDisimpan ? e.pesan : 'Belum berhasil. Coba lagi.',
        );
      }
      return;
    }
    if (!mounted) return;
    setState(() => _gagal = null);
    kabari(
      context,
      'Daftar dikosongkan. Notanya tetap ada.',
      urungkan: () => unawaited(
        simpanan
            .kembalikan(tempat, Pelaku(petugas.id), id)
            .catchError((Object _) {}),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftar = ref.watch(penyediaStrukBelum);
    final kerja = ref.watch(penyediaPencetak);
    final isi = daftar.value;
    if (isi == null) {
      return Halaman(
        judul: 'Struk Belum Tercetak',
        isi: [
          if (daftar.hasError)
            const Pesan(
              'Daftarnya belum bisa dibaca. Kembali, lalu buka lagi.',
            ),
        ],
      );
    }
    bool berjalan(StrukBelum s) => kerja[s.notaId]?.tahap == TahapCetak.jalan;
    final sibuk = _semua || isi.any(berjalan);

    return HalamanDaftar(
      judul: 'Struk Belum Tercetak',
      atas: [
        if (isi.isEmpty) ...[
          Text(
            'Tidak ada struk yang tertunda',
            style: Huruf.judulBilah,
            textAlign: TextAlign.center,
          ),
          Text(
            'Struk yang gagal dicetak muncul di sini. Notanya selalu tersimpan.',
            style: Huruf.isi,
            textAlign: TextAlign.center,
          ),
        ] else
          Text(
            'Semua notanya sudah tersimpan. Cetak kalau pembeli masih '
            'membutuhkan struknya.',
            style: Huruf.isi,
          ),
        if (_gagal case final g?)
          Pesan(
            tulisSebab(g.printer, g.sebab!),
            jenis: JenisPesan.peringatan,
            tindakan: 'Cara memperbaiki',
            ditekan: () => unawaited(bukaPeriksaPrinter(context, g.printer)),
          ),
      ],
      banyak: isi.length,
      baris: (context, i) {
        final s = isi[i];
        return Row(
          children: [
            Expanded(
              child: Baris(
                [
                  'Nota ${s.nomorUrut}',
                  if (s.total case final t?) tulisRupiah(t),
                ].join(', '),
                keterangan: tulisWaktu(s.waktu),
                ditekan: () => unawaited(bukaRincianNota(context, s.notaId)),
              ),
            ),
            Tombol(
              berjalan(s) ? 'Mencetak' : 'Cetak',
              jenis: JenisTombol.tautan,
              penuh: false,
              ditekan: sibuk ? null : () => unawaited(_cetak([s])),
            ),
            const SizedBox(width: 8),
          ],
        );
      },
      bawah: isi.isEmpty
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                if (isi.length > 1)
                  Tombol(
                    _semua ? 'Mencetak...' : 'Cetak semua',
                    ditekan: sibuk
                        ? null
                        : () => unawaited(_cetak(isi.reversed.toList())),
                  ),
                Tombol(
                  'Kosongkan daftar',
                  jenis: JenisTombol.garis,
                  ditekan: sibuk ? null : () => unawaited(_kosongkan(isi)),
                ),
              ],
            ),
    );
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/struk/penyedia_struk.dart';
import '../../data/data_kasirio.dart';
import '../../data/izin.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'cetak_percobaan.dart';
import 'layar_atur_printer.dart';
import 'layar_belum_tercetak.dart';
import 'layar_isi_struk.dart';
import 'layar_periksa_printer.dart';
import 'layar_tambah_printer.dart';

/// Printer di perangkat ini, isi struk, dan struk yang belum tercetak.
///
/// Yang tidak boleh mengatur hanya melihat daftarnya dan memeriksa printer.
class LayarPrinter extends ConsumerWidget {
  const LayarPrinter({super.key, required this.tempat, required this.petugas});

  final Tempat tempat;
  final Staf petugas;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(penyediaPrinter);
    final semua = data.value;
    if (semua == null) {
      return Halaman(
        judul: 'Printer',
        isi: [
          if (data.hasError)
            const Pesan(
              'Daftar printer belum bisa dibaca. Kembali, lalu buka lagi.',
            ),
        ],
      );
    }
    final bisaAtur = petugas.peran.bolehAturPrinter;
    final belum = ref.watch(penyediaStrukBelum).value?.length ?? 0;
    final pelaku = Pelaku(petugas.id);

    void buka(Widget halaman) => unawaited(
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => halaman)),
    );

    return Halaman(
      judul: 'Printer',
      isi: [
        if (semua.isEmpty)
          Kartu(
            isi: [
              Baris(
                'Belum ada printer',
                keterangan: bisaAtur
                    ? 'Tanpa printer, jualan tetap jalan dan struknya bisa '
                          'dibagikan.'
                    : 'Printer ditambahkan oleh pemilik.',
              ),
            ],
          )
        else
          Kartu(
            judul: 'Di perangkat ini',
            isi: [
              for (final p in semua)
                Baris(
                  p.nama,
                  keterangan: [
                    tulisSambungan(p),
                    if (p.utama && p.cetakOtomatis) 'cetak otomatis',
                  ].join(', '),
                  akhir: p.utama && semua.length > 1
                      ? const Lencana('Utama')
                      : null,
                  ditekan: () => bisaAtur
                      ? buka(
                          LayarAturPrinter(p, tempat: tempat, pelaku: pelaku),
                        )
                      : unawaited(bukaPeriksaPrinter(context, p)),
                ),
            ],
          ),
        Kartu(
          judul: 'Struk',
          isi: [
            if (bisaAtur)
              Baris(
                'Isi struk',
                keterangan: 'Tulisan toko dan yang ditampilkan',
                ditekan: () =>
                    buka(LayarIsiStruk(tempat: tempat, pelaku: pelaku)),
              ),
            Baris(
              'Struk Belum Tercetak',
              keterangan: belum == 0 ? 'Tidak ada' : '$belum struk',
              ditekan: () => unawaited(bukaStrukBelum(context)),
            ),
          ],
        ),
      ],
      bawah: bisaAtur
          ? Tombol(
              'Tambah printer',
              ditekan: () =>
                  buka(LayarTambahPrinter(tempat: tempat, pelaku: pelaku)),
            )
          : null,
    );
  }
}

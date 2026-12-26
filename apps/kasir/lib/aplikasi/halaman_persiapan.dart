import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../contoh/halaman_contoh.dart';
import '../data/data_kasirio.dart';
import '../data/simpanan/umum.dart';
import '../tampilan/tampilan.dart';
import 'minta_pin.dart';
import 'penyedia.dart';

/// Halaman sementara untuk mencoba PIN dan kode pemulihan. Diganti menu dan
/// halaman Profil dan PIN di PR berikutnya.
class HalamanPersiapan extends ConsumerStatefulWidget {
  const HalamanPersiapan({super.key, required this.tempat});

  final Tempat tempat;

  @override
  ConsumerState<HalamanPersiapan> createState() => _HalamanPersiapanState();
}

class _HalamanPersiapanState extends ConsumerState<HalamanPersiapan> {
  late final Stream<Toko?> _toko = ref
      .read(penyediaSimpananToko)
      .pantau(widget.tempat.tokoId);
  late final Stream<Staf> _pemilik = ref
      .read(penyediaSimpananPin)
      .pantauPemilik(widget.tempat);

  Future<void> _cobaPin({required bool adaPin}) async {
    final bukti = await mintaPinPemilik(
      context,
      ref,
      widget.tempat,
      untuk: 'mencoba PIN',
    );
    if (adaPin && bukti != null && mounted) {
      kabari(context, 'Disetujui pemilik.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _toko,
      builder: (context, toko) => StreamBuilder(
        stream: _pemilik,
        builder: (context, pemilik) {
          final adaPin = pemilik.data?.pinHash != null;
          return LayarSatuTugas(
            judul: toko.data?.nama ?? '',
            penjelasan:
                'Tokonya sudah tersimpan di perangkat ini. Layar jualan '
                'sedang dibuat.',
            isi: [
              if (pemilik.data case final staf?)
                Kartu(
                  judul: 'PIN pemilik',
                  isi: [
                    Baris(
                      adaPin ? 'Coba PIN' : 'Buat PIN',
                      keterangan: adaPin
                          ? 'Sudah dibuat'
                          : 'Belum dibuat. Diminta saat pertama kali '
                                'dibutuhkan.',
                      ditekan: () => _cobaPin(adaPin: adaPin),
                    ),
                    if (adaPin) ...[
                      Baris(
                        'Buat kode pemulihan baru',
                        keterangan: staf.kodePemulihanDipastikan
                            ? 'Sudah disimpan. Kode baru membuat kode lama '
                                  'tidak berlaku.'
                            : 'Belum dipastikan tersimpan. Buat kode baru '
                                  'kalau hilang.',
                        ditekan: () =>
                            buatKodePemulihanBaru(context, ref, widget.tempat),
                      ),
                      Baris(
                        'Lupa PIN',
                        ditekan: () => bukaLupaPin(context, widget.tempat),
                      ),
                    ],
                  ],
                ),
              Tombol(
                'Lihat contoh tampilan',
                jenis: JenisTombol.tautan,
                ditekan: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const HalamanContoh(),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

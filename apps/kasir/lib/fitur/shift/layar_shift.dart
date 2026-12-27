import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_shift.dart';
import '../../data/data_kasirio.dart';
import '../../data/izin.dart';
import '../../data/simpanan/simpanan_shift.dart';
import '../../data/simpanan/umum.dart';
import '../../data/tabel/shift.dart';
import '../../tampilan/tampilan.dart';
import 'isian_buka_shift.dart';
import 'isian_kas.dart';
import 'layar_atur_shift.dart';
import 'layar_rincian_shift.dart';
import 'layar_riwayat_shift.dart';
import 'layar_tutup_shift.dart';
import 'umum.dart';

/// Shift Kasir: membuka shift, atau isi laci shift yang sedang berjalan.
class LayarShift extends ConsumerWidget {
  const LayarShift({
    super.key,
    required this.tempat,
    required this.petugas,
    required this.menu,
  });

  final Tempat tempat;
  final Staf petugas;
  final Widget menu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(penyediaShiftBerjalan(petugas.id));
    final lainnya = ref.watch(penyediaShiftLainnya(petugas.id)).value;
    void ke(Widget halaman) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => halaman));

    return Halaman(
      judul: 'Shift Kasir',
      menu: menu,
      isi: [
        ...switch (data) {
          AsyncValue(hasError: true) => [
            Pesan(
              'Shift belum bisa dibaca. Jualan tetap bisa, dan datanya tidak '
              'diubah.',
              tindakan: 'Coba lagi',
              ditekan: () => ref.invalidate(penyediaShiftBerjalan(petugas.id)),
            ),
          ],
          AsyncValue(:final value?) => _berjalan(context, ref, value, ke),
          AsyncValue(hasValue: true) => [
            Text(
              'Shift belum dibuka. Jualan tetap bisa, tetapi uang laci tidak '
              'dihitung.',
              style: Huruf.isi,
            ),
            IsianBukaShift(tempat: tempat, petugas: petugas),
          ],
          _ => const [SizedBox(height: 240)],
        },
        if (lainnya != null && lainnya.isNotEmpty)
          Kartu(
            judul: 'Shift lain yang berjalan',
            isi: [
              for (final r in lainnya)
                Baris(
                  '${r.kasir}, ${r.laci}',
                  keterangan: 'Mulai ${tulisWaktu(r.shift.dibukaPada)}',
                  ditekan: () => ke(
                    LayarRincianShift(
                      tempat: tempat,
                      petugas: petugas,
                      shiftId: r.shift.id,
                    ),
                  ),
                ),
            ],
          ),
        Kartu(
          judul: 'Lihat juga',
          isi: [
            Baris(
              'Riwayat Shift',
              keterangan: petugas.peran.bolehKelolaShift
                  ? 'Shift yang sudah ditutup'
                  : 'Shift Anda yang sudah ditutup',
              awal: const Icon(Icons.history, color: Warna.teksKedua),
              ditekan: () =>
                  ke(LayarRiwayatShift(tempat: tempat, petugas: petugas)),
            ),
            if (petugas.peran.bolehUbahToko)
              Baris(
                'Pengaturan Shift',
                keterangan: 'Laci dan cara menutup shift',
                awal: const Icon(
                  Icons.settings_outlined,
                  color: Warna.teksKedua,
                ),
                ditekan: () => ke(
                  LayarAturShift(tempat: tempat, pelaku: Pelaku(petugas.id)),
                ),
              ),
          ],
        ),
      ],
    );
  }

  List<Widget> _berjalan(
    BuildContext context,
    WidgetRef ref,
    RincianShift r,
    ValueChanged<Widget> ke,
  ) {
    final hitungan = r.hitungan;
    final kas = [
      for (final g in r.gerakan.reversed)
        if (g.jenis == JenisKas.kasMasuk || g.jenis == JenisKas.kasKeluar) g,
    ];
    final laciKosong =
        ref.watch(penyediaLaci).value?.any((l) => !l.dipakai) ?? false;
    void catat(bool masuk) => bukaIsianKas(
      context,
      tempat: tempat,
      petugas: petugas,
      shiftId: r.shift.id,
      masuk: masuk,
    );

    return [
      if (!r.milikSendiri)
        Pesan(
          'Ini shift ${r.kasir}. Uang tunai dari jualan Anda masuk ke '
          '${r.laci} juga.',
          jenis: JenisPesan.peringatan,
          tindakan: laciKosong ? 'Buka shift sendiri' : null,
          ditekan: laciKosong
              ? () => bukaDialogShift(context, tempat: tempat, petugas: petugas)
              : null,
        ),
      KotakAngka([
        Angka(
          'Seharusnya di laci',
          hitungan == null ? 'Tersembunyi' : tulisRupiah(hitungan.isi),
          keterangan: hitungan == null
              ? 'Terlihat setelah shift ditutup'
              : 'Dihitung aplikasi',
          warna: hitungan == null ? Warna.teksKedua : Warna.utamaDitekan,
        ),
        Angka(
          'Nota di shift ini',
          '${r.banyakNota}',
          keterangan: 'Mulai ${tulisWaktu(r.shift.dibukaPada)}',
        ),
        Angka('Kasir', r.kasir, keterangan: r.laci),
      ]),
      if (r.bolehTutup)
        Tombol(
          'Tutup shift',
          ditekan: () => ke(
            LayarTutupShift(
              tempat: tempat,
              petugas: petugas,
              shiftId: r.shift.id,
            ),
          ),
        ),
      Row(
        spacing: 10,
        children: [
          for (final (nama, masuk) in const [
            ('Kas masuk', true),
            ('Kas keluar', false),
          ])
            Expanded(
              child: Tombol(
                nama,
                jenis: JenisTombol.sekunder,
                ditekan: () => catat(masuk),
              ),
            ),
        ],
      ),
      if (hitungan != null) KartuHitungan(hitungan),
      Kartu(
        judul: 'Kas masuk dan keluar',
        isi: [
          if (kas.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Belum ada catatan di shift ini.', style: Huruf.isi),
            ),
          for (final g in kas.take(_paling)) BarisGerakan(g),
          Baris(
            hitungan == null ? 'Semua catatan' : 'Semua gerakan uang',
            ditekan: () => ke(
              LayarRincianShift(
                tempat: tempat,
                petugas: petugas,
                shiftId: r.shift.id,
              ),
            ),
          ),
        ],
      ),
    ];
  }
}

/// Catatan kas yang tampil di halaman ini. Sisanya ada di rinciannya.
const _paling = 5;

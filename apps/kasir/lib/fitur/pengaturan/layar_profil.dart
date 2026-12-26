import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/minta_pin.dart';
import '../../aplikasi/penyedia.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/umum.dart';
import '../../data/tabel/staf.dart';
import '../../tampilan/tampilan.dart';

/// Siapa yang sedang masuk, ganti kasir, dan PIN pemilik.
class LayarProfil extends ConsumerWidget {
  const LayarProfil({super.key, required this.tempat});

  final Tempat tempat;

  Future<void> _gantiKasir(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(penyediaSimpananSesi).kunci();
    } on Exception {
      if (context.mounted) kabari(context, 'Belum bisa mengunci. Coba lagi.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final petugas = ref.watch(penyediaPetugas).value;
    // Sudah dikunci, dan halaman ini sedang ditutup.
    if (petugas == null) return const Scaffold();

    final toko = ref.watch(penyediaToko).value?.nama;
    final pemilik = petugas.peran == Peran.pemilik;
    return Halaman(
      judul: 'Profil dan PIN',
      isi: [
        Kartu(
          judul: 'Sedang masuk',
          isi: [
            Baris(
              petugas.nama,
              keterangan: [petugas.peran.nama, ?toko].join(', '),
              awal: Inisial(petugas.nama),
            ),
            if (pemilik)
              Baris(
                'Ganti nama',
                keterangan: 'Tampil di struk dan catatan toko',
                ditekan: () => bukaDialog<void>(
                  context,
                  judul: 'Ganti nama',
                  isi: (_) => _GantiNama(tempat: tempat, staf: petugas),
                ),
              ),
          ],
        ),
        Tombol('Ganti kasir', ditekan: () => _gantiKasir(context, ref)),
        if (pemilik) _pin(context, ref, petugas),
      ],
    );
  }

  Widget _pin(BuildContext context, WidgetRef ref, Staf pemilik) {
    final ada = pemilik.pinHash != null;
    return Kartu(
      judul: 'PIN pemilik',
      isi: [
        Baris(
          ada ? 'Ganti PIN' : 'Buat PIN',
          keterangan: ada
              ? 'Sudah dibuat'
              : 'Belum dibuat. Diminta saat pertama kali dibutuhkan.',
          ditekan: () => gantiPinPemilik(context, ref, tempat),
        ),
        if (ada) ...[
          Baris(
            'Buat kode pemulihan baru',
            keterangan: pemilik.kodePemulihanDipastikan
                ? 'Sudah disimpan. Kode baru membuat kode lama tidak berlaku.'
                : 'Belum dipastikan tersimpan. Buat kode baru kalau hilang.',
            ditekan: () => buatKodePemulihanBaru(context, ref, tempat),
          ),
          Baris('Lupa PIN', ditekan: () => bukaLupaPin(context, tempat)),
        ],
      ],
    );
  }
}

class _GantiNama extends ConsumerStatefulWidget {
  const _GantiNama({required this.tempat, required this.staf});

  final Tempat tempat;
  final Staf staf;

  @override
  ConsumerState<_GantiNama> createState() => _GantiNamaState();
}

class _GantiNamaState extends ConsumerState<_GantiNama> {
  late final _nama = TextEditingController(text: widget.staf.nama);
  bool _menyimpan = false;
  String? _salah;

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_menyimpan) return;
    setState(() => _menyimpan = true);
    try {
      await ref
          .read(penyediaSimpananStaf)
          .ubah(
            widget.tempat,
            Pelaku(widget.staf.id),
            widget.staf.id,
            nama: _nama.text,
            peran: widget.staf.peran,
          );
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _salah = switch (e) {
          TidakBisaDisimpan(:final pesan) => pesan,
          _ => 'Belum tersimpan. Coba lagi.',
        };
      });
      return;
    }
    if (!mounted) return;
    kabari(context, 'Nama disimpan.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Isian(
        label: 'Nama',
        pengendali: _nama,
        besarkanKata: true,
        salah: _salah,
        berubah: (_) {
          if (_salah != null) setState(() => _salah = null);
        },
        selesai: (_) => _simpan(),
      ),
      Tombol(
        _menyimpan ? 'Menyimpan...' : 'Simpan',
        ditekan: _menyimpan ? null : _simpan,
      ),
    ],
  );
}

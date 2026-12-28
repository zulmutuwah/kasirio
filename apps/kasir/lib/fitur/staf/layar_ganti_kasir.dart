import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/isi_pin.dart';
import '../../aplikasi/minta_pin.dart';
import '../../aplikasi/penyedia.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/umum.dart';
import '../../data/tabel/staf.dart';
import '../../tampilan/tampilan.dart';

/// Layar terkunci: pilih siapa yang bertugas, lalu isi PIN-nya.
class LayarGantiKasir extends ConsumerStatefulWidget {
  const LayarGantiKasir({super.key, required this.tempat});

  final Tempat tempat;

  @override
  ConsumerState<LayarGantiKasir> createState() => _LayarGantiKasirState();
}

class _LayarGantiKasirState extends ConsumerState<LayarGantiKasir> {
  String? _dipilih;
  bool _masuk = false;

  Future<void> _pilih(Staf staf) async {
    if (staf.pinHash != null) {
      setState(() => _dipilih = staf.id);
      return;
    }
    if (_masuk) return;
    _masuk = true;
    try {
      await ref.read(penyediaSimpananSesi).masuk(widget.tempat, staf.id);
      if (mounted) _kabariMasuk(staf);
    } on TidakBisaDisimpan catch (e) {
      if (mounted) kabari(context, e.pesan);
    } on Exception {
      if (mounted) kabari(context, 'Belum bisa masuk. Coba lagi.');
    } finally {
      _masuk = false;
    }
  }

  void _kabariMasuk(Staf staf) =>
      kabari(context, '${staf.nama} sekarang bertugas.');

  void _batal() => setState(() => _dipilih = null);

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(penyediaDaftarStaf);
    final semua = data.value ?? const [];
    final aktif = [
      for (final s in semua)
        if (s.aktif) s,
    ];
    final dipilih = aktif.where((s) => s.id == _dipilih).firstOrNull;
    final toko = ref.watch(penyediaToko).value?.nama;

    final daftar = [
      if (data.hasError)
        Pesan(
          'Daftar staf belum bisa dibaca. Datanya tidak diubah.',
          tindakan: 'Coba lagi',
          ditekan: () => ref.invalidate(penyediaDaftarStaf),
        ),
      if (aktif.isNotEmpty)
        Kartu(
          isi: [
            for (final s in aktif)
              Baris(
                s.nama,
                keterangan:
                    '${s.peran.nama}${s.pinHash == null ? ', tanpa PIN' : ''}',
                awal: Inisial(s.nama),
                terpilih: s.id == dipilih?.id,
                ditekan: () => _pilih(s),
              ),
          ],
        ),
    ];
    const judul = 'Siapa yang bertugas?';

    return PopScope(
      canPop: dipilih == null,
      onPopInvokedWithResult: (sudah, _) {
        if (!sudah) _batal();
      },
      child: dipilih == null
          ? LayarSatuTugas(judul: judul, penjelasan: toko, isi: daftar)
          : layarHp(context)
          ? LayarSatuTugas(
              key: ValueKey(dipilih.id),
              judul: 'PIN ${dipilih.nama}',
              kembali: _batal,
              isi: [_isiPin(dipilih)],
            )
          : _Berdampingan(
              kiri: [
                _Judul(judul, penjelasan: toko),
                ...daftar,
              ],
              kanan: [_Judul('PIN ${dipilih.nama}'), _isiPin(dipilih)],
            ),
    );
  }

  Widget _isiPin(Staf staf) {
    final sesi = ref.read(penyediaSimpananSesi);
    final pemilik = staf.peran == Peran.pemilik;
    return IsiPin(
      key: ValueKey(staf.id),
      tombol: 'Masuk',
      periksa: (pin) => sesi.masuk(widget.tempat, staf.id, pin: pin),
      sisaTunggu: () => sesi.sisaTunggu(staf.id),
      cocok: _kabariMasuk,
      tulisanLupa: pemilik ? 'Lupa PIN' : 'Lupa PIN staf',
      lupa: () => pemilik ? _lupaPinPemilik() : _jelaskanLupaPin(staf),
    );
  }

  Future<void> _lupaPinPemilik() async {
    final pilihOrang = await bukaLupaPin(context, widget.tempat);
    if (pilihOrang && mounted) _batal();
  }

  Future<void> _jelaskanLupaPin(Staf staf) => bukaDialog<void>(
    context,
    judul: 'Lupa PIN staf',
    isi: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text(
          'Minta pemilik membuat PIN baru untuk ${staf.nama} di Pengaturan, '
          'bagian Staf.',
          style: Huruf.isi,
        ),
        Tombol('Mengerti', ditekan: () => Navigator.of(context).pop()),
      ],
    ),
  );
}

class _Berdampingan extends StatelessWidget {
  const _Berdampingan({required this.kiri, required this.kanan});

  final List<Widget> kiri;
  final List<Widget> kanan;

  @override
  Widget build(BuildContext context) {
    Widget kolom(List<Widget> isi) => Flexible(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: lebarSatuTugas),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: isi,
        ),
      ),
    );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 48,
              children: [kolom(kiri), kolom(kanan)],
            ),
          ),
        ),
      ),
    );
  }
}

class _Judul extends StatelessWidget {
  const _Judul(this.judul, {this.penjelasan});

  final String judul;
  final String? penjelasan;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 6,
    children: [
      Semantics(header: true, child: Text(judul, style: Huruf.judulHalaman)),
      if (penjelasan != null) Text(penjelasan!, style: Huruf.isi),
    ],
  );
}

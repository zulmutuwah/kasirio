import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../aplikasi/penyedia.dart';
import '../../../aplikasi/penyedia_kasir.dart';
import '../../../aplikasi/penyedia_pesanan.dart';
import '../../../data/simpanan/simpanan_keranjang.dart';
import '../../../data/simpanan/umum.dart';
import '../../../data/tabel/pesanan.dart';
import '../../../tampilan/tampilan.dart';
import '../kendali_keranjang.dart';

Future<void> bukaTahan(BuildContext context) => bukaDialog<void>(
  context,
  judul: 'Tahan pesanan',
  isi: (_) => const IsianTahan(),
);

/// Isi dialog Tahan. Semuanya boleh kosong, supaya menahan tetap cepat.
class IsianTahan extends ConsumerStatefulWidget {
  const IsianTahan({super.key});

  @override
  ConsumerState<IsianTahan> createState() => _IsianTahanState();
}

class _IsianTahanState extends ConsumerState<IsianTahan> {
  late final _awal = ref.read(penyediaKeranjang).requireValue.isi.keranjang;
  late final _nama = TextEditingController(text: _awal.nama);
  late final _meja = TextEditingController(text: _awal.meja);
  bool _menyimpan = false;
  String? _gagal;

  @override
  void dispose() {
    _nama.dispose();
    _meja.dispose();
    super.dispose();
  }

  Future<void> _tahan() async {
    if (_menyimpan) return;
    setState(() {
      _menyimpan = true;
      _gagal = null;
    });
    final simpanan = ref.read(penyediaSimpananPesanan);
    final tempat = ref.read(penyediaTempat).requireValue!;
    final pelaku = Pelaku(ref.read(penyediaPetugas).requireValue!.id);
    final nama = bolehKosong(_nama.text);
    final meja = bolehKosong(_meja.text);
    try {
      await ref
          .read(penyediaKeranjang.notifier)
          .tutupDengan(
            (isi) => simpanan.tahan(
              tempat,
              pelaku,
              IsiKeranjang(
                isi.keranjang.copyWith(
                  nama: Value(nama),
                  meja: Value(meja),
                  jenis: meja == null ? JenisPesanan.umum : JenisPesanan.meja,
                ),
                baris: isi.baris,
                biaya: isi.biaya,
              ),
            ),
          );
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _gagal = e is TidakBisaDisimpan
            ? e.pesan
            : 'Belum tertahan, tetapi keranjangnya masih utuh. Coba lagi.';
      });
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    kabari(context, 'Pesanan ditahan. Stoknya belum berkurang.');
  }

  /// Meja itu masih punya pesanan lain yang belum dibayar.
  bool get _mejaDipakai {
    final meja = _meja.text.trim().toLowerCase();
    if (meja.isEmpty) return false;
    final semua =
        ref
            .watch(
              penyediaPesanan((
                teks: '',
                jenis: JenisPesanan.meja,
                arsip: false,
                paling: 200,
              )),
            )
            .value ??
        const [];
    return semua.any(
      (p) => p.id != _awal.pesananId && p.pesanan.meja?.toLowerCase() == meja,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pakaiMeja =
        _awal.meja != null ||
        (ref.watch(penyediaPilihanKasir).value?.nomorMeja ?? false);
    final pelanggan = _awal.pelangganId == null
        ? null
        : ref.watch(penyediaSatuPelanggan(_awal.pelangganId!)).value?.nama;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Isian(
          label: 'Nama pesanan (boleh kosong)',
          pengendali: _nama,
          contoh: pelanggan ?? 'Contoh: Bu Sri',
          besarkanKata: true,
          langsungIsi: true,
          selesai: (_) => _tahan(),
        ),
        if (pakaiMeja)
          Isian(
            label: 'Nomor meja (boleh kosong)',
            pengendali: _meja,
            contoh: 'Contoh: 5',
            keterangan: _mejaDipakai
                ? 'Meja ini sudah punya pesanan lain. Keduanya bisa digabung '
                      'di Pesanan Tertahan.'
                : null,
            berubah: (_) => setState(() {}),
            selesai: (_) => _tahan(),
          ),
        if (_gagal case final g?) Pesan(g),
        Tombol(
          _menyimpan ? 'Menyimpan...' : 'Tahan',
          ditekan: _menyimpan ? null : _tahan,
        ),
      ],
    );
  }
}

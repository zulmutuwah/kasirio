import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/minta_pin.dart';
import '../../aplikasi/penyedia.dart';
import '../../aplikasi/penyedia_bayar.dart';
import '../../aplikasi/penyedia_nota.dart';
import '../../aplikasi/sambungan_nota.dart';
import '../../data/data_kasirio.dart';
import '../../data/hitungan_retur.dart';
import '../../data/simpanan/pembaca_nota.dart';
import '../../data/simpanan/simpanan_pin.dart';
import '../../data/simpanan/simpanan_retur.dart';
import '../../data/simpanan/umum.dart';
import '../../data/tabel/nota.dart';
import '../../data/tabel/pembayaran.dart';
import '../../data/tabel/staf.dart';
import '../../data/tabel/umum.dart';
import '../../tampilan/tampilan.dart';
import 'isian_uang_kembali.dart';
import 'umum.dart';

/// Membatalkan nota, lalu membuka catatan pembatalannya.
Future<void> bukaBatalNota(BuildContext context, NotaLengkap nota) async {
  final buka = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(penyediaSambunganNota).buka;
  final batal = await bukaDialog<NotaLengkap>(
    context,
    judul: 'Batalkan nota ${nota.nota.nomorUrut}',
    isi: (_) => IsianBatal(nota),
  );
  if (batal == null || !context.mounted) return;
  kabari(context, 'Nota ${nota.nota.nomorUrut} dibatalkan.');
  await buka(context, batal.nota.id);
}

class IsianBatal extends ConsumerStatefulWidget {
  const IsianBatal(this.nota, {super.key});

  final NotaLengkap nota;

  @override
  ConsumerState<IsianBatal> createState() => _IsianBatalState();
}

class _IsianBatalState extends ConsumerState<IsianBatal> {
  /// Sekali untuk dialog ini, jadi menekan dua kali tidak membatalkan dua kali.
  final _id = idBaru();
  final _keterangan = TextEditingController();
  AlasanRetur? _alasan;
  CaraBayar? _lewat;
  bool _menyimpan = false;
  String? _salahKeterangan;
  String? _gagal;

  @override
  void dispose() {
    _keterangan.dispose();
    super.dispose();
  }

  Future<void> _simpan(RencanaRetur rencana, Staf petugas) async {
    if (_menyimpan) return;
    final alasan = _alasan!;
    if (alasan == AlasanRetur.lain && _keterangan.text.trim().isEmpty) {
      return setState(() => _salahKeterangan = 'Tulis alasannya dulu.');
    }
    setState(() {
      _menyimpan = true;
      _gagal = null;
    });
    final tempat = ref.read(penyediaTempat).requireValue!;
    try {
      BuktiPemilik? bukti;
      if (petugas.peran != Peran.pemilik) {
        bukti = await mintaPinPemilik(
          context,
          ref,
          tempat,
          untuk: 'membatalkan nota',
        );
        if (!mounted) return;
        if (bukti == null) return setState(() => _menyimpan = false);
      }
      final batal = await ref
          .read(penyediaSimpananRetur)
          .simpan(
            tempat,
            Pelaku(petugas.id),
            PermintaanRetur.batal(
              id: _id,
              notaId: widget.nota.nota.id,
              alasan: alasan,
              keterangan: _keterangan.text,
              caraBayarId: _lewat?.id,
              nilai: rencana.nilai.total,
              uangKembali: rencana.uangKembali,
            ),
            bukti: bukti,
          );
      if (mounted) Navigator.of(context).pop(batal);
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _gagal = pesanGagalNota(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final keadaan = ref.watch(penyediaKeadaanNota(widget.nota.nota.id)).value;
    final petugas = ref.watch(penyediaPetugas).value;
    final tunai = ref
        .watch(penyediaCaraBayar)
        .value
        ?.where((c) => c.jenis == JenisBayar.tunai)
        .firstOrNull;
    if (keadaan == null || petugas == null || tunai == null) {
      return const SizedBox(height: 200);
    }
    final rencana = rencanakanRetur(
      widget.nota,
      keadaan,
      tunai: tunai,
      lewat: _lewat,
    );
    return PopScope(
      canPop: !_menyimpan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text(
            'Stok dan uangnya kembali, dan nota ini tetap tercatat sebagai '
            'dibatalkan. Tidak bisa diurungkan.',
            style: Huruf.isi,
          ),
          IsianAlasan(
            terpilih: _alasan,
            dipilih: (a) => setState(() {
              _alasan = a;
              _salahKeterangan = _gagal = null;
            }),
            keterangan: _keterangan,
            salah: _salahKeterangan,
            berubah: () => setState(() => _salahKeterangan = null),
          ),
          IsianUangKembali(
            rencana: rencana,
            petugas: petugas,
            lewat: _lewat,
            dipilih: (c) => setState(() => _lewat = c),
          ),
          if (_gagal case final g?) Pesan(g),
          Tombol(
            _menyimpan ? 'Menyimpan...' : 'Batalkan nota',
            jenis: JenisTombol.bahaya,
            ditekan: _menyimpan || _alasan == null
                ? null
                : () => _simpan(rencana, petugas),
          ),
          if (_alasan == null)
            Text('Pilih alasannya dulu.', style: Huruf.keterangan),
        ],
      ),
    );
  }
}

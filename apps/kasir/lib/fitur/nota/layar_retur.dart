import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/minta_pin.dart';
import '../../aplikasi/penyedia.dart';
import '../../aplikasi/penyedia_bayar.dart';
import '../../aplikasi/penyedia_nota.dart';
import '../../aplikasi/sambungan_nota.dart';
import '../../data/data_kasirio.dart';
import '../../data/hitungan_retur.dart';
import '../../data/simpanan/pembaca_nota.dart';
import '../../data/simpanan/simpanan_keranjang.dart';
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

Future<void> bukaRetur(BuildContext context, NotaLengkap nota) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => LayarRetur(nota)));

/// Retur Barang: memilih barang yang kembali, lalu mengembalikan uangnya atau
/// menukarnya dengan barang lain.
class LayarRetur extends ConsumerStatefulWidget {
  const LayarRetur(this.nota, {super.key});

  final NotaLengkap nota;

  @override
  ConsumerState<LayarRetur> createState() => _LayarReturState();
}

class _LayarReturState extends ConsumerState<LayarRetur> {
  /// Sekali untuk layar ini, jadi menekan dua kali tidak meretur dua kali.
  final _id = idBaru();
  final _keterangan = TextEditingController();
  late final _kembali = List.filled(widget.nota.baris.length, 0);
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

  void _atur(int i, int jumlah, int sisa) => setState(() {
    _kembali[i] = min(max(jumlah, 0), sisa);
    _gagal = null;
  });

  Future<void> _ketik(int i, int sisa) => bukaDialog<void>(
    context,
    judul: widget.nota.baris[i].baris.nama,
    isi: (_) => _IsianKembali(
      satuan: widget.nota.baris[i].baris.satuan,
      kembali: _kembali[i],
      sisa: sisa,
      disimpan: (jumlah) => _atur(i, jumlah, sisa),
    ),
  );

  Future<void> _simpan(
    RencanaRetur rencana,
    Staf petugas, {
    required bool tukar,
  }) async {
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
    final sambungan = ref.read(penyediaSambunganNota);
    try {
      if (tukar && !await sambungan.tukar!.keranjangKosong()) {
        throw const TidakBisaDisimpan(
          'Keranjangnya masih berisi. Selesaikan atau tahan dulu, lalu tukar '
          'barangnya. Returnya belum disimpan.',
        );
      }
      if (!mounted) return;
      BuktiPemilik? bukti;
      if (petugas.peran != Peran.pemilik) {
        bukti = await mintaPinPemilik(
          context,
          ref,
          tempat,
          untuk: 'meretur barang',
        );
        if (!mounted) return;
        if (bukti == null) return setState(() => _menyimpan = false);
      }
      final retur = await ref
          .read(penyediaSimpananRetur)
          .simpan(
            tempat,
            Pelaku(petugas.id),
            PermintaanRetur(
              id: _id,
              notaId: widget.nota.nota.id,
              kembali: [..._kembali],
              alasan: alasan,
              keterangan: _keterangan.text,
              caraBayarId: _lewat?.id,
              nilai: rencana.nilai.total,
              uangKembali: rencana.uangKembali,
            ),
            bukti: bukti,
          );
      if (!mounted) return;
      if (tukar) {
        sambungan.tukar!.mulai(
          TukarBarang(
            notaReturId: retur.nota.id,
            nomor: retur.nota.nomor,
            uangKembali: rencana.uangKembali,
          ),
        );
        kabari(context, 'Retur tersimpan. Pilih barang penggantinya.');
        Navigator.of(context).popUntil((r) => r.isFirst);
        return;
      }
      kabari(context, 'Retur tersimpan.');
      final navigator = Navigator.of(context)..pop();
      unawaited(sambungan.buka(navigator.context, retur.nota.id));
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
    final data = ref.watch(penyediaKeadaanNota(widget.nota.nota.id));
    final keadaan = data.value;
    final petugas = ref.watch(penyediaPetugas).value;
    final tunai = ref
        .watch(penyediaCaraBayar)
        .value
        ?.where((c) => c.jenis == JenisBayar.tunai)
        .firstOrNull;
    if (keadaan == null || petugas == null || tunai == null) {
      return Halaman(
        judul: 'Retur Barang',
        isi: [
          if (data.hasError)
            const Pesan('Notanya belum bisa dibaca. Kembali, lalu buka lagi.'),
        ],
      );
    }
    // Selama menyimpan, sisanya sudah berkurang oleh retur ini sendiri.
    final sisa = keadaan.sisa;
    final kembali = [for (final (i, k) in _kembali.indexed) min(k, sisa[i])];
    final ada = kembali.any((k) => k > 0);
    final rencana = rencanakanRetur(
      widget.nota,
      keadaan,
      tunai: tunai,
      kembali: kembali,
      lewat: _lewat,
    );
    final semua = [for (final (i, s) in sisa.indexed) kembali[i] == s]
        .every((x) => x);
    final siap = ada && _alasan != null && !_menyimpan;
    final bisaTukar = ref.watch(penyediaSambunganNota).tukar != null;

    return PopScope(
      canPop: !_menyimpan,
      child: Halaman(
        judul: 'Retur Barang',
        bawah: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            if (!_menyimpan && (!ada || _alasan == null))
              Text(
                ada
                    ? 'Pilih alasannya dulu.'
                    : 'Pilih barang yang kembali dulu.',
                textAlign: TextAlign.center,
                style: Huruf.keterangan,
              ),
            Row(
              spacing: 10,
              children: [
                if (bisaTukar)
                  Expanded(
                    child: Tombol(
                      'Tukar barang',
                      jenis: JenisTombol.sekunder,
                      ditekan: siap
                          ? () => _simpan(rencana, petugas, tukar: true)
                          : null,
                    ),
                  ),
                Expanded(
                  child: Tombol(
                    _menyimpan ? 'Menyimpan...' : 'Simpan retur',
                    ditekan: siap
                        ? () => _simpan(rencana, petugas, tukar: false)
                        : null,
                  ),
                ),
              ],
            ),
          ],
        ),
        isi: [
          Text(
            'Nota ${widget.nota.nota.nomorUrut}, '
            '${tulisWaktu(widget.nota.nota.waktu)}. Nota ini tidak berubah. '
            'Returnya dicatat sebagai nota baru.',
            style: Huruf.isi,
          ),
          if (_gagal case final g?) Pesan(g),
          Kartu(
            isi: [
              for (final (i, b) in widget.nota.baris.indexed)
                _BarisRetur(
                  baris: b.baris,
                  sisa: sisa[i],
                  kembali: kembali[i],
                  diatur: _menyimpan ? null : (j) => _atur(i, j, sisa[i]),
                  diketik: _menyimpan
                      ? null
                      : () => unawaited(_ketik(i, sisa[i])),
                ),
            ],
          ),
          if (!semua)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Tombol(
                'Pilih semua',
                jenis: JenisTombol.tautan,
                penuh: false,
                ditekan: _menyimpan
                    ? null
                    : () => setState(() => _kembali.setAll(0, sisa)),
              ),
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
          if (ada)
            IsianUangKembali(
              rencana: rencana,
              petugas: petugas,
              lewat: _lewat,
              dipilih: (c) => setState(() => _lewat = c),
            ),
          if (widget.nota.biaya.isNotEmpty)
            Text(
              'Biaya lain, misalnya ongkos kirim, tidak ikut kembali.',
              style: Huruf.keterangan,
            ),
        ],
      ),
    );
  }
}

class _BarisRetur extends StatelessWidget {
  const _BarisRetur({
    required this.baris,
    required this.sisa,
    required this.kembali,
    required this.diatur,
    required this.diketik,
  });

  final NotaBaris baris;
  final int sisa;
  final int kembali;
  final ValueChanged<int>? diatur;
  final VoidCallback? diketik;

  @override
  Widget build(BuildContext context) {
    final atur = diatur;
    final satuan = baris.satuan == null ? '' : ' ${baris.satuan}';
    final sudah = baris.jumlah - sisa;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(baris.nama, style: Huruf.baris),
                Text(
                  'Dibeli ${tulisJumlah(baris.jumlah)}$satuan, '
                  '${tulisRupiah(baris.subtotal)}',
                  style: Huruf.keterangan,
                ),
                if (sudah > 0)
                  Text(
                    sisa == 0
                        ? 'Sudah kembali semua.'
                        : 'Sudah kembali ${tulisJumlah(sudah)}$satuan.',
                    style: Huruf.keterangan,
                  ),
              ],
            ),
          ),
          if (sisa > 0)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  onPressed: atur == null || kembali == 0
                      ? null
                      : () => atur(kembali - 1000),
                  tooltip: 'Kurangi ${baris.nama}',
                  icon: const Icon(Icons.remove),
                ),
                Flexible(
                  child: Semantics(
                    hint: 'Ketik jumlahnya',
                    child: Tombol(
                      '${tulisJumlah(kembali)} dari ${tulisJumlah(sisa)}',
                      jenis: JenisTombol.tautan,
                      penuh: false,
                      ditekan: diketik,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: atur == null || kembali == sisa
                      ? null
                      : () => atur(kembali + 1000),
                  tooltip: 'Tambah ${baris.nama}',
                  icon: const Icon(Icons.add),
                ),
              ],
            )
          else
            const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _IsianKembali extends StatefulWidget {
  const _IsianKembali({
    required this.satuan,
    required this.kembali,
    required this.sisa,
    required this.disimpan,
  });

  final String? satuan;
  final int kembali;
  final int sisa;
  final ValueChanged<int> disimpan;

  @override
  State<_IsianKembali> createState() => _IsianKembaliState();
}

class _IsianKembaliState extends State<_IsianKembali> {
  late final _jumlah = TextEditingController(
    text: widget.kembali == 0 ? '' : isianJumlah(widget.kembali),
  );
  String? _salah;

  @override
  void dispose() {
    _jumlah.dispose();
    super.dispose();
  }

  void _pakai(int? jumlah) {
    if (jumlah == null || jumlah > widget.sisa) {
      return setState(
        () => _salah = 'Isi paling banyak ${tulisJumlah(widget.sisa)}.',
      );
    }
    widget.disimpan(jumlah);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      IsianJumlah(
        label: 'Yang kembali',
        pengendali: _jumlah,
        satuan: widget.satuan,
        salah: _salah,
        berubah: (_) => setState(() => _salah = null),
      ),
      Tombol(
        'Pakai jumlah ini',
        ditekan: () => _pakai(bacaJumlah(_jumlah.text)?.perseribu),
      ),
      Tombol(
        'Semuanya, ${tulisJumlah(widget.sisa)}',
        jenis: JenisTombol.garis,
        ditekan: () => _pakai(widget.sisa),
      ),
    ],
  );
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia.dart';
import '../../aplikasi/penyedia_nota.dart';
import '../../aplikasi/sambungan_nota.dart';
import '../../aplikasi/sebutan_nota.dart';
import '../../aplikasi/struk/pencetak.dart';
import '../../aplikasi/struk/penyedia_struk.dart';
import '../../aplikasi/struk/susunan_struk.dart';
import '../../data/data_kasirio.dart';
import '../../data/izin.dart';
import '../../data/simpanan/pembaca_nota.dart';
import '../../data/simpanan/simpanan_struk.dart';
import '../../data/tabel/nota.dart';
import '../../data/tabel/pembayaran.dart';
import '../../tampilan/tampilan.dart';
import 'cetak.dart';
import 'lembar_struk.dart';
import 'status_struk.dart';

/// Bisa dibuka dari mana saja yang punya ID notanya.
Future<void> bukaRincianNota(BuildContext context, String notaId) =>
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => LayarRincianNota(notaId)));

/// Rincian Nota: isinya, keadaan struknya, cetak ulang, dan bagikan.
///
/// Modal dan untung sengaja tidak ada di sini.
class LayarRincianNota extends ConsumerWidget {
  const LayarRincianNota(this.notaId, {super.key});

  final String notaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(penyediaNota(notaId));
    final n = data.value;
    if (n == null) {
      return Halaman(
        judul: 'Rincian Nota',
        isi: [
          if (data.hasError)
            const Pesan('Notanya belum bisa dibaca. Kembali, lalu buka lagi.')
          else if (data.hasValue)
            const Pesan('Nota ini tidak ada di toko ini.'),
        ],
      );
    }
    final nota = n.nota;
    final riwayat = ref.watch(penyediaRiwayatCetak(notaId)).value;
    final peran = ref.watch(penyediaPetugas).value?.peran;
    final bolehCetak = peran?.bolehCetakStruk ?? false;
    final keadaan = nota.jenis == JenisNota.terlewat
        ? null
        : ref.watch(penyediaKeadaanNota(notaId)).value;
    final sambungan = ref.watch(penyediaSambunganNota);
    final kembali =
        nota.jenis == JenisNota.batal || nota.jenis == JenisNota.retur;
    final tunggu =
        ref.watch(penyediaPencetak.select((s) => s[notaId]?.tahap)) ==
        TahapCetak.jalan;

    return Halaman(
      judul: sebutanNota(nota.jenis, nota.nomorUrut),
      isi: [
        if (nota.jenis == JenisNota.batal)
          const Pesan('Ini catatan nota yang dibatalkan.')
        else if (nota.jenis == JenisNota.retur)
          const Pesan('Ini catatan retur.', jenis: JenisPesan.peringatan)
        else if (keadaan != null && keadaan.status != StatusNota.selesai)
          Pesan(
            switch (keadaan.status) {
              StatusNota.dibatalkan => 'Nota ini sudah dibatalkan.',
              StatusNota.diretur => 'Semua barangnya sudah diretur.',
              _ => 'Sebagian barangnya sudah diretur.',
            },
            jenis: keadaan.status == StatusNota.dibatalkan
                ? JenisPesan.bahaya
                : JenisPesan.peringatan,
          ),
        KotakAngka([
          Angka('Total', tulisRupiah(nota.total)),
          Angka('Kasir', n.kasir, keterangan: tulisWaktu(nota.waktu)),
        ]),
        if (bolehCetak) StatusStruk(notaId),
        Kartu(
          judul: 'Barang',
          isi: [for (final b in n.baris) _BarisBarang(b.baris)],
        ),
        Kartu(
          judul: 'Pembayaran',
          isi: [
            if (nota.total != nota.subtotal || n.biaya.isNotEmpty)
              BarisNilai('Subtotal', tulisRupiah(nota.subtotal)),
            if (nota.diskon != 0)
              BarisNilai(
                nota.namaDiskon ?? 'Diskon',
                tulisRupiah(-nota.diskon),
              ),
            if (nota.layanan != 0)
              BarisNilai('Layanan', tulisRupiah(nota.layanan)),
            if (nota.pajak != 0)
              BarisNilai(nota.namaPajak ?? 'Pajak', tulisRupiah(nota.pajak)),
            for (final b in n.biaya) BarisNilai(b.nama, tulisRupiah(b.jumlah)),
            if (nota.pembulatan != 0)
              BarisNilai('Pembulatan', tulisRupiah(nota.pembulatan)),
            BarisNilai('Total', tulisRupiah(nota.total)),
            for (final b in n.bayar)
              if (!kembali)
                BarisNilai(b.nama, tulisRupiah(b.diterima ?? b.jumlah))
              else if (b.jenis == JenisBayar.kasbon)
                BarisNilai('Kasbon berkurang', tulisRupiah(-b.jumlah))
              else
                BarisNilai('Kembali ${b.nama}', tulisRupiah(-b.jumlah)),
            if (n.kembalian != 0)
              BarisNilai('Kembalian', tulisRupiah(n.kembalian)),
            if (n.jatuhTempo case final tempo?)
              BarisNilai('Jatuh tempo', tulisTanggal(tempo)),
          ],
        ),
        if (keadaan != null) _NotaTerkait(nota, keadaan, buka: sambungan.buka),
        Kartu(
          judul: 'Catatan',
          isi: [
            BarisNilai('Nomor nota', nota.nomor),
            if (nota.alasan case final alasan?)
              BarisNilai(
                'Alasan',
                [alasan.nama, ?nota.keteranganAlasan].join(', '),
              ),
            if (nota.namaPelanggan case final nama?)
              BarisNilai('Pelanggan', nama),
            if (nota.meja case final meja?) BarisNilai('Meja', meja),
            if (nota.keterangan case final keterangan?)
              BarisNilai('Keterangan', keterangan),
            if (n.penyetuju case final nama?) BarisNilai('Disetujui', nama),
            if (riwayat != null) BarisNilai('Struk', _tulisRiwayat(riwayat)),
          ],
        ),
        if (nota.jenis == JenisNota.jual && keadaan != null) ...[
          if (sambungan.retur case final retur?
              when (peran?.bolehRetur ?? false) && keadaan.bisaDiretur)
            Tombol(
              'Retur atau tukar barang',
              jenis: JenisTombol.garis,
              ditekan: () => unawaited(retur(context, n)),
            ),
          if (sambungan.batalkan case final batalkan?
              when (peran?.bolehBatalNota ?? false) && keadaan.bisaDibatalkan)
            Tombol(
              'Batalkan nota',
              jenis: JenisTombol.bahaya,
              ditekan: () => unawaited(batalkan(context, n)),
            ),
        ],
      ],
      bawah: bolehCetak
          ? Row(
              spacing: 10,
              children: [
                Expanded(
                  child: Tombol(
                    tunggu ? 'Mencetak...' : 'Cetak struk',
                    ditekan: tunggu || riwayat == null
                        ? null
                        : () => unawaited(_cetak(context, n, riwayat.pernah)),
                  ),
                ),
                Expanded(child: _TombolBagikan(n)),
              ],
            )
          : null,
    );
  }
}

/// Batal, retur, atau tukar barang yang berhubungan dengan nota ini.
class _NotaTerkait extends StatelessWidget {
  const _NotaTerkait(this.nota, this.keadaan, {required this.buka});

  final Nota nota;
  final KeadaanNota keadaan;
  final Future<void> Function(BuildContext context, String notaId) buka;

  @override
  Widget build(BuildContext context) {
    final terkait = [
      if (keadaan.asal case final asal?)
        (asal, nota.jenis == JenisNota.jual ? 'Barang yang ditukar' : null),
      if (keadaan.batal case final batal?) (batal, null),
      for (final r in keadaan.retur) (r, null),
      if (keadaan.tukar case final tukar?) (tukar, 'Barang penggantinya'),
    ];
    if (terkait.isEmpty) return const SizedBox.shrink();
    return Kartu(
      judul: 'Nota terkait',
      isi: [
        for (final (t, sebagai) in terkait)
          Baris(
            sebutanNota(t.jenis, t.nomorUrut),
            keterangan: [?sebagai, tulisWaktu(t.waktu)].join(', '),
            akhir: Text(tulisRupiah(t.total), style: Huruf.label),
            ditekan: () => unawaited(buka(context, t.id)),
          ),
      ],
    );
  }
}

String _tulisRiwayat(RiwayatCetak r) => !r.pernah
    ? 'Belum pernah tercetak'
    : 'Tercetak ${r.terkirim.length} kali, terakhir '
          '${tulisWaktu(r.terkirim.last.dibuatPada)}';

class _BarisBarang extends StatelessWidget {
  const _BarisBarang(this.b);

  final NotaBaris b;

  @override
  Widget build(BuildContext context) => Baris(
    b.nama,
    keterangan: [
      '${tulisJumlah(b.jumlah)}${b.satuan == null ? '' : ' ${b.satuan}'}'
          ' x ${tulisRupiah(b.harga)}',
      if (b.diskon > 0) 'diskon ${tulisRupiah(b.diskon)} per barang',
      ?b.catatan,
    ].join(', '),
    akhir: Text(tulisRupiah(b.subtotal), style: Huruf.label),
  );
}

class _TombolBagikan extends StatefulWidget {
  const _TombolBagikan(this.nota);

  final NotaLengkap nota;

  @override
  State<_TombolBagikan> createState() => _TombolBagikanState();
}

class _TombolBagikanState extends State<_TombolBagikan> {
  bool _sibuk = false;

  Future<void> _bagikan() async {
    setState(() => _sibuk = true);
    try {
      await bagikanStruk(context, widget.nota);
    } on Exception {
      if (mounted) kabari(context, 'Belum bisa dibagikan. Coba lagi.');
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) => Tombol(
    'Bagikan',
    jenis: JenisTombol.sekunder,
    ditekan: _sibuk ? null : () => unawaited(_bagikan()),
  );
}

/// Tanpa printer, langsung ditawari menambah printer.
Future<void> _cetak(BuildContext context, NotaLengkap nota, bool pernah) async {
  final wadah = ProviderScope.containerOf(context, listen: false);
  final tempat = wadah.read(penyediaTempat).requireValue!;
  final printer = await wadah.read(penyediaSimpananPrinter).semua(tempat);
  if (!context.mounted) return;
  if (printer.isEmpty) return mulaiCetak(context, nota.nota.id);
  final toko = await wadah.read(penyediaSimpananToko).toko(tempat);
  final setelan = await wadah.read(penyediaSimpananStruk).setelan(tempat);
  if (!context.mounted) return;
  final pilihan = await bukaDialog<(Printer, int)>(
    context,
    judul: pernah ? 'Cetak ulang struk' : 'Cetak struk',
    isi: (_) => _IsianCetak(
      semua: printer,
      pernah: pernah,
      contoh: (p) => LembarStruk(
        susunStruk(
          nota,
          toko: toko,
          lebar: p.hurufPerBaris,
          setelan: setelan,
          cetakUlang: pernah,
        ),
      ),
    ),
  );
  if (pilihan == null || !context.mounted) return;
  await mulaiCetak(
    context,
    nota.nota.id,
    printer: pilihan.$1,
    lembar: pilihan.$2,
  );
}

class _IsianCetak extends StatefulWidget {
  const _IsianCetak({
    required this.semua,
    required this.pernah,
    required this.contoh,
  });

  final List<Printer> semua;
  final bool pernah;
  final Widget Function(Printer printer) contoh;

  @override
  State<_IsianCetak> createState() => _IsianCetakState();
}

class _IsianCetakState extends State<_IsianCetak> {
  late Printer _printer = widget.semua.first;
  int _lembar = 1;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      if (widget.semua.length > 1)
        Pilihan(
          daftar: {for (final p in widget.semua) p.id: p.nama},
          terpilih: _printer.id,
          dipilih: (id) => setState(
            () => _printer = widget.semua.firstWhere((p) => p.id == id),
          ),
        ),
      Row(
        spacing: 12,
        children: [
          Text('Lembar', style: Huruf.label),
          Expanded(
            child: Pilihan(
              daftar: const {1: '1', 2: '2', 3: '3'},
              terpilih: _lembar,
              dipilih: (n) => setState(() => _lembar = n),
            ),
          ),
        ],
      ),
      Tombol(
        'Cetak di ${_printer.nama}',
        ditekan: () => Navigator.of(context).pop((_printer, _lembar)),
      ),
      if (widget.pernah)
        Text(
          'Struknya diberi tulisan CETAK ULANG, karena sudah pernah tercetak.',
          style: Huruf.keterangan,
        ),
      widget.contoh(_printer),
    ],
  );
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_laporan.dart';
import '../../data/simpanan/pembaca_laporan.dart';
import '../../tampilan/tampilan.dart';

/// Laporan yang sedang dibaca. Selagi angka barunya dihitung, angka lamanya
/// pudar, supaya tidak dikira angka untuk waktu yang baru dipilih.
class IsiLaporan extends ConsumerStatefulWidget {
  const IsiLaporan(this.kunci, {super.key, required this.isi});

  final KunciLaporan kunci;
  final List<Widget> Function(LaporanPenjualan laporan) isi;

  @override
  ConsumerState<IsiLaporan> createState() => _IsiLaporanState();
}

class _IsiLaporanState extends ConsumerState<IsiLaporan> {
  LaporanPenjualan? _terakhir;

  @override
  Widget build(BuildContext context) {
    final penyedia = penyediaLaporanPenjualan(widget.kunci);
    final data = ref.watch(penyedia);
    if (data.hasError) {
      return PesanGagalLaporan(ulangi: () => ref.invalidate(penyedia));
    }
    final baru = data.value;
    if (baru != null) _terakhir = baru;
    final l = baru ?? _terakhir;
    if (l == null) return Text('Menghitung...', style: Huruf.isi);
    return Opacity(
      opacity: baru == null ? 0.4 : 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: widget.isi(l),
      ),
    );
  }
}

class PesanGagalLaporan extends StatelessWidget {
  const PesanGagalLaporan({super.key, required this.ulangi});

  final VoidCallback ulangi;

  @override
  Widget build(BuildContext context) => Pesan(
    'Laporannya belum bisa dibaca. Datanya tidak diubah.',
    tindakan: 'Coba lagi',
    ditekan: ulangi,
  );
}

/// Misalnya "Naik 20%". Kosong kalau tidak ada dasar perbandingannya.
String? _banding(int kini, int? lalu) => switch (lalu) {
  null => null,
  final l => switch (persenBerubah(kini, l)) {
    null => null,
    0 => 'Sama',
    final p => '${p > 0 ? 'Naik' : 'Turun'} ${p.abs()}%',
  },
};

/// Omzet, untung, banyaknya transaksi, dan rata-ratanya.
class KotakPenjualan extends StatelessWidget {
  const KotakPenjualan(this.laporan, {super.key});

  final LaporanPenjualan laporan;

  @override
  Widget build(BuildContext context) {
    final a = laporan.angka;
    final lalu = laporan.lalu;
    final laba = a.laba;
    final omzet = _banding(a.omzet, lalu?.angka.omzet);
    final untung = laba == null
        ? null
        : _banding(laba.untung, lalu?.angka.laba?.untung);
    final transaksi = _banding(a.transaksi, lalu?.angka.transaksi);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        KotakAngka([
          Angka('Omzet', tulisRupiah(a.omzet), keterangan: omzet),
          if (laba != null)
            Angka(
              'Untung',
              tulisRupiah(laba.untung),
              keterangan: untung,
              warna: laba.untung < 0 ? Warna.bahaya : null,
            ),
          Angka(
            'Transaksi',
            tulisJumlah(a.transaksi * 1000),
            keterangan: transaksi,
          ),
          Angka('Rata-rata per nota', tulisRupiah(a.rataRata)),
        ]),
        if (a.dibatalkan > 0 || a.diretur > 0)
          Text(
            'Sudah dikurangi ${[if (a.dibatalkan > 0) '${a.dibatalkan} pembatalan', if (a.diretur > 0) '${a.diretur} retur'].join(' dan ')}.',
            style: Huruf.keterangan,
          ),
        if (lalu != null && (omzet ?? untung ?? transaksi) != null)
          Text(
            'Dibandingkan dengan ${tulisMasa(lalu.masa)}'
            '${_sampaiJam(lalu.masa)}.',
            style: Huruf.keterangan,
          ),
        if (laporan.adaTersembunyi)
          const Pesan(
            'Nota di shift yang masih berjalan belum dihitung. Angkanya '
            'tampil setelah shiftnya ditutup.',
            jenis: JenisPesan.peringatan,
          ),
      ],
    );
  }
}

String _sampaiJam(Masa masa) {
  final s = masa.sampai;
  return s == DateTime(s.year, s.month, s.day)
      ? ''
      : ' sampai pukul ${tulisJam(s)}';
}

/// Dari omzet sampai untung. Semua barisnya berjumlah persis untungnya.
class KartuUntung extends StatelessWidget {
  const KartuUntung(this.angka, {super.key});

  final AngkaLaporan angka;

  @override
  Widget build(BuildContext context) {
    final laba = angka.laba;
    if (laba == null) {
      return angka.pajak == 0
          ? const SizedBox.shrink()
          : Kartu(
              judul: 'Rincian omzet',
              isi: [
                BarisNilai('Omzet', tulisRupiah(angka.omzet)),
                BarisNilai('Termasuk pajak', tulisRupiah(angka.pajak)),
              ],
            );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Kartu(
          judul: 'Dari omzet ke untung',
          isi: [
            BarisNilai('Omzet', tulisRupiah(laba.omzet)),
            for (final (nama, jumlah) in [
              ('Pajak', laba.pajak),
              ('Biaya lain', laba.biayaLain),
              ('Harga modal tidak diketahui', laba.tanpaModal),
            ])
              if (jumlah != 0) BarisNilai(nama, tulisRupiah(-jumlah)),
            BarisNilai('Modal barang terjual', tulisRupiah(-laba.modal)),
            if (laba.mdr != 0)
              BarisNilai('Potongan bank', tulisRupiah(-laba.mdr)),
            BarisNilai('Untung', tulisRupiah(laba.untung)),
          ],
        ),
        if (laba.tanpaModal != 0)
          Pesan(
            'Penjualan ${tulisRupiah(laba.tanpaModal)} tidak dihitung '
            'untungnya, karena harga modalnya tidak diketahui.',
            jenis: JenisPesan.peringatan,
          ),
        if (angka.bermodalNol != 0)
          Pesan(
            'Barang dengan harga beli Rp\u00a00 terjual '
            '${tulisRupiah(angka.bermodalNol)}. Kalau barangnya tidak gratis, '
            'isi harga belinya supaya untung berikutnya tepat.',
            jenis: JenisPesan.peringatan,
          ),
      ],
    );
  }
}

class KartuCaraBayar extends StatelessWidget {
  const KartuCaraBayar(this.laporan, {super.key});

  final LaporanPenjualan laporan;

  @override
  Widget build(BuildContext context) => laporan.perCara.isEmpty
      ? const SizedBox.shrink()
      : Kartu(
          judul: 'Cara bayar',
          isi: [
            for (final c in laporan.perCara)
              BarisNilai(c.nama, tulisRupiah(c.jumlah)),
          ],
        );
}

class KartuTerlaris extends StatelessWidget {
  const KartuTerlaris(this.barang, {super.key});

  final List<BarangTerjual> barang;

  @override
  Widget build(BuildContext context) => barang.isEmpty
      ? const SizedBox.shrink()
      : Kartu(
          judul: 'Barang terlaris',
          isi: [
            for (final b in barang)
              Baris(
                b.nama,
                keterangan: [
                  '${tulisJumlah(b.jumlah)} ${b.satuan ?? ''} terjual'
                      .replaceFirst('  ', ' '),
                  if (b.tanpaModal) 'Harga modal tidak diketahui',
                ].join('\n'),
                akhir: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.32,
                  ),
                  child: Text(
                    tulisRupiah(b.omzet),
                    textAlign: TextAlign.end,
                    style: Huruf.label,
                  ),
                ),
              ),
          ],
        );
}

/// Pecahan yang masih enak dibaca di layar HP.
PecahanMasa pecahanUntuk(Masa masa) => switch (masa.banyakHari) {
  <= 1 => PecahanMasa.jam,
  <= 31 => PecahanMasa.hari,
  <= 366 => PecahanMasa.bulan,
  _ => PecahanMasa.tahun,
};

enum _Ukuran { omzet, untung, transaksi }

class KartuGrafik extends StatefulWidget {
  const KartuGrafik(this.laporan, {super.key, required this.pecah});

  final LaporanPenjualan laporan;
  final PecahanMasa pecah;

  @override
  State<KartuGrafik> createState() => _KartuGrafikState();
}

class _KartuGrafikState extends State<KartuGrafik> {
  _Ukuran _ukuran = _Ukuran.omzet;

  @override
  Widget build(BuildContext context) {
    var isi = widget.laporan.perMasa;
    if (widget.pecah == PecahanMasa.jam) {
      // Jam sebelum buka dan setelah tutup tidak perlu digambar.
      final awal = isi.indexWhere((m) => m.nota > 0);
      final akhir = isi.lastIndexWhere((m) => m.nota > 0);
      isi = awal < 0 ? const [] : isi.sublist(awal, akhir + 1);
    }
    if (!isi.any((m) => m.nota > 0)) return const SizedBox.shrink();
    final adaUntung = isi.first.untung != null;
    final nama = {
      _Ukuran.omzet: 'Omzet',
      if (adaUntung) _Ukuran.untung: 'Untung',
      _Ukuran.transaksi: 'Transaksi',
    };
    final ukuran = nama.containsKey(_ukuran) ? _ukuran : _Ukuran.omzet;
    return Kartu(
      judul: switch (widget.pecah) {
        PecahanMasa.jam => 'Per jam',
        PecahanMasa.hari => 'Per hari',
        PecahanMasa.bulan => 'Per bulan',
        PecahanMasa.tahun => 'Per tahun',
      },
      isi: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              Pilihan(
                daftar: nama,
                terpilih: ukuran,
                dipilih: (u) => setState(() => _ukuran = u),
              ),
              GrafikBatang(
                nama: nama[ukuran]!,
                batang: [
                  for (final m in isi)
                    (
                      nama: tulisPotongan(m.masa, widget.pecah),
                      nilai: switch (ukuran) {
                        _Ukuran.omzet => m.omzet,
                        _Ukuran.untung => m.untung!,
                        _Ukuran.transaksi => m.transaksi,
                      },
                    ),
                ],
                tulis: ukuran == _Ukuran.transaksi
                    ? (n) => '$n transaksi'
                    : tulisRupiah,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Keterangan untuk waktu yang tidak ada notanya.
class TanpaNota extends StatelessWidget {
  const TanpaNota(this.teks, {super.key});

  final String teks;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Text(teks, style: Huruf.isi, textAlign: TextAlign.center),
  );
}

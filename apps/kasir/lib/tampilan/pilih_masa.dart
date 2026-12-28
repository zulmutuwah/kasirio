import 'package:inti_dart/inti_dart.dart';
import 'package:material_ui/material_ui.dart';

import 'dialog.dart';
import 'pilihan.dart';
import 'tema.dart';
import 'tombol.dart';
import 'waktu.dart';
import 'warna.dart';

enum RentangMasa {
  hariIni('Hari ini'),
  kemarin('Kemarin'),
  tujuhHari('7 hari'),
  tigaPuluhHari('30 hari'),
  bulanIni('Bulan ini'),
  tanggal('Pilih tanggal');

  const RentangMasa(this.nama);

  final String nama;
}

/// Waktu yang dipilih di laporan. Selain [RentangMasa.tanggal], isinya ikut
/// berganti saat harinya berganti.
class WaktuLaporan {
  const WaktuLaporan(this.rentang) : _masa = null;

  const WaktuLaporan.tanggal(Masa masa)
    : rentang = RentangMasa.tanggal,
      _masa = masa;

  final RentangMasa rentang;
  final Masa? _masa;

  Masa masa(DateTime hariIni) {
    DateTime mundur(int hari) =>
        DateTime(hariIni.year, hariIni.month, hariIni.day - hari);
    return switch (rentang) {
      RentangMasa.hariIni => Masa.hari(hariIni),
      RentangMasa.kemarin => Masa.hari(mundur(1)),
      RentangMasa.tujuhHari => Masa.antara(mundur(6), hariIni),
      RentangMasa.tigaPuluhHari => Masa.antara(mundur(29), hariIni),
      RentangMasa.bulanIni => Masa.antara(
        DateTime(hariIni.year, hariIni.month),
        hariIni,
      ),
      RentangMasa.tanggal => _masa!,
    };
  }
}

/// Tombol rentang waktu di atas laporan.
class PilihMasa extends StatelessWidget {
  const PilihMasa({
    super.key,
    required this.terpilih,
    required this.hariIni,
    required this.dipilih,
    this.satuHari = false,
  });

  final WaktuLaporan terpilih;
  final DateTime hariIni;
  final ValueChanged<WaktuLaporan> dipilih;

  /// Hanya satu tanggal, bukan rentang.
  final bool satuHari;

  @override
  Widget build(BuildContext context) => Pilihan(
    daftar: {
      for (final r in RentangMasa.values)
        if (!satuHari ||
            r == RentangMasa.hariIni ||
            r == RentangMasa.kemarin ||
            r == RentangMasa.tanggal)
          r: r == RentangMasa.tanggal && terpilih.rentang == r
              ? tulisMasa(terpilih.masa(hariIni))
              : r.nama,
    },
    terpilih: terpilih.rentang,
    dipilih: (r) async {
      if (r != RentangMasa.tanggal) return dipilih(WaktuLaporan(r));
      final masa = await bukaDialog<Masa>(
        context,
        judul: satuHari ? 'Pilih tanggal' : 'Pilih rentang tanggal',
        isi: (_) => _Kalender(
          hariIni: hariIni,
          awal: terpilih.masa(hariIni),
          satuHari: satuHari,
        ),
      );
      if (masa != null) dipilih(WaktuLaporan.tanggal(masa));
    },
    sebaris: true,
  );
}

class _Kalender extends StatefulWidget {
  const _Kalender({
    required this.hariIni,
    required this.awal,
    required this.satuHari,
  });

  final DateTime hariIni;
  final Masa awal;
  final bool satuHari;

  @override
  State<_Kalender> createState() => _KalenderState();
}

class _KalenderState extends State<_Kalender> {
  late Masa _masa = widget.awal;
  late DateTime _bulan = DateTime(
    _masa.hariTerakhir.year,
    _masa.hariTerakhir.month,
  );

  /// Tekanan berikutnya menentukan tanggal terakhirnya.
  bool _menungguAkhir = false;

  void _tekan(DateTime hari) => setState(() {
    if (_menungguAkhir) {
      final awal = _masa.mulai;
      _masa = hari.isBefore(awal)
          ? Masa.antara(hari, awal)
          : Masa.antara(awal, hari);
      _menungguAkhir = false;
    } else {
      _masa = Masa.hari(hari);
      _menungguAkhir = !widget.satuHari;
    }
  });

  void _geser(int bulan) =>
      setState(() => _bulan = DateTime(_bulan.year, _bulan.month + bulan));

  @override
  Widget build(BuildContext context) {
    final banyak = Masa.bulan(_bulan.year, _bulan.month).banyakHari;
    final kosong = _bulan.weekday - DateTime.monday;
    final bulanIni = DateTime(widget.hariIni.year, widget.hariIni.month);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => _geser(-1),
              tooltip: 'Bulan sebelumnya',
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                tulisBulan(_bulan),
                textAlign: TextAlign.center,
                style: Huruf.baris,
              ),
            ),
            IconButton(
              onPressed: _bulan.isBefore(bulanIni) ? () => _geser(1) : null,
              tooltip: 'Bulan berikutnya',
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        ExcludeSemantics(
          child: Row(
            children: [
              for (final h in ['Sn', 'Sl', 'Rb', 'Km', 'Jm', 'Sb', 'Mg'])
                Expanded(
                  child: Text(
                    h,
                    textAlign: TextAlign.center,
                    textScaler: TextScaler.noScaling,
                    style: Huruf.keterangan,
                  ),
                ),
            ],
          ),
        ),
        Column(
          children: [
            for (var pekan = 0; pekan * 7 < kosong + banyak; pekan++)
              Row(
                children: [
                  for (var i = pekan * 7 - kosong + 1, n = 0; n < 7; i++, n++)
                    Expanded(
                      child: i < 1 || i > banyak
                          ? const SizedBox(height: 44)
                          : _tanggal(DateTime(_bulan.year, _bulan.month, i)),
                    ),
                ],
              ),
          ],
        ),
        Text(
          _menungguAkhir
              ? '${tulisMasa(_masa)}. Tekan tanggal terakhirnya, atau langsung '
                    'tampilkan.'
              : tulisMasa(_masa),
          style: Huruf.keterangan,
        ),
        Tombol('Tampilkan', ditekan: () => Navigator.of(context).pop(_masa)),
      ],
    );
  }

  Widget _tanggal(DateTime hari) {
    final bisa = !hari.isAfter(widget.hariIni);
    final ujung = hari == _masa.mulai || hari == _masa.hariTerakhir;
    final dalam =
        !hari.isBefore(_masa.mulai) && !hari.isAfter(_masa.hariTerakhir);
    return Semantics(
      button: true,
      enabled: bisa,
      selected: dalam,
      label: tulisTanggal(hari),
      excludeSemantics: true,
      onTap: bisa ? () => _tekan(hari) : null,
      child: Material(
        color: ujung
            ? Warna.navy
            : dalam
            ? Warna.sekunder
            : Colors.transparent,
        borderRadius: sudutTombol,
        child: InkWell(
          onTap: bisa ? () => _tekan(hari) : null,
          borderRadius: sudutTombol,
          child: SizedBox(
            height: 44,
            child: Center(
              child: Text(
                '${hari.day}',
                textScaler: MediaQuery.textScalerOf(context)
                    .clamp(maxScaleFactor: 1.5),
                style: Huruf.label.copyWith(
                  color: ujung
                      ? Colors.white
                      : bisa
                      ? Warna.teks
                      : Warna.garisIsian,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

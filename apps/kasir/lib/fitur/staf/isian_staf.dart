import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/umum.dart';
import '../../data/tabel/staf.dart';
import '../../tampilan/tampilan.dart';

/// Isi dialog Tambah staf dan Ubah staf.
class IsianStaf extends ConsumerStatefulWidget {
  const IsianStaf({
    super.key,
    required this.tempat,
    required this.pelaku,
    this.staf,
  });

  final Tempat tempat;
  final Pelaku pelaku;

  /// Kosong berarti staf baru.
  final Staf? staf;

  @override
  ConsumerState<IsianStaf> createState() => _IsianStafState();
}

class _IsianStafState extends ConsumerState<IsianStaf> {
  late final _nama = TextEditingController(text: widget.staf?.nama);
  final _pin = TextEditingController();
  late Peran _peran = widget.staf?.peran ?? Peran.kasir;
  String? _salahNama;
  String? _salahPin;
  bool _menyimpan = false;

  @override
  void dispose() {
    _nama.dispose();
    _pin.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    final pin = _pin.text;
    setState(() {
      _salahNama = _nama.text.trim().isEmpty ? 'Isi nama staf dulu.' : null;
      _salahPin = pin.isEmpty || pinSah(pin)
          ? null
          : 'PIN harus 4 sampai 6 angka.';
    });
    if (_salahNama != null || _salahPin != null) return;

    final simpanan = ref.read(penyediaSimpananStaf);
    final pinBaru = pin.isEmpty ? null : pin;
    await _jalankan(
      () => widget.staf == null
          ? simpanan.tambah(
              widget.tempat,
              widget.pelaku,
              nama: _nama.text,
              peran: _peran,
              pin: pinBaru,
            )
          : simpanan.ubah(
              widget.tempat,
              widget.pelaku,
              widget.staf!.id,
              nama: _nama.text,
              peran: _peran,
              pin: pinBaru,
            ),
      'Staf disimpan.',
    );
  }

  Future<void> _aturAktif() {
    final staf = widget.staf!;
    return _jalankan(
      () => ref
          .read(penyediaSimpananStaf)
          .aturAktif(widget.tempat, widget.pelaku, staf.id, aktif: !staf.aktif),
      '${staf.nama} ${staf.aktif ? 'dinonaktifkan' : 'diaktifkan'}.',
    );
  }

  Future<void> _jalankan(
    Future<void> Function() tindakan,
    String berhasil,
  ) async {
    if (_menyimpan) return;
    setState(() => _menyimpan = true);
    try {
      await tindakan();
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _salahNama = switch (e) {
          TidakBisaDisimpan(:final pesan) => pesan,
          _ => 'Belum tersimpan. Coba lagi.',
        };
      });
      return;
    }
    if (!mounted) return;
    kabari(context, berhasil);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final staf = widget.staf;
    final punyaPin = staf?.pinHash != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Isian(
          label: 'Nama',
          pengendali: _nama,
          besarkanKata: true,
          salah: _salahNama,
          berubah: (_) {
            if (_salahNama != null) setState(() => _salahNama = null);
          },
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            Text('Tugas', style: Huruf.label),
            Pilihan(
              daftar: {
                for (final p in const [
                  Peran.kasir,
                  Peran.adminStok,
                  Peran.pengelola,
                ])
                  p: p.nama,
              },
              terpilih: _peran,
              dipilih: (p) => setState(() => _peran = p),
            ),
          ],
        ),
        Isian(
          label: punyaPin ? 'PIN baru (boleh kosong)' : 'PIN (boleh kosong)',
          pengendali: _pin,
          rahasia: true,
          papanKetik: TextInputType.number,
          penyaring: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(pinTerpanjang),
          ],
          salah: _salahPin,
          keterangan: pinMudahDitebak(_pin.text)
              ? 'PIN ini mudah ditebak orang lain.'
              : punyaPin
              ? '4 sampai 6 angka. Kosong berarti PIN lamanya tetap.'
              : '4 sampai 6 angka. Tanpa PIN, siapa pun bisa masuk memakai '
                    'nama ini.',
          berubah: (_) => setState(() => _salahPin = null),
        ),
        Tombol(
          _menyimpan ? 'Menyimpan...' : 'Simpan',
          ditekan: _menyimpan ? null : _simpan,
        ),
        if (staf != null)
          Tombol(
            staf.aktif ? 'Nonaktifkan' : 'Aktifkan',
            jenis: staf.aktif ? JenisTombol.bahaya : JenisTombol.sekunder,
            ditekan: _menyimpan ? null : _aturAktif,
          ),
      ],
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/minta_pin.dart';
import '../../aplikasi/penyedia.dart';
import '../../aplikasi/penyedia_cadangan.dart';
import '../../data/cadangan/berkas_cadangan.dart';
import '../../data/cadangan/ruang_nota.dart';
import '../../data/data_kasirio.dart';
import '../../data/simpanan/simpanan_pin.dart';
import '../../data/simpanan/umum.dart';
import '../../data/tabel/staf.dart';
import '../../perangkat/berkas.dart';
import '../../tampilan/tampilan.dart';

const _sandiTerpendek = 8;

/// Hasil memastikan yang meminta adalah pemilik. [bukti] kosong kalau pemilik
/// belum punya PIN.
typedef IzinCadangan = ({BuktiPemilik? bukti});

/// Kosong kalau dibatalkan atau bukan pemilik.
Future<IzinCadangan?> mintaIzinCadangan(
  BuildContext context,
  WidgetRef ref, {
  required Tempat tempat,
  required Staf petugas,
}) async {
  final pemilik = await ref.read(penyediaSimpananPin).pemilik(tempat);
  if (!context.mounted) return null;
  if (pemilik.pinHash == null && petugas.peran == Peran.pemilik) {
    return (bukti: null);
  }
  final bukti = await mintaPinPemilik(
    context,
    ref,
    tempat,
    untuk: 'menyimpan cadangan',
  );
  return bukti == null ? null : (bukti: bukti);
}

/// Meminta PIN pemilik kalau ada, lalu menyimpan atau membagikan cadangan.
Future<void> bukaSimpanCadangan(
  BuildContext context,
  WidgetRef ref, {
  required Tempat tempat,
  required Staf petugas,
}) async {
  final izin = await mintaIzinCadangan(
    context,
    ref,
    tempat: tempat,
    petugas: petugas,
  );
  if (izin == null || !context.mounted) return;
  final kabar = await bukaDialog<String>(
    context,
    judul: 'Simpan cadangan',
    isi: (_) => _IsianCadangan(
      tempat: tempat,
      pelaku: Pelaku(petugas.id),
      bukti: izin.bukti,
    ),
  );
  if (kabar != null && context.mounted) kabari(context, kabar);
}

/// Misalnya "Kasirio Toko Kenanga 2026-12-27 15.04.kasirio". Huruf yang tidak
/// diterima di nama file dibuang.
String namaFileCadangan(String toko, DateTime waktu) {
  final w = waktu.toLocal();
  String dua(int angka) => '$angka'.padLeft(2, '0');
  final nama = toko
      .replaceAll(RegExp('[^A-Za-z0-9 -]'), ' ')
      .replaceAll(RegExp(' +'), ' ')
      .trim();
  final pendek = nama.length > 40 ? nama.substring(0, 40).trim() : nama;
  return [
        'Kasirio',
        if (pendek.isNotEmpty) pendek,
        '${w.year}-${dua(w.month)}-${dua(w.day)}',
        '${dua(w.hour)}.${dua(w.minute)}',
      ].join(' ') +
      akhiranCadangan;
}

class _IsianCadangan extends ConsumerStatefulWidget {
  const _IsianCadangan({
    required this.tempat,
    required this.pelaku,
    required this.bukti,
  });

  final Tempat tempat;
  final Pelaku pelaku;
  final BuktiPemilik? bukti;

  @override
  ConsumerState<_IsianCadangan> createState() => _IsianCadanganState();
}

class _IsianCadanganState extends ConsumerState<_IsianCadangan> {
  final _sandi = TextEditingController();
  final _ulang = TextEditingController();
  bool _kunci = false;
  bool _bekerja = false;
  String? _salahSandi;
  String? _salahUlang;
  String? _gagal;

  @override
  void dispose() {
    _sandi.dispose();
    _ulang.dispose();
    super.dispose();
  }

  bool _periksaSandi() {
    if (!_kunci) return true;
    setState(() {
      _salahSandi = _sandi.text.length < _sandiTerpendek
          ? 'Isi paling sedikit $_sandiTerpendek huruf atau angka.'
          : null;
      _salahUlang = _salahSandi == null && _sandi.text != _ulang.text
          ? 'Kata sandinya tidak sama. Ketik ulang.'
          : null;
    });
    return _salahSandi == null && _salahUlang == null;
  }

  Future<void> _simpan({required bool bagikan}) async {
    if (_bekerja || !_periksaSandi()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _bekerja = true;
      _gagal = null;
    });
    // Dibaca sekarang, karena dialognya bisa ditutup selagi bekerja.
    final simpanan = ref.read(penyediaSimpananCadangan);
    final data = ref.read(penyediaData).requireValue;
    final toko = ref.read(penyediaSimpananToko);
    final jendela = ref.read(penyediaJendelaBerkas);
    final kirim = ref.read(penyediaBagikanFile);
    final navigator = Navigator.of(context);
    final sandi = _kunci ? _sandi.text : null;
    String? gagal;
    var selesai = false;
    try {
      await simpanan.pastikanBoleh(widget.tempat, widget.pelaku, widget.bukti);
      final tempat = await ref.read(penyediaTempatCadangan.future);
      final waktu = data.sekarang();
      final nama = namaFileCadangan(
        (await toko.toko(widget.tempat)).nama,
        waktu,
      );
      try {
        final jadi = await tempat.buat(
          nama: nama,
          waktu: waktu,
          kataSandi: sandi,
        );
        if (jadi == null) throw StateError('Toko tidak ditemukan.');
        final ukuran = await jadi.file.length();
        selesai = bagikan
            ? await kirim(jadi.file.path)
            : await jendela!.simpan(jadi.file, nama: nama);
        if (selesai) {
          await simpanan.catatDisimpan(
            widget.tempat,
            widget.pelaku,
            widget.bukti,
            waktu: jadi.waktu,
            namaFile: nama,
            ukuran: ukuran,
          );
        }
      } finally {
        await tempat.buangSementara();
      }
    } on TidakBisaDisimpan catch (e) {
      gagal = e.pesan;
    } on Object catch (e) {
      final penuh = karenaPenuh(e) || (e is GagalBerkas && e.penuh);
      gagal = penuh
          ? 'Ruangnya tidak cukup. Kosongkan sebagian, atau pilih tempat lain.'
          : 'Cadangan belum tersimpan. Data toko tetap aman. Coba lagi.';
    }
    if (!mounted) return;
    if (selesai && gagal == null) {
      navigator.pop(
        bagikan
            ? 'Cadangan dibagikan. Pastikan kirimannya sampai.'
            : 'Cadangan tersimpan. Pindahkan juga ke tempat lain.',
      );
      return;
    }
    setState(() {
      _bekerja = false;
      _gagal = gagal;
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      Text(
        'File ini berisi seluruh data toko: nota, harga modal, nama dan nomor '
        'HP pelanggan, dan PIN yang sudah diacak. Jangan kirim ke orang yang '
        'tidak Anda percaya.',
        style: Huruf.isi,
      ),
      Kartu(
        isi: [
          BarisSaklar(
            'Kunci dengan kata sandi',
            keterangan: 'Disarankan kalau dikirim lewat WhatsApp atau email',
            nyala: _kunci,
            diubah: _bekerja
                ? null
                : (nyala) => setState(() {
                    _kunci = nyala;
                    _salahSandi = null;
                    _salahUlang = null;
                  }),
          ),
        ],
      ),
      if (_kunci) ...[
        Isian(
          label: 'Kata sandi',
          pengendali: _sandi,
          rahasia: true,
          salah: _salahSandi,
          keterangan: 'Paling sedikit $_sandiTerpendek huruf atau angka',
        ),
        Isian(
          label: 'Ulangi kata sandi',
          pengendali: _ulang,
          rahasia: true,
          salah: _salahUlang,
        ),
        const Pesan(
          'Catat kata sandinya. Kalau lupa, cadangan ini tidak bisa dibuka '
          'siapa pun, termasuk Kasirio.',
          jenis: JenisPesan.peringatan,
        ),
      ],
      if (_gagal != null) Pesan(_gagal!),
      Tombol(
        _bekerja ? 'Menyiapkan cadangan...' : 'Simpan ke file',
        ditekan: _bekerja ? null : () => _simpan(bagikan: false),
      ),
      Tombol(
        'Bagikan',
        jenis: JenisTombol.sekunder,
        ditekan: _bekerja ? null : () => _simpan(bagikan: true),
      ),
    ],
  );
}

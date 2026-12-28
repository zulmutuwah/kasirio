import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../../aplikasi/penyedia_bayar.dart';
import '../../../aplikasi/penyedia_kasir.dart';
import '../../../aplikasi/sambungan_pesanan.dart';
import '../../../data/data_kasirio.dart';
import '../../../data/hitungan_keranjang.dart';
import '../../../data/simpanan/simpanan_cara_bayar.dart';
import '../../../data/simpanan/simpanan_keranjang.dart';
import '../../../data/simpanan/simpanan_nota.dart';
import '../../../data/simpanan/umum.dart';
import '../../../data/tabel/pembayaran.dart';
import '../../../data/tabel/umum.dart';
import '../../../tampilan/tampilan.dart';
import '../../pelanggan/pilih_pelanggan.dart';
import '../bagian/rincian_total.dart';
import '../kendali_keranjang.dart';
import 'layar_selesai.dart';
import 'rencana_bayar.dart';

/// Menerima pembayaran sampai notanya tersimpan.
///
/// Tunai sudah terisi uang pas, jadi pembeli dengan uang pas cukup satu
/// ketukan.
class LayarBayar extends ConsumerStatefulWidget {
  const LayarBayar({
    super.key,
    required this.tempat,
    required this.petugas,
    required this.siap,
  });

  final Tempat tempat;
  final Staf petugas;
  final KeranjangSiap siap;

  @override
  ConsumerState<LayarBayar> createState() => _LayarBayarState();
}

const _bagiDua = 'dua';
const _kasbon = 'kasbon';

/// Kunci pilihan tempo yang diketik sendiri.
const _tempoLain = -1;

class _LayarBayarState extends ConsumerState<LayarBayar> {
  /// Dibuat sekali, supaya mengulang simpan tidak membuat nota kedua.
  final _notaId = idBaru();

  late final _uang = _isi(widget.siap.total.total);
  final _pertama = TextEditingController();
  final _kedua = TextEditingController();
  final _uangMuka = TextEditingController();
  final _hari = TextEditingController();
  late TextEditingController _aktif = _uang;

  CaraMelunasi _melunasi = CaraMelunasi.satu;
  String? _caraSatu;
  String? _caraKedua;
  String? _caraUangMuka;

  /// Jumlah kedua mengikuti sisanya sampai kasir mengetik sendiri.
  bool _keduaDiketik = false;
  int _tempo = 0;

  /// Yang terakhir digambar.
  late int _total = widget.siap.total.total;

  bool _menyimpan = false;
  String? _gagal;

  /// Isi keranjang saat disimpan, karena keranjangnya kosong lebih dulu
  /// daripada layar ini tertutup.
  IsiKeranjang? _disimpan;

  static TextEditingController _isi(int jumlah) {
    final pengendali = TextEditingController();
    _tulis(pengendali, jumlah);
    return pengendali;
  }

  /// Isinya terpilih semua, supaya ketikan berikutnya menggantikannya.
  static void _tulis(TextEditingController pengendali, int jumlah) {
    pengendali.text = jumlah == 0 ? '' : tulisAngka(jumlah);
    _pilihSemua(pengendali);
  }

  static void _pilihSemua(TextEditingController pengendali) =>
      pengendali.selection = TextSelection(
        baseOffset: 0,
        extentOffset: pengendali.text.length,
      );

  @override
  void dispose() {
    for (final p in [_uang, _pertama, _kedua, _uangMuka, _hari]) {
      p.dispose();
    }
    super.dispose();
  }

  void _ubah(VoidCallback tindakan) => setState(() {
    tindakan();
    _gagal = null;
  });

  void _pilihCara(String pilihan) => _ubah(() {
    switch (pilihan) {
      case _bagiDua:
        _melunasi = CaraMelunasi.dua;
        _aktif = _pertama;
      case _kasbon:
        _melunasi = CaraMelunasi.kasbon;
        _aktif = _uangMuka;
      default:
        _melunasi = CaraMelunasi.satu;
        _caraSatu = pilihan;
        _aktif = _uang;
        _tulis(_uang, _total);
    }
  });

  /// Uang yang sudah diterima menjadi uang muka.
  void _sisaJadiKasbon() => _ubah(() {
    _melunasi = CaraMelunasi.kasbon;
    _caraUangMuka = _caraSatu;
    _tulis(_uangMuka, bacaUang(_uang.text) ?? 0);
    _aktif = _uangMuka;
  });

  void _pilihPelanggan(String? terpilih) => unawaited(
    bukaDialog<void>(
      context,
      judul: 'Pelanggan',
      isi: (_) => PilihPelanggan(
        tempat: widget.tempat,
        pelaku: Pelaku(widget.petugas.id),
        terpilih: terpilih,
        dipilih: (id) {
          ref.read(penyediaKeranjang.notifier).aturPelanggan(id);
          _ubah(() {});
        },
      ),
    ),
  );

  Future<void> _selesaikan(RencanaBayar rencana) async {
    if (_menyimpan || rencana.masalah != null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _menyimpan = true;
      _gagal = null;
      _disimpan = ref.read(penyediaKeranjang).requireValue.isi;
    });
    final pelaku = Pelaku(
      widget.petugas.id,
      disetujuiOleh: widget.siap.disetujuiOleh,
    );
    final setelahBayar = ref.read(penyediaSambunganPesanan).setelahBayar;
    final simpanan = ref.read(penyediaSimpananNota);
    try {
      final nota = await ref
          .read(penyediaKeranjang.notifier)
          .tutupDengan(
            (isi) => simpanan.jual(
              widget.tempat,
              pelaku,
              PermintaanNota(
                id: _notaId,
                isi: isi,
                total: rencana.total,
                bayar: rencana.bayar,
                kasbon: rencana.kasbon,
                tempoHari: rencana.kasbon ? _tempoHari : null,
              ),
              sekalian: setelahBayar == null
                  ? null
                  : (nota) => setelahBayar(widget.tempat, pelaku, nota),
            ),
          );
      if (!mounted) return;
      unawaited(
        Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(builder: (_) => LayarSelesai(nota: nota)),
        ),
      );
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _disimpan = null;
        _gagal = e is TidakBisaDisimpan
            ? '${e.pesan} Notanya belum tersimpan.'
            : 'Notanya belum tersimpan, tetapi keranjangnya masih utuh. Coba '
                  'lagi.';
      });
    }
  }

  int? get _tempoHari => switch (_tempo) {
    0 => null,
    _tempoLain => int.tryParse(_hari.text),
    final hari => hari,
  };

  bool get _tempoSah {
    if (_tempo == 0) return true;
    final hari = _tempoHari;
    return hari != null && hari >= 1 && hari <= tempoTerlama;
  }

  @override
  Widget build(BuildContext context) {
    final pilihan = ref.watch(penyediaPilihanKasir).value;
    final keranjang = ref.watch(penyediaKeranjang).value?.isi;
    final cara = [
      for (final c in ref.watch(penyediaCaraBayar).value ?? const <CaraBayar>[])
        if (c.aktif) c,
    ];
    final isi = _disimpan ?? keranjang ?? widget.siap.isi;
    final total = pilihan == null
        ? widget.siap.total
        : isi.total(kelipatan: pilihan.pembulatan);
    _total = total.total;
    final keadaan = _Keadaan(
      isi: isi,
      total: total,
      cara: cara,
      bolehKasbon: pilihan?.kasbon ?? false,
    );
    final rencana = _rencana(keadaan);
    final hp = layarHp(context);

    final bayar = SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (hp) _AngkaBesar('Total', total.total),
          if (total.total == 0)
            Text('Tidak ada yang perlu dibayar.', style: Huruf.isi)
          else if (cara.isNotEmpty)
            ..._pembayaran(keadaan, rencana),
        ],
      ),
    );
    final kaki = _Kaki(
      rencana: rencana,
      menyimpan: _menyimpan,
      gagal: _gagal,
      selesaikan: () => _selesaikan(rencana),
    );

    return PopScope(
      canPop: !_menyimpan,
      child: Scaffold(
        appBar: AppBar(title: const Text('Bayar')),
        bottomNavigationBar: hp ? kaki : null,
        body: SafeArea(
          child: AbsorbPointer(
            absorbing: _menyimpan,
            child: hp
                ? bayar
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _Rincian(isi, total: total)),
                      const VerticalDivider(width: 1, color: Warna.garis),
                      SizedBox(
                        width: 480,
                        child: ColoredBox(
                          color: Warna.permukaan,
                          child: Column(
                            children: [
                              Expanded(child: bayar),
                              kaki,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  RencanaBayar _rencana(_Keadaan k) {
    final total = k.total.total;
    int baca(TextEditingController p) => bacaUang(p.text) ?? 0;
    final satu = k.pilih(_caraSatu);
    final kedua = k.pilih(_caraKedua, selain: satu);
    final uangMuka = k.pilihTanpaMdr(_caraUangMuka);
    return RencanaBayar(
      total: total,
      melunasi: _melunasi,
      adaPelanggan: k.isi.keranjang.pelangganId != null,
      tempoSah: _melunasi != CaraMelunasi.kasbon || _tempoSah,
      isi: switch (_melunasi) {
        CaraMelunasi.satu => [
          if (satu != null) (satu, satu.tunai ? baca(_uang) : total),
        ],
        CaraMelunasi.dua => [
          if (satu != null && kedua != null) ...[
            (satu, baca(_pertama)),
            (kedua, baca(_kedua)),
          ],
        ],
        CaraMelunasi.kasbon => [
          if (uangMuka != null) (uangMuka, baca(_uangMuka)),
        ],
      },
    );
  }

  List<Widget> _pembayaran(_Keadaan k, RencanaBayar rencana) {
    final satu = k.pilih(_caraSatu);
    return [
      Pilihan<String>(
        daftar: {
          for (final c in k.cara) c.id: c.nama,
          if (k.bolehKasbon) _kasbon: JenisBayar.kasbon.nama,
          if (k.cara.length > 1) _bagiDua: 'Bagi dua',
        },
        terpilih: switch (_melunasi) {
          CaraMelunasi.satu => satu?.id,
          CaraMelunasi.dua => _bagiDua,
          CaraMelunasi.kasbon => _kasbon,
        },
        dipilih: _pilihCara,
      ),
      ...switch (_melunasi) {
        CaraMelunasi.satu =>
          satu!.tunai ? _tunai(k, rencana) : [_petunjuk(satu, rencana.total)],
        CaraMelunasi.dua => _dua(k, rencana),
        CaraMelunasi.kasbon => _isianKasbon(k, rencana),
      },
    ];
  }

  Widget _petunjuk(CaraBayar cara, int total) => Text(switch (cara.jenis) {
    JenisBayar.qris =>
      'Minta pembeli membayar ${tulisRupiah(total)} dengan QRIS toko. '
          'Selesaikan setelah uangnya masuk.',
    JenisBayar.transfer =>
      'Minta pembeli mentransfer ${tulisRupiah(total)}. Selesaikan setelah '
          'uangnya masuk.',
    JenisBayar.kartu =>
      'Gesek atau tempelkan kartu di mesin EDC sebesar '
          '${tulisRupiah(total)}. Selesaikan setelah berhasil.',
    _ =>
      'Terima ${tulisRupiah(total)} lewat ${cara.nama}. Selesaikan setelah '
          'uangnya masuk.',
  }, style: Huruf.isi);

  List<Widget> _tunai(_Keadaan k, RencanaBayar rencana) => [
    _uangIsian('Uang diterima', _uang, langsungIsi: !layarHp(context)),
    SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 8,
        children: [
          for (final (nama, jumlah) in [
            ('Uang pas', rencana.total),
            for (final u in uangCepat(rencana.total)) (tulisAngka(u), u),
          ])
            Tombol(
              nama,
              jenis: JenisTombol.sekunder,
              penuh: false,
              ditekan: () => _ubah(() {
                _tulis(_uang, jumlah);
                _aktif = _uang;
              }),
            ),
        ],
      ),
    ),
    _papan(),
    if (k.bolehKasbon && rencana.sisa > 0 && rencana.sisa < rencana.total)
      Tombol(
        'Catat sisa ${tulisRupiah(rencana.sisa)} sebagai kasbon',
        jenis: JenisTombol.garis,
        ditekan: _sisaJadiKasbon,
      ),
  ];

  List<Widget> _dua(_Keadaan k, RencanaBayar rencana) {
    final satu = k.pilih(_caraSatu)!;
    final kedua = k.pilih(_caraKedua, selain: satu)!;
    final daftar = {for (final c in k.cara) c.id: c.nama};
    return [
      IsianDropdown<String>(
        label: 'Cara pertama',
        contoh: 'Pilih',
        daftar: daftar,
        terpilih: satu.id,
        // Yang sama dengan cara kedua bertukar tempat.
        dipilih: (id) => _ubah(() {
          _caraKedua = id == kedua.id ? satu.id : kedua.id;
          _caraSatu = id;
        }),
      ),
      _uangIsian('Jumlah pertama', _pertama),
      IsianDropdown<String>(
        label: 'Cara kedua',
        contoh: 'Pilih',
        daftar: daftar,
        terpilih: kedua.id,
        dipilih: (id) => _ubah(() {
          _caraSatu = id == satu.id ? kedua.id : satu.id;
          _caraKedua = id;
        }),
      ),
      _uangIsian('Jumlah kedua', _kedua),
      _papan(),
    ];
  }

  List<Widget> _isianKasbon(_Keadaan k, RencanaBayar rencana) {
    final id = k.isi.keranjang.pelangganId;
    final nama = id == null
        ? null
        : ref.watch(penyediaSatuPelanggan(id)).value?.nama;
    final lama = id == null ? 0 : ref.watch(penyediaSisaKasbon(id)).value ?? 0;
    final uangMuka = k.pilihTanpaMdr(_caraUangMuka);
    return [
      Kartu(
        isi: [
          Baris(
            nama ?? 'Pilih pelanggan',
            keterangan: nama == null
                ? 'Wajib, supaya jelas siapa yang berhutang.'
                : lama > 0
                ? 'Kasbon sekarang ${tulisRupiah(lama)}'
                : 'Belum punya kasbon',
            awal: const Icon(Icons.person_outline, color: Warna.teksKedua),
            ditekan: () => _pilihPelanggan(id),
          ),
        ],
      ),
      IsianDropdown<int>(
        label: 'Jatuh tempo',
        contoh: 'Pilih',
        daftar: const {
          0: 'Tanpa batas',
          7: '7 hari',
          14: '14 hari',
          30: '30 hari',
          _tempoLain: 'Isi sendiri',
        },
        terpilih: _tempo,
        dipilih: (hari) => _ubah(() => _tempo = hari),
      ),
      if (_tempo == _tempoLain)
        Isian(
          label: 'Berapa hari lagi',
          pengendali: _hari,
          contoh: 'Contoh: 45',
          akhiran: 'hari',
          papanKetik: TextInputType.number,
          penyaring: [PenyaringPecahan(utuh: 3, pecahan: 0)],
          berubah: (_) => _ubah(() {}),
        ),
      if (uangMuka != null) ...[
        _uangIsian('Uang muka (boleh kosong)', _uangMuka),
        if (k.tanpaMdr.length > 1 && (bacaUang(_uangMuka.text) ?? 0) > 0)
          IsianDropdown<String>(
            label: 'Uang muka dibayar dengan',
            contoh: 'Pilih',
            daftar: {for (final c in k.tanpaMdr) c.id: c.nama},
            terpilih: uangMuka.id,
            dipilih: (id) => _ubah(() => _caraUangMuka = id),
          ),
        _papan(),
      ],
    ];
  }

  Widget _uangIsian(
    String label,
    TextEditingController pengendali, {
    bool langsungIsi = false,
  }) => Isian(
    key: ValueKey(label),
    label: label,
    pengendali: pengendali,
    awalan: 'Rp',
    contoh: '0',
    langsungIsi: langsungIsi,
    // Memakai PapanAngka. Papan ketik komputer tetap bisa dipakai.
    papanKetik: TextInputType.none,
    penyaring: const [PenyaringRupiah()],
    ditekan: () {
      _pilihSemua(pengendali);
      setState(() => _aktif = pengendali);
    },
    berubah: (_) {
      _aktif = pengendali;
      _diketik();
    },
  );

  Widget _papan() => PapanAngka(pengendali: _aktif, berubah: _diketik);

  void _diketik() => _ubah(() {
    if (_melunasi != CaraMelunasi.dua) return;
    if (_aktif == _kedua) _keduaDiketik = _kedua.text.isNotEmpty;
    if (_aktif != _pertama || _keduaDiketik) return;
    final pertama = bacaUang(_pertama.text) ?? 0;
    _tulis(_kedua, pertama == 0 ? 0 : sisaTagihan(_total, pertama));
  });
}

/// Yang dibaca dari data untuk menggambar layarnya.
class _Keadaan {
  const _Keadaan({
    required this.isi,
    required this.total,
    required this.cara,
    required this.bolehKasbon,
  });

  final IsiKeranjang isi;
  final TotalNota total;

  /// Yang menyala saja.
  final List<CaraBayar> cara;
  final bool bolehKasbon;

  /// Uang muka kasbon tidak bisa memakai cara yang dipotong bank.
  List<CaraBayar> get tanpaMdr => [
    for (final c in cara)
      if (!c.berMdr) c,
  ];

  /// Kalau belum dipilih, atau baru saja dimatikan, yang paling atas.
  CaraBayar? pilih(String? id, {CaraBayar? selain}) =>
      _cari(cara.where((c) => c.id != selain?.id), id);

  CaraBayar? pilihTanpaMdr(String? id) => _cari(tanpaMdr, id);

  static CaraBayar? _cari(Iterable<CaraBayar> daftar, String? id) =>
      daftar.where((c) => c.id == id).firstOrNull ?? daftar.firstOrNull;
}

class _AngkaBesar extends StatelessWidget {
  const _AngkaBesar(this.nama, this.jumlah);

  final String nama;
  final int jumlah;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      spacing: 12,
      children: [
        Text(nama, style: Huruf.judulKartu),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(tulisRupiah(jumlah), style: Huruf.angkaBesar),
          ),
        ),
      ],
    ),
  );
}

/// Kembalian atau yang masih kurang, lalu tombol untuk menyimpan.
class _Kaki extends StatelessWidget {
  const _Kaki({
    required this.rencana,
    required this.menyimpan,
    required this.gagal,
    required this.selesaikan,
  });

  final RencanaBayar rencana;
  final bool menyimpan;
  final String? gagal;
  final VoidCallback selesaikan;

  @override
  Widget build(BuildContext context) {
    final masalah = rencana.masalah;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Warna.permukaan,
        border: Border(top: BorderSide(color: Warna.garis)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              if (gagal != null) Pesan(gagal!),
              if (masalah != null)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    masalah,
                    style: Huruf.label.copyWith(color: Warna.peringatanTeks),
                  ),
                )
              else if (rencana.kasbon)
                _AngkaBesar('Kasbon', rencana.sisa)
              else if (rencana.kembalian > 0)
                _AngkaBesar('Kembalian', rencana.kembalian),
              Tombol(
                menyimpan ? 'Menyimpan...' : 'Selesaikan',
                ditekan: menyimpan || masalah != null ? null : selesaikan,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Isi nota di sebelah pembayaran, khusus layar lebar.
class _Rincian extends StatelessWidget {
  const _Rincian(this.isi, {required this.total});

  final IsiKeranjang isi;
  final TotalNota total;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            _AngkaBesar('Total', total.total),
            Kartu(
              isi: [
                for (final b in isi.baris)
                  Baris(
                    b.nama,
                    keterangan:
                        '${tulisJumlah(b.hitungan.jumlah.perseribu)}'
                        '${b.satuan == null ? '' : ' ${b.satuan}'} x '
                        '${tulisRupiah(b.hitungan.harga)}',
                    akhir: Text(
                      tulisRupiah(b.hitungan.subtotal),
                      style: Huruf.baris,
                    ),
                  ),
              ],
            ),
            RincianTotal(isi, total: total),
          ],
        ),
      ),
    ),
  );
}

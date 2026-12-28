import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;
import 'package:material_ui/material_ui.dart';

import '../../../aplikasi/penyedia_kasir.dart';
import '../../../data/data_kasirio.dart';
import '../../../data/izin.dart';
import '../../../data/simpanan/simpanan_barang.dart';
import '../../../data/simpanan/umum.dart';
import '../../../tampilan/tampilan.dart';
import '../../../data/hitungan_keranjang.dart';
import '../kendali_keranjang.dart';
import 'isian_potongan.dart';

const _pecahan = {
  250: '¼',
  500: '½',
  750: '¾',
  1000: '1',
  1500: '1½',
  2000: '2',
};
const _gram = {100000: '100', 250000: '250', 500000: '500', 1000000: '1.000'};

/// Pilihan cepat untuk satuan yang ditimbang atau diukur, per seribu. Kosong
/// untuk satuan yang dihitung per buah.
Map<int, String> _pilihanCepat(String? satuan) =>
    switch (satuan?.trim().toLowerCase()) {
      'kg' ||
      'kilo' ||
      'kilogram' ||
      'liter' ||
      'ltr' ||
      'l' ||
      'ons' ||
      'meter' ||
      'm' => _pecahan,
      'gram' || 'gr' || 'g' || 'ml' => _gram,
      _ => const {},
    };

bool satuanTimbangan(String satuan) => _pilihanCepat(satuan).isNotEmpty;

/// Jumlah barang, atau uang yang diketik kalau dijual menurut nominal.
class _Banyaknya {
  _Banyaknya({int? jumlah, int? nominal})
    : jumlah = TextEditingController(
        text: jumlah == null || nominal != null ? '' : isiJumlah(jumlah),
      ),
      nominal = TextEditingController(
        text: nominal == null ? '' : tulisAngka(nominal),
      ),
      menurutNominal = nominal != null;

  final TextEditingController jumlah;
  final TextEditingController nominal;
  bool menurutNominal;
  String? salah;

  int? get isiNominal => menurutNominal ? bacaUang(nominal.text) : null;

  int get isiJumlahnya => bacaJumlah(jumlah.text)?.perseribu ?? 0;

  /// Mengisi [salah] kalau belum bisa dipakai.
  bool periksa({required int harga}) {
    salah = menurutNominal
        ? (isiNominal ?? 0) == 0
              ? 'Isi uangnya dulu.'
              : harga == 0
              ? 'Harga barangnya masih kosong. Pakai jumlah saja.'
              : null
        : isiJumlahnya == 0
        ? 'Isi jumlahnya dulu.'
        : null;
    return salah == null;
  }

  void buang() {
    jumlah.dispose();
    nominal.dispose();
  }
}

class _IsianBanyaknya extends StatelessWidget {
  const _IsianBanyaknya(
    this.isi, {
    required this.satuan,
    required this.bolehNominal,
    required this.harga,
    required this.berubah,
    this.selesai,
    this.langsungIsi = false,
  });

  final _Banyaknya isi;
  final String? satuan;
  final bool bolehNominal;
  final int harga;
  final VoidCallback berubah;
  final VoidCallback? selesai;
  final bool langsungIsi;

  @override
  Widget build(BuildContext context) {
    final cepat = _pilihanCepat(satuan);
    final nominal = isi.isiNominal ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        if (bolehNominal)
          Pilihan(
            daftar: const {false: 'Jumlah', true: 'Uang pembeli'},
            terpilih: isi.menurutNominal,
            dipilih: (v) {
              isi
                ..menurutNominal = v
                ..salah = null;
              berubah();
            },
          ),
        if (isi.menurutNominal)
          Isian(
            key: const ValueKey('nominal'),
            label: 'Dibeli seharga',
            pengendali: isi.nominal,
            contoh: 'Contoh: 10.000',
            papanKetik: TextInputType.number,
            penyaring: const [PenyaringRupiah()],
            salah: isi.salah,
            keterangan: nominal > 0 && harga > 0
                ? 'Dapat ${tulisJumlah(hitungBarisNominal(harga: harga, nominal: nominal).jumlah.perseribu)} ${satuan ?? ''}'
                : null,
            langsungIsi: langsungIsi,
            berubah: (_) {
              isi.salah = null;
              berubah();
            },
            selesai: (_) => selesai?.call(),
          )
        else ...[
          Isian(
            key: const ValueKey('jumlah'),
            label: satuan == null ? 'Jumlah' : 'Jumlah ($satuan)',
            pengendali: isi.jumlah,
            contoh: cepat.isEmpty ? null : 'Contoh: 1,5',
            papanKetik: const TextInputType.numberWithOptions(decimal: true),
            penyaring: [PenyaringPecahan.jumlah],
            salah: isi.salah,
            langsungIsi: langsungIsi,
            berubah: (_) {
              isi.salah = null;
              berubah();
            },
            selesai: (_) => selesai?.call(),
          ),
          if (cepat.isNotEmpty)
            Pilihan(
              daftar: cepat,
              terpilih: isi.isiJumlahnya,
              dipilih: (v) {
                isi
                  ..jumlah.text = isiJumlah(v)
                  ..salah = null;
                berubah();
              },
            ),
        ],
      ],
    );
  }
}

class _Tagihan extends StatelessWidget {
  const _Tagihan(this.jumlah);

  final int? jumlah;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      children: [
        Expanded(child: Text('Jadi', style: Huruf.isi)),
        Text(
          jumlah == null ? '-' : tulisRupiah(jumlah!),
          style: Huruf.judulHalaman,
        ),
      ],
    ),
  );
}

/// Isi dialog untuk barang yang ditimbang, sebelum masuk keranjang.
class IsianTimbangan extends ConsumerStatefulWidget {
  const IsianTimbangan({super.key, required this.barang});

  final BarangStok barang;

  @override
  ConsumerState<IsianTimbangan> createState() => _IsianTimbanganState();
}

class _IsianTimbanganState extends ConsumerState<IsianTimbangan> {
  final _banyaknya = _Banyaknya();

  @override
  void dispose() {
    _banyaknya.buang();
    super.dispose();
  }

  void _tambahkan() {
    final barang = widget.barang;
    if (!_banyaknya.periksa(harga: barang.barang.hargaJual)) {
      return setState(() {});
    }
    final kendali = ref.read(penyediaKeranjang.notifier);
    if (_banyaknya.isiNominal case final nominal?) {
      kendali.tambahNominal(barang, nominal);
    } else {
      kendali.tambah(barang, jumlah: _banyaknya.isiJumlahnya);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.barang.barang;
    final jumlah = _banyaknya.isiJumlahnya;
    final potongan = diskonBawaan(b, b.hargaJual);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          [
            '${tulisRupiah(b.hargaJual - potongan)} per ${b.satuan}',
            if (b.stokDihitung)
              'stok ${tulisJumlah(widget.barang.stok)} ${b.satuan}',
          ].join(', '),
          style: Huruf.isi,
        ),
        _IsianBanyaknya(
          _banyaknya,
          satuan: b.satuan,
          harga: b.hargaJual,
          bolehNominal:
              ref.watch(penyediaPilihanKasir).value?.jualNominal ?? false,
          langsungIsi: true,
          berubah: () => setState(() {}),
          selesai: _tambahkan,
        ),
        _Tagihan(
          _banyaknya.menurutNominal
              ? _banyaknya.isiNominal
              : jumlah == 0
              ? null
              : hitungBaris(
                  harga: b.hargaJual,
                  jumlah: Jumlah(jumlah),
                  diskon: DiskonRupiah(potongan),
                ).subtotal,
        ),
        Tombol('Tambahkan', ditekan: _tambahkan),
      ],
    );
  }
}

/// Isi dialog untuk satu baris di keranjang.
class IsianBaris extends ConsumerStatefulWidget {
  const IsianBaris({
    super.key,
    required this.baris,
    required this.petugas,
    required this.barang,
    required this.dihapus,
  });

  final KeranjangBaris baris;
  final Staf petugas;

  /// Kosong untuk "Ketik harga saja".
  final BarangStok? barang;
  final VoidCallback dihapus;

  @override
  ConsumerState<IsianBaris> createState() => _IsianBarisState();
}

class _IsianBarisState extends ConsumerState<IsianBaris> {
  late final _banyaknya = _Banyaknya(
    jumlah: widget.baris.jumlah,
    nominal: widget.baris.nominal,
  );
  late final _harga = TextEditingController(
    text: tulisAngka(widget.baris.harga),
  );
  late final _potongan = PengendaliPotongan(
    persen: widget.baris.diskonPersen,
    rupiah: widget.baris.diskonRupiah,
  );
  late final _catatan = TextEditingController(text: widget.baris.catatan);
  String? _salahHarga;
  String? _salah;

  /// Harga di "Ketik harga saja" memang diketik kasir.
  bool get _bolehHarga =>
      widget.baris.barangId == null || widget.petugas.peran.bolehUbahHarga;

  @override
  void dispose() {
    _banyaknya.buang();
    _harga.dispose();
    _potongan.buang();
    _catatan.dispose();
    super.dispose();
  }

  int get _isiHarga => bacaUang(_harga.text) ?? 0;

  /// Baris menurut isian sekarang. Kosong kalau isiannya belum lengkap.
  KeranjangBaris? _rancangan() {
    final lama = widget.baris;
    final harga = _isiHarga;
    final nominal = _banyaknya.isiNominal;
    final tanpaHarga = lama.barangId == null && harga == 0;
    if (_harga.text.isEmpty || tanpaHarga) return null;
    if (_banyaknya.menurutNominal
        ? (nominal ?? 0) == 0 || harga == 0
        : _banyaknya.isiJumlahnya == 0) {
      return null;
    }
    if (!_banyaknya.menurutNominal && !_potongan.sah(harga)) return null;
    final baru = lama.copyWith(
      harga: harga,
      hargaAsal: Value(
        lama.barangId == null || harga == lama.hargaNormal
            ? null
            : lama.hargaNormal,
      ),
      nominal: Value(nominal),
      jumlah: _banyaknya.menurutNominal ? null : _banyaknya.isiJumlahnya,
      diskonPersen: Value(nominal == null ? _potongan.persen : null),
      diskonRupiah: Value(nominal == null ? _potongan.rupiah : null),
      catatan: Value(bolehKosong(_catatan.text)),
    );
    return nominal == null
        ? baru
        : baru.copyWith(jumlah: baru.hitungan.jumlah.perseribu);
  }

  void _simpan() {
    final harga = _isiHarga;
    setState(() {
      _salah = null;
      _salahHarga =
          _harga.text.isEmpty || widget.baris.barangId == null && harga == 0
          ? 'Isi harganya dulu.'
          : null;
      _banyaknya.periksa(harga: harga);
      _potongan.periksa(harga, untuk: 'harganya');
    });
    final baru = _rancangan();
    if (baru == null) return;
    try {
      ref.read(penyediaKeranjang.notifier).ubah(widget.baris.urutan, baru);
    } on TidakBisaDisimpan catch (e) {
      return setState(() => _salah = e.pesan);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final baris = widget.baris;
    final barang = widget.barang;
    final peran = widget.petugas.peran;
    final bolehNominal =
        baris.nominal != null ||
        barang != null &&
            (ref.watch(penyediaPilihanKasir).value?.jualNominal ?? false);
    void segarkan() => setState(() {});

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        if (_salah case final s?) Pesan(s),
        _IsianBanyaknya(
          _banyaknya,
          satuan: baris.satuan,
          harga: _isiHarga,
          bolehNominal: bolehNominal,
          berubah: segarkan,
          selesai: _simpan,
        ),
        if (_bolehHarga)
          Isian(
            label: baris.satuan == null ? 'Harga' : 'Harga per ${baris.satuan}',
            pengendali: _harga,
            papanKetik: TextInputType.number,
            penyaring: const [PenyaringRupiah()],
            salah: _salahHarga,
            keterangan: baris.barangId == null
                ? null
                : 'Harga biasa ${tulisRupiah(baris.hargaNormal)}. Diganti untuk '
                      'nota ini saja.',
            berubah: (_) => setState(() => _salahHarga = null),
            selesai: (_) => _simpan(),
          ),
        if (_banyaknya.menurutNominal)
          Text('Uang pembeli tidak memakai diskon.', style: Huruf.keterangan)
        else if (peran.bolehDiskon)
          IsianPotongan(
            _potongan,
            label: baris.satuan == null
                ? 'Diskon'
                : 'Diskon per ${baris.satuan}',
            berubah: segarkan,
          ),
        Isian(
          label: 'Catatan (boleh kosong)',
          pengendali: _catatan,
          contoh: 'Contoh: tanpa gula',
        ),
        _Tagihan(_rancangan()?.hitungan.subtotal),
        Tombol('Simpan', ditekan: _simpan),
        if (barang != null)
          Tombol(
            'Tambah baris lain',
            jenis: JenisTombol.garis,
            ditekan: () {
              ref
                  .read(penyediaKeranjang.notifier)
                  .tambah(barang, barisBaru: true);
              Navigator.of(context).pop();
            },
          ),
        Tombol(
          'Hapus dari keranjang',
          jenis: JenisTombol.bahaya,
          ditekan: () {
            Navigator.of(context).pop();
            widget.dihapus();
          },
        ),
      ],
    );
  }
}

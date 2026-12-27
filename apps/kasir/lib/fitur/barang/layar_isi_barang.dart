import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart';
import 'package:material_ui/material_ui.dart';

import '../../aplikasi/penyedia_barang.dart';
import '../../data/data_kasirio.dart';
import '../../data/izin.dart';
import '../../data/simpanan/daftar_barang.dart';
import '../../data/simpanan/simpanan_data_barang.dart';
import '../../data/simpanan/simpanan_kategori.dart';
import '../../data/simpanan/umum.dart';
import '../../tampilan/tampilan.dart';
import 'layar_kategori.dart';
import 'umum.dart';

/// Yang sering dipakai. Satuan lain yang pernah diisi ikut muncul.
const _satuanUmum = [
  'Pcs',
  'Kg',
  'Gram',
  'Liter',
  'Meter',
  'Bungkus',
  'Botol',
  'Kotak',
  'Dus',
  'Lusin',
];

enum _DiskonTetap {
  tidak('Tidak ada'),
  persen('Persen'),
  rupiah('Rupiah');

  const _DiskonTetap(this.nama);

  final String nama;
}

/// Bagian yang bisa ditandai salah, urut dari atas.
enum _Kolom { nama, kode, satuan, hargaBeli, hargaJual, stokAwal, diskon }

/// Menambah atau mengubah barang. Jenis barang lain menyusul di tahap 3.
class LayarIsiBarang extends ConsumerStatefulWidget {
  const LayarIsiBarang({
    super.key,
    required this.tempat,
    required this.petugas,
    this.rincian,
    this.kode,
  });

  final Tempat tempat;
  final Staf petugas;

  /// Kosong berarti barang baru.
  final RincianBarang? rincian;

  /// Kode barang baru yang sudah diketahui, misalnya dari scan.
  final String? kode;

  @override
  ConsumerState<LayarIsiBarang> createState() => _LayarIsiBarangState();
}

class _LayarIsiBarangState extends ConsumerState<LayarIsiBarang> {
  late final Barang? _lama = widget.rincian?.barang;
  late final _nama = TextEditingController(text: _lama?.nama);
  late final _kode = TextEditingController(text: _lama?.kode ?? widget.kode);
  late final _hargaBeli = TextEditingController(
    text: _lihatModal ? isianRupiah(_lama?.hargaBeli) : '',
  );
  late final _hargaJual = TextEditingController(
    text: isianRupiah(_lama?.hargaJual),
  );
  final _untung = TextEditingController();
  final _stokAwal = TextEditingController();
  late final _minimum = TextEditingController(
    text: isianJumlah(_lama?.stokMinimum),
  );
  late final _diskonPersen = TextEditingController(
    text: isianPersen(_lama?.diskonPersen),
  );
  late final _diskonRupiah = TextEditingController(
    text: isianRupiah(_lama?.diskonRupiah),
  );
  late final _rak = TextEditingController(text: _lama?.rak);
  late final _berat = TextEditingController(text: _lama?.beratGram?.toString());
  late final _keterangan = TextEditingController(text: _lama?.keterangan);

  late bool _stokDihitung = _lama?.stokDihitung ?? true;
  late String? _kategoriId = _lama?.kategoriId;
  late String _satuan = _lama?.satuan ?? _satuanUmum.first;
  late _DiskonTetap _diskon = _lama?.diskonPersen != null
      ? _DiskonTetap.persen
      : _lama?.diskonRupiah != null
      ? _DiskonTetap.rupiah
      : _DiskonTetap.tidak;
  late bool _tampil = _lama?.tampilDiKasir ?? true;
  late bool _isianLain =
      _lama != null &&
      (_diskon != _DiskonTetap.tidak ||
          _lama.rak != null ||
          _lama.beratGram != null ||
          _lama.keterangan != null ||
          !_lama.tampilDiKasir);

  List<String> _satuanDipakai = const [];
  final _kunci = {for (final k in _Kolom.values) k: GlobalKey()};
  Map<_Kolom, String> _salah = const {};
  String? _gagal;
  bool _berubah = false;
  bool _menyimpan = false;

  bool get _baru => _lama == null;
  bool get _lihatModal => widget.petugas.peran.bolehLihatModal;

  /// Admin stok mengisi harga beli barang baru, tetapi tidak melihat yang
  /// lama.
  bool get _bolehHargaBeli => _baru || _lihatModal;
  bool get _hargaBeliTerkunci => widget.rincian?.hargaBeliTerkunci ?? false;

  /// Kosong kalau belum diisi atau nol.
  int? get _modal {
    if (!_bolehHargaBeli) return null;
    final harga = bacaRupiah(_hargaBeli.text) ?? 0;
    return harga > 0 ? harga : null;
  }

  @override
  void initState() {
    super.initState();
    _hitungUntung();
    ref.read(penyediaSimpananDataBarang).satuan(widget.tempat).then((semua) {
      if (mounted) setState(() => _satuanDipakai = semua);
    }, onError: (_) {});
  }

  @override
  void dispose() {
    for (final p in [
      _nama,
      _kode,
      _hargaBeli,
      _hargaJual,
      _untung,
      _stokAwal,
      _minimum,
      _diskonPersen,
      _diskonRupiah,
      _rak,
      _berat,
      _keterangan,
    ]) {
      p.dispose();
    }
    super.dispose();
  }

  void _diubah([VoidCallback? ubah]) => setState(() {
    ubah?.call();
    _berubah = true;
    _salah = const {};
    _gagal = null;
  });

  /// Mengisi persen untung dari harga beli dan harga jual.
  void _hitungUntung() {
    final modal = _modal;
    final jual = bacaRupiah(_hargaJual.text);
    final persen = modal == null || jual == null
        ? null
        : persenUntung(hargaJual: jual, modal: modal);
    _untung.text = persen == null ? '' : '$persen';
  }

  /// Mengisi harga jual dari persen untung.
  void _hitungHargaJual() {
    final modal = _modal;
    final persen = bacaPersen(_untung.text);
    if (modal == null || persen == null) return;
    _hargaJual.text = isianRupiah(
      hargaDariUntung(modal: modal, untung: Persen(persen)),
    );
  }

  Map<_Kolom, String> _periksa() {
    final jual = bacaRupiah(_hargaJual.text) ?? 0;
    final stokAwal = bacaJumlah(_stokAwal.text) ?? Jumlah.nol;
    return {
      if (_nama.text.trim().isEmpty) _Kolom.nama: 'Isi nama barang dulu.',
      if (_baru &&
          _stokDihitung &&
          stokAwal > Jumlah.nol &&
          bacaRupiah(_hargaBeli.text) == null)
        _Kolom.hargaBeli:
            'Isi harga beli untuk stok yang ada. Isi 0 kalau gratis.',
      if (jual <= 0) _Kolom.hargaJual: 'Isi harga jual dulu.',
      if (_diskon == _DiskonTetap.persen &&
              (bacaPersen(_diskonPersen.text) ?? 0) > 10000 ||
          _diskon == _DiskonTetap.rupiah &&
              (bacaRupiah(_diskonRupiah.text) ?? 0) > jual)
        _Kolom.diskon: 'Diskon tidak boleh melebihi harga jual.',
    };
  }

  void _tunjukkan(Map<_Kolom, String> salah) {
    setState(() {
      _salah = salah;
      if (salah.containsKey(_Kolom.diskon)) _isianLain = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pertama = _Kolom.values.firstWhere(salah.containsKey);
      final letak = _kunci[pertama]!.currentContext;
      if (letak == null) return;
      Scrollable.ensureVisible(
        letak,
        alignment: 0.2,
        duration: const Duration(milliseconds: 150),
      );
    });
  }

  Future<void> _simpan({bool lagi = false}) async {
    if (_menyimpan) return;
    final salah = _periksa();
    if (salah.isNotEmpty) {
      _tunjukkan(salah);
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _menyimpan = true;
      _gagal = null;
    });
    final berat = bacaRupiah(_berat.text) ?? 0;
    final minimum = bacaJumlah(_minimum.text) ?? Jumlah.nol;
    final diskonPersen = bacaPersen(_diskonPersen.text) ?? 0;
    final diskonRupiah = bacaRupiah(_diskonRupiah.text) ?? 0;
    final isi = IsiBarang(
      nama: _nama.text,
      kode: _kode.text,
      kategoriId: _kategoriId,
      satuan: _satuan,
      hargaBeli: _bolehHargaBeli && !_hargaBeliTerkunci
          ? bacaRupiah(_hargaBeli.text)
          : null,
      hargaJual: bacaRupiah(_hargaJual.text)!,
      stokDihitung: _stokDihitung,
      stokMinimum: _stokDihitung && minimum > Jumlah.nol
          ? minimum.perseribu
          : null,
      diskonPersen: _diskon == _DiskonTetap.persen && diskonPersen > 0
          ? diskonPersen
          : null,
      diskonRupiah: _diskon == _DiskonTetap.rupiah && diskonRupiah > 0
          ? diskonRupiah
          : null,
      rak: _rak.text,
      beratGram: berat > 0 ? berat : null,
      keterangan: _keterangan.text,
      tampilDiKasir: _tampil,
    );
    final simpanan = ref.read(penyediaSimpananDataBarang);
    final pelaku = Pelaku(widget.petugas.id);
    try {
      if (_lama case final lama?) {
        await simpanan.ubah(widget.tempat, pelaku, lama.id, isi);
      } else {
        await simpanan.tambah(
          widget.tempat,
          pelaku,
          isi,
          stokAwal: _stokDihitung
              ? bacaJumlah(_stokAwal.text) ?? Jumlah.nol
              : Jumlah.nol,
        );
      }
    } on Exception catch (e) {
      if (!mounted) return;
      final pesan = pesanGagal(e);
      setState(() => _menyimpan = false);
      if (e is TidakBisaDisimpan && pesan.startsWith('Kode')) {
        _tunjukkan({_Kolom.kode: pesan});
      } else if (e is TidakBisaDisimpan && pesan.contains('nama')) {
        _tunjukkan({_Kolom.nama: pesan});
      } else {
        setState(() => _gagal = pesan);
      }
      return;
    }
    if (!mounted) return;
    kabari(context, '${_nama.text.trim()} disimpan.');
    if (lagi) {
      _kosongkan();
    } else {
      Navigator.of(context).pop();
    }
  }

  /// Kategori, satuan, dan jenisnya dipertahankan, karena barang berikutnya
  /// biasanya sejenis.
  void _kosongkan() {
    for (final p in [
      _nama,
      _kode,
      _hargaBeli,
      _hargaJual,
      _untung,
      _stokAwal,
      _minimum,
      _diskonPersen,
      _diskonRupiah,
      _rak,
      _berat,
      _keterangan,
    ]) {
      p.clear();
    }
    if (!_satuanDipakai.contains(_satuan)) {
      _satuanDipakai = [..._satuanDipakai, _satuan];
    }
    setState(() {
      _menyimpan = false;
      _berubah = false;
      _diskon = _DiskonTetap.tidak;
      _tampil = true;
      _isianLain = false;
      _salah = const {};
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final atas = _kunci[_Kolom.nama]!.currentContext;
      if (atas != null) Scrollable.ensureVisible(atas, alignment: 0.3);
    });
  }

  Future<void> _kategoriBaru() async {
    final id = await bukaTambahKategori(
      context,
      tempat: widget.tempat,
      petugas: widget.petugas,
    );
    if (id != null && mounted) _diubah(() => _kategoriId = id);
  }

  Future<void> _satuanLain() async {
    final satuan = await bukaDialog<String>(
      context,
      judul: 'Satuan lain',
      isi: (_) => const _IsianSatuan(),
    );
    if (satuan == null || !mounted) return;
    // "pcs" dan "Pcs" dianggap sama.
    final sama = _semuaSatuan.where(
      (s) => s.toLowerCase() == satuan.toLowerCase(),
    );
    _diubah(() => _satuan = sama.firstOrNull ?? satuan);
  }

  List<String> get _semuaSatuan =>
      {..._satuanUmum, ..._satuanDipakai, _satuan}.toList();

  Widget _isian(_Kolom kolom, Widget Function(String? salah) buat) =>
      KeyedSubtree(key: _kunci[kolom], child: buat(_salah[kolom]));

  @override
  Widget build(BuildContext context) {
    return JagaPerubahan(
      berubah: _berubah,
      menyimpan: _menyimpan,
      child: Halaman(
        judul: _baru ? 'Tambah barang' : 'Ubah barang',
        isi: [
          _Bagian('Data barang', _dataBarang()),
          _Bagian('Harga', _harga()),
          if (_stokDihitung) _Bagian('Stok', _stok()),
          if (_isianLain)
            _Bagian('Isian lain', _lainnya())
          else
            Tombol(
              'Isian lain',
              jenis: JenisTombol.garis,
              ditekan: () => setState(() => _isianLain = true),
            ),
        ],
        bawah: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            if (_gagal != null) Pesan(_gagal!),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  if (_baru)
                    Expanded(
                      child: Tombol(
                        'Simpan, tambah lagi',
                        jenis: JenisTombol.garis,
                        ditekan: _menyimpan ? null : () => _simpan(lagi: true),
                      ),
                    ),
                  Expanded(
                    child: Tombol(
                      _menyimpan ? 'Menyimpan...' : 'Simpan',
                      ditekan: _menyimpan ? null : _simpan,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _dataBarang() => [
    if (_baru) ...[
      Text('Jenis barang', style: Huruf.label),
      Pilihan(
        daftar: const {true: 'Barang biasa', false: 'Jasa atau tanpa stok'},
        terpilih: _stokDihitung,
        // Isian stok yang disembunyikan tetap diingat, jadi tidak ada yang
        // hilang kalau pilihannya dikembalikan.
        dipilih: (d) => _diubah(() => _stokDihitung = d),
      ),
      Text(
        _stokDihitung
            ? 'Stoknya berkurang setiap terjual.'
            : 'Selalu bisa dijual, misalnya fotokopi atau ongkos pasang.',
        style: Huruf.keterangan,
      ),
    ],
    _isian(
      _Kolom.nama,
      (salah) => Isian(
        label: 'Nama barang',
        pengendali: _nama,
        besarkanKata: true,
        salah: salah,
        berubah: (_) => _diubah(),
      ),
    ),
    _isian(
      _Kolom.kode,
      (salah) => Isian(
        label: 'Kode atau barcode (boleh kosong)',
        pengendali: _kode,
        contoh: 'Dibuatkan kalau kosong',
        penyaring: [
          FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9-]')),
          LengthLimitingTextInputFormatter(kodeTerpanjang),
        ],
        salah: salah,
        berubah: (_) => _diubah(),
      ),
    ),
    IsianDropdown<String?>(
      label: 'Kategori',
      contoh: 'Tanpa kategori',
      daftar: {
        null: 'Tanpa kategori',
        for (final k
            in ref.watch(penyediaKategori).value ?? const <KategoriBarang>[])
          k.kategori.id: k.kategori.nama,
      },
      terpilih: _kategoriId,
      dipilih: (id) => _diubah(() => _kategoriId = id),
      tambah: ('Kategori baru', _kategoriBaru),
    ),
    IsianDropdown<String>(
      label: 'Satuan',
      contoh: 'Pilih satuan',
      daftar: {for (final s in _semuaSatuan) s: s},
      terpilih: _satuan,
      dipilih: (s) => _diubah(() => _satuan = s),
      tambah: ('Satuan lain', _satuanLain),
    ),
  ];

  List<Widget> _harga() {
    final modal = _modal;
    final jual = bacaRupiah(_hargaJual.text) ?? 0;
    return [
      if (_bolehHargaBeli)
        if (_hargaBeliTerkunci)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Harga beli ${tulisRupiah(_lama!.hargaBeli)}',
                style: Huruf.baris,
              ),
              Text(
                'Selama ada stok, harga beli berubah saat barang datang, atau '
                'diperbaiki pemilik di Rincian Barang.',
                style: Huruf.keterangan,
              ),
            ],
          )
        else
          _isian(
            _Kolom.hargaBeli,
            (salah) => IsianRupiah(
              label: _stokDihitung
                  ? 'Harga beli per $_satuan'
                  : 'Modal per $_satuan (boleh kosong)',
              pengendali: _hargaBeli,
              salah: salah,
              berubah: (_) => _diubah(_hitungUntung),
            ),
          ),
      if (modal != null)
        IsianPersen(
          label: 'Untung dari modal (boleh kosong)',
          pengendali: _untung,
          keterangan: 'Mengisi harga jual, dibulatkan ke atas ke Rp 100.',
          berubah: (_) => _diubah(_hitungHargaJual),
        ),
      _isian(
        _Kolom.hargaJual,
        (salah) => IsianRupiah(
          label: 'Harga jual per $_satuan',
          pengendali: _hargaJual,
          keterangan: modal != null && jual >= modal
              ? 'Untung ${tulisRupiah(jual - modal)} per $_satuan'
              : null,
          salah: salah,
          berubah: (_) => _diubah(_hitungUntung),
        ),
      ),
      if (modal != null && jual > 0 && jual < modal)
        const Pesan(
          'Harga jualnya di bawah harga beli, jadi setiap penjualan rugi.',
          jenis: JenisPesan.peringatan,
        ),
    ];
  }

  List<Widget> _stok() => [
    if (_baru)
      _isian(
        _Kolom.stokAwal,
        (salah) => IsianJumlah(
          label: 'Stok yang ada sekarang',
          pengendali: _stokAwal,
          satuan: _satuan,
          salah: salah,
          berubah: (_) => _diubah(),
        ),
      )
    else
      Text(
        'Stok sekarang ${tulisStok(widget.rincian!.stok, _lama!.satuan)}. '
        'Mengubahnya lewat Ubah stok.',
        style: Huruf.isi,
      ),
    IsianJumlah(
      label: 'Ingatkan kalau stok di bawah (boleh kosong)',
      pengendali: _minimum,
      satuan: _satuan,
      berubah: (_) => _diubah(),
    ),
  ];

  List<Widget> _lainnya() => [
    Text('Diskon tetap', style: Huruf.label),
    Pilihan(
      daftar: {for (final d in _DiskonTetap.values) d: d.nama},
      terpilih: _diskon,
      dipilih: (d) => _diubah(() => _diskon = d),
    ),
    if (_diskon != _DiskonTetap.tidak)
      _isian(
        _Kolom.diskon,
        (salah) => _diskon == _DiskonTetap.persen
            ? IsianPersen(
                label: 'Diskon persen',
                pengendali: _diskonPersen,
                salah: salah,
                berubah: (_) => _diubah(),
              )
            : IsianRupiah(
                label: 'Diskon per $_satuan',
                pengendali: _diskonRupiah,
                salah: salah,
                berubah: (_) => _diubah(),
              ),
      ),
    Isian(
      label: 'Rak (boleh kosong)',
      contoh: 'Misalnya A3',
      pengendali: _rak,
      berubah: (_) => _diubah(),
    ),
    Isian(
      label: 'Berat (boleh kosong)',
      pengendali: _berat,
      akhiran: 'gram',
      contoh: '0',
      papanKetik: TextInputType.number,
      penyaring: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(7),
      ],
      berubah: (_) => _diubah(),
    ),
    Isian(
      label: 'Keterangan (boleh kosong)',
      pengendali: _keterangan,
      berubah: (_) => _diubah(),
    ),
    Text('Tampil di layar kasir', style: Huruf.label),
    Pilihan(
      daftar: const {true: 'Tampilkan', false: 'Sembunyikan'},
      terpilih: _tampil,
      dipilih: (t) => _diubah(() => _tampil = t),
    ),
  ];
}

/// Beberapa isian yang berhubungan, dalam satu kartu.
class _Bagian extends StatelessWidget {
  const _Bagian(this.judul, this.isi);

  final String judul;
  final List<Widget> isi;

  @override
  Widget build(BuildContext context) => Kartu(
    judul: judul,
    isi: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: isi,
        ),
      ),
    ],
  );
}

class _IsianSatuan extends StatefulWidget {
  const _IsianSatuan();

  @override
  State<_IsianSatuan> createState() => _IsianSatuanState();
}

class _IsianSatuanState extends State<_IsianSatuan> {
  final _nama = TextEditingController();
  String? _salah;

  @override
  void dispose() {
    _nama.dispose();
    super.dispose();
  }

  void _pakai() {
    final nama = _nama.text.trim();
    if (nama.isEmpty) {
      setState(() => _salah = 'Isi satuannya dulu.');
      return;
    }
    Navigator.of(context).pop(nama);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Isian(
        label: 'Nama satuan',
        contoh: 'Misalnya Ikat',
        pengendali: _nama,
        besarkanKata: true,
        penyaring: [LengthLimitingTextInputFormatter(12)],
        salah: _salah,
        berubah: (_) => setState(() => _salah = null),
        selesai: (_) => _pakai(),
      ),
      Tombol('Pakai satuan ini', ditekan: _pakai),
    ],
  );
}

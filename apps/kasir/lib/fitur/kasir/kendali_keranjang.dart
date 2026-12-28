import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inti_dart/inti_dart.dart' hide Diskon;

import '../../aplikasi/penyedia.dart';
import '../../aplikasi/penyedia_kasir.dart';
import '../../data/data_kasirio.dart';
import '../../data/izin.dart';
import '../../data/simpanan/simpanan_barang.dart';
import '../../data/simpanan/simpanan_keranjang.dart';
import '../../data/simpanan/simpanan_pin.dart';
import '../../data/simpanan/simpanan_potongan.dart';
import '../../data/simpanan/umum.dart';
import '../../data/tabel/pesanan.dart';
import '../../data/tabel/staf.dart';
import '../../data/hitungan_keranjang.dart';
import '../../data/hitungan_pesanan.dart';

final penyediaKeranjang =
    AsyncNotifierProvider<KendaliKeranjang, KeadaanKeranjang>(
      KendaliKeranjang.new,
      retry: (_, _) => null,
    );

/// Barang di keranjang menurut data yang sekarang, termasuk stoknya.
final penyediaBarangKeranjang = StreamProvider<Map<String, BarangStok>>((ref) {
  // Teks, supaya tidak membaca ulang saat hanya jumlahnya yang berubah.
  final id = ref.watch(
    penyediaKeranjang.select((k) => _idBarang(k.value?.isi).join(' ')),
  );
  return ref
      .watch(penyediaSimpananKasir)
      .pantauIsi(
        ref.watch(penyediaTempat).requireValue!,
        id.isEmpty ? const {} : id.split(' ').toSet(),
      );
});

/// Peringatan dan perkiraan untung keranjang yang sekarang.
final penyediaPeriksaKeranjang = FutureProvider<PeriksaKeranjang>((ref) async {
  final keadaan = ref.watch(penyediaKeranjang).value;
  ref
    ..watch(penyediaBarangKeranjang)
    ..watch(penyediaPilihanKasir)
    ..watch(penyediaPetugas);
  if (keadaan == null || keadaan.isi.kosong) return const PeriksaKeranjang();
  return ref.read(penyediaKeranjang.notifier).periksa();
});

Set<String> _idBarang(IsiKeranjang? isi) => {
  for (final b in isi?.baris ?? const <KeranjangBaris>[]) ?b.barangId,
};

class KeadaanKeranjang {
  const KeadaanKeranjang(
    this.isi, {
    this.gagalSimpan = false,
    this.dipulihkan = false,
    this.disetujui = const {},
    this.penyetuju,
  });

  final IsiKeranjang isi;

  /// Isinya masih ada di layar, tetapi belum tersimpan di perangkat.
  final bool gagalSimpan;

  /// Isinya dari sebelum aplikasi ditutup.
  final bool dipulihkan;

  /// Tanda dari [PeriksaKeranjang.perluPin] yang sudah disetujui dengan PIN.
  final Set<String> disetujui;

  /// Pemilik yang mengisi PIN itu.
  final String? penyetuju;

  bool sudahDisetujui(PeriksaKeranjang hasil) =>
      disetujui.containsAll(hasil.perluPin);

  KeadaanKeranjang _dengan({
    IsiKeranjang? isi,
    bool? gagalSimpan,
    bool? dipulihkan,
  }) => KeadaanKeranjang(
    isi ?? this.isi,
    gagalSimpan: gagalSimpan ?? this.gagalSimpan,
    dipulihkan: dipulihkan ?? this.dipulihkan,
    disetujui: disetujui,
    penyetuju: penyetuju,
  );
}

/// Keranjang yang batas potongan dan modalnya sudah diperiksa. Diterima
/// pembayaran.
class KeranjangSiap {
  const KeranjangSiap({
    required this.isi,
    required this.total,
    this.disetujuiOleh,
  });

  final IsiKeranjang isi;
  final TotalNota total;

  /// Pemilik yang mengisi PIN. Kosong kalau PIN tidak diperlukan.
  final String? disetujuiOleh;
}

/// Jumlah terbesar satu baris: 99.999,999.
const _jumlahTerbesar = 99999999;

/// Satu-satunya yang mengubah keranjang. Setiap perubahan langsung tampil,
/// lalu disimpan berurutan di belakangnya.
class KendaliKeranjang extends AsyncNotifier<KeadaanKeranjang> {
  late Tempat _tempat;
  late SimpananKeranjang _simpanan;
  BawaanNota _bawaan = const BawaanNota();

  /// Isi terakhir yang sudah sampai di database.
  IsiKeranjang? _tersimpan;
  Future<void>? _penulisan;
  bool _menulis = false;
  bool _menutup = false;

  @override
  Future<KeadaanKeranjang> build() async {
    _simpanan = ref.watch(penyediaSimpananKeranjang);
    _tempat = ref.watch(penyediaTempat).requireValue!;
    final potongan = ref.watch(penyediaSimpananPotongan);
    ref
      ..listen(penyediaBawaanNota, (_, baru) {
        if (baru.value case final b?) _gantiBawaan(b);
      })
      // PIN pemilik hanya berlaku untuk orang yang memintanya.
      ..listen(penyediaPetugas, (lama, baru) {
        if (lama?.value?.id == baru.value?.id) return;
        if (state.value case final k?) {
          state = AsyncData(
            KeadaanKeranjang(
              k.isi,
              gagalSimpan: k.gagalSimpan,
              dipulihkan: k.dipulihkan,
            ),
          );
        }
      });
    _bawaan = await potongan.ambilBawaan(_tempat);
    final lama = await _simpanan.ambil(_tempat);
    _tersimpan = lama ?? _baru();
    return KeadaanKeranjang(
      _tersimpan!,
      dipulihkan: lama != null && !lama.kosong,
    );
  }

  KeadaanKeranjang get _sekarang => state.requireValue;
  IsiKeranjang get _isi => _sekarang.isi;

  IsiKeranjang _baru() => keranjangBaru(_tempat.perangkatId, _bawaan);

  /// Keranjang yang sudah berisi tidak ikut berubah.
  void _gantiBawaan(BawaanNota baru) {
    _bawaan = baru;
    final k = state.value;
    if (k == null || !k.isi.kosong || k.isi.keranjang.pesananId != null) return;
    state = AsyncData(k._dengan(isi: _baru().untukTukar(k.isi.tukar)));
  }

  // Isi keranjang

  /// Menambah [jumlah] (per seribu) ke baris terakhir barang itu, atau membuat
  /// baris baru kalau belum ada atau [barisBaru].
  void tambah(BarangStok barang, {int jumlah = 1000, bool barisBaru = false}) {
    final b = barang.barang;
    final lama = barisBaru
        ? -1
        : _isi.baris.lastIndexWhere(
            (x) => x.barangId == b.id && x.nominal == null,
          );
    if (lama >= 0) {
      return aturJumlah(lama, _isi.baris[lama].jumlah + jumlah);
    }
    _aturBaris([..._isi.baris, _barisBarang(b, jumlah: jumlah)]);
  }

  /// Jual menurut nominal: yang ditagih tepat sebesar [nominal].
  void tambahNominal(BarangStok barang, int nominal) {
    final b = barang.barang;
    final hitungan = hitungBarisNominal(harga: b.hargaJual, nominal: nominal);
    _aturBaris([
      ..._isi.baris,
      _barisBarang(b, jumlah: hitungan.jumlah.perseribu).copyWith(
        nominal: Value(nominal),
        diskonPersen: const Value(null),
        diskonRupiah: const Value(null),
      ),
    ]);
  }

  /// "Ketik harga saja": tidak terhubung ke barang, jadi stoknya tidak
  /// dihitung.
  void tambahKetikHarga({
    required int harga,
    String nama = '',
    int jumlah = 1000,
  }) => _aturBaris([
    ..._isi.baris,
    KeranjangBaris(
      perangkatId: _tempat.perangkatId,
      urutan: 0,
      nama: bolehKosong(nama) ?? 'Barang lain',
      isi: 1,
      jumlah: jumlah,
      harga: harga,
    ),
  ]);

  KeranjangBaris _barisBarang(Barang b, {required int jumlah}) =>
      KeranjangBaris(
        perangkatId: _tempat.perangkatId,
        urutan: 0,
        barangId: b.id,
        nama: b.nama,
        satuan: b.satuan,
        isi: 1,
        jumlah: jumlah,
        harga: b.hargaJual,
        diskonPersen: b.diskonPersen,
        diskonRupiah: b.diskonRupiah,
      );

  void aturJumlah(int urutan, int jumlah) {
    if (jumlah <= 0) {
      hapus(urutan);
      return;
    }
    _gantiBaris(
      urutan,
      _isi.baris[urutan].copyWith(jumlah: min(jumlah, _jumlahTerbesar)),
    );
  }

  /// Mengganti baris dari dialog Ubah barang. Harga dan diskonnya ditolak
  /// kalau petugas tidak berizin.
  void ubah(int urutan, KeranjangBaris baru) {
    final lama = _isi.baris[urutan];
    if (baru.barangId != null && baru.harga != lama.harga) {
      _pastikan((p) => p.bolehUbahHarga, 'mengubah harga');
    }
    if (baru.diskonPersen != lama.diskonPersen ||
        baru.diskonRupiah != lama.diskonRupiah) {
      // Menjual menurut nominal selalu tanpa diskon baris.
      if (baru.nominal == null) _pastikanDiskon();
    }
    _gantiBaris(
      urutan,
      baru.nominal == null
          ? baru
          : baru.copyWith(jumlah: baru.hitungan.jumlah.perseribu),
    );
  }

  void _gantiBaris(int urutan, KeranjangBaris baru) =>
      _aturBaris([..._isi.baris]..[urutan] = baru);

  /// Mengembalikan isi sebelumnya, untuk [kembalikan].
  IsiKeranjang hapus(int urutan) {
    final lama = _isi;
    // Pesanan yang sedang dibuka ikut dilepas, supaya barang pembeli
    // berikutnya tidak masuk ke pesanan itu.
    if (lama.baris.length == 1) return kosongkan();
    _aturBaris([...lama.baris]..removeAt(urutan));
    return lama;
  }

  /// Mengembalikan isi sebelumnya, untuk [kembalikan].
  IsiKeranjang kosongkan() {
    final lama = _isi;
    _ubah(_baru().untukTukar(lama.tukar));
    return lama;
  }

  /// Mengurungkan [hapus] atau [kosongkan]. Yang ditambahkan sesudahnya tetap
  /// ada.
  void kembalikan(IsiKeranjang lama, {int? urutan}) {
    final sekarang = _isi;
    if (urutan != null && !sekarang.kosong) {
      final baris = [...sekarang.baris];
      return _aturBaris(
        baris..insert(min(urutan, baris.length), lama.baris[urutan]),
      );
    }
    _ubah(
      IsiKeranjang(
        lama.keranjang,
        baris: _urut([...lama.baris, ...sekarang.baris]),
        biaya: lama.biaya,
        tukar: sekarang.tukar,
      ),
    );
  }

  // Untuk seluruh nota

  /// Isi salah satu: [persen] atau [rupiah]. Kosong keduanya berarti tanpa
  /// diskon, dan itu boleh untuk siapa saja.
  void aturDiskon({String? nama, int? persen, int? rupiah}) {
    if (persen != null || rupiah != null) _pastikanDiskon();
    _aturNota(
      (k) => k.copyWith(
        namaDiskon: Value(nama),
        diskonPersen: Value(persen),
        diskonRupiah: Value(rupiah),
      ),
    );
  }

  void aturPajak({String? nama, int persen = 0}) =>
      _aturNota((k) => k.copyWith(namaPajak: Value(nama), pajakPersen: persen));

  void aturPelanggan(String? id) =>
      _aturNota((k) => k.copyWith(pelangganId: Value(id)));

  void aturCatatan(String teks) =>
      _aturNota((k) => k.copyWith(catatan: Value(bolehKosong(teks))));

  void aturMeja(String teks) {
    final meja = bolehKosong(teks);
    _aturNota(
      (k) => k.copyWith(
        meja: Value(meja),
        jenis: meja == null ? JenisPesanan.umum : JenisPesanan.meja,
      ),
    );
  }

  void aturBiaya(List<({String nama, int jumlah})> biaya) => _ubah(
    _isi.dengan(
      biaya: [
        for (final (i, b) in biaya.indexed)
          KeranjangBiaya(
            perangkatId: _tempat.perangkatId,
            urutan: i,
            nama: b.nama,
            jumlah: b.jumlah,
          ),
      ],
    ),
  );

  void _aturNota(Keranjang Function(Keranjang k) ganti) =>
      _ubah(_isi.dengan(keranjang: ganti(_isi.keranjang)));

  /// Barang berikutnya menggantikan yang diretur. Keranjangnya harus kosong.
  void mulaiTukar(TukarBarang tukar) {
    if (!_isi.lepas) throw StateError('Keranjang masih berisi.');
    _ubah(_baru().untukTukar(tukar));
  }

  /// Returnya tetap tersimpan. Hanya notanya tidak lagi dihubungkan.
  void lepasTukar() => _ubah(_isi.untukTukar(null));

  // Batas dan persetujuan

  /// Memeriksa stok, potongan, dan modal dengan data yang paling baru.
  Future<PeriksaKeranjang> periksa() async {
    final simpanan = ref.read(penyediaSimpananKasir);
    final isi = _isi;
    final barang = await simpanan.ambilIsi(_tempat, _idBarang(isi));
    return periksaKeranjang(
      isi,
      barang: barang,
      stokModal: await simpanan.stokModal(_tempat, barang.values),
      pilihan: await simpanan.ambilPilihan(_tempat),
      batasDiskon: _peran == Peran.pemilik ? null : batasDiskonStaf,
    );
  }

  /// Mengingat persetujuan pemilik selama yang disetujui tidak berubah.
  void setujui(PeriksaKeranjang hasil, BuktiPemilik bukti) {
    final k = _sekarang;
    state = AsyncData(
      KeadaanKeranjang(
        k.isi,
        gagalSimpan: k.gagalSimpan,
        dipulihkan: k.dipulihkan,
        disetujui: {...k.disetujui, ...hasil.perluPin},
        penyetuju: bukti.stafId,
      ),
    );
  }

  /// Yang diserahkan ke pembayaran. Kosong kalau masih perlu PIN pemilik.
  Future<KeranjangSiap?> siapkan() async {
    final isi = _isi;
    final hasil = await periksa();
    final pilihan = await ref.read(penyediaSimpananKasir).ambilPilihan(_tempat);
    if (!identical(isi, _isi) || !_sekarang.sudahDisetujui(hasil)) return null;
    return KeranjangSiap(
      isi: isi,
      total: isi.total(kelipatan: pilihan.pembulatan),
      disetujuiOleh: hasil.perluPin.isEmpty ? null : _sekarang.penyetuju,
    );
  }

  Peran? get _peran => ref.read(penyediaPetugas).value?.peran;

  void _pastikanDiskon() => _pastikan((p) => p.bolehDiskon, 'memberi diskon');

  void _pastikan(bool Function(Peran p) boleh, String untuk) {
    final peran = _peran;
    if (peran == null || !boleh(peran)) {
      throw TidakBisaDisimpan('Anda belum punya izin $untuk.');
    }
  }

  // Penyimpanan

  void _aturBaris(List<KeranjangBaris> baris) =>
      _ubah(_isi.dengan(baris: _urut(baris)));

  List<KeranjangBaris> _urut(List<KeranjangBaris> baris) => [
    for (final (i, b) in baris.indexed) b.copyWith(urutan: i),
  ];

  void _ubah(IsiKeranjang isi) {
    // Notanya sedang disimpan, jadi isinya tidak boleh bergeser.
    if (_menutup) return;
    state = AsyncData(_sekarang._dengan(isi: isi, dipulihkan: false));
    _simpan();
  }

  void cobaSimpanLagi() => _simpan();

  void _simpan() {
    if (_menulis) return;
    _menulis = true;
    _penulisan = _tulisTerus();
  }

  /// Satu penulisan dalam satu waktu. Setelah selesai, isi yang paling baru
  /// ditulis lagi kalau sudah berbeda.
  Future<void> _tulisTerus() async {
    try {
      while (!identical(_isi, _tersimpan)) {
        final isi = _isi;
        if (isi.kosong && isi.keranjang.pesananId == null) {
          await _simpanan.kosongkan(_tempat);
        } else {
          await _simpanan.simpan(isi);
        }
        _tersimpan = isi;
        if (!ref.mounted) return;
      }
      if (_sekarang.gagalSimpan) {
        state = AsyncData(_sekarang._dengan(gagalSimpan: false));
      }
    } on Object {
      // Jualan tetap jalan. Perubahan berikutnya mencoba lagi.
      if (ref.mounted) state = AsyncData(_sekarang._dengan(gagalSimpan: true));
    } finally {
      _menulis = false;
    }
  }

  /// Menunggu semua perubahan sampai di database.
  Future<void> tungguTersimpan() async => _penulisan;

  /// Menyimpan nota atau pesanan, lalu mengosongkan keranjang di layar.
  ///
  /// [simpan] wajib memanggil `SimpananKeranjang.kosongkan` di dalam
  /// transaksinya. Kalau gagal, isi keranjangnya tetap.
  Future<T> tutupDengan<T>(Future<T> Function(IsiKeranjang isi) simpan) =>
      _ganti(simpan, (_) => _baru());

  /// Mengganti isi keranjang dengan hasil [simpan], misalnya pesanan yang
  /// dibuka. [simpan] wajib menulis isi barunya ke `SimpananKeranjang` di
  /// dalam transaksinya. Kalau gagal, isi keranjangnya tetap.
  Future<IsiKeranjang> gantiDengan(
    Future<IsiKeranjang> Function(IsiKeranjang isi) simpan,
  ) => _ganti(simpan, (baru) => baru.untukTukar(_isi.tukar));

  Future<T> _ganti<T>(
    Future<T> Function(IsiKeranjang isi) simpan,
    IsiKeranjang Function(T hasil) isiBaru,
  ) async {
    if (_menutup) throw StateError('Keranjang sedang ditutup.');
    _menutup = true;
    try {
      await _penulisan;
      final hasil = await simpan(_isi);
      final baru = isiBaru(hasil);
      _tersimpan = baru;
      if (ref.mounted) state = AsyncData(KeadaanKeranjang(baru));
      return hasil;
    } finally {
      _menutup = false;
    }
  }
}
